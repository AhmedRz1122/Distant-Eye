import 'package:material_ui/material_ui.dart';

class AppColors {
  static const background = Color(0xFF070B16);
  static const surface = Color(0xFF10182A);
  static const surfaceHigh = Color(0xFF18233A);
  static const stroke = Color(0xFF2A3B5C);
  static const accent = Color(0xFF3EE0D0);
  static const accentSoft = Color(0xFF1B4F55);
  static const text = Color(0xFFE8F1FF);
  static const muted = Color(0xFF93A4C3);
  static const warning = Color(0xFFF5C16C);
  static const danger = Color(0xFFFF7A8A);
  static const success = Color(0xFF7DFFB3);
}

ThemeData buildDarkTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: Color(0xFF042226),
    secondary: AppColors.warning,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    error: AppColors.danger,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Segoe UI',
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
        letterSpacing: -0.6,
        decoration: TextDecoration.none,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
        decoration: TextDecoration.none,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
        decoration: TextDecoration.none,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: AppColors.text,
        height: 1.4,
        decoration: TextDecoration.none,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: AppColors.muted,
        height: 1.4,
        decoration: TextDecoration.none,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.stroke),
      ),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: AppColors.surface,
      selectedIconTheme: IconThemeData(color: AppColors.accent),
      unselectedIconTheme: IconThemeData(color: AppColors.muted),
      selectedLabelTextStyle: TextStyle(color: AppColors.accent),
      unselectedLabelTextStyle: TextStyle(color: AppColors.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: const Color(0xFF042226),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.stroke),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.accent;
        return AppColors.muted;
      }),
    ),
  );
}
