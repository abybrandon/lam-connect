import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF266D8D);
  static const Color bgGradientStart = Color.fromARGB(255, 179, 222, 241);
  static const Color bgGradientEnd = Color(0xFFF8FAFB);
  static const Color textPrimary = Color(0xFF2D3142);
  static const Color textSecondary = Color(0xFF757575);
  static const Color inputFill = Colors.white;
  static const Color bgRed = Color(0xFFC5312D);
static const Color bgGreen = Color(0xFF2E6F40);

}

class AppTheme {
  // Dekorasi background gradient yang dipakai di semua halaman login/regis
  static BoxDecoration get loginGradient => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgGradientStart, AppColors.bgGradientEnd],
          stops: [0.3, 0.7],
        ),
      );

  static ThemeData get lightTheme {
    return ThemeData(
      scaffoldBackgroundColor: AppColors.bgGradientEnd,
      primaryColor: AppColors.primaryBlue,
      
      // Mengatur tema TextField secara global
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        hintStyle: TextStyle(color: Colors.grey.shade400),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: BorderSide.none,
        ),
      ),

      // Mengatur tema Tombol secara global
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}