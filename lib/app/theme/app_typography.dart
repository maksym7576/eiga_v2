

import 'package:flutter/material.dart';

import 'package:eiga_v2/app/theme/colors.dart';

class AppTypography {
  static const String fontSans = 'Plus Jakarta Sans';
  static const String fontJp = 'M PLUS Rounded 1c';

  static final TextStyle display = TextStyle(
    fontFamily: fontSans,
    fontSize: 72,
    fontWeight: FontWeight.w800,
    color: AppColors().textPrimary,
    letterSpacing: -1.5,
  );

  static final TextStyle logo = TextStyle(
    fontFamily: fontSans,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    color: AppColors().textPrimary,
    letterSpacing: -1.0,
  );

  static final TextStyle subtitle = TextStyle(
    fontFamily: fontSans,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors().textPrimary.withValues(alpha: 0.75),
  );

  static TextStyle logoJapanese({required double size}) =>
      logo.copyWith(
        fontFamily: fontJp,
        fontFamilyFallback: const ['Noto Sans JP'],
        fontSize: size,
        height: 1,
        color: AppColors().textPrimary,
        letterSpacing: 0,
      );
}