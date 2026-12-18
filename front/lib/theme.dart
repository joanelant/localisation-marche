import 'package:material_ui/material_ui.dart';

/// Palette de la maquette.
abstract final class AppColors {
  static const navy = Color(0xFF0F2A5C);
  static const green = Color(0xFF1A9A4A);
  static const greenSoft = Color(0xFFE7F7EC);
  static const orange = Color(0xFFF28C28);
  static const orangeSoft = Color(0xFFFFF0DF);
  static const orangeText = Color(0xFF9A4A00);
  static const ink = Color(0xFF12203D);
  static const muted = Color(0xFF5A6B84);
  static const bg = Color(0xFFEEF1F5);
  static const line = Color(0xFFE4EAF2);
  static const chip = Color(0xFFF0F3F8);
  static const field = Color(0xFFF7F9FC);
  static const red = Color(0xFFD92D20);
  static const redSoft = Color(0xFFFDECEC);
  static const userBlue = Color(0xFF2563EB);
}

ThemeData buildTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      secondary: AppColors.green,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.bg,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.navy,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.navy,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? Colors.white : AppColors.navy,
        ),
      ),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
        ),
      ),
    ),
  );
}
