import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/opportunity.dart';
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/skill_chip.dart';
import '../applications/apply_form_screen.dart';

class OpportunityDetailScreen extends StatelessWidget {
  final String opportunityId;
  const OpportunityDetailScreen({super.key, required this.opportunityId});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    final auth = context.watch<AppAuthProvider>();
    final oppProvider = context.watch<OpportunityProvider>();

    return Scaffold(
      body: StreamBuilder<Opportunity?>(
        stream: service.watchOpportunity(opportunityId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load this opportunity: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final o = snapshot.data;
          if (o == null) {
            return const Center(child: Text('This opportunity is no longer available.'));
          }
          final isSaved = oppProvider.savedIds.contains(o.id);
          final isStudent = auth.profile?.role == UserRole.student;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 180,
                pinned: true,
                backgroundColor: AppColors.navy,
                flexibleSpace: FlexibleSpaceBar(
                  background: o.startupLogoUrl != null
                      ? CachedNetworkImage(imageUrl: o.startupLogoUrl!, fit: BoxFit.cover, color: Colors.black26, colorBlendMode: BlendMode.darken)
                      : Container(color: AppColors.navy),
                ),
                actions: [
                  if (isStudent)
                    IconButton(
                      icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: Colors.white),
                      onPressed: () => oppProvider.toggleSaved(auth.profile!.uid, o.id),
                    ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(o.startupName, style: AppTextStyles.heading3()),
                          if (o.startupVerified) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.verified, size: 16, color: AppColors.verifiedGreen),
                          ],
                        ],
                      ),
                      Text(o.location, style: AppTextStyles.bodySmall()),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: AppColors.redLightBg, borderRadius: BorderRadius.circular(20)),
                        child: Text(o.category, style: AppTextStyles.caption(color: AppColors.red)),
                      ),
                      const SizedBox(height: 10),
                      Text(o.title, style: AppTextStyles.heading1()),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _MetaItem(icon: Icons.calendar_today, label: o.duration),
                          _MetaItem(icon: Icons.attach_money, label: o.isPaid ? 'Paid Stipend' : 'Unpaid'),
                          _MetaItem(icon: Icons.people, label: '${o.slotsAvailable} Slots Available'),
                          _MetaItem(icon: Icons.location_on, label: workModeLabel(o.workMode)),
                        ],
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: !isStudent
                              ? null
                              : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ApplyFormScreen(opportunity: o))),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.navy),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [Text('Submit Interest'), SizedBox(width: 8), Icon(Icons.arrow_forward, size: 18)],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text('ROLE OVERVIEW', style: AppTextStyles.caption()),
                      const SizedBox(height: 10),
                      Text(o.description, style: AppTextStyles.body().copyWith(height: 1.6)),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(18)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                                const SizedBox(width: 8),
                                Text('Startup Mission', style: AppTextStyles.heading3(color: Colors.white)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'We believe in building solutions that create real impact for communities across Africa.',
                              style: AppTextStyles.body(color: Colors.white70).copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('REQUIRED SKILLS', style: AppTextStyles.caption()),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: o.skillsNeeded.map((s) => SkillChip(label: s)).toList()),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
      ],
    );
  }
}
