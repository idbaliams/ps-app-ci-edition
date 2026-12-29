import 'package:flutter/material.dart';

class PsColors {
  static const bg = Color(0xFF0A0E17);
  static const surface = Color(0xFF121826);
  static const card = Color(0xFF161E31);
  static const cardAlt = Color(0xFF0E1422);
  static const psBlue = Color(0xFF0070D1);
  static const psElectric = Color(0xFF00A2FF);
  static const psDeep = Color(0xFF003791);
  static const border = Color(0x1FFFFFFF);
  static const textMuted = Color(0xFF94A3B8);
  static const platinum = Color(0xFF7DD3FC);
  static const gold = Color(0xFFFCD34D);
  static const silver = Color(0xFFCBD5E1);
  static const bronze = Color(0xFFFB923C);
  static const online = Color(0xFF22C55E);
}

ThemeData buildPsTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: PsColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: PsColors.psBlue,
      secondary: PsColors.psElectric,
      surface: PsColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: PsColors.surface,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: PsColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: PsColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PsColors.bg,
      hintStyle: const TextStyle(color: PsColors.textMuted, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: PsColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: PsColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: PsColors.psElectric, width: 1.5),
      ),
    ),
  );
}
