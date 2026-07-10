import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/application.dart';
import '../../providers/application_provider.dart';

/// Where a startup actually reviews a single applicant — the CV link,
/// portfolio link, and cover note gathered at apply time, plus the
/// controls to move them through Under Review -> Interviewing ->
/// Accepted/Rejected. Nothing in the app called
/// ApplicationProvider.updateStatus before this screen existed, so the
/// whole status timeline on the student side was decorative.
class ApplicantDetailScreen extends StatefulWidget {
  final JobApplication application;
  const ApplicantDetailScreen({super.key, required this.application});

  @override
  State<ApplicantDetailScreen> createState() => _ApplicantDetailScreenState();
}

class _ApplicantDetailScreenState extends State<ApplicantDetailScreen> {
  late ApplicationStatus _status;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _status = widget.application.status;
  }

  Future<void> _openLink(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open that link.')));
    }
  }

  Future<void> _setStatus(ApplicationStatus status) async {
    setState(() => _updating = true);
    try {
      await context.read<ApplicationProvider>().updateStatus(widget.application.id, status);
      if (mounted) setState(() => _status = status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to ${applicationStatusLabel(status)}')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update status. Try again.')));
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.application;

    return Scaffold(
      appBar: AppBar(title: const Text('Applicant')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.chipBackground,
                backgroundImage: a.studentPhotoUrl != null ? CachedNetworkImageProvider(a.studentPhotoUrl!) : null,
                child: a.studentPhotoUrl == null ? const Icon(Icons.person, color: AppColors.navy) : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.studentName, style: AppTextStyles.heading3()),
                    Text('Applied for ${a.opportunityTitle}', style: AppTextStyles.bodySmall()),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('STATUS', style: AppTextStyles.caption()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusButton(label: 'Under Review', status: ApplicationStatus.underReview, current: _status, disabled: _updating, onTap: _setStatus),
              _StatusButton(label: 'Interviewing', status: ApplicationStatus.interviewing, current: _status, disabled: _updating, onTap: _setStatus),
              _StatusButton(label: 'Accept', status: ApplicationStatus.accepted, current: _status, disabled: _updating, onTap: _setStatus, color: AppColors.success),
              _StatusButton(label: 'Reject', status: ApplicationStatus.rejected, current: _status, disabled: _updating, onTap: _setStatus, color: AppColors.danger),
            ],
          ),
          const SizedBox(height: 24),
          Text('APPLICATION MATERIALS', style: AppTextStyles.caption()),
          const SizedBox(height: 10),
          _LinkTile(
            icon: Icons.description,
            title: 'CV / Resume',
            subtitle: a.studentCvUrl ?? 'No CV link on file',
            onTap: a.studentCvUrl != null ? () => _openLink(a.studentCvUrl) : null,
          ),
          const SizedBox(height: 10),
          _LinkTile(
            icon: Icons.link,
            title: 'Portfolio',
            subtitle: a.studentPortfolioUrl ?? 'No portfolio link',
            onTap: a.studentPortfolioUrl != null ? () => _openLink(a.studentPortfolioUrl) : null,
          ),
          const SizedBox(height: 24),
          Text('COVER NOTE', style: AppTextStyles.caption()),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14)),
            child: Text(
              a.coverNote.isNotEmpty ? a.coverNote : 'No cover note included.',
              style: AppTextStyles.body(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final ApplicationStatus status;
  final ApplicationStatus current;
  final bool disabled;
  final Color? color;
  final ValueChanged<ApplicationStatus> onTap;

  const _StatusButton({
    required this.label,
    required this.status,
    required this.current,
    required this.disabled,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = current == status;
    final activeColor = color ?? AppColors.navy;
    return ChoiceChip(
      label: Text(label),
      selected: isActive,
      onSelected: disabled || isActive ? null : (_) => onTap(status),
      selectedColor: activeColor,
      labelStyle: AppTextStyles.bodySmall(color: isActive ? Colors.white : null, weight: FontWeight.w600),
      showCheckmark: false,
    );
  }
}

class _LinkTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  const _LinkTile({required this.icon, required this.title, required this.subtitle, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.navy),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.body(weight: FontWeight.w600)),
                  Text(subtitle, style: AppTextStyles.bodySmall(), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (onTap != null) const Icon(Icons.open_in_new, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
