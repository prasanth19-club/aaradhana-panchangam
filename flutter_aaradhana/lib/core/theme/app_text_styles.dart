import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle appBarTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.darkBrown,
    letterSpacing: 0.3,
  );

  static const TextStyle panchangamTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.headingBrown,
    fontStyle: FontStyle.italic,
  );

  static const TextStyle calendarSubtitle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.subtitleGrey,
    letterSpacing: 1.5,
  );

  static const TextStyle calendarDayHeader = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.subtitleGrey,
    letterSpacing: 0.5,
  );

  static const TextStyle calendarDate = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.bodyText,
  );

  static const TextStyle calendarDateSelected = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static const TextStyle sectionHeading = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.bodyText,
  );

  static const TextStyle selectButton = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  static const TextStyle bookingReviewTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.3,
  );

  static const TextStyle sectionOrangeLabel = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.sectionOrange,
  );

  static const TextStyle labelGrey = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.subtitleGrey,
    letterSpacing: 1.2,
  );

  static const TextStyle valueText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.bodyText,
  );

  static const TextStyle priceLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.bodyText,
  );

  static const TextStyle priceValue = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.bodyText,
  );

  static const TextStyle totalLabel = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.bodyText,
  );

  static const TextStyle totalValue = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.darkBrown,
  );

  static const TextStyle payButton = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  );
}
