import 'package:flutter/material.dart';

/// Central color + theme definitions for Lu Word.
///
/// The look is minimalist (Wordle-style tiles) with a modern neon accent
/// so the game reads as "calm puzzle" in the menus and "energetic" in play.
class AppColors {
  AppColors._();

  // Brand / accent — mutable so the theme picker can recolor the app.
  static Color accent = const Color(0xFF6C5CE7); // Lu purple (default)
  static Color accentBright = const Color(0xFF8B7CF6);

  // Tile feedback states (shared light/dark)
  static const Color correct = Color(0xFF2ECC71); // letter in right spot
  static const Color present = Color(0xFFF1C40F); // letter in word, wrong spot
  static const Color absent = Color(0xFF6B7280); // letter not in word

  // Dark theme surfaces
  static const Color darkBg = Color(0xFF12131A);
  static const Color darkSurface = Color(0xFF1C1E29);
  static const Color darkTile = Color(0xFF272A38);
  static const Color darkBorder = Color(0xFF3A3D4D);
  static const Color darkKey = Color(0xFF3A3D4D);

  // Light theme surfaces
  static const Color lightBg = Color(0xFFF7F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightTile = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFD3D6E0);
  static const Color lightKey = Color(0xFFD3D6E0);
}

/// Selectable accent palette + helpers for the theme picker.
class ThemeService {
  ThemeService._();

  /// Accent options (paired bright shade for highlights).
  static const List<List<Color>> palette = [
    [Color(0xFF6C5CE7), Color(0xFF8B7CF6)], // purple (default)
    [Color(0xFF0984E3), Color(0xFF54A0FF)], // blue
    [Color(0xFF00B894), Color(0xFF55EFC4)], // teal
    [Color(0xFFE84393), Color(0xFFFD79A8)], // pink
    [Color(0xFFE17055), Color(0xFFFAB1A0)], // coral
    [Color(0xFFE1B12C), Color(0xFFFFD56B)], // amber
    [Color(0xFFEB4D4B), Color(0xFFFF7675)], // red
    [Color(0xFF2D3436), Color(0xFF636E72)], // graphite
  ];

  static void applyAccent(int index) {
    final i = index.clamp(0, palette.length - 1);
    AppColors.accent = palette[i][0];
    AppColors.accentBright = palette[i][1];
  }

  static ThemeMode modeFromIndex(int i) {
    switch (i) {
      case 1:
        return ThemeMode.light;
      case 2:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark => _build(Brightness.dark);
  static ThemeData get light => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
        elevation: 0,
        centerTitle: true,
        foregroundColor: isDark ? Colors.white : const Color(0xFF1A1A2E),
      ),
    );
  }
}
