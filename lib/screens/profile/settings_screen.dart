import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../auth/login_screen.dart';
import '../notifications/notifications_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionLabel('PREFERENCES'),
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: themeProvider.isDarkMode,
              activeColor: AppColors.red,
              onChanged: themeProvider.toggleDarkMode,
            ),
          ),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          ),
          const SizedBox(height: 20),
          _SectionLabel('ACCOUNT'),
          _SettingsTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: () async {
              final email = context.read<AppAuthProvider>().profile?.email;
              if (email == null) return;
              final messenger = ScaffoldMessenger.of(context);
              try {
                await context.read<AppAuthProvider>().resetPassword(email);
                messenger.showSnackBar(SnackBar(content: Text('Password reset link sent to $email')));
              } catch (e) {
                messenger.showSnackBar(const SnackBar(content: Text('Could not send reset email. Try again later.')));
              }
            },
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => _showInfoDialog(
              context,
              'Privacy Policy',
              'ALU Internships stores your profile, application, and posting data in Firebase to run the '
                  'matching and application features you see in the app. Your CV link and portfolio link are '
                  'only shared with startups you actually apply to. This is a student project — no data is sold '
                  'or shared with third parties.',
            ),
          ),
          _SettingsTile(
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () => _showInfoDialog(
              context,
              'Help & Support',
              'Having trouble with the app? Reach out to the ALU Internships team at support@alustudent.com '
                  'and describe what you were trying to do — screenshots help a lot.',
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel('ABOUT'),
          _SettingsTile(icon: Icons.info_outline, title: 'App Version', trailing: Text('1.0.0', style: AppTextStyles.bodySmall())),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await context.read<AppAuthProvider>().signOut();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
                }
              },
              icon: const Icon(Icons.logout, color: AppColors.danger),
              label: const Text('Log Out', style: TextStyle(color: AppColors.danger)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger)),
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close'))],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(label, style: AppTextStyles.caption()),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _SettingsTile({required this.icon, required this.title, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.navy),
        title: Text(title, style: AppTextStyles.body(weight: FontWeight.w600)),
        trailing: trailing ?? (onTap != null ? const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted) : null),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
