import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF07122B);
  static const panel = Color(0xFF0E1D40);
  static const card = Color(0xFF17294F);
  static const border = Color(0xFF34497A);
  static const blue = Color(0xFF0A66FF);
  static const cyan = Color(0xFF29B6F6);
  static const green = Color(0xFF14C853);
  static const red = Color(0xFFD5202F);
  static const muted = Color(0xFFB7C3DD);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: Brightness.dark,
    ).copyWith(primary: AppColors.blue, surface: AppColors.panel),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(foregroundColor: Colors.white),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.cyan,
      inactiveTrackColor: AppColors.border,
      thumbColor: Colors.white,
      trackHeight: 8,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.blue
            : AppColors.border,
      ),
    ),
  );
}
