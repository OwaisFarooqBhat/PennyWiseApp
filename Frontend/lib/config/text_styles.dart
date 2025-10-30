import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme.dart';

class AppTextStyles {
  // Screen title style
  static TextStyle screenTitle(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: AppTheme.getTextColor(context),
      letterSpacing: -0.5,
    );
  }

  // Caption/subtitle style
  static TextStyle caption(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppTheme.getSubtitleColor(context),
    );
  }

  // Additional common text styles
  static TextStyle heading(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: AppTheme.getTextColor(context),
    );
  }

  static TextStyle subheading(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppTheme.getTextColor(context),
    );
  }

  static TextStyle body(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AppTheme.getTextColor(context),
    );
  }

  static TextStyle bodySmall(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppTheme.getTextColor(context),
    );
  }

  static TextStyle button(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppTheme.getTextColor(context),
    );
  }
}