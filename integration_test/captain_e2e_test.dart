// End-to-end check on a simulator against the LIVE calls-v1 server, with screenshots.
// Run by tool/captain_check.command (trigger file tool/.e2e). The OTP is read from
// /tmp/captain_otp.txt, which the script copies from tool/otp.txt.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wizzridedriverapp/captain/api.dart';
import 'package:wizzridedriverapp/captain/capture.dart';
import 'package:wizzridedriverapp/captain/i18n.dart';
import 'package:wizzridedriverapp/main_captain.dart';

const phone = String.fromEnvironment('PHONE', defaultValue: '8637554387');
const otpFile = '/tmp/captain_otp.txt';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, Finder f, {int seconds = 30}) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (f.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Timed out waiting for $f');
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await binding.takeScreenshot(name);
  }

  testWidgets('log in on the live server', (tester) async {
    await initializeDateFormatting();
    final api = Api();
    await api.logout(); // start logged out
    final otp = File(otpFile);
    if (otp.existsSync()) otp.deleteSync();

    await tester.pumpWidget(CaptainApp(api: api, lang: Lang(), capture: Capture.device()));
    await waitFor(tester, find.byKey(const Key('phone')));
    await shot(tester, '01-login');

    await tester.enterText(find.byKey(const Key('phone')), phone);
    await tester.tap(find.byKey(const Key('submit')));
    await waitFor(tester, find.byKey(const Key('otp')));
    await shot(tester, '02-otp');

    // Wait (up to 10 min) for Ashish to pass on the SMS code.
    for (var i = 0; !otp.existsSync(); i++) {
      if (i > 600) throw TestFailure('No OTP received');
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.enterText(find.byKey(const Key('otp')), otp.readAsStringSync().trim());
    await waitFor(tester, find.byKey(const Key('sos')));
    await shot(tester, '03-home');

    await tester.tap(find.byKey(const Key('tab_menu')));
    await shot(tester, '04-menu');

    await tester.ensureVisible(find.text('हिन्दी'));
    await tester.tap(find.text('हिन्दी'));
    await shot(tester, '05-menu-hindi');
    await tester.tap(find.byKey(const Key('tab_home')));
    await shot(tester, '06-home-hindi');

    await tester.tap(find.byKey(const Key('tab_menu')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('नेपाली'));
    await tester.tap(find.text('नेपाली'));
    await tester.tap(find.byKey(const Key('tab_passengers')));
    await shot(tester, '07-passengers-nepali');

    // Back to English and log out.
    await tester.tap(find.byKey(const Key('tab_menu')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    final logout = find.text(kStrings['en']!['logout']!);
    await tester.ensureVisible(logout);
    await tester.tap(logout);
    await tester.pumpAndSettle();
    await shot(tester, '08-logout-confirm');
    await tester.tap(logout.last);
    await waitFor(tester, find.byKey(const Key('phone')));
    await shot(tester, '09-logged-out');
    expect(await api.token, isNull);
  }, timeout: const Timeout(Duration(minutes: 15)));
}
