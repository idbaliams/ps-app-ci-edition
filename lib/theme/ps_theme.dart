import 'package:flutter/material.dart';

class PsColors {
  // Official PS App Obsidian Dark Surfaces
  static const bg = Color(0xFF0B0E14);
  static const surface = Color(0xFF131722);
  static const card = Color(0xFF1A1F2E);
  static const cardAlt = Color(0xFF121621);
  static const border = Color(0x1EFFFFFF);
  static const textMuted = Color(0xFF9BA4B5);

  // Côte d'Ivoire Flag Theme Accents (Orange · White · Green)
  static const ciOrange = Color(0xFFFF8200);
  static const ciOrangeSoft = Color(0xFFFF9F38);
  static const ciWhite = Color(0xFFFFFFFF);
  static const ciGreen = Color(0xFF009E60);
  static const ciGreenBright = Color(0xFF10B981);

  // Semantic Aliases mapped to Côte d'Ivoire palette
  static const psBlue = ciOrange;
  static const psElectric = ciOrangeSoft;
  static const psDeep = Color(0xFF23170A);
  static const online = ciGreenBright;

  // Trophy Metals
  static const platinum = Color(0xFFE2F1FF);
  static const gold = Color(0xFFFCD34D);
  static const silver = Color(0xFFCBD5E1);
  static const bronze = Color(0xFFFB923C);

  static const LinearGradient ciLightbarGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [ciOrange, ciWhite, ciGreen],
  );
}

ThemeData buildPsTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: PsColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: PsColors.ciOrange,
      secondary: PsColors.ciGreen,
      surface: PsColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: PsColors.bg,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: PsColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: PsColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PsColors.card,
      hintStyle: const TextStyle(color: PsColors.textMuted, fontSize: 13.5),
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
        borderSide: const BorderSide(color: PsColors.ciOrange, width: 1.5),
      ),
    ),
  );
}
