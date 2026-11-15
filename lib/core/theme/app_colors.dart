import 'package:flutter/material.dart';

abstract final class AppColors {
  static const canvasWhite = Color(0xFFFFFFFF);
  static const canvasAlabaster = Color(0xFFF4F4F5);
  static const surfacePlatinum = Color(0xFFFAFAFA);
  static const obsidianBlack = Color(0xFF09090B);
  static const pureBlack = Color(0xFF000000);
  static const charcoalGlass = Color(0xFF18181B);
  static const borderLight = Color(0xFFE4E4E7);
  static const borderDark = Color(0xFF27272A);
  static const textPrimary = Color(0xFF09090B);
  static const textSecondary = Color(0xFF52525B);
  static const textMuted = Color(0xFF71717A);

  static const stationaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFF7F7F7),
    ],
  );

  static const black = Color(0xFF000000);
  static const obsidian = Color(0xFF09090B);
  static const jetBlack = Color(0xFF09090B);
  static const charcoal = Color(0xFF3F3F46);
  static const mutedSilver = Color(0xFF71717A);
  static const zincBorder = Color(0xFFE4E4E7);
  static const zincDarkBorder = Color(0xFF27272A);
  static const alabaster = Color(0xFFFAFAFA);
  static const platinum = Color(0xFFF4F4F5);
  static const white = Color(0xFFFFFFFF);
  static const pureWhite = Color(0xFFFFFFFF);
  static const ink = Color(0xFF111111);
  static const graphite = Color(0xFF27272A);
  static const smoke = Color(0xFF71717A);
  static const silver = Color(0xFFA1A1AA);
  static const mist = Color(0xFFE4E4E7);
  static const cloud = Color(0xFFFAFAFA);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
}
