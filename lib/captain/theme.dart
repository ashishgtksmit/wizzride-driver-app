import 'package:flutter/material.dart';

/// Brand colours from the approved design.
class C {
  static const ink = Color(0xFF0B0D10);
  static const cyan = Color(0xFF19C6E6);
  static const deepCyan = Color(0xFF0A8FA8);
  static const green = Color(0xFF16A34A);
  static const amber = Color(0xFFF59E0B);
  static const red = Color(0xFFE5484D);
  static const bg = Color(0xFFF4F5F7);
  static const line = Color(0xFFE8EAEE);
  static const muted = Color(0xFF6B7280);
}

const double kRadius = 20;

ThemeData captainTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'PlusJakartaSans', // bundled in fonts/, works offline
    fontFamilyFallback: const ['NotoSansDevanagari'], // only loaded in screenshot tests; phones use their own Hindi/Nepali font
    colorScheme: ColorScheme.fromSeed(seedColor: C.cyan, primary: C.ink, secondary: C.cyan, error: C.red, surface: Colors.white),
    scaffoldBackgroundColor: C.bg,
  );
  final text = base.textTheme.apply(bodyColor: C.ink, displayColor: C.ink);
  return base.copyWith(
    textTheme: text,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.deepCyan, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.cyan,
        foregroundColor: C.ink,
        disabledBackgroundColor: C.line,
        minimumSize: const Size.fromHeight(58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: C.ink),
  );
}

/// White rounded card used across the app.
class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.dark = false});
  final Widget child;
  final EdgeInsets padding;
  final bool dark;

  @override
  Widget build(BuildContext context) => Material(
        // Material (not a decorated Container) so list rows inside show their tap ripple.
        color: dark ? C.ink : Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadius + (dark ? 8 : 0)),
          side: dark ? BorderSide.none : const BorderSide(color: C.line),
        ),
        child: Padding(padding: padding, child: child),
      );
}
