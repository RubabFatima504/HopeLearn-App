import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Cherry Bomb One — display / branding ──────────────────────────────────
  static TextStyle get appBrandTitle => GoogleFonts.cherryBombOne(
    fontSize: 46.sp,
    color: AppColors.textWhite,
    letterSpacing: 0.5,
  );

  static TextStyle get screenHeading => GoogleFonts.cherryBombOne(
    fontSize: 26.sp,
    color: AppColors.textDark,
    height: 1.25,
  );

  static TextStyle get questionHeading => GoogleFonts.cherryBombOne(
    fontSize: 22.sp,
    color: AppColors.textDark,
    height: 1.3,
  );

  static TextStyle get buddyName =>
      GoogleFonts.cherryBombOne(fontSize: 20.sp, color: AppColors.textDark);

  static TextStyle get dashboardCategory =>
      GoogleFonts.cherryBombOne(fontSize: 14.sp, color: AppColors.textWhite);

  // ── Lexend — body / UI text ───────────────────────────────────────────────
  static TextStyle get splashSubtitle => GoogleFonts.lexend(
    fontSize: 20.sp,
    color: AppColors.textWhite.withValues(alpha: 0.9),
    fontWeight: FontWeight.w400,
    letterSpacing: 0.3,
  );

  static TextStyle get bodyLarge => GoogleFonts.lexend(
    fontSize: 16.sp,
    color: AppColors.textMedium,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static TextStyle get bodyMedium => GoogleFonts.lexend(
    fontSize: 14.sp,
    color: AppColors.textMedium,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static TextStyle get bodySmall => GoogleFonts.lexend(
    fontSize: 12.sp,
    color: AppColors.textLight,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get buttonLabel => GoogleFonts.lexend(
    fontSize: 22.sp,
    color: AppColors.textWhite,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  static TextStyle get outlineButtonLabel => GoogleFonts.lexend(
    fontSize: 15.sp,
    color: AppColors.textDark,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  static TextStyle get inputLabel => GoogleFonts.lexend(
    fontSize: 13.sp,
    color: AppColors.textMedium,
    fontWeight: FontWeight.w500,
  );

  static TextStyle get inputText => GoogleFonts.lexend(
    fontSize: 14.sp,
    color: AppColors.textDark,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get linkText => GoogleFonts.lexend(
    fontSize: 13.sp,
    color: AppColors.linkColor,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.linkColor,
  );

  static TextStyle get captionText => GoogleFonts.lexend(
    fontSize: 12.sp,
    color: AppColors.textLight,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get screenTitleBold => GoogleFonts.lexend(
    fontSize: 26.sp,
    color: AppColors.textDark,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get progressLabel => GoogleFonts.lexend(
    fontSize: 12.sp,
    color: AppColors.textLight,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get homeLabelText => GoogleFonts.lexend(
    fontSize: 13.sp,
    color: AppColors.textDark,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get dashboardScore => GoogleFonts.lexend(
    fontSize: 13.sp,
    color: AppColors.textWhite,
    fontWeight: FontWeight.w500,
  );

  static TextStyle get dashboardHeader => GoogleFonts.lexend(
    fontSize: 15.sp,
    color: AppColors.textDark,
    fontWeight: FontWeight.w600,
  );
}
