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
import 'applicant_detail_screen.dart';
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
          if (snapshot.hasError) {
            return Center(child: Text('Could not load your postings: ${snapshot.error}'));
          }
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

  Future<void> _toggleActive(BuildContext context) async {
    await FirestoreService().updateOpportunity(opportunity.id, {'isActive': !opportunity.isActive});
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete this posting?'),
        content: Text('"${opportunity.title}" and its visibility to students will be permanently removed. Applications already submitted stay intact.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirestoreService().deleteOpportunity(opportunity.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filtered from the startup-wide applications stream (already active
    // via MainShell's listenForStartup) instead of opening a fresh
    // per-card Firestore query — a query filtered by opportunityId alone
    // can't satisfy firestore.rules' studentUid/startupId check, since
    // Firestore can't prove the rule holds for a filter it doesn't
    // reference, so that query was rejected outright with permission-denied.
    final applicants = context.watch<ApplicationProvider>().applications.where((a) => a.opportunityId == opportunity.id).toList();
    final statusColor = opportunity.isActive ? AppColors.success : AppColors.textMuted;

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
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(opportunity.isActive ? 'Active' : 'Closed', style: AppTextStyles.caption(color: statusColor)),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textMuted),
                onSelected: (value) {
                  if (value == 'toggle') _toggleActive(context);
                  if (value == 'delete') _confirmDelete(context);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'toggle', child: Text(opportunity.isActive ? 'Close posting' : 'Reopen posting')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete posting', style: TextStyle(color: AppColors.danger))),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          if (applicants.isEmpty)
            Text('No applicants yet', style: AppTextStyles.bodySmall())
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${applicants.length} applicant${applicants.length == 1 ? '' : 's'}', style: AppTextStyles.bodySmall(weight: FontWeight.w600)),
                const SizedBox(height: 10),
                ...applicants.take(3).map((a) => _ApplicantRow(application: a)),
                if (applicants.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: TextButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => _AllApplicantsScreen(opportunityTitle: opportunity.title, applicants: applicants),
                      )),
                      child: Text('View all ${applicants.length} applicants'),
                    ),
                  ),
              ],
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
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ApplicantDetailScreen(application: application))),
      child: Padding(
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
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _AllApplicantsScreen extends StatelessWidget {
  final String opportunityTitle;
  final List<JobApplication> applicants;
  const _AllApplicantsScreen({required this.opportunityTitle, required this.applicants});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Applicants — $opportunityTitle')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: applicants.length,
        separatorBuilder: (_, __) => const Divider(height: 20),
        itemBuilder: (context, i) => _ApplicantRow(application: applicants[i]),
      ),
    );
  }
}
