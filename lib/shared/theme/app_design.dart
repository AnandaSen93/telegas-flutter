import 'package:flutter/material.dart';

abstract final class AppColors {
  static const white = Color(0xFFFFFFFF);
  static const accent = Color(0xFFF86118);
  static const textMuted = Color(0xFFCAD5E2);
  static const borderMuted = Color(0xFFCBD5E1);
  static const blue = Color(0xFF0768BA);
  static const teal = Color(0xFF005F5A);
  static const mediumBlue = Color(0xFF395882);
  static const navy = Color(0xFF011F51);
  static const brightBlue = Color(0xFF028AD9);
}

abstract final class AppTypography {
  static const headingFontFamily = 'Barlow Condensed';
  static const bodyFontFamily = 'DM Sans';
  static const fontFamily = bodyFontFamily;

  static const pageTitle = TextStyle(
    fontFamily: headingFontFamily,
    color: AppColors.white,
    fontSize: 26,
    fontWeight: FontWeight.w700,
  );

  static const sectionTitle = TextStyle(
    fontFamily: headingFontFamily,
    color: AppColors.white,
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );
  static const sectionSubTitle = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.white,
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );

  static const body = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.white,
    fontSize: 14,
  );

  static const bodyMedium = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.white,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const caption = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.textMuted,
    fontSize: 12,
  );

  static const formError = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.white,
  );

  static const price = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.white,
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  static const description = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.textMuted,
    fontSize: 16,
    height: 1.55,
  );

  static const cardTitle = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.white,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const cardDescription = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.textMuted,
    fontSize: 14,
    height: 1.35,
  );

  static const footer = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.textMuted,
    fontSize: 14,
    height: 1.55,
  );

  static const footerLink = TextStyle(
    fontFamily: bodyFontFamily,
    color: AppColors.textMuted,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.textMuted,
  );
}

abstract final class AppLayout {
  static const pageInset = 22.0;
  static const maxContentWidth = 520.0;
  static const cardHeight = 96.0;
  static const iconBoxSize = 44.0;
  static const cardRadius = 12.0;
}
