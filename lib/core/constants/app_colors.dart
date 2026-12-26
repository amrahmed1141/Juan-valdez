import 'package:flutter/material.dart';

/// JUVA specialty coffee brand palette (maroon & cream).
abstract final class AppColors {
  // Core brand colors
  static const Color brandPrimary = Color(0xFF5E1A26);
  static const Color brandSecondary = Color(0xFF7A2C38);
  static const Color cream = Color(0xFFF3E3C3);
  static const Color taupe = Color(0xFF938572);
  static const Color dark = Color(0xFF3A0F18);
  static const Color white = Color(0xFFFFFFFF);

  /// Semantic aliases mapped to Stay palette.
  static const Color brandRed = brandPrimary;
  static const Color brandGold = brandSecondary;
  static const Color primaryPink = brandPrimary;
  static const Color orange = brandSecondary;
  static const Color accent = brandPrimary;
  static const Color badgeOrange = brandSecondary;

  static const Color background = cream;
  static const Color backgroundAlt = Color(0xFFE7DDD0);
  static const Color card = white;
  static const Color accentSoft = Color(0xFFB59F8E);
  static const Color textPrimary = dark;
  static const Color textSecondary = taupe;
  static const Color divider = Color(0xFFDDD2C2);
  static const Color navInactive = taupe;
  static const Color shadow = Color(0x1A34110A);
  static const Color searchBorder = Color(0xFFDAD0C0);
  static const Color progressTrack = Color(0xFFDDD2C2);
  static const Color offerGreen = Color(0xFFC6F54F);

  /// Soft section washes derived from Stay cream & taupe
  static const Color exploreSection = Color(0xFFE6DCCB);
  static const Color trendingSection = Color(0xFFE8DED0);
  static const Color rewardsSection = Color(0xFFF6EFE5);

  // Soft warm product backdrops harmonized with Stay palette
  static const Color pastelTeal = Color(0xFFE3D8C8);
  static const Color pastelPink = Color(0xFFE8D5CF);
  static const Color pastelYellow = Color(0xFFEDE2D0);
  static const Color pastelMint = Color(0xFFE6DDD0);
  static const Color pastelLavender = Color(0xFFE5D7CE);
  static const Color pastelPeach = Color(0xFFEADCD0);
  static const Color pastelBlue = Color(0xFFE5DDD4);
  static const Color pastelCream = Color(0xFFF4EDE1);

  static const Color storyBorderInactive = Color(0xFFCBBBA8);

  static const LinearGradient primaryPinkGradient = LinearGradient(
    colors: [
      Color(0xFF5E1A26),
      Color(0xFF7A2C38),
      Color(0xFF938572),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient brandGradient = LinearGradient(
    colors: [
      Color(0xFF5E1A26),
      Color(0xFF7A2C38),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [
      Color(0xFF7A2C38),
      Color(0xFF5E1A26),
      Color(0xFF3A0F18),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
