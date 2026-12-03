// Screenshots of every Captain app screen in ~10 s, no Xcode or simulator needed.
// They are previews, rewritten on every run (not compared). Also run as part of captain_test.dart.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wizzridedriverapp/captain/api.dart';
import 'package:wizzridedriverapp/captain/i18n.dart';
import 'package:wizzridedriverapp/main_captain.dart';

import 'captain_test.dart' show MemoryStore, fakeServer, fakeCapture;

Future<void> loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(Future.value(ByteData.sublistView(File(p).readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    autoUpdateGoldenFiles = true;
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting();
    await loadFont('PlusJakartaSans', [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) 'fonts/plus_jakarta_sans/PlusJakartaSans-$w.ttf',
    ]);
    await loadFont('NotoSansDevanagari', ['test/fonts/NotoSansDevanagari-Regular.ttf', 'test/fonts/NotoSansDevanagari-Bold.ttf']);
    await loadFont('MaterialIcons', ['${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  });

  testWidgets('screens', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // iPhone 15/16 size
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final lang = Lang();
    final api = Api(client: fakeServer(), store: MemoryStore(), base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: lang, capture: fakeCapture()));
    await tester.pumpAndSettle();

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('../tool/shots/$name.png'));
    }

    await shot('01-login');
    await lang.set('hi');
    await shot('02-login-hindi');
    await lang.set('en');

    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.byKey(const Key('submit')));
    await shot('03-otp');
    await tester.enterText(find.byKey(const Key('otp')), '000000');
    await shot('04-otp-wrong');

    await tester.enterText(find.byKey(const Key('otp')), '123456');
    await shot('05-home');
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await shot('06-home-trip');
    await tester.tap(find.byKey(const Key('tab_passengers')));
    await shot('07-passengers');
    await tester.tap(find.byKey(const Key('board_AB1234')));
    await shot('08-board-sheet');
    await tester.tapAt(const Offset(20, 60)); // close the sheet
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drop_CD5678')));
    await shot('09-drop-rating');
    await tester.tap(find.byKey(const Key('star_4')));
    await shot('10-drop-rating-4');
    await tester.tapAt(const Offset(20, 60));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await shot('11-passengers-wizzblack-sightseeing');
    await tester.drag(find.byType(ListView).first, const Offset(0, 900));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('call_AB1234')));
    await tester.pump();
    await shot('11b-calling');
    await tester.tap(find.byKey(const Key('no_show_AB1234')));
    await shot('12-no-show-confirm');
    await tester.tap(find.text(kStrings['en']!['cancel']!));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab_menu')));
    await shot('13-menu');

    await lang.set('hi');
    await tester.tap(find.byKey(const Key('tab_passengers')));
    await shot('14-passengers-hindi');
    await tester.tap(find.byKey(const Key('tab_home')));
    await shot('15-home-hindi');
    await lang.set('ne');
    await tester.tap(find.byKey(const Key('tab_passengers')));
    await shot('16-passengers-nepali');
    await lang.set('en');
    await tester.tap(find.byKey(const Key('tab_home')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sos')));
    await tester.pump();
    await shot('17-sos-coming-soon');
  });

  testWidgets('no trip right now', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final api = Api(client: fakeServer(noTrip: true), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture()));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../tool/shots/18-home-no-trip.png'));
  });

  testWidgets('start checklist screens', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final lang = Lang();
    final api = Api(client: fakeServer(checklistDone: false), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: lang, capture: fakeCapture()));
    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('../tool/shots/$name.png'));
    }

    await shot('20-home-checklist-todo');
    await tester.tap(find.byKey(const Key('open_checklist')));
    await shot('21-checklist');
    await tester.tap(find.byKey(const Key('step_step_selfie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('step_step_vehicle')));
    await shot('22-vehicle-check-empty');
    for (final side in ['front', 'back']) {
      await tester.tap(find.byKey(Key('side_$side')));
      await tester.pumpAndSettle();
    }
    await shot('23-vehicle-check-2-photos');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('step_step_odo_start')));
    await shot('24-odometer-confirm');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await lang.set('hi');
    await shot('25-checklist-hindi');
    await lang.set('ne');
    await tester.pageBack();
    await shot('26-home-checklist-nepali');
    await lang.set('en');
  });

  testWidgets('selfie not matched', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final api = Api(client: fakeServer(checklistDone: false, faceMatches: false), store: MemoryStore()..data['token'] = 'tok', base: 'https://x', captainBase: 'https://x');
    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: fakeCapture()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open_checklist')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('step_step_selfie')));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../tool/shots/27-selfie-not-matched.png'));
  });
}
