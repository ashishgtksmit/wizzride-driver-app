// The new Wizzride Captain app (step 1). Run with: flutter run -t lib/main_captain.dart
// The old app (lib/main.dart) stays untouched until launch day.
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'captain/api.dart';
import 'captain/i18n.dart';
import 'captain/login_screen.dart';
import 'captain/shell.dart';
import 'captain/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final lang = Lang();
  await lang.load();
  runApp(CaptainApp(api: Api(), lang: lang));
}

class CaptainApp extends StatelessWidget {
  const CaptainApp({super.key, required this.api, required this.lang});
  final Api api;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    return LangScope(
      lang: lang,
      child: ValueListenableBuilder<String>(
        valueListenable: lang,
        builder: (context, code, _) => MaterialApp(
          title: lang.t('app_name'),
          debugShowCheckedModeBanner: false,
          theme: captainTheme(),
          home: _Gate(api: api),
        ),
      ),
    );
  }
}

/// Checks the saved session on start, then shows login or the app.
class _Gate extends StatefulWidget {
  const _Gate({required this.api});
  final Api api;

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  bool _checking = true;
  Driver? _driver;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    Driver? d;
    try {
      d = await widget.api.me();
    } on ApiException {
      d = await widget.api.savedDriver(); // server trouble: keep working with what we know
    }
    if (mounted) {
      setState(() {
        _driver = d;
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) return const Scaffold(body: Center(child: CircularProgressIndicator(color: C.cyan)));
    final d = _driver;
    if (d == null) return LoginScreen(api: widget.api, onLoggedIn: (d) => setState(() => _driver = d));
    return Shell(api: widget.api, driver: d, onLoggedOut: () => setState(() => _driver = null));
  }
}
