import 'package:flutter/material.dart';

class AppColors {
  // Base Surface Colors
  static const Color surface = Color(0xFFFBF9F6);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F3F0);
  static const Color surfaceContainer = Color(0xFFEFEEEB);
  static const Color surfaceContainerHigh = Color(0xFFEAE8E5);
  static const Color surfaceContainerHighest = Color(0xFFE4E2DF);
  static const Color surfaceVariant = Color(0xFFE4E2DF);

  // Primary Colors
  static const Color primary = Color(0xFF0D631B);
  static const Color primaryContainer = Color(0xFF2E7D32);
  static const Color onPrimaryContainer = Color(0xFFCBFFC2);
  static const Color inversePrimary = Color(0xFF88D982);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF755B00);
  static const Color secondaryContainer = Color(0xFFFED255);
  
  // Tertiary Colors
  static const Color tertiary = Color(0xFF6E5D30);
  static const Color tertiaryContainer = Color(0xFFBFA975);

  // Text / On Colors
  static const Color onSurface = Color(0xFF1B1C1A);
  static const Color onSurfaceVariant = Color(0xFF40493D);
  static const Color onBackground = Color(0xFF1B1C1A);
  
  static const Color error = Color(0xFFBA1A1A);
  
  static const LinearGradient luminousGradient = LinearGradient(
    colors: [primary, primaryContainer],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
