import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wizzridedriverapp/captain/api.dart';
import 'package:wizzridedriverapp/captain/capture.dart';
import 'package:wizzridedriverapp/captain/fuel.dart';
import 'package:wizzridedriverapp/captain/i18n.dart';
import 'package:wizzridedriverapp/captain/me.dart';
import 'package:wizzridedriverapp/captain/safety.dart';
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
http.Response fail(String code, int status, [String? message]) =>
    http.Response(jsonEncode({'success': false, 'error': {'code': code, 'message': message ?? 'msg $code'}}), status);

/// Camera, AI and GPS stand-ins: every photo is a tiny PNG, one face, the odometer reads 52,140.
final tinyPng = Uint8List.fromList(base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='));
/// Spoken-alert clips the app asked to play (item 8f).
final played = <String>[];

Capture fakeCapture({int faces = 1, String text = 'TRIP 0.0\n052140 km\n12:45', double? yaw = 30}) => Capture(
      photo: (context, {required selfie, required hintKey}) async => tinyPng,
      countFaces: (_) async => faces,
      faceYaw: (_) async => yaw, // the head-turn photo
      readText: (_) async => text,
      location: () async => (27.33, 88.61),
      play: played.add,
    );

/// A fake calls-v1 + captain-v1 server: OTP 123456 works for 9876543210.
/// Today's trip has two passengers unless [noTrip]; actions change their status.
MockClient fakeServer({List<http.Request>? log, bool noTrip = false, bool checklistDone = true, bool faceMatches = true, bool Function()? down, int trainingDue = 0}) {
  final cl = <String, dynamic>{
    'day': '2026-12-03', 'car': {'number': 'SK01P1234', 'type': 'Innova'}, 'selfie': checklistDone, 'vehicle': checklistDone,
    'skipped': false, 'can_skip': true, 'odometer_start': checklistDone ? {'reading': 52040} : null, 'odometer_end': null,
    'last_reading': 52000, 'flag': null, 'selfie_match': null, 'car_alerts': {'speeding': 2, 'long_drive': 0},
    'training': {'due': trainingDue, 'blocking': false},
  };
  Map<String, dynamic> clState() => cl..['ready'] = cl['selfie'] == true && cl['vehicle'] == true && cl['odometer_start'] != null;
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
  final fuel = <Map<String, dynamic>>[];
  var nextId = 3;
  final posts = <Map<String, dynamic>>[
    {'id': 1, 'kind': 'hq', 'text': 'Welcome to the new Captains\' Wall!', 'pinned': true, 'author': 'Wizzride HQ', 'initials': 'HQ',
      'mine': false, 'likes': 4, 'liked': false, 'reported': false, 'created_at': '2026-12-01 09:00:00', 'expires_at': null},
    {'id': 2, 'kind': 'post', 'text': 'Fuel at Melli pump is back to normal.', 'pinned': false, 'author': 'Tenzin B.', 'initials': 'TB',
      'mine': false, 'likes': 0, 'liked': false, 'reported': false, 'created_at': '2026-12-03 08:00:00', 'expires_at': null},
  ];
  Map<String, dynamic> post(int id) => posts.firstWhere((p) => p['id'] == id);
  Map<String, dynamic> find(String pnr) => passengers.firstWhere((p) => p['pnr'] == pnr.toUpperCase());
  return MockClient((req) async {
    if (down?.call() ?? false) throw const SocketException('no signal');
    log?.add(req);
    final isJson = req.headers['Content-Type']?.contains('json') ?? false;
    final body = isJson && req.bodyBytes.isNotEmpty ? jsonDecode(req.body) as Map<String, dynamic> : <String, dynamic>{};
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
      case '/me':
        return ok({'name': 'Ashish Mittal', 'photo': null, 'captain_id': 'WZ-C-0476', 'trips_completed': 812, 'joined': '2021-04-01',
          'licence_no': 'SK0120210001234', 'blood_group': 'B+', 'emergency_contact': 'Rita (Wife)', 'car': {'number': 'SK01P1234', 'type': 'Innova'},
          'documents': [
            {'key': 'insuranceExpiry', 'label': 'Insurance', 'expiry': '2026-12-13', 'days_left': 10, 'state': 'soon'},
            {'key': 'pollutionExpiry', 'label': 'Pollution (PUC)', 'expiry': '2026-12-01', 'days_left': -2, 'state': 'expired'},
            {'key': 'rcBookExpiry', 'label': 'RC book', 'expiry': '2030-05-01', 'days_left': 1245, 'state': 'ok'},
          ]});
      case '/me/ratings':
        return ok({'count': 128, 'overall': 4.7, 'categories': {'behaviour': 4.8, 'punctuality': 4.6, 'cleanliness': 4.7, 'car_condition': 4.6},
          'stars': {'1': 1, '2': 1, '3': 5, '4': 16, '5': 105},
          'recent': [{'name': 'Ravi', 'date': '2026-12-02', 'rating': 5, 'comment': 'Very safe driving on the hill roads.'}]});
      case '/leave':
        if (req.method == 'POST') return body['reason'] == 'overlap' ? fail('LEAVE_REFUSED', 409, 'Leave request overlaps with an already approved leave.') : ok({'leaves': []});
        return ok({'leaves': [
          {'start': '2099-12-20', 'end': '2099-12-22', 'days': 3, 'reason': 'Family function', 'status': 'APPROVED', 'applied': '2026-12-01 10:00:00'},
          {'start': '2026-01-05', 'end': '2026-01-05', 'days': 1, 'reason': 'Doctor', 'status': 'PENDING', 'applied': '2026-01-01 10:00:00'},
        ]});
      case '/wall':
        if (req.method == 'POST') {
          posts.insert(1, {'id': nextId++, 'kind': body['kind'], 'text': body['text'], 'pinned': false, 'author': 'Ashish M.', 'initials': 'AM',
            'mine': true, 'likes': 0, 'liked': false, 'reported': false, 'created_at': DateTime.now().toIso8601String(), 'expires_at': null});
        }
        return ok({'posts': posts});
      case '/wall/like':
        final p = post(body['id'] as int);
        p['liked'] = !(p['liked'] as bool);
        p['likes'] = (p['likes'] as int) + (p['liked'] == true ? 1 : -1);
        return ok({'posts': posts});
      case '/wall/report':
        post(body['id'] as int)['reported'] = true;
        return ok({'posts': posts});
      case '/wall/delete':
        posts.removeWhere((p) => p['id'] == body['id']);
        return ok({'posts': posts});
      case '/training':
        Map<String, dynamic> q(String t, List<String> o) => {'q': {'en': t}, 'options': {'en': o}};
        return ok({'due': trainingDue, 'blocking': false, 'modules': [
          {'id': 'hill_driving', 'safety': true, 'title': {'en': 'Hill driving'}, 'video': {}, 'status': 'todo',
            'video_pct': 95, 'video_done': true, 'attempts': 0, 'quiz': [q('Who has the right of way?', ['Downhill', 'Uphill']), q('Coast in neutral?', ['Never', 'Always'])]},
          {'id': 'captain_app', 'safety': false, 'title': {'en': 'Using the Captain app'}, 'video': {}, 'status': 'todo',
            'video_pct': 0, 'video_done': false, 'attempts': 0, 'quiz': [q('Board how?', ['QR', 'Name'])]},
        ]});
      case '/training/quiz':
        final a = body['answers'] as List;
        final right = [a[0] == 1, a[1] == 0];
        return ok({'score': right.every((r) => r) ? 100 : 50, 'passed': right.every((r) => r), 'results': right, 'points': right.every((r) => r) ? 20 : 0});
      case '/points':
        return ok({
          'week': {'from': '2026-11-30', 'to': '2026-12-06', 'points': 18,
            'parts': {'checklist': 10, 'clean': 0, 'ratings': 1, 'fuel': 2, 'mileage': 10, 'training': 0, 'speeding': -5, 'long_drive': 0}},
          'streak': 3,
          'badges': [{'badge': 'first_week', 'period': null, 'earned_at': '2026-12-04 09:00:00'}],
          'all_badges': ['first_week', 'on_a_roll', 'iron_streak', 'safe_hands', 'crowd_favourite', 'fuel_keeper', 'road_guardian', 'top3'],
          'leaderboard': {'top': [{'rank': 1, 'name': 'Tenzin B.', 'points': 40, 'me': false}, {'rank': 2, 'name': 'Ashish M.', 'points': 18, 'me': true}],
            'my_rank': 2, 'drivers': 2},
          'mileage': {'car': 'SK01P1234', 'car_type': 'Innova', 'today_km': 100, 'last_fill': 12.0, 'month': 12.0, 'model_avg': 11.0},
        });
      case '/safety/limits':
        return ok({'defaults': {'hill': 40, 'plain': 60, 'hill_altitude_m': 400, 'over_by': 5, 'drive_hours': 4, 'break_minutes': 15},
          'zones': [], 'osm_date': '2026-12-04T06:50:27Z', 'points': [[27.33, 88.61, 30]]});
      case '/safety/event':
        return ok({'saved': true});
      case '/fuel':
        if (req.method == 'POST') {
          final f = latin1.decode(req.bodyBytes);
          String field(String n) => RegExp('name="$n"\r\n\r\n([^\r]*)').firstMatch(f)!.group(1)!;
          fuel.insert(0, {'id': fuel.length + 1, 'day': '2026-12-04', 'car': 'SK01P1234', 'litres': double.parse(field('litres')),
            'rate': double.parse(field('rate')), 'amount': double.parse(field('amount')), 'odometer': null, 'flag': null, 'created_at': '2026-12-04 10:00:00'});
        }
        final body = latin1.decode(req.bodyBytes);
        return ok({'entries': fuel, 'flag': null,
          'km_per_litre': req.method == 'POST' && body.contains('name="full_tank"\r\n\r\n1') && body.contains('name="odometer"') ? 12.0 : null,
          'month': {'litres': fuel.fold<double>(0, (a, e) => a + (e['litres'] as double)), 'amount': fuel.fold<double>(0, (a, e) => a + (e['amount'] as double)), 'count': fuel.length}});
      case '/sos':
        return ok({'sent': true});
      case '/checklist/today':
        return ok(clState());
      case '/checklist/selfie' || '/checklist/vehicle' when !latin1.decode(req.bodyBytes).contains('name="lat"'):
        return fail('NO_LOCATION', 422); // the phone must send where it is (checked against the car's GPS)
      case '/checklist/selfie':
        final accept = latin1.decode(req.bodyBytes).contains('name="accept"');
        if (!faceMatches && !accept) return fail('FACE_MISMATCH', 422);
        cl..['selfie'] = true..['selfie_match'] = faceMatches ? 'new' : 'unverified';
        return ok(clState());
      case '/checklist/vehicle':
        cl['vehicle'] = true;
        return ok(clState());
      case '/checklist/skip':
        cl..['selfie'] = true..['vehicle'] = true..['skipped'] = true..['can_skip'] = false;
        return ok(clState());
      case '/odometer':
        final f = latin1.decode(req.bodyBytes); // multipart (photo bytes are not UTF-8)
        final reading = int.parse(RegExp(r'name="reading"\r\n\r\n(\d+)').firstMatch(f)!.group(1)!);
        if (reading < 52000 && !f.contains('name="confirm"')) return fail('READING_TOO_LOW', 409, 'This is lower than the last reading (52000 km).');
        cl[f.contains('name="kind"\r\n\r\nend') ? 'odometer_end' : 'odometer_start'] = {'reading': reading};
        cl['flag'] = reading < 52000 ? 'below_52000' : null;
        return ok(clState());
      case '/trips/board':
        if (clState()['ready'] != true) return fail('CHECKLIST_PENDING', 409);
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

  test('item 8b: offline — saved lists, trip actions saved and sent in order', () async {
    var down = false;
    final log = <http.Request>[];
    final store = MemoryStore()..data['token'] = 'tok';
    final api = Api(client: fakeServer(log: log, down: () => down), store: store, base: 'https://x', captainBase: 'https://x');
    String status(Today t, String pnr) => t.trips.expand((t) => t.passengers).firstWhere((p) => p.pnr == pnr).status;

    expect(status(await api.today(), 'AB1234'), 'waiting'); // online: saved on the phone
    down = true;
    expect(status(await api.today(), 'AB1234'), 'waiting'); // offline: the saved copy
    expect(api.offline.value, isTrue);
    await expectLater(api.ratings(), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NO_INTERNET'))); // never loaded

    await api.board('AB1234');
    await api.drop('AB1234', 5, 'Good');
    await api.board('ZZ9999'); // not on this trip: refused once sent
    expect(api.pending.value, 3);
    final t = await api.today();
    expect(status(t, 'AB1234'), 'dropped');
    expect(t.trips.first.dropped, 2);

    down = false;
    await api.flush();
    expect(api.pending.value, 0);
    expect(api.offline.value, isFalse);
    expect([for (final r in log.where((r) => r.method == 'POST')) r.url.path], ['/trips/board', '/trips/drop', '/trips/board']);
    expect(api.rejected.value, ['ZZ9999: msg NOT_ON_YOUR_TRIP']);
    expect(status(await api.today(), 'AB1234'), 'dropped'); // the server agrees

    await api.logout();
    expect(store.data.keys.where((k) => k.startsWith('cache:')), isEmpty);
  });

  test('item 8b: a saved "today" list from yesterday is not shown', () async {
    final store = MemoryStore()
      ..data['token'] = 'tok'
      ..data['cache:/trips/today'] = jsonEncode({'day': '2020-01-01', 'data': {'trips': []}})
      ..data['cache:/wall'] = jsonEncode({'day': '2020-01-01', 'data': {'posts': []}});
    final api = Api(client: fakeServer(down: () => true), store: store, base: 'https://x', captainBase: 'https://x');
    await expectLater(api.today(), throwsA(isA<ApiException>()));
    expect(await api.wall(), isEmpty); // older lists are still fine
  });

  testWidgets('item 8b: offline banner, boarding saved on the phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    var down = false;
    final api = Api(client: fakeServer(down: () => down), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offline_banner')), findsNothing);
    down = true;
    await tester.tap(find.byKey(const Key('tab_passengers')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('board_AB1234')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pnr')), 'AB1234');
    await tester.tap(find.byKey(const Key('pnr_ok')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['saved_offline']!), findsOneWidget);
    expect(find.byKey(const Key('board_AB1234')), findsNothing); // shown as boarded
    expect(find.byKey(const Key('offline_banner')), findsOneWidget);
    expect(find.textContaining('1 action(s) waiting'), findsOneWidget);
    down = false;
    await tester.runAsync(() => api.flush());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offline_banner')), findsNothing);
  });

  test('item 8c: speed limit at a place — correction, OSM road, then hill/plain', () {
    final l = SpeedLimits({
      'defaults': {'hill': 40, 'plain': 60},
      'hill_areas': [[26.80, 87.95, 27.15, 88.45], [26.92, 88.40, 28.20, 89.00], [25.20, 90.80, 25.95, 92.80]],
      'zones': [{'name': 'MG Marg', 'lat': 27.3289, 'lng': 88.6122, 'radius_m': 200, 'limit': 20}],
      'points': [[27.3300, 88.6100, 30], [27.3309, 88.6100, 30], [26.7000, 88.4200, 65]],
    });
    expect(l.at(27.3290, 88.6120), 20); // inside the correction
    expect(l.at(27.33045, 88.61005), 30); // on the OSM road (~50 m from a point)
    expect(l.at(27.3400, 88.6200), 40); // Gangtok: hill road not in OSM
    expect(l.at(26.7100, 88.4300), 60); // Siliguri: plains
    expect(l.at(26.7003, 88.4201), 65);
    expect(l.at(25.5700, 91.8800), 40); // Shillong
    expect(l.at(26.1400, 91.7300), 60); // Guwahati
    expect(l.at(26.8600, 88.7500), 60); // Malbazar (Dooars plains)
    expect(SpeedLimits({}).at(27.34, 88.62), 40); // nothing from the server yet: the same hill areas
  });

  test('item 8c: alerts after 10 s over the limit and after 4 h without a break', () {
    final alerts = <SafetyAlert>[];
    final m = SafetyMonitor(SpeedLimits({}), alerts.add);
    final t0 = DateTime(2026, 12, 4, 6);
    Fix at(int sec, double kmh) => Fix(27.34, 88.62, kmh, 1650, t0.add(Duration(seconds: sec)));
    for (final s in [0, 5, 9]) {
      m.onFix(at(s, 58));
    }
    expect(alerts, isEmpty); // 45 km/h is still within 40 + 5; 58 for only 9 s
    m.onFix(at(10, 58));
    expect(alerts.single.kind, 'speeding');
    expect((alerts.single.speed, alerts.single.limit), (58, 40));
    m.onFix(at(60, 60));
    expect(alerts, hasLength(1)); // at most one every 2 minutes
    m.onFix(at(70, 38));
    m.onFix(at(75, 58));
    expect(alerts, hasLength(1)); // dipped below: the 10 s start again

    alerts.clear();
    final d = SafetyMonitor(SpeedLimits({}), alerts.add);
    Fix min(int m) => Fix(27.34, 88.62, 30, 1650, t0.add(Duration(minutes: m)));
    for (var i = 0; i <= 120; i++) {
      d.onFix(min(i));
    }
    for (var i = 136; i <= 370; i++) {
      d.onFix(min(i)); // a 16-minute stop at 2 h resets the clock
    }
    expect(alerts, isEmpty);
    d.onFix(min(376));
    expect(alerts.single.kind, 'long_drive');
    expect(alerts.single.minutes, 240);
  });

  testWidgets('item 8c: the alert shows, is logged for the digest, and closes on tap', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    final log = <http.Request>[];
    final gps = StreamController<Fix>();
    final cap = fakeCapture();
    final api = Api(client: fakeServer(log: log), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: Capture(photo: cap.photo, countFaces: cap.countFaces,
        readText: cap.readText, location: cap.location, faceYaw: cap.faceYaw, positions: () => gps.stream, play: played.add)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('car_alerts')), findsOneWidget); // logged by the car's GPS while the app was closed
    expect(find.textContaining('over the speed limit 2 time(s)'), findsOneWidget);
    final t0 = DateTime(2026, 12, 4, 7);
    for (final s in [0, 6, 12]) {
      gps.add(Fix(27.3301, 88.6100, 44, 1650, t0.add(Duration(seconds: s)))); // OSM road limit 30
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('safety_alert')), findsOneWidget);
    expect(find.text('44 km/h here. Limit 30 km/h.'), findsOneWidget);
    expect(played.last, 'voice_slow_down_en.mp3'); // spoken too (item 8f)
    final ev = log.lastWhere((r) => r.url.path == '/safety/event');
    expect(jsonDecode(ev.body), allOf(containsPair('kind', 'speeding'), containsPair('speed', 44), containsPair('limit', 30), contains('at')));
    await tester.tap(find.byKey(const Key('safety_alert')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('safety_alert')), findsNothing);
    await gps.close();
  });

  testWidgets('item 8d: mileage card, streak, leaderboard, achievements; full tank needs the meter', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    final log = <http.Request>[];
    final api = Api(client: fakeServer(log: log), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture(text: 'RATE/LTR: 89.62\nVOLUME(L): 33.47\nAMOUNT(Rs): 3000.00')));
    await tester.pumpAndSettle();
    expect(find.text('3-day streak'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('mileage_card')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('mileage_card')), findsOneWidget);
    expect(find.text('Better than the Innova average of 11 km/l. Well done!'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('leaderboard_home')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('You are #2 of 2 this week.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('leaderboard_home')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('week_total')), findsOneWidget);
    expect(find.text('Speeding'), findsOneWidget);
    expect(find.text('-5'), findsOneWidget);
    expect(find.text('Training'), findsNothing); // zero lines are hidden
    expect(tester.widget<Opacity>(find.byKey(const Key('badge_first_week'))).opacity, 1);
    expect(tester.widget<Opacity>(find.byKey(const Key('badge_iron_streak'))).opacity, lessThan(1));
    await tester.pageBack();
    await tester.pumpAndSettle();

    // fuel: a full tank without the meter reading is stopped on the phone; with it, the km/l is shown
    await tester.tap(find.byKey(const Key('tab_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fuel log'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fuel_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fuel_save')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['fuel_need_odo']!), findsOneWidget);
    expect(log.where((r) => r.url.path == '/fuel' && r.method == 'POST'), isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.byKey(const Key('fuel_add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('fuel_odometer')), '52300');
    await tester.tap(find.byKey(const Key('fuel_save')));
    await tester.pumpAndSettle();
    expect(find.text('Saved. Mileage 12.0 km/l.'), findsOneWidget);
  });

  testWidgets('item 8e: training reminder on Home, quiz unlocked after the video, marked by the server', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    final log = <http.Request>[];
    final api = Api(client: fakeServer(log: log, trainingDue: 2), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture()));
    await tester.pumpAndSettle();
    expect(find.text('2 training module(s) to finish.'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('training_home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('training_home')));
    await tester.pumpAndSettle();
    expect(find.text('Safety · To do'), findsOneWidget);
    await tester.tap(find.byKey(const Key('module_captain_app')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('video_soon')), findsOneWidget); // no video file yet
    expect(find.byKey(const Key('watch_first')), findsOneWidget); // quiz locked until watched
    expect(find.byKey(const Key('quiz_submit')), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('module_hill_driving')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byKey(const Key('quiz_submit'))).onPressed, isNull); // answer every question first
    await tester.tap(find.byKey(const Key('q0_1')));
    await tester.tap(find.byKey(const Key('q1_0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('quiz_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Passed! 100% · +20 points'), findsOneWidget);
    expect(jsonDecode(log.lastWhere((r) => r.url.path == '/training/quiz').body), {'module': 'hill_driving', 'answers': [1, 0]});
  });

  testWidgets('log in, switch to Hindi, log out', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    final api = Api(client: fakeServer(), store: MemoryStore(), base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture()));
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
    expect(find.byKey(const Key('voice')), findsNothing); // item 8f is spoken alerts only, no voice commands

    // Today's trip on Home, then board / call / drop on Passengers.
    expect(find.text('SLG-GTK'), findsOneWidget);
    expect(find.text('2 of 3'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('view_passengers')));
    await tester.pumpAndSettle();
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

  test('odometer number is picked from OCR text', () {
    expect(pickOdometer('TRIP 0.0\n052140 km\n12:45'), '52140');
    expect(pickOdometer('ODO 1 2 3 4 5 6'), '123456');
    expect(pickOdometer('km/h 120 60 0'), isNull);
    expect(pickOdometer('12:45 25.5°C'), isNull);
  });

  testWidgets('start checklist: selfie, vehicle, start reading, then boarding is allowed', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    final api = Api(client: fakeServer(checklistDone: false), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture()));
    await tester.pumpAndSettle();
    expect(find.text('0 of 3 done'), findsOneWidget);

    // Boarding is refused until the checklist is done.
    await tester.tap(find.byKey(const Key('tab_passengers')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('board_AB1234')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pnr')), 'AB1234');
    await tester.tap(find.byKey(const Key('pnr_ok')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['err_CHECKLIST_PENDING']!), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open_checklist')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('step_step_selfie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('step_step_vehicle')));
    await tester.pumpAndSettle();
    Future<void> toSubmit() async {
      await tester.scrollUntilVisible(find.byKey(const Key('vehicle_submit')), 300, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
    }
    for (final side in ['front', 'back', 'left']) {
      await tester.tap(find.byKey(Key('side_$side')));
      await tester.pumpAndSettle();
    }
    await toSubmit();
    expect(tester.widget<FilledButton>(find.byKey(const Key('vehicle_submit'))).onPressed, isNull); // needs all 4 photos
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('side_right')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('item_first_aid')), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byKey(const Key('item_first_aid')));
    await toSubmit();
    await tester.tap(find.byKey(const Key('vehicle_submit')));
    await tester.pumpAndSettle();

    // Start reading: OCR proposes 52140; the driver types a low one, then confirms it.
    await tester.tap(find.byKey(const Key('step_step_odo_start')));
    await tester.pumpAndSettle();
    expect(find.text('52140'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('odo_value')), '51990');
    await tester.tap(find.byKey(const Key('odo_save')));
    await tester.pumpAndSettle();
    expect(find.text('This is lower than the last reading (52000 km).'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_low')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['flagged_note']!), findsOneWidget);
    expect(find.text('51990 km'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['ready_to_go']!), findsOneWidget);
    await tester.tap(find.byKey(const Key('tab_passengers')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('board_AB1234')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pnr')), 'AB1234');
    await tester.tap(find.byKey(const Key('pnr_ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('board_AB1234')), findsNothing); // boarded
  });

  testWidgets('a selfie with no clear face is refused on the phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    final log = <http.Request>[];
    final api = Api(client: fakeServer(checklistDone: false, log: log), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture(faces: 2)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open_checklist')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('step_step_selfie')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['err_FACE_NOT_CLEAR']!), findsOneWidget);
    expect(log.where((r) => r.url.path == '/checklist/selfie'), isEmpty);
  });

  testWidgets('selfie: head turn needed; a face mismatch offers retake or continue unverified', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    final log = <http.Request>[];
    final api = Api(client: fakeServer(checklistDone: false, log: log, faceMatches: false), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    var yaw = 4.0; // looked straight: not a live turn
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: Capture(
      photo: (context, {required selfie, required hintKey}) async => tinyPng,
      countFaces: (_) async => 1,
      readText: (_) async => '',
      location: () async => (27.33, 88.61),
      faceYaw: (_) async => yaw,
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open_checklist')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('step_step_selfie')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['err_TURN_NOT_SEEN']!), findsOneWidget);
    expect(log.where((r) => r.url.path == '/checklist/selfie'), isEmpty);

    yaw = -28; // turned: live
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.byKey(const Key('step_step_selfie')));
    await tester.pumpAndSettle();
    expect(find.text(kStrings['en']!['err_FACE_MISMATCH']!), findsOneWidget);
    expect(latin1.decode(log.last.bodyBytes), isNot(contains('name="accept"')));
    await tester.tap(find.byKey(const Key('face_retake'))); // retake: whole selfie again, still not matched
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('face_continue')));
    await tester.pumpAndSettle();
    expect(latin1.decode(log.last.bodyBytes), contains('name="accept"\r\n\r\n1'));
    expect(log.where((r) => r.url.path == '/checklist/selfie').length, 3);
    expect(find.text(kStrings['en']!['saved']!), findsOneWidget);
  });

  testWidgets('item 6: ratings tab, profile, documents, leave request and SOS', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    final log = <http.Request>[];
    final api = Api(client: fakeServer(log: log), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tab_ratings')));
    await tester.pumpAndSettle();
    expect(find.text('4.7'), findsOneWidget);
    expect(find.text('Very safe driving on the hill roads.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My documents'));
    await tester.pumpAndSettle();
    expect(find.text('10 days left'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('My profile'));
    await tester.pumpAndSettle();
    expect(find.text('Rita (Wife)'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Leave requests'));
    await tester.pumpAndSettle();
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    await tester.tap(find.byKey(const Key('leave_new')));
    await tester.pumpAndSettle();
    expect(find.text('Pick your leave dates'), findsOneWidget);
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('22').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('leave_reason')), 'overlap');
    await tester.tap(find.byKey(const Key('leave_send')));
    await tester.pumpAndSettle();
    expect(find.text('Leave request overlaps with an already approved leave.'), findsOneWidget); // the old system's own words
    final leaveReq = log.lastWhere((r) => r.url.path == '/leave' && r.method == 'POST');
    expect(jsonDecode(leaveReq.body)['reason'], 'overlap');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sos')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sos_call')), findsOneWidget);
    await tester.tap(find.byKey(const Key('sos_breakdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sos_send')));
    await tester.pumpAndSettle();
    final sos = jsonDecode(log.lastWhere((r) => r.url.path == '/sos').body) as Map;
    expect(sos, {'kind': 'breakdown', 'lat': 27.33, 'lng': 88.61});
    expect(find.text(kStrings['en']!['sos_sent']!), findsOneWidget);
    expect(played.last, 'voice_sos_sent_en.mp3');
  });

  testWidgets('item 7: Wall — Home card, road alert, like, report, delete', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    final log = <http.Request>[];
    final api = Api(client: fakeServer(log: log), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('wall_home_card')), 300);
    expect(find.text("Welcome to the new Captains' Wall!"), findsOneWidget); // no alert yet: pinned HQ post

    await tester.tap(find.byKey(const Key('tab_wall')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('new_alert')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('post_text')), 'Landslide near Rangpo, keep 30 minutes extra');
    await tester.tap(find.byKey(const Key('post_send')));
    await tester.pumpAndSettle();
    expect(jsonDecode(log.lastWhere((r) => r.url.path == '/wall' && r.method == 'POST').body), {'kind': 'alert', 'text': 'Landslide near Rangpo, keep 30 minutes extra'});
    expect(find.text('Landslide near Rangpo, keep 30 minutes extra'), findsOneWidget);

    await tester.tap(find.byKey(const Key('like_2')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('like_2')), matching: find.text('1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('post_menu_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('report_yes')));
    await tester.pumpAndSettle();
    expect(log.where((r) => r.url.path == '/wall/report'), hasLength(1));

    await tester.tap(find.byKey(const Key('post_menu_3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete my post'));
    await tester.pumpAndSettle();
    expect(find.text('Landslide near Rangpo, keep 30 minutes extra'), findsNothing);

    await tester.tap(find.byKey(const Key('tab_home')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('wall_home_card')), 300);
    expect(find.byKey(const Key('wall_home_card')), findsOneWidget);
  });

  testWidgets('Loaded reloads after an async action', (tester) async {
    var n = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Loaded<int>(
          load: () async => ++n,
          onLoggedOut: () {},
          builder: (context, v, reload) => [
            Text('value $v'),
            TextButton(onPressed: () async { await Future<void>.delayed(const Duration(milliseconds: 10)); reload(); }, child: const Text('go')),
          ],
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('value 1'), findsOneWidget);
    await tester.tap(find.text('go'));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('value 2'), findsOneWidget);
  });

  test('fuel receipt numbers are read from common layouts', () {
    var f = pickFuel('INDIAN OIL\nFUEL: HSD\nRATE/LTR: 89.62\nVOLUME(L): 33.47\nAMOUNT(Rs): 3000.00\nDATE 04/12/26');
    expect([f.litres, f.rate, f.amount], [33.47, 89.62, 3000.0]);
    f = pickFuel('HP PETROL PUMP\nPrice\n91.20\nQty\n21.93\nSale\n2000');
    expect([f.litres, f.rate, f.amount], [21.93, 91.2, 2000.0]);
    f = pickFuel('Rate Rs/L 90.00\nTotal 1800.00'); // litres missing: worked out
    expect([f.litres, f.rate, f.amount], [20.0, 90.0, 1800.0]);
    f = pickFuel('blurry photo');
    expect([f.litres, f.rate, f.amount], [null, null, null]);
  });

  testWidgets('item 8a: fuel log from a receipt photo', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    final log = <http.Request>[];
    final api = Api(client: fakeServer(log: log), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture(text: 'RATE/LTR: 89.62\nVOLUME(L): 33.47\nAMOUNT(Rs): 3000.00')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fuel log'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fuel_add')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '33.47'), findsOneWidget);
    expect(find.widgetWithText(TextField, '3000'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('fuel_odometer')), '52300');
    await tester.tap(find.byKey(const Key('fuel_save')));
    await tester.pumpAndSettle();
    final body = latin1.decode(log.lastWhere((r) => r.url.path == '/fuel' && r.method == 'POST').bodyBytes);
    for (final part in ['name="full_tank"\r\n\r\n1', 'name="litres"\r\n\r\n33.47', 'name="rate"\r\n\r\n89.62', 'name="amount"\r\n\r\n3000.0', 'name="odometer"\r\n\r\n52300', 'name="source"\r\n\r\nocr', 'name="photo"']) {
      expect(body, contains(part));
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(log.where((r) => r.url.path == '/fuel' && r.method == 'GET').length, 2, reason: 'list reloaded after saving');
    expect(find.textContaining('3,000'), findsWidgets);
  });

  group('screenshots', screens.main); // writes tool/shots/*.png
}
