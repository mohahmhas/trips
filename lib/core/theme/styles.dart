import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'font_weidth_helper.dart';
import 'app_theme.dart';

class TextStyles {

  // 🔹 32 -
  static TextStyle font32Bold(BuildContext context) =>
      GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeightsHelper.regular,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkTextPrimary
            : AppTheme.lightTextPrimary,
      );

  // 🔹 24 -
  static TextStyle font24Bold(BuildContext context) =>
      GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeightsHelper.bold,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkTextPrimary
            : AppTheme.lightTextPrimary,
      );

  // 🔹 18 -
  static TextStyle font18Medium(BuildContext context) =>
      GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeightsHelper.medium,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkTextPrimary
            : AppTheme.lightTextPrimary,
      );

  // 🔹 16 -
  static TextStyle font16Regular(BuildContext context) =>
      GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeightsHelper.regular,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkTextSecondary
            : AppTheme.lightTextSecondary,
      );

  // 🔹 14 -
  static TextStyle font14Regular(BuildContext context) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeightsHelper.regular,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkTextSecondary
            : AppTheme.lightTextSecondary,
      );
  // 🔹 14 -
  static TextStyle font14RegularWhite(BuildContext context) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeightsHelper.regular,
        color:  AppTheme.lightTextWhite);

  // 🔹 12 -
  static TextStyle font12Regular(BuildContext context) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeightsHelper.regular,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkTextTertiary
            : AppTheme.lightTextTertiary,
      );


  // 🔹 16 -
  static TextStyle font16WhiteSemiBold = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeightsHelper.semiBold,
    color: Colors.white,
  );

  // 🔹 18 -
  static TextStyle font18PrimaryBold = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeightsHelper.bold,
    color: AppTheme.primaryColorWhite,
  );
}
