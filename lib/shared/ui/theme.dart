import 'package:flutter/material.dart';

abstract final class C {
  static const bg = Color(0xFF0A0A0A),
      panel = Color(0xFF151515),
      line = Color(0xFF2B2B2B),
      yellow = Color(0xFFF5C518),
      dim = Color(0xFF8C8C8C),
      red = Color(0xFFFF6B6B);
}

const monoFont = 'Menlo';
const monoFallback = ['Roboto Mono', 'monospace', 'Courier'];
TextStyle mono(double size,
        {Color color = Colors.white, FontWeight w = FontWeight.w700}) =>
    TextStyle(
        fontFamily: monoFont,
        fontFamilyFallback: monoFallback,
        fontSize: size,
        color: color,
        fontWeight: w);

ThemeData buildTheme() {
  OutlineInputBorder b(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: c));
  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
        primary: C.yellow,
        onPrimary: Colors.black,
        surface: C.panel,
        error: C.red),
    appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: C.panel,
        border: b(C.line),
        enabledBorder: b(C.line),
        focusedBorder: b(C.yellow),
        errorBorder: b(C.red),
        focusedErrorBorder: b(C.red),
        errorMaxLines: 3,
        suffixStyle: mono(11, color: C.dim, w: FontWeight.w400)),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: C.yellow,
            foregroundColor: Colors.black,
            minimumSize: const Size(48, 52),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4)))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            foregroundColor: C.yellow,
            minimumSize: const Size(48, 48),
            side: const BorderSide(color: C.yellow),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4)))),
    dialogTheme: const DialogThemeData(backgroundColor: C.panel),
  );
}
