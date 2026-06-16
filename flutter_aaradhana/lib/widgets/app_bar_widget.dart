import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class AaradhanaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AaradhanaAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        border: Border(
          bottom: BorderSide(color: AppColors.borderLight, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.softOrange,
                  ),
                  child: const Icon(
                    Icons.temple_hindu,
                    color: AppColors.templeOrange,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Text('Aaradhana', style: AppTextStyles.appBarTitle),
                const Spacer(),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.cream,
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.darkBrown,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
