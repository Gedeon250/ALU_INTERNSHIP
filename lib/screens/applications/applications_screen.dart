import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/application.dart';
import '../../models/user_profile.dart';
import '../../providers/application_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../startup/applicant_detail_screen.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<ApplicationProvider>();
    final role = context.watch<AppAuthProvider>().profile?.role;
    final isStartup = role == UserRole.startup;

    return Scaffold(
      appBar: AppBar(title: Text(isStartup ? 'Applicants' : 'Applications', style: AppTextStyles.heading2())),
      body: role == UserRole.admin
          ? const EmptyState(
              icon: Icons.description_outlined,
              title: 'Nothing to track here',
              message: 'Admin accounts don\'t receive or post applications.',
            )
          : appProvider.errorMessage != null
          ? EmptyState(icon: Icons.error_outline, title: 'Could not load applications', message: appProvider.errorMessage!)
          : appProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : appProvider.applications.isEmpty
              ? EmptyState(
                  icon: Icons.description_outlined,
                  title: isStartup ? 'No applicants yet' : 'No applications yet',
                  message: isStartup
                      ? 'Applicants to any of your postings will show up here.'
                      : 'Explore Discover to find your first opportunity.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: appProvider.applications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => isStartup
                      ? _ApplicantCard(application: appProvider.applications[i])
                      : _ApplicationCard(application: appProvider.applications[i]),
                ),
    );
  }
}

class _ApplicantCard extends StatelessWidget {
  final JobApplication application;
  const _ApplicantCard({required this.application});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ApplicantDetailScreen(application: application))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(application.studentName, style: AppTextStyles.heading3()),
                  Text(application.opportunityTitle, style: AppTextStyles.bodySmall()),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)),
              child: Text(
                applicationStatusLabel(application.status),
                style: AppTextStyles.bodySmall(color: AppColors.navy, weight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final JobApplication application;
  const _ApplicationCard({required this.application});

  Color get _statusColor {
    switch (application.status) {
      case ApplicationStatus.accepted:
        return AppColors.success;
      case ApplicationStatus.rejected:
        return AppColors.danger;
      case ApplicationStatus.interviewing:
        return AppColors.warning;
      default:
        return AppColors.navy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(application.opportunityTitle, style: AppTextStyles.heading3()),
                    Text(application.startupName, style: AppTextStyles.bodySmall()),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: _statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  applicationStatusLabel(application.status),
                  style: AppTextStyles.bodySmall(color: _statusColor, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatusTimeline(status: application.status),
        ],
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final ApplicationStatus status;
  const _StatusTimeline({required this.status});

  static const _order = [
    ApplicationStatus.applied,
    ApplicationStatus.underReview,
    ApplicationStatus.interviewing,
    ApplicationStatus.accepted,
  ];

  @override
  Widget build(BuildContext context) {
    if (status == ApplicationStatus.rejected) {
      return Row(
        children: const [
          Icon(Icons.close_rounded, size: 16, color: AppColors.danger),
          SizedBox(width: 6),
          Text('Not selected this time', style: TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      );
    }
    final currentIndex = _order.indexOf(status);
    return Row(
      children: List.generate(_order.length, (i) {
        final reached = i <= currentIndex;
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: i == _order.length - 1 ? 0 : 4),
            decoration: BoxDecoration(
              color: reached ? AppColors.red : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}
