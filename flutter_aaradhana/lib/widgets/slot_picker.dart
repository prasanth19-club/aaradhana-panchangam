import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/time_slot_model.dart';

class SlotPicker extends StatelessWidget {
  final List<TimeSlotModel> slots;
  final String? selectedSlotId;
  final ValueChanged<TimeSlotModel>? onSlotSelected;

  const SlotPicker({
    super.key,
    required this.slots,
    required this.selectedSlotId,
    this.onSlotSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: slots.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemBuilder: (context, index) {
        final slot = slots[index];
        final isSelected = slot.id == selectedSlotId;

        return _SlotCard(
          slot: slot,
          isSelected: isSelected,
          onTap: () => onSlotSelected?.call(slot),
        );
      },
    );
  }
}

class _SlotCard extends StatelessWidget {
  final TimeSlotModel slot;
  final bool isSelected;
  final VoidCallback onTap;

  const _SlotCard(
      {required this.slot, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDisabled = slot.status == SlotStatus.disabled;

    Color bgColor;
    Color borderColor;
    TextStyle timeStyle;
    TextStyle availabilityStyle;

    if (isSelected) {
      bgColor = AppColors.templeOrange;
      borderColor = AppColors.templeOrange;
      timeStyle = AppTextStyles.slotTimeSelected;
      availabilityStyle = AppTextStyles.slotAvailabilitySelected;
    } else if (isDisabled) {
      bgColor = AppColors.disabledBg;
      borderColor = AppColors.disabledBg;
      timeStyle = AppTextStyles.slotTimeDisabled;
      availabilityStyle = AppTextStyles.slotAvailabilityDisabled;
    } else {
      bgColor = AppColors.cardWhite;
      borderColor = AppColors.borderLight;
      timeStyle = AppTextStyles.slotTime;
      availabilityStyle = AppTextStyles.slotAvailability;
    }

    return InkWell(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: isDisabled
              ? null
              : const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 12,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(slot.time, style: timeStyle),
            const SizedBox(height: 4),
            Text(slot.availabilityLabel, style: availabilityStyle),
          ],
        ),
      ),
    );
  }
}
