import 'package:flutter/material.dart';

abstract final class AppColors {
  static const canvasWhite = Color(0xFFF7F7F7);
  static const canvasAlabaster = Color(0xFFEFEFEF);
  static const surfacePlatinum = Color(0xFFFFFFFF);
  static const obsidianBlack = Color(0xFF242424);
  static const pureBlack = Color(0xFF242424);
  static const charcoalGlass = Color(0xFF2E2E2E);
  static const borderLight = Color(0xFFE2E2E2);
  static const borderDark = Color(0xFF333333);
  static const textPrimary = Color(0xFF242424);
  static const textSecondary = Color(0xFF52525B);
  static const textMuted = Color(0xFF71717A);

  static const limeAccent = Color(0xFFB8EB0E);

  static const stationaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF7F7F7),
      Color(0xFFF0F0F0),
    ],
  );

  static const black = Color(0xFF242424);
  static const obsidian = Color(0xFF242424);
  static const jetBlack = Color(0xFF242424);
  static const charcoal = Color(0xFF3F3F46);
  static const mutedSilver = Color(0xFF71717A);
  static const zincBorder = Color(0xFFE2E2E2);
  static const zincDarkBorder = Color(0xFF333333);
  static const alabaster = Color(0xFFF7F7F7);
  static const platinum = Color(0xFFEFEFEF);
  static const white = Color(0xFFF7F7F7);
  static const pureWhite = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1A1A1A);
  static const graphite = Color(0xFF2E2E2E);
  static const smoke = Color(0xFF71717A);
  static const silver = Color(0xFFA1A1AA);
  static const mist = Color(0xFFE2E2E2);
  static const cloud = Color(0xFFF7F7F7);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
}
