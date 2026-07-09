import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/opportunity.dart';
import '../../providers/application_provider.dart';
import '../../providers/auth_provider.dart';
import '../profile/edit_profile_screen.dart';

/// The apply flow deliberately surfaces the student's CV/portfolio
/// status BEFORE letting them submit — a startup can only evaluate a
/// candidate through what's on their profile, so an incomplete profile
/// is blocked here with a direct link to fix it, rather than allowing
/// a hollow application to go through silently.
class ApplyFormScreen extends StatefulWidget {
  final Opportunity opportunity;
  const ApplyFormScreen({super.key, required this.opportunity});

  @override
  State<ApplyFormScreen> createState() => _ApplyFormScreenState();
}

class _ApplyFormScreenState extends State<ApplyFormScreen> {
  final _coverController = TextEditingController();
  bool _submitting = false;

  Future<void> _submit() async {
    final auth = context.read<AppAuthProvider>();
    final profile = auth.profile;
    if (profile == null) return;

    setState(() => _submitting = true);
    final success = await context.read<ApplicationProvider>().apply(
          opportunity: widget.opportunity,
          student: profile,
          coverNote: _coverController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (success) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Application Submitted 🎉'),
          content: Text('Your application to ${widget.opportunity.startupName} has been sent. You can track its status in the Applications tab.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You already applied to this opportunity.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppAuthProvider>().profile;
    final hasCv = profile?.cvUrl != null;
    final hasPortfolio = profile?.portfolioUrl != null && profile!.portfolioUrl!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Submit Interest')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.opportunity.title, style: AppTextStyles.heading2()),
            Text(widget.opportunity.startupName, style: AppTextStyles.bodySmall()),
            const SizedBox(height: 24),
            Text('YOUR APPLICATION MATERIALS', style: AppTextStyles.caption()),
            const SizedBox(height: 10),
            _MaterialRow(
              icon: Icons.description,
              label: hasCv ? profile!.cvFileName ?? 'CV uploaded' : 'No CV uploaded',
              ok: hasCv,
            ),
            const SizedBox(height: 8),
            _MaterialRow(
              icon: Icons.link,
              label: hasPortfolio ? 'Portfolio link added' : 'No portfolio link',
              ok: hasPortfolio,
            ),
            if (!hasCv) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.redLightBg, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: AppColors.red, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Startups review your CV to decide who to interview. Add one before applying.',
                        style: AppTextStyles.bodySmall(color: AppColors.red),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                child: const Text('Upload CV Now'),
              ),
            ],
            const SizedBox(height: 28),
            Text('COVER NOTE (OPTIONAL)', style: AppTextStyles.caption()),
            const SizedBox(height: 10),
            TextField(
              controller: _coverController,
              maxLines: 5,
              decoration: const InputDecoration(hintText: 'Tell the startup why you\'re a great fit for this role...'),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (!hasCv || _submitting) ? null : _submit,
                child: _submitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Submit Application'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MaterialRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool ok;
  const _MaterialRow({required this.icon, required this.label, required this.ok});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.navy),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: AppTextStyles.body())),
          Icon(ok ? Icons.check_circle : Icons.cancel, size: 18, color: ok ? AppColors.verifiedGreen : AppColors.textMuted),
        ],
      ),
    );
  }
}
