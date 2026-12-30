import 'package:flutter/material.dart';

/// The look comes from the paper receipt book that reps carry: white sheets with
/// blue ruled lines, blue carbon paper, a red printed number, and the pink copy
/// that stays in the book. Pink always means one thing here: the office does not
/// have it yet.
abstract final class Tint {
  static const text = Color(0xFF171C3A);
  static const soft = Color(0xFF535A7C);
  static const carbon = Color(0xFF27348B);
  static const carbonDark = Color(0xFF1B2569);
  static const line = Color(0xFFAEB8DC);
  static const sheet = Color(0xFFFFFFFF);
  static const desk = Color(0xFFE6EAF4);
  static const pink = Color(0xFFFFD3DD);
  static const plum = Color(0xFF8E1039);
  static const serial = Color(0xFFC8102E);
  static const yellow = Color(0xFFFFE9A3);
  static const brown = Color(0xFF5A4200);
  static const green = Color(0xFF0B6B45);
}

/// Lettering for titles and the big buttons.
const signFont = 'Lalezar';

/// The printed number.
const serialFont = 'Courier Prime';

const corner = BorderRadius.all(Radius.circular(3));

ThemeData laffaTheme() {
  final colors = ColorScheme.fromSeed(seedColor: Tint.carbon).copyWith(
    primary: Tint.carbon,
    onPrimary: Colors.white,
    surface: Tint.sheet,
    onSurface: Tint.text,
    onSurfaceVariant: Tint.soft,
    outline: Tint.soft,
    outlineVariant: Tint.line,
    error: Tint.serial,
  );
  return ThemeData(
    colorScheme: colors,
    fontFamily: 'Rubik',
    scaffoldBackgroundColor: Tint.desk,
    splashFactory: InkRipple.splashFactory,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(fontSize: 17, height: 1.35),
      bodyMedium: TextStyle(fontSize: 16, height: 1.35),
      bodySmall: TextStyle(fontSize: 14, height: 1.35, color: Tint.soft),
      titleMedium: TextStyle(fontSize: 18, height: 1.3, fontWeight: FontWeight.w600),
    ).apply(displayColor: Tint.text),
    dividerTheme: const DividerThemeData(color: Tint.line, thickness: 1, space: 1),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Tint.sheet,
      border: OutlineInputBorder(borderRadius: corner, borderSide: BorderSide(color: Tint.soft)),
      enabledBorder: OutlineInputBorder(borderRadius: corner, borderSide: BorderSide(color: Tint.soft)),
      focusedBorder: OutlineInputBorder(borderRadius: corner, borderSide: BorderSide(color: Tint.carbon, width: 2)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Tint.text,
      contentTextStyle: TextStyle(fontFamily: 'Rubik', fontSize: 16, color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: corner),
    ),
  );
}
