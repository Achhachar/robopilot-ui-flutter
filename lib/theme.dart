import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF07122B);
  static const panel = Color(0xFF0E1D40);
  static const card = Color(0xFF17294F);
  static const border = Color(0xFF34497A);

  static const lightBackground = Color(0xFFF1F5F9);
  static const lightPanel = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFF8FAFC);
  static const lightBorder = Color(0xFFCBD5E1);

  static const blue = Color(0xFF0A66FF);
  static const cyan = Color(0xFF0284C7);
  static const green = Color(0xFF14C853);
  static const red = Color(0xFFD5202F);
  static const muted = Color(0xFFB7C3DD);
  static const lightMuted = Color(0xFF64748B);
}

ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor:
        isDark ? AppColors.background : AppColors.lightBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.blue,
      surface: isDark ? AppColors.panel : AppColors.lightPanel,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(foregroundColor: Colors.white),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColors.cyan,
      inactiveTrackColor: isDark ? AppColors.border : AppColors.lightBorder,
      thumbColor: isDark ? Colors.white : AppColors.blue,
      trackHeight: 8,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.blue
            : (isDark ? AppColors.border : AppColors.lightBorder),
      ),
    ),
  );
}
