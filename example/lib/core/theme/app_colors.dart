import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary seed color — change this to customize the entire color scheme
  static const Color primarySeed = Color(0xFF6750A4);

  // Custom colors beyond Material's ColorScheme
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Light theme specific
  static const Color lightBackground = Color(0xFFFFFBFE);
  static const Color lightSurface = Color(0xFFFFFBFE);

  // Dark theme specific
  static const Color darkBackground = Color(0xFF1C1B1F);
  static const Color darkSurface = Color(0xFF1C1B1F);
}
