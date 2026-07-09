import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class SkillChip extends StatelessWidget {
  final String label;
  final bool emphasized;
  final VoidCallback? onDeleted;

  const SkillChip({super.key, required this.label, this.emphasized = false, this.onDeleted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 12, right: onDeleted != null ? 6 : 12, top: 6, bottom: 6),
      decoration: BoxDecoration(
        color: emphasized ? AppColors.redLightBg : AppColors.chipBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall(
              color: emphasized ? AppColors.red : AppColors.navy,
              weight: FontWeight.w600,
            ),
          ),
          if (onDeleted != null) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: onDeleted,
              child: const Icon(Icons.close, size: 14, color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
