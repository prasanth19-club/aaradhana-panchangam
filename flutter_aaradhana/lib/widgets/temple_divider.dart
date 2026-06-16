import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class TempleDivider extends StatelessWidget {
  const TempleDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              color: AppColors.borderLight,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.softOrange,
              ),
              child: const Icon(
                Icons.brightness_low_rounded,
                size: 16,
                color: AppColors.templeOrange,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              color: AppColors.borderLight,
            ),
          ),
        ],
      ),
    );
  }
}
