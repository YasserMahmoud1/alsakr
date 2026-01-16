import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:flutter/material.dart';

class AppThemes {
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.white,
    primaryColor: AppColors.goldDark,

    // Color Scheme
    colorScheme: ColorScheme.light(
      primary: AppColors.goldDark,
      secondary: AppColors.goldDark,
      surface: AppColors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.black,
      error: Colors.red,
    ),

    // App Bar
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.black,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.black),
    ),

    // Bottom Navigation Bar
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.bottomNavBarBackgroundLight,
      selectedItemColor: AppColors.goldDark,
      unselectedItemColor: AppColors.greyDark,
      type: BottomNavigationBarType.fixed,
    ),

    // Progress Indicator
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.goldDark,
    ),

    // Dialogs & Popups
    // dialogTheme: const DialogTheme(
    //   backgroundColor: AppColors.white,
    //   surfaceTintColor: Colors.transparent,
    //   titleTextStyle: TextStyle(
    //     color: AppColors.black,
    //     fontSize: 20,
    //     fontWeight: FontWeight.bold,
    //   ),
    //   contentTextStyle: TextStyle(color: AppColors.black, fontSize: 16),
    // ),

    // Bottom Sheets
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),

    // Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.goldDark,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.goldDark,
        side: const BorderSide(color: AppColors.goldDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.goldDark),
    ),

    // Inputs
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.borderColorDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.borderColorDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.goldDark, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.greyDark),
    ),

    // Cards
    // cardTheme: CardTheme(
    //   color: Colors.white,
    //   surfaceTintColor: Colors.transparent,
    //   elevation: 2,
    //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    // ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.black,
    primaryColor: AppColors.goldLight,

    // Color Scheme
    colorScheme: ColorScheme.dark(
      primary: AppColors.goldLight,
      secondary: AppColors.goldLight,
      surface: const Color(0xFF1E1E1E), // Slightly lighter than black standard
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onSurface: Colors.white,
      error: Colors.redAccent,
    ),

    // App Bar
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.black,
      foregroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
    ),

    // Bottom Navigation Bar
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.bottomNavBarBackgroundDark,
      selectedItemColor: AppColors.goldLight,
      unselectedItemColor: AppColors.greyLight,
      type: BottomNavigationBarType.fixed,
    ),

    // Progress Indicator
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.goldLight,
    ),

    // Dialogs & Popups
    // dialogTheme: const DialogTheme(
    //   backgroundColor: Color(0xFF1E1E1E),
    //   surfaceTintColor: Colors.transparent,
    //   titleTextStyle: TextStyle(
    //     color: Colors.white,
    //     fontSize: 20,
    //     fontWeight: FontWeight.bold,
    //   ),
    //   contentTextStyle: TextStyle(color: Colors.white70, fontSize: 16),
    // ),

    // Bottom Sheets
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFF1E1E1E),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),

    // Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.goldLight,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.goldLight,
        side: const BorderSide(color: AppColors.goldLight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
    ),

    // Inputs
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.goldLight, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.greyLight),
    ),

    // Cards
    // cardTheme: CardTheme(
    //   color: const Color(0xFF1E1E1E),
    //   surfaceTintColor: Colors.transparent,
    //   elevation: 2,
    //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    // ),
  );
}
