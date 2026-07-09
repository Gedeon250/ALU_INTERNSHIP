import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../core/theme/app_colors.dart';

/// Skeleton loader shown while Firestore opportunity data streams in,
/// instead of a plain spinner — makes loading feel intentional rather
/// than like the app is stuck.
class ShimmerOpportunityCard extends StatelessWidget {
  const ShimmerOpportunityCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boneColor = isDark ? AppColors.darkBorder : AppColors.chipBackground;
    return Shimmer.fromColors(
      baseColor: boneColor,
      highlightColor: isDark ? AppColors.darkSurface : Colors.white,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        height: 180,
        decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: boneColor, borderRadius: BorderRadius.circular(10))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 14, width: 140, color: boneColor),
                      const SizedBox(height: 8),
                      Container(height: 10, width: 100, color: boneColor),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(height: 10, width: double.infinity, color: boneColor),
            const SizedBox(height: 20),
            Container(height: 36, width: double.infinity, color: boneColor),
          ],
        ),
      ),
    );
  }
}
