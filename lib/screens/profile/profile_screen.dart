import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/startup.dart';
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/skill_chip.dart';
import '../startup/edit_startup_profile_screen.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppAuthProvider>().profile;
    if (profile == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: AppTextStyles.heading2()),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.chipBackground,
                  backgroundImage: profile.photoUrl != null ? CachedNetworkImageProvider(profile.photoUrl!) : null,
                  child: profile.photoUrl == null
                      ? Text(profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?', style: AppTextStyles.heading1())
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
                    child: const Icon(Icons.edit, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(child: Text(profile.name, style: AppTextStyles.heading2())),
          Center(child: Text(profile.email, style: AppTextStyles.bodySmall())),
          if (profile.major != null) Center(child: Text(profile.major!, style: AppTextStyles.bodySmall(color: AppColors.navy, weight: FontWeight.w600))),
          if (profile.role != UserRole.admin) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Theme.of(context).cardTheme.color, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profile strength', style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: profile.completeness,
                            minHeight: 6,
                            backgroundColor: AppColors.chipBackground,
                            valueColor: const AlwaysStoppedAnimation(AppColors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${(profile.completeness * 100).round()}%', style: AppTextStyles.heading3(color: AppColors.red)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => profile.role == UserRole.startup ? const EditStartupProfileScreen() : const EditProfileScreen(),
              )),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.navy),
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Edit Profile'),
            ),
          ],
          const SizedBox(height: 24),
          if (profile.role == UserRole.student) ...[
            Text('ABOUT', style: AppTextStyles.caption()),
            const SizedBox(height: 8),
            Text(profile.bio?.isNotEmpty == true ? profile.bio! : 'Add a short bio so startups know who you are.',
                style: AppTextStyles.body(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Text('SKILLS', style: AppTextStyles.caption()),
            const SizedBox(height: 10),
            profile.skills.isEmpty
                ? Text('No skills added yet.', style: AppTextStyles.bodySmall())
                : Wrap(spacing: 8, runSpacing: 8, children: profile.skills.map((s) => SkillChip(label: s)).toList()),
            const SizedBox(height: 20),
            Text('APPLICATION MATERIALS', style: AppTextStyles.caption()),
            const SizedBox(height: 10),
            _MaterialTile(
              icon: Icons.description,
              title: 'CV / Resume',
              subtitle: profile.cvUrl != null ? 'Link added — visible to startups you apply to' : 'Not added yet',
              done: profile.cvUrl != null,
            ),
            const SizedBox(height: 10),
            _MaterialTile(
              icon: Icons.link,
              title: 'Portfolio link',
              subtitle: profile.portfolioUrl ?? 'Not added yet',
              done: profile.portfolioUrl != null && profile.portfolioUrl!.isNotEmpty,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MaterialTile(
                    icon: Icons.code,
                    title: 'GitHub',
                    subtitle: profile.githubUrl ?? 'Not linked',
                    done: profile.githubUrl != null,
                    compact: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MaterialTile(
                    icon: Icons.business_center,
                    title: 'LinkedIn',
                    subtitle: profile.linkedinUrl ?? 'Not linked',
                    done: profile.linkedinUrl != null,
                    compact: true,
                  ),
                ),
              ],
            ),
          ],
          if (profile.role == UserRole.startup) _StartupProfileSection(startupId: profile.startupId ?? profile.uid),
        ],
      ),
    );
  }
}

class _StartupProfileSection extends StatelessWidget {
  final String startupId;
  const _StartupProfileSection({required this.startupId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Startup?>(
      stream: FirestoreService().watchStartup(startupId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(padding: const EdgeInsets.only(top: 20), child: Text('Could not load startup profile: ${snapshot.error}'));
        }
        final startup = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(padding: EdgeInsets.only(top: 20), child: Center(child: CircularProgressIndicator()));
        }
        final (label, color) = switch (startup?.status) {
          VerificationStatus.verified => ('Verified startup', AppColors.success),
          VerificationStatus.rejected => ('Verification rejected', AppColors.danger),
          _ => ('Verification pending', AppColors.warning),
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Icon(startup?.isVerified == true ? Icons.verified : Icons.schedule, size: 18, color: color),
                  const SizedBox(width: 8),
                  Text(label, style: AppTextStyles.bodySmall(weight: FontWeight.w600, color: color)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('SECTOR', style: AppTextStyles.caption()),
            const SizedBox(height: 8),
            Text(startup?.sector.isNotEmpty == true ? startup!.sector : 'Not set yet', style: AppTextStyles.body(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Text('LOCATION', style: AppTextStyles.caption()),
            const SizedBox(height: 8),
            Text(startup?.location.isNotEmpty == true ? startup!.location : 'Not set yet', style: AppTextStyles.body(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Text('ABOUT', style: AppTextStyles.caption()),
            const SizedBox(height: 8),
            Text(
              startup?.description.isNotEmpty == true ? startup!.description : 'Add a description so students know what you do.',
              style: AppTextStyles.body(color: AppColors.textSecondary),
            ),
          ],
        );
      },
    );
  }
}

class _MaterialTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;
  final bool compact;
  const _MaterialTile({required this.icon, required this.title, required this.subtitle, required this.done, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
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
                Text(title, style: AppTextStyles.body(weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(subtitle, style: AppTextStyles.bodySmall(), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (!compact) Icon(done ? Icons.check_circle : Icons.cancel, size: 18, color: done ? AppColors.verifiedGreen : AppColors.textMuted),
        ],
      ),
    );
  }
}
