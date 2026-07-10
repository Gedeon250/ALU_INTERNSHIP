import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../models/opportunity.dart';
import 'skill_chip.dart';

/// The core reusable card shown in Discover, Home > Recommended, and
/// Saved Opportunities. Matches the reference: logo thumbnail, category
/// pill, skill chips, verified badge, red "Apply Now" CTA.
class OpportunityCard extends StatelessWidget {
  final Opportunity opportunity;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback? onSaveToggle;
  final VoidCallback? onApply;
  final bool compact;

  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.onTap,
    this.isSaved = false,
    this.onSaveToggle,
    this.onApply,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : AppColors.navy).withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: opportunity.startupLogoUrl != null
                      ? CachedNetworkImage(
                          imageUrl: opportunity.startupLogoUrl!,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          placeholder: (c, u) => Container(width: 44, height: 44, color: AppColors.chipBackground),
                          errorWidget: (c, u, e) => _fallbackLogo(),
                        )
                      : _fallbackLogo(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(opportunity.title, style: AppTextStyles.heading3(), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(
                        '${opportunity.startupName} • ${opportunity.location}',
                        style: AppTextStyles.bodySmall(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.redLightBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(opportunity.category, style: AppTextStyles.caption(color: AppColors.red)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: opportunity.skillsNeeded.take(3).map((s) => SkillChip(label: s)).toList(),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  opportunity.startupVerified ? Icons.verified : Icons.schedule,
                  size: 16,
                  color: opportunity.startupVerified ? AppColors.verifiedGreen : AppColors.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  opportunity.startupVerified ? 'Verified' : 'Pending',
                  style: AppTextStyles.bodySmall(
                    color: opportunity.startupVerified ? AppColors.verifiedGreen : AppColors.textMuted,
                    weight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (onSaveToggle != null)
                  IconButton(
                    onPressed: onSaveToggle,
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: isSaved ? AppColors.red : AppColors.textMuted,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                if (!compact)
                  ElevatedButton(
                    onPressed: onApply ?? onTap,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      textStyle: AppTextStyles.button().copyWith(fontSize: 13),
                    ),
                    child: const Text('Apply Now'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackLogo() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(10)),
      child: Center(
        child: Text(
          opportunity.startupName.isNotEmpty ? opportunity.startupName[0].toUpperCase() : '?',
          style: AppTextStyles.heading3(color: Colors.white),
        ),
      ),
    );
  }
}
