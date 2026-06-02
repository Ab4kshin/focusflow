import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Display Styles
  static TextStyle displayLarge(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 57,
      fontWeight: FontWeight.w700,
      height: 1.12,
      letterSpacing: -0.25,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  static TextStyle displayMedium(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 45,
      fontWeight: FontWeight.w700,
      height: 1.16,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  static TextStyle displaySmall(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 36,
      fontWeight: FontWeight.w600,
      height: 1.22,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  // Headline Styles
  static TextStyle headlineLarge(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 32,
      fontWeight: FontWeight.w600,
      height: 1.25,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  static TextStyle headlineMedium(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      height: 1.29,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  static TextStyle headlineSmall(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 1.33,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  // Title Styles
  static TextStyle titleLarge(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      height: 1.27,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  static TextStyle titleMedium(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.5,
      letterSpacing: 0.15,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  static TextStyle titleSmall(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.43,
      letterSpacing: 0.1,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  // Body Styles
  static TextStyle bodyLarge(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: 0.5,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  static TextStyle bodyMedium(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.43,
      letterSpacing: 0.25,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textSecondaryLight
          : AppColors.textSecondaryDark,
    );
  }

  static TextStyle bodySmall(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.33,
      letterSpacing: 0.4,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textSecondaryLight
          : AppColors.textSecondaryDark,
    );
  }

  // Label Styles
  static TextStyle labelLarge(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.43,
      letterSpacing: 0.1,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  static TextStyle labelMedium(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.33,
      letterSpacing: 0.5,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textSecondaryLight
          : AppColors.textSecondaryDark,
    );
  }

  static TextStyle labelSmall(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      height: 1.45,
      letterSpacing: 0.5,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textTertiaryLight
          : AppColors.textTertiaryDark,
    );
  }

  // Timer Display (Special)
  static TextStyle timerDisplay(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 72,
      fontWeight: FontWeight.w700,
      height: 1.0,
      letterSpacing: -1.5,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }

  // Streak Counter (Special)
  static TextStyle streakCounter(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 48,
      fontWeight: FontWeight.w700,
      height: 1.0,
      color: Theme.of(context).brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );
  }
}
