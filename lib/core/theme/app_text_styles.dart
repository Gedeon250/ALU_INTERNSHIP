import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography system: Poppins for headings (bold, confident),
/// Inter for body text (clean, highly readable at small sizes).
class AppTextStyles {
  AppTextStyles._();

  // heading1/2/3 and body deliberately leave color null when the caller
  // doesn't pass one: Text/RichText merge a null-color TextStyle with the
  // ambient DefaultTextStyle, which MaterialApp derives from
  // AppTheme.light/dark's textTheme — so these stay legible in dark mode
  // for free. Hardcoding AppColors.textPrimary here made every heading and
  // body Text nearly invisible on the dark background (near-black on
  // near-black) since that constant never switched with the theme.
  static TextStyle heading1({Color? color}) => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.2,
      );

  static TextStyle heading2({Color? color}) => GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.25,
      );

  static TextStyle heading3({Color? color}) => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle body({Color? color, FontWeight? weight}) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: weight ?? FontWeight.w400,
        color: color,
        height: 1.4,
      );

  static TextStyle bodySmall({Color? color, FontWeight? weight}) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: weight ?? FontWeight.w400,
        color: color ?? AppColors.textSecondary,
      );

  static TextStyle button({Color? color}) => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textOnDark,
      );

  static TextStyle caption({Color? color}) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: color ?? AppColors.textMuted,
      );
}
