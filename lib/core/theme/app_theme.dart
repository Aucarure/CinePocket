import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: AppColors.textPrimary,
          secondary: AppColors.primaryDark,
          onSecondary: AppColors.textPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: AppColors.primary,
          onError: AppColors.textPrimary,
        ),
        scaffoldBackgroundColor: AppColors.background,

        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        cardTheme: CardThemeData(
          color: AppColors.surfaceCard,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceCard,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          hintStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 14),
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          prefixIconColor: AppColors.textTertiary,
          suffixIconColor: AppColors.textTertiary,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textPrimary,
            disabledBackgroundColor: AppColors.primaryDark,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            elevation: 0,
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        ),

        navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: AppColors.rail,
          selectedIconTheme: IconThemeData(color: AppColors.primary, size: 22),
          unselectedIconTheme: IconThemeData(color: AppColors.textTertiary, size: 22),
          selectedLabelTextStyle: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w600),
          unselectedLabelTextStyle: TextStyle(color: AppColors.textTertiary, fontSize: 9),
          indicatorColor: AppColors.primary10,
          minWidth: 64,
        ),

        chipTheme: ChipThemeData(
          backgroundColor: AppColors.surfaceVariant,
          selectedColor: AppColors.primary20,
          labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),

        dividerTheme: const DividerThemeData(
          color: AppColors.divider,
          thickness: 1,
          space: 1,
        ),

        iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 22),

        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? AppColors.primary : AppColors.textTertiary),
          trackColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? AppColors.primary20 : AppColors.surfaceVariant),
        ),

        textTheme: const TextTheme(
          displayLarge:   TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.bold),
          displayMedium:  TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.bold),
          displaySmall:   TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.bold),
          headlineLarge:  TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.bold),
          headlineMedium: TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.w600, fontSize: 20),
          headlineSmall:  TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.w600, fontSize: 18),
          titleLarge:     TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.w600, fontSize: 16),
          titleMedium:    TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.w500, fontSize: 14),
          titleSmall:     TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.w500, fontSize: 13),
          bodyLarge:      TextStyle(color: AppColors.textPrimary,   fontSize: 14),
          bodyMedium:     TextStyle(color: AppColors.textSecondary, fontSize: 13),
          bodySmall:      TextStyle(color: AppColors.textTertiary,  fontSize: 12),
          labelLarge:     TextStyle(color: AppColors.textPrimary,   fontWeight: FontWeight.w600, fontSize: 14),
          labelMedium:    TextStyle(color: AppColors.textSecondary, fontSize: 12),
          labelSmall:     TextStyle(color: AppColors.textTertiary,  fontSize: 11),
        ),
      );
}
