import 'package:flutter/material.dart';
import 'app_colors.dart';
class AppTypography {
  static const String display = 'PlusJakartaSans';
  static const String body = 'Inter';
  static TextStyle h1 = const TextStyle(fontFamily: display, fontSize: 28, fontWeight: FontWeight.w800, height: 1.2, color: AppColors.textPrimary);
  static TextStyle h2 = const TextStyle(fontFamily: display, fontSize: 22, fontWeight: FontWeight.w700, height: 1.25, color: AppColors.textPrimary);
  static TextStyle h3 = const TextStyle(fontFamily: display, fontSize: 18, fontWeight: FontWeight.w700, height: 1.3, color: AppColors.textPrimary);
  static TextStyle title = const TextStyle(fontFamily: display, fontSize: 16, fontWeight: FontWeight.w600, height: 1.35, color: AppColors.textPrimary);
  static TextStyle bodyL = const TextStyle(fontFamily: body, fontSize: 16, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.textPrimary);
  static TextStyle bodyM = const TextStyle(fontFamily: body, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.textPrimary);
  static TextStyle bodyS = const TextStyle(fontFamily: body, fontSize: 12, fontWeight: FontWeight.w400, height: 1.45, color: AppColors.textSecondary);
  static TextStyle label = const TextStyle(fontFamily: body, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4, color: AppColors.textPrimary);
  static TextStyle caption = const TextStyle(fontFamily: body, fontSize: 12, fontWeight: FontWeight.w500, height: 1.4, color: AppColors.textSecondary);
}
