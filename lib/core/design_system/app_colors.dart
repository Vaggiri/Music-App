import 'package:flutter/material.dart';

class AppColors {
  // Base Colors
  static const Color background = Color(0xFF050505);
  static const Color surface = Color(0xFF121212);
  static const Color onBackground = Color(0xFFFFFFFF);
  
  // Glassmorphism tokens
  static const Color glassBase = Color(0x1AFFFFFF); // 10% opacity white
  static const Color glassBorder = Color(0x33FFFFFF); // 20% opacity white
  
  // Default Accents (will be overridden by PaletteGenerator)
  static const Color primary = Color(0xFF6C5CE7);
  static const Color secondary = Color(0xFFA29BFE);
  
  // Semantic Colors
  static const Color error = Color(0xFFFF7675);
  static const Color success = Color(0xFF55E6C1);
}
