import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StepGateColors {
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFF14141A);
  static const Color pureBlack = Color(0xFF09090B);
  static const Color charcoalInk = Color(0xFFF4F4F5);
  static const Color mutedInk = Color(0xFFA1A1AA);
  static const Color hairline = Color(0xFF27272A);

  // Accent color: Blue
  static const Color bluePrimary = Color(0xFF2563EB);
  static const Color blueDeep = Color(0xFF1E40AF);
  static const Color blueSoft = Color(0xFF172554);
  static const Color blueBorder = Color(0xFF3B82F6);
}

ThemeData buildStepGateTheme() {
  final playfairText = GoogleFonts.playfairDisplayTextTheme(
    ThemeData.dark().textTheme,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: StepGateColors.pureBlack,
    colorScheme: const ColorScheme.dark(
      primary: StepGateColors.bluePrimary,
      onPrimary: StepGateColors.pureWhite,
      secondary: StepGateColors.pureWhite,
      onSecondary: StepGateColors.pureBlack,
      surface: StepGateColors.pureBlack,
      onSurface: StepGateColors.pureWhite,
      outline: StepGateColors.hairline,
    ),
    textTheme: playfairText.apply(
      bodyColor: StepGateColors.charcoalInk,
      displayColor: StepGateColors.pureWhite,
    ),
  );
}