import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'i18n.dart';
import 'theme.dart';

/// Phone number → OTP → logged in. Calls [onLoggedIn] with the driver.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.api, required this.onLoggedIn});
  final Api api;
  final ValueChanged<Driver> onLoggedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  bool _otpStep = false;
  bool _busy = false;
  String? _error;
  int _wait = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final reason = widget.api.logoutReason;
    if (reason == 'SESSION_ENDED') _error = 'err_SESSION_ENDED';
    widget.api.logoutReason = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  String _errorKey(ApiException e) {
    if (e.code == 'NO_INTERNET') return 'no_internet';
    if (e.code == 'INVALID_PHONE') return 'bad_phone';
    return kStrings['en']!.containsKey('err_${e.code}') ? 'err_${e.code}' : '!${e.message}';
  }

  Future<void> _run(Future<void> Function() job) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await job();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = _errorKey(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _wait = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _wait--);
      if (_wait <= 0) t.cancel();
    });
  }

  Future<void> _sendOtp() async {
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_phone.text)) {
      setState(() => _error = 'bad_phone');
      return;
    }
    await _run(() async {
      await widget.api.requestOtp(_phone.text);
      _otp.clear();
      setState(() => _otpStep = true);
      _startCooldown();
    });
  }

  Future<void> _verify() async {
    if (_otp.text.length != 6 || _busy) return;
    await _run(() async {
      final driver = await widget.api.verifyOtp(_phone.text, _otp.text);
      widget.onLoggedIn(driver);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final err = _error == null ? null : (_error!.startsWith('!') ? _error!.substring(1) : context.t(_error!));
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.local_taxi_rounded, color: C.cyan, size: 28),
              ),
              const SizedBox(width: 16),
              const Expanded(child: Align(alignment: Alignment.centerRight, child: LanguagePicker())),
            ]),
            const SizedBox(height: 40),
            Text(context.t(_otpStep ? 'otp_title' : 'login_title'),
                style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            Text(
              _otpStep ? context.t('otp_sub', {'phone': _phone.text}) : context.t('login_sub'),
              style: tt.bodyLarge?.copyWith(color: C.muted),
            ),
            const SizedBox(height: 32),
            if (!_otpStep)
              TextField(
                key: const Key('phone'),
                controller: _phone,
                enabled: !_busy,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                decoration: InputDecoration(
                  labelText: context.t('phone_label'),
                  prefixText: '+91  ',
                ),
                onSubmitted: (_) => _sendOtp(),
              )
            else
              TextField(
                key: const Key('otp'),
                controller: _otp,
                enabled: !_busy,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                textAlign: TextAlign.center,
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 12),
                decoration: const InputDecoration(hintText: '••••••'),
                onChanged: (v) {
                  if (v.length == 6) _verify();
                },
              ),
            if (err != null) ...[
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.error_outline_rounded, color: C.red, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(err, key: const Key('error'), style: tt.bodyMedium?.copyWith(color: C.red))),
              ]),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('submit'),
              onPressed: _busy ? null : (_otpStep ? _verify : _sendOtp),
              child: _busy
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: C.ink))
                  : Text(context.t(_otpStep ? 'verify' : 'send_otp')),
            ),
            if (_otpStep) ...[
              const SizedBox(height: 12),
              Wrap(alignment: WrapAlignment.spaceBetween, children: [ // wraps when long (Hindi/Nepali)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _otpStep = false;
                            _error = null;
                          }),
                  child: Text(context.t('change_number')),
                ),
                TextButton(
                  onPressed: (_busy || _wait > 0) ? null : _sendOtp,
                  child: Text(_wait > 0 ? context.t('resend_in', {'s': '$_wait'}) : context.t('resend')),
                ),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}

/// English / हिन्दी / नेपाली switch (also used in the Menu tab).
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = LangScope.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown, // three names must fit on small phones
      child: SegmentedButton<String>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: C.ink,
        selectedForegroundColor: Colors.white,
        visualDensity: VisualDensity.compact,
      ),
      segments: [for (final e in kLanguageNames.entries) ButtonSegment(value: e.key, label: Text(e.value))],
      selected: {lang.value},
      onSelectionChanged: (s) => lang.set(s.first),
      ),
    );
  }
}
