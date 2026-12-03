import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wizzridedriverapp/captain/api.dart';
import 'package:wizzridedriverapp/captain/i18n.dart';
import 'package:wizzridedriverapp/main_captain.dart';

import 'captain_screens_test.dart' as screens;

class MemoryStore implements TokenStore {
  final Map<String, String> data = {};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> delete(String key) async => data.remove(key);
}

http.Response ok(Object data) => http.Response(jsonEncode({'success': true, 'data': data}), 200);
http.Response fail(String code, int status) =>
    http.Response(jsonEncode({'success': false, 'error': {'code': code, 'message': 'msg $code'}}), status);

/// A fake calls-v1 + captain-v1 server: OTP 123456 works for 9876543210.
/// Today's trip has two passengers unless [noTrip]; actions change their status.
MockClient fakeServer({List<http.Request>? log, bool noTrip = false}) {
  final passengers = noTrip
      ? <Map<String, dynamic>>[]
      : [
          {'type': 'wizzshare', 'pnr': 'AB1234', 'name': 'Ravi Kumar', 'seat': '3', 'pickup': 'NJP Station', 'drop': 'Gangtok', 'time': '07:30 AM', 'status': 'waiting', 'rating': 4.6},
          {'type': 'wizzshare', 'pnr': 'CD5678', 'name': 'Mina Rai', 'seat': '4', 'pickup': 'Sevoke Road', 'drop': 'Ranipool', 'time': '07:45 AM', 'status': 'boarded', 'rating': null},
          {'type': 'wizzshare', 'pnr': 'EF9012', 'name': 'Tenzing Bhutia', 'seat': '5', 'pickup': 'Siliguri', 'drop': 'Gangtok', 'time': '07:50 AM', 'status': 'dropped', 'rating': 4.9},
          {'type': 'wizzblack', 'pnr': 'F123456', 'name': 'Sonam Lepcha', 'seat': '3', 'pickup': 'Bagdogra Airport', 'drop': 'MG Marg', 'time': '01:15 PM', 'status': 'waiting', 'rating': null},
          {'type': 'sightseeing', 'pnr': 'SSG-1001', 'name': 'Priya Sharma', 'seat': '2', 'pickup': 'MG Marg Taxi Stand', 'drop': 'Tsomgo Lake', 'time': '05:30 PM', 'status': 'waiting', 'rating': null},
        ];
  Map<String, dynamic> trip(String key, String type, String title, String from, String to) {
    final ps = passengers.where((p) => p['type'] == type).toList();
    final n = (List<String> s) => ps.where((p) => s.contains(p['status'])).length;
    return {'key': key, 'type': type, 'title': title, 'from': from, 'to': to, 'departure': ps.first['time'],
            'total': ps.length, 'boarded': n(['boarded', 'dropped']), 'dropped': n(['dropped']), 'can_board': type != 'sightseeing', 'passengers': ps};
  }
  Map<String, dynamic> find(String pnr) => passengers.firstWhere((p) => p['pnr'] == pnr.toUpperCase());
  return MockClient((req) async {
    log?.add(req);
    final body = req.body.isEmpty ? <String, dynamic>{} : jsonDecode(req.body) as Map<String, dynamic>;
    final driver = {'id': 476, 'first_name': 'Ashish', 'last_name': 'Mittal'};
    switch (req.url.path) {
      case '/auth/driver/otp':
        return body['phone'] == '9876543210' ? ok({'expires_in': 300}) : fail('NOT_A_DRIVER', 404);
      case '/auth/driver/verify':
        return body['otp'] == '123456' ? ok({'token': 'tok', 'expires_in_days': 30, 'driver': driver}) : fail('WRONG_OTP', 401);
      case '/auth/me':
        return req.headers['Authorization'] == 'Bearer tok' ? ok({'driver': driver}) : fail('SESSION_ENDED', 401);
      case '/auth/logout':
        return ok({'logged_out': true});
      case '/trips/today':
        return ok({
          'trips': passengers.isEmpty
              ? []
              : [
                  trip('wizzshare', 'wizzshare', 'SLG-GTK', 'Siliguri', 'Gangtok'),
                  trip('wizzblack:F123456', 'wizzblack', 'Innova', 'Bagdogra', 'Gangtok'),
                  trip('sightseeing:d7', 'sightseeing', 'Tsomgo Lake & Baba Mandir', 'MG Marg Taxi Stand', 'Tsomgo Lake'),
                ],
        });
      case '/trips/board':
        if (!passengers.any((p) => p['pnr'] == '${body['pnr']}'.toUpperCase())) return fail('NOT_ON_YOUR_TRIP', 404);
        find(body['pnr'])['status'] = 'boarded';
        return ok({});
      case '/trips/drop':
        find(body['pnr'])['status'] = 'dropped';
        return ok({});
      case '/trips/no-show':
        return ok({'reported': true});
      case '/trips/call':
        return ok({'calling': true});
    }
    return fail('NOT_FOUND', 404);
  });
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting();
  });

  test('every text exists in English, Hindi and Nepali', () {
    final en = kStrings['en']!.keys.toSet();
    for (final lang in ['hi', 'ne']) {
      expect(kStrings[lang]!.keys.toSet(), en, reason: lang);
      expect(kStrings[lang]!.values.where((v) => v.trim().isEmpty), isEmpty, reason: lang);
    }
  });

  group('Api', () {
    test('login stores the token and sends it afterwards', () async {
      final log = <http.Request>[];
      final store = MemoryStore();
      final api = Api(client: fakeServer(log: log), store: store, base: 'https://x', captainBase: 'https://x');
      final d = await api.verifyOtp('9876543210', '123456');
      expect(d.fullName, 'Ashish Mittal');
      expect(d.initials, 'AM');
      expect(store.data['token'], 'tok');
      expect(store.data['device_id'], hasLength(32));
      expect(jsonDecode(log.first.body)['device_id'], store.data['device_id']);
      expect((await api.me())!.id, 476);
      expect(log.last.headers['Authorization'], 'Bearer tok');
    });

    test('server errors keep their code', () async {
      final api = Api(client: fakeServer(), store: MemoryStore(), base: 'https://x', captainBase: 'https://x');
      await expectLater(api.requestOtp('9000000000'),
          throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NOT_A_DRIVER')));
      await expectLater(api.verifyOtp('9876543210', '000000'),
          throwsA(isA<ApiException>().having((e) => e.code, 'code', 'WRONG_OTP')));
    });

    test('a session ended by the server clears the token and says why', () async {
      final store = MemoryStore()..data.addAll({'token': 'old', 'driver': '{"id":1}'});
      final api = Api(client: fakeServer(), store: store, base: 'https://x', captainBase: 'https://x');
      expect(await api.me(), isNull);
      expect(store.data.containsKey('token'), isFalse);
      expect(store.data.containsKey('driver'), isFalse);
      expect(api.logoutReason, 'SESSION_ENDED');
    });

    test('offline: no internet error, and the saved driver is used', () async {
      final store = MemoryStore()
        ..data.addAll({'token': 'tok', 'driver': '{"id":476,"first_name":"Ashish","last_name":""}'});
      final api = Api(client: MockClient((_) async => throw const SocketException('down')), store: store, base: 'https://x', captainBase: 'https://x');
      await expectLater(api.requestOtp('9876543210'),
          throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NO_INTERNET')));
      expect((await api.me())!.firstName, 'Ashish');
      expect(store.data['token'], 'tok');
    });
  });

  testWidgets('log in, switch to Hindi, log out', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    final api = Api(client: fakeServer(), store: MemoryStore(), base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang()));
    await tester.pumpAndSettle();

    // Bad number is caught on the phone.
    await tester.enterText(find.byKey(const Key('phone')), '12345');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pump();
    expect(find.text(kStrings['en']!['bad_phone']!), findsOneWidget);

    // Not a driver: the server's code is shown as our own text.
    await tester.enterText(find.byKey(const Key('phone')), '9000000000');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['err_NOT_A_DRIVER']!), findsOneWidget);

    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('otp')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('otp')), '000000');
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['err_WRONG_OTP']!), findsOneWidget);

    await tester.enterText(find.byKey(const Key('otp')), '123456'); // submits by itself at 6 digits
    await tester.pumpAndSettle();
    expect(find.text('Namaste, Ashish'), findsOneWidget);
    expect(find.byKey(const Key('sos')), findsOneWidget);
    expect(find.byKey(const Key('voice')), findsOneWidget);

    // Today's trip on Home, then board / call / drop on Passengers.
    expect(find.text('SLG-GTK'), findsOneWidget);
    expect(find.text('2 of 3'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('view_passengers')));
    await tester.tap(find.byKey(const Key('view_passengers')));
    await tester.pumpAndSettle();
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.textContaining('98'), findsNothing); // no phone numbers anywhere

    await tester.tap(find.byKey(const Key('board_AB1234')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pnr')), 'zz0000');
    await tester.tap(find.byKey(const Key('pnr_ok')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['err_NOT_ON_YOUR_TRIP']!), findsOneWidget);
    await tester.tap(find.byKey(const Key('board_AB1234')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pnr')), 'ab1234');
    await tester.tap(find.byKey(const Key('pnr_ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('board_AB1234')), findsNothing);
    expect(find.text('3 of 5'), findsOneWidget); // all trips today

    await tester.tap(find.byKey(const Key('call_AB1234')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['calling']!), findsOneWidget);

    await tester.tap(find.byKey(const Key('drop_AB1234')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byKey(const Key('rate_save'))).onPressed, isNull); // needs a rating
    await tester.tap(find.byKey(const Key('star_5')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('rate_save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('drop_AB1234')), findsNothing);

    // WizzBlack: board, then drop with a simple confirm (no rating). Sightseeing: call only.
    await tester.scrollUntilVisible(find.byKey(const Key('board_F123456')), 300, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.byKey(const Key('board_F123456')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('board_F123456')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pnr')), 'F123456');
    await tester.tap(find.byKey(const Key('pnr_ok')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('drop_F123456')), 300, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.byKey(const Key('drop_F123456')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drop_F123456')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('star_5')), findsNothing);
    await tester.tap(find.byKey(const Key('drop_ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('drop_F123456')), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const Key('call_SSG-1001')), 300, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.byKey(const Key('call_SSG-1001')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('board_SSG-1001')), findsNothing);
    expect(find.text('Sightseeing'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_menu')));
    await tester.pumpAndSettle();
    expect(find.text('Ashish Mittal'), findsOneWidget);
    expect(find.text('Captain ID · WZ-C-0476'), findsOneWidget);

    await tester.ensureVisible(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['hi']!['tab_home']!), findsOneWidget);

    await tester.ensureVisible(find.text(kStrings['hi']!['logout']!));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kStrings['hi']!['logout']!));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kStrings['hi']!['logout']!).last); // confirm in the dialog
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
    expect(find.text(kStrings['hi']!['login_title']!), findsOneWidget);
  });

  group('screenshots', screens.main); // writes tool/shots/*.png
}
