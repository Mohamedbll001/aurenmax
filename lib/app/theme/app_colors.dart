import 'package:flutter/material.dart';

class AppColors {
  // Primary accent
  static const Color accent = Color(0xFF8B6BFF); // Electric violet
  static const Color accentSoft = Color(0xFFB9A3FF);
  static const Color accentDeep = Color(0xFF5B3FD6);

  // Backgrounds
  static const Color background = Color(0xFF09090F); // Near-black
  static const Color backgroundRaised = Color(0xFF100D18);
  static const Color surface = Color(0xFF15111F); // Primary surface
  static const Color surfaceVariant = Color(0xFF201A2E); // Secondary surface
  static const Color surfaceElevated = Color(0xFF2A2240);

  // Feedback
  static const Color success = Color(0xFF5BD6A2);
  static const Color warning = Color(0xFFFFC46B);
  static const Color error = Color(0xFFFF7D95);
  static const Color premium = Color(0xFFFFD37A);
  static const Color water = Color(0xFF72D8FF);

  // Text
  static const Color textPrimary = Color(0xFFFBF9FF);
  static const Color textSecondary = Color(0xFFB9B2C9);
  static const Color textTertiary = Color(0xFFA099B0);

  // Lines and tints
  static const Color border = Color(0x1FFFFFFF);
  static const Color accentLowOpacity = Color(0x1F8B6BFF);
  static const Color accentMediumOpacity = Color(0x3D8B6BFF);
}

class AppGradients {
  const AppGradients._();

  /// Ambient page wash. Kept subtle so text contrast stays high.
  static const LinearGradient page = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF120D1F), AppColors.background, AppColors.background],
    stops: [0, .42, 1],
  );

  static const LinearGradient hero = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF2A1D4A), Color(0xFF171122), Color(0xFF15111F)],
    stops: [0, .58, 1],
  );

  static const LinearGradient accent = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [AppColors.accent, AppColors.accentDeep],
  );

  static const LinearGradient surface = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF1A1526), AppColors.surface],
  );

  static const RadialGradient glow = RadialGradient(
    colors: [Color(0x338B6BFF), Color(0x008B6BFF)],
  );

  static const RadialGradient premiumGlow = RadialGradient(
    colors: [Color(0x33FFD37A), Color(0x00FFD37A)],
  );
}
