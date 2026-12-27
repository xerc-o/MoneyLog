import 'package:flutter/material.dart';

class MoneyLogColors {
  MoneyLogColors._();

  /// Warna utama MoneyLog (menggantikan biru #1565C0 pada DuitKita).
  static const Color primary = Color(0xFF280155);
  static const Color primaryLight = Color(0xFF4C1D95);
  static const Color primarySoft = Color(0xFFEDE7F6);
  static const Color primaryTint = Color(0xFFF6F2FC);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8F6FB);
  static const Color border = Color(0xFFE6DFF0);

  static const Color textPrimary = Color(0xFF1A1226);
  static const Color textSecondary = Color(0xFF665A78);
  static const Color textMuted = Color(0xFF8E82A1);

  static const Color income = Color(0xFF2E7D5B);
  static const Color incomeSoft = Color(0xFFE8F5EE);

  static const Color expense = Color(0xFFC0392B);
  static const Color expenseSoft = Color(0xFFFCECEC);

  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFFF4E5);

  static const Color protected = Color(0xFF4A148C);
  static const Color protectedSoft = Color(0xFFF3E5F5);

  static const List<String> paletteHex = [
    '#280155',
    '#6D4C9F',
    '#00695C',
    '#00838F',
    '#2E7D5B',
    '#EF6C00',
    '#AD1457',
    '#B84A6B',
    '#C0392B',
    '#546E7A',
  ];

  static Color fromHex(String hex, {Color fallback = primary}) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  static Color alpha(Color color, double opacity) {
    final clamped = opacity.clamp(0.0, 1.0);
    return color.withAlpha((clamped * 255).round());
  }
}

ThemeData buildMoneyLogTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: MoneyLogColors.primary,
    primary: MoneyLogColors.primary,
    onPrimary: Colors.white,
    secondary: MoneyLogColors.primaryLight,
    onSecondary: Colors.white,
    surface: MoneyLogColors.surface,
    onSurface: MoneyLogColors.textPrimary,
    error: MoneyLogColors.expense,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: MoneyLogColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: MoneyLogColors.background,
      foregroundColor: MoneyLogColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: MoneyLogColors.textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: MoneyLogColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: MoneyLogColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: MoneyLogColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: MoneyLogColors.primary,
        side: const BorderSide(color: MoneyLogColors.primary),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: MoneyLogColors.primary,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: CircleBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MoneyLogColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MoneyLogColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MoneyLogColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MoneyLogColors.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MoneyLogColors.expense),
      ),
      labelStyle: const TextStyle(color: MoneyLogColors.textSecondary),
      hintStyle: const TextStyle(color: MoneyLogColors.textMuted),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: MoneyLogColors.surface,
      indicatorColor: MoneyLogColors.primarySoft,
      elevation: 0,
      height: 70,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: 'Inter',
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? MoneyLogColors.primary : MoneyLogColors.textMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 23,
          color: selected ? MoneyLogColors.primary : MoneyLogColors.textMuted,
        );
      }),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: MoneyLogColors.surface,
      selectedColor: MoneyLogColors.primarySoft,
      side: const BorderSide(color: MoneyLogColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: MoneyLogColors.textPrimary,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: MoneyLogColors.border,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: MoneyLogColors.primary,
      contentTextStyle: const TextStyle(
        fontFamily: 'Inter',
        color: Colors.white,
        fontSize: 13.5,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: MoneyLogColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
