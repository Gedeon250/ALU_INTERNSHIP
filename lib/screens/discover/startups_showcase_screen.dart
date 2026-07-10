import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/startup.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';

/// Read-only browse of verified startups — what "Explore Founders" on
/// Discover actually opens into. Unverified/rejected startups aren't
/// shown here since this is the public-facing trust signal; a student
/// still meets an unverified startup's postings through Discover itself.
class StartupsShowcaseScreen extends StatelessWidget {
  const StartupsShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: Text('Startup Founders', style: AppTextStyles.heading2())),
      body: StreamBuilder<List<Startup>>(
        stream: service.watchAllStartups(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load startups: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final verified = (snapshot.data ?? []).where((s) => s.isVerified).toList();
          if (verified.isEmpty) {
            return const EmptyState(
              icon: Icons.rocket_launch_outlined,
              title: 'No verified founders yet',
              message: 'Once startups are verified, they\'ll show up here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: verified.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, i) => _StartupCard(startup: verified[i]),
          );
        },
      ),
    );
  }
}

class _StartupCard extends StatelessWidget {
  final Startup startup;
  const _StartupCard({required this.startup});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.chipBackground,
            backgroundImage: startup.logoUrl != null ? CachedNetworkImageProvider(startup.logoUrl!) : null,
            child: startup.logoUrl == null ? const Icon(Icons.business, color: AppColors.navy) : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(startup.name, style: AppTextStyles.heading3())),
                    const Icon(Icons.verified, size: 16, color: AppColors.verifiedGreen),
                  ],
                ),
                if (startup.sector.isNotEmpty || startup.location.isNotEmpty)
                  Text(
                    [startup.sector, startup.location].where((s) => s.isNotEmpty).join(' • '),
                    style: AppTextStyles.bodySmall(),
                  ),
                if (startup.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(startup.description, style: AppTextStyles.body(color: AppColors.textSecondary), maxLines: 3, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
