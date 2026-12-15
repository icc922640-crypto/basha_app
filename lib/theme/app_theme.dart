import 'package:material_ui/material_ui.dart';

/// Brand palette and Material 3 theme for Basha City Transport.
/// Colors follow the Basha identity: Deep Navy, Golden Yellow, and White.
class BashaColors {
  static const Color navy = Color(0xFF0B1F4B);
  static const Color navyDark = Color(0xFF071535);
  static const Color navyLight = Color(0xFF163578);
  static const Color yellow = Color(0xFFFFC107);
  static const Color yellowDark = Color(0xFFFFA000);
  static const Color yellowSoft = Color(0xFFFFF6D6);
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF3F6FB);
  static const Color surfaceAlt = Color(0xFFEAF0FA);
  static const Color textPrimary = Color(0xFF0B1F4B);
  static const Color textSecondary = Color(0xFF54637D);
  static const Color border = Color(0xFFD9E2F0);

  // Semantic status colors
  static const Color success = Color(0xFF12805C);
  static const Color successBg = Color(0xFFE6F6F0);
  static const Color warning = Color(0xFFC47F00);
  static const Color warningBg = Color(0xFFFFF4DC);
  static const Color danger = Color(0xFFC62828);
  static const Color dangerBg = Color(0xFFFDECEC);
  static const Color info = Color(0xFF1565C0);
  static const Color infoBg = Color(0xFFE8F1FC);
}

class BashaTheme {
  static ThemeData buildTheme() {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: BashaColors.navy,
      onPrimary: BashaColors.white,
      primaryContainer: BashaColors.navyLight,
      onPrimaryContainer: BashaColors.white,
      secondary: BashaColors.yellow,
      onSecondary: BashaColors.navyDark,
      secondaryContainer: BashaColors.yellowSoft,
      onSecondaryContainer: BashaColors.navyDark,
      tertiary: BashaColors.info,
      onTertiary: BashaColors.white,
      error: BashaColors.danger,
      onError: BashaColors.white,
      surface: BashaColors.white,
      onSurface: BashaColors.textPrimary,
      surfaceContainerHighest: BashaColors.surfaceAlt,
      onSurfaceVariant: BashaColors.textSecondary,
      outline: BashaColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: BashaColors.background,
      fontFamilyFallback: const ['Cairo', 'Tajawal', 'Segoe UI', 'Roboto'],
      appBarTheme: const AppBarTheme(
        backgroundColor: BashaColors.navy,
        foregroundColor: BashaColors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: BashaColors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: BashaColors.yellow),
      ),
      cardTheme: CardThemeData(
        color: BashaColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: BashaColors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BashaColors.navy,
          foregroundColor: BashaColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: BashaColors.yellow,
          foregroundColor: BashaColors.navyDark,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: BashaColors.navy,
          side: const BorderSide(color: BashaColors.navy, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: BashaColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BashaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BashaColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BashaColors.navy, width: 1.6),
        ),
        labelStyle: const TextStyle(color: BashaColors.textSecondary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: BashaColors.white,
        indicatorColor: BashaColors.yellow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: BashaColors.navyDark);
          }
          return const IconThemeData(color: BashaColors.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? BashaColors.navy
                : BashaColors.textSecondary,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: BashaColors.surfaceAlt,
        selectedColor: BashaColors.yellow,
        labelStyle: const TextStyle(
          color: BashaColors.navy,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: const DividerThemeData(
        color: BashaColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
