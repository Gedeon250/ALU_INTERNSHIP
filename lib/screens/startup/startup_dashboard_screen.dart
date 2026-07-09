import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/application.dart';
import '../../models/opportunity.dart';
import '../../providers/application_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';
import 'post_opportunity_screen.dart';

class StartupDashboardScreen extends StatelessWidget {
  const StartupDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppAuthProvider>().profile;
    final service = FirestoreService();
    final startupId = profile?.startupId ?? profile?.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: Text('Your Postings', style: AppTextStyles.heading2())),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PostOpportunityScreen())),
        backgroundColor: AppColors.red,
        icon: const Icon(Icons.add),
        label: const Text('Post Role'),
      ),
      body: StreamBuilder<List<Opportunity>>(
        stream: service.watchOpportunitiesForStartup(startupId),
        builder: (context, snapshot) {
          final opportunities = snapshot.data ?? [];
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (opportunities.isEmpty) {
            return const EmptyState(
              icon: Icons.post_add,
              title: 'No opportunities posted yet',
              message: 'Tap "Post Role" to publish your first internship or opportunity for ALU students.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            itemCount: opportunities.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, i) => _PostingCard(opportunity: opportunities[i]),
          );
        },
      ),
    );
  }
}

class _PostingCard extends StatelessWidget {
  final Opportunity opportunity;
  const _PostingCard({required this.opportunity});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.read<ApplicationProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(opportunity.title, style: AppTextStyles.heading3()),
                    Text('${opportunity.category} • ${opportunity.location}', style: AppTextStyles.bodySmall()),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AppColors.redLightBg, borderRadius: BorderRadius.circular(20)),
                child: Text(opportunity.isActive ? 'Active' : 'Closed', style: AppTextStyles.caption(color: AppColors.red)),
              ),
            ],
          ),
          const Divider(height: 24),
          StreamBuilder<List<JobApplication>>(
            stream: appProvider.applicantsFor(opportunity.id),
            builder: (context, snapshot) {
              final applicants = snapshot.data ?? [];
              if (applicants.isEmpty) {
                return Text('No applicants yet', style: AppTextStyles.bodySmall());
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${applicants.length} applicant${applicants.length == 1 ? '' : 's'}', style: AppTextStyles.bodySmall(weight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  ...applicants.take(3).map((a) => _ApplicantRow(application: a)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ApplicantRow extends StatelessWidget {
  final JobApplication application;
  const _ApplicantRow({required this.application});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.chipBackground,
            backgroundImage: application.studentPhotoUrl != null ? CachedNetworkImageProvider(application.studentPhotoUrl!) : null,
            child: application.studentPhotoUrl == null ? const Icon(Icons.person, size: 16, color: AppColors.navy) : null,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(application.studentName, style: AppTextStyles.body(weight: FontWeight.w600))),
          Text(applicationStatusLabel(application.status), style: AppTextStyles.bodySmall(color: AppColors.navy, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}
