import 'package:flutter/material.dart';

class AppColors {
  // Background
  static const Color background = Color(0xFF0A0A12);
  static const Color surface = Color(0xFF12121E);
  static const Color cardBg = Color(0xFF1A1A2E);
  static const Color cardBorder = Color(0xFF2A2A45);

  // Brand gradients
  static const Color primaryBlue = Color(0xFF4B6EFF);
  static const Color primaryPurple = Color(0xFF8B5CF6);
  static const Color accentCyan = Color(0xFF00D4FF);
  static const Color accentPink = Color(0xFFFF3DC8);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);

  // Feature card colors
  static const Color cardBlue = Color(0xFF1E2A5E);
  static const Color cardPurple = Color(0xFF2D1B5E);
  static const Color cardGreen = Color(0xFF1A3A2A);
  static const Color cardOrange = Color(0xFF3A2A10);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [primaryBlue, primaryPurple, accentPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient micGradient = LinearGradient(
    colors: [primaryBlue, primaryPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'SF Pro Display',
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryBlue,
          secondary: AppColors.primaryPurple,
          surface: AppColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      );
}
