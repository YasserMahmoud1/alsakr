import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/core/themes/text_styles/app_font_families.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextStyles {
  AppTextStyles._();

  static bool _isArabic(BuildContext context) {
    return context.locale.languageCode == 'ar';
  }

  /// Primary Font (Headings/Titles)
  /// Arabic: Cairo (Local Asset)
  /// English: Montserrat (Google Fonts)
  static TextStyle fontHeading(BuildContext context) {
    return _isArabic(context)
        ? const TextStyle(fontFamily: AppFontFamilies.cairo)
        : const TextStyle(fontFamily: AppFontFamilies.montserrat);
  }

  /// Secondary Font (Body/Regular Text)
  /// Arabic: Cairo (Local Asset)
  /// English: Open Sans (Google Fonts)
  static TextStyle fontBody(BuildContext context) {
    return _isArabic(context)
        ? const TextStyle(fontFamily: AppFontFamilies.cairo)
        : const TextStyle(fontFamily: AppFontFamilies.openSans);
  }

  // --- Headings ---

  static TextStyle font24BoldPrimary(BuildContext context) =>
      fontHeading(context).copyWith(
        fontSize: 24.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryColor(context),
      );

  static TextStyle font18SemiBold(BuildContext context) => fontHeading(
    context,
  ).copyWith(fontSize: 18.sp, fontWeight: FontWeight.w600);

  static TextStyle font16Medium(BuildContext context) =>
      fontBody(context).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w500);

  // --- Body Text ---

  static TextStyle font14Regular(BuildContext context) =>
      fontBody(context).copyWith(fontSize: 14.sp, fontWeight: FontWeight.w400);

  static TextStyle font14Bold(BuildContext context) =>
      fontBody(context).copyWith(fontSize: 14.sp, fontWeight: FontWeight.bold);

  static TextStyle font12RegularGrey(BuildContext context) =>
      fontBody(context).copyWith(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        color: AppColors.textGrey(context),
      );

  // --- Button Text ---
  static TextStyle buttonText(BuildContext context) =>
      fontHeading(context).copyWith(
        fontSize: 16.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.white,
      );
}
