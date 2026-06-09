import 'package:flutter/material.dart';

class AppTheme {
  static const accent = Color(0xFF4FC3F7);
  static const armed = Color(0xFFFFB74D);
  static const playing = Color(0xFF66BB6A);
  static const surface = Color(0xFF1A1A1E);
  static const surfaceHigh = Color(0xFF25252B);
  static const border = Color(0xFF3A3A42);

  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: surface,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: armed,
        surface: surfaceHigh,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
      ),
      dividerColor: border,
      sliderTheme: const SliderThemeData(
        activeTrackColor: accent,
        thumbColor: accent,
      ),
    );
  }
}
