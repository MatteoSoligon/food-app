import 'package:flutter/material.dart';
import 'models/food.dart';

class AppPalette {
  static const Color primary = Color(0xFF2E7D32); // green
  static const Color secondary = Color(0xFFFFC107); // amber
  static const Color tertiary = Color(0xFF29B6F6); // light blue
  static const Color lightBg = Color(0xFFF1F8E9); // very light green
  static const Color dark = Color(0xFF1B5E20); // dark green (unused but available)
}

final ColorScheme appColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppPalette.primary,
  onPrimary: Colors.white,
  secondary: AppPalette.secondary,
  onSecondary: Colors.black,
  tertiary: AppPalette.tertiary,
  onTertiary: Colors.black,
  error: Colors.red,
  onError: Colors.white,
  surface: Colors.white,
  onSurface: Colors.black,
);

ThemeData getAppTheme() {
  final base = ThemeData.light();
  return base.copyWith(
    colorScheme: appColorScheme,
    appBarTheme: AppBarTheme(backgroundColor: appColorScheme.primary, foregroundColor: appColorScheme.onPrimary),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: appColorScheme.secondary,
      selectedItemColor: appColorScheme.onSecondary,
      unselectedItemColor: appColorScheme.onSecondary.withAlpha(180),
      showUnselectedLabels: true,
    ),
    cardTheme: CardThemeData(color: appColorScheme.surface, elevation: 2, margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8)),
    elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: appColorScheme.primary, foregroundColor: appColorScheme.onPrimary)),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: appColorScheme.primary, foregroundColor: appColorScheme.onPrimary),
    scaffoldBackgroundColor: AppPalette.lightBg,
    textTheme: base.textTheme.copyWith(
      labelSmall: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
    ),
  );
}

Color macroColor(Macronutrient m) {
  switch (m) {
    case Macronutrient.carbs:
      return const Color(0xFFFFA726); // orange for carbs
    case Macronutrient.protein:
      return const Color(0xFFE53935); // red for protein
    case Macronutrient.vegetable:
      return const Color(0xFF66BB6A); // green for veg
  }
}

