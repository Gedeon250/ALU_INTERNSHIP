import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/application.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/empty_state.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Opening the screen is the "read" action — clears the unread badge.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsProvider>().markAllSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationsProvider>();
    final feed = provider.feed;

    return Scaffold(
      appBar: AppBar(title: Text('Notifications', style: AppTextStyles.heading2())),
      body: provider.errorMessage != null
          ? EmptyState(icon: Icons.error_outline, title: 'Could not load notifications', message: provider.errorMessage!)
          : provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : feed.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none,
              title: 'No notifications yet',
              message: 'You\'ll see updates here the moment a startup changes your application status.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: feed.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _NotificationTile(application: feed[i]),
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final JobApplication application;
  const _NotificationTile({required this.application});

  (IconData, Color) get _iconAndColor {
    switch (application.status) {
      case ApplicationStatus.accepted:
        return (Icons.celebration, AppColors.success);
      case ApplicationStatus.rejected:
        return (Icons.cancel_outlined, AppColors.danger);
      case ApplicationStatus.interviewing:
        return (Icons.forum_outlined, AppColors.warning);
      case ApplicationStatus.underReview:
        return (Icons.hourglass_top, AppColors.navy);
      case ApplicationStatus.applied:
        return (Icons.send_outlined, AppColors.navy);
    }
  }

  String get _message {
    switch (application.status) {
      case ApplicationStatus.applied:
        return 'Your application for ${application.opportunityTitle} was submitted.';
      case ApplicationStatus.underReview:
        return '${application.startupName} is reviewing your application for ${application.opportunityTitle}.';
      case ApplicationStatus.interviewing:
        return 'You\'ve moved to interviewing for ${application.opportunityTitle}!';
      case ApplicationStatus.accepted:
        return 'Congratulations! ${application.startupName} accepted your application for ${application.opportunityTitle}.';
      case ApplicationStatus.rejected:
        return '${application.startupName} moved on for the ${application.opportunityTitle} role.';
    }
  }

  String _relativeTime(DateTime? at) {
    if (at == null) return '';
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _iconAndColor;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_message, style: AppTextStyles.body(weight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(_relativeTime(application.updatedAt), style: AppTextStyles.bodySmall()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
