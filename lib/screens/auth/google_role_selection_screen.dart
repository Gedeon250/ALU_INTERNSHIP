import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../main_shell.dart';
import '../startup/edit_startup_profile_screen.dart';

class GoogleRoleSelectionScreen extends StatefulWidget {
  const GoogleRoleSelectionScreen({super.key});

  @override
  State<GoogleRoleSelectionScreen> createState() => _GoogleRoleSelectionScreenState();
}

class _GoogleRoleSelectionScreenState extends State<GoogleRoleSelectionScreen> {
  bool _submitting = false;

  Future<void> _choose(UserRole role) async {
    setState(() => _submitting = true);
    final auth = context.read<AppAuthProvider>();
    final success = await auth.completeGoogleSignUp(role);
    if (!mounted) return;
    if (!success) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.errorMessage ?? 'Something went wrong')));
      return;
    }
    final destination = role == UserRole.startup ? const EditStartupProfileScreen(firstRun: true) : const MainShell();
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => destination), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _submitting
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Text('Welcome! One last step', style: AppTextStyles.heading1()),
                    const SizedBox(height: 8),
                    Text('Tell us who you are so we can tailor your experience.', style: AppTextStyles.body(color: AppColors.textSecondary)),
                    const SizedBox(height: 32),
                    _RoleCard(
                      icon: Icons.school,
                      title: 'I\'m a Student',
                      subtitle: 'Discover internships, build your profile, and apply with your CV.',
                      onTap: () => _choose(UserRole.student),
                    ),
                    const SizedBox(height: 16),
                    _RoleCard(
                      icon: Icons.rocket_launch,
                      title: 'I\'m a Startup',
                      subtitle: 'Post opportunities and discover talented ALU students.',
                      onTap: () => _choose(UserRole.startup),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.heading3()),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.bodySmall()),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
