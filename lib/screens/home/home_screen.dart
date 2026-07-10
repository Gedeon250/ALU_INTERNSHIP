import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/application.dart';
import '../../providers/application_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../widgets/opportunity_card.dart';
import '../../widgets/empty_state.dart';
import '../applications/applications_screen.dart';
import '../discover/discover_screen.dart';
import '../discover/opportunity_detail_screen.dart';
import '../notifications/notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final oppProvider = context.watch<OpportunityProvider>();
    // Derived live from the same application stream MainShell already
    // keeps active for students, instead of a one-off fetch in initState
    // — that fetch ran once when HomeScreen first mounted and, if the
    // auth profile hadn't loaded yet at that exact moment, silently gave
    // up and never retried, leaving these stats stuck at 0 forever even
    // after applications existed and got accepted/interviewed.
    final appProvider = context.watch<ApplicationProvider>();
    final applied = appProvider.applications.length;
    final interviewing =
        appProvider.countByStatus(ApplicationStatus.interviewing);
    final offers = appProvider.countByStatus(ApplicationStatus.accepted);
    final profile = auth.profile;
    final recommended = profile != null
        ? oppProvider.recommendedFor(profile.skills)
        : <dynamic>[];
    final saved = oppProvider.savedOpportunities;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.chipBackground,
              backgroundImage: profile?.photoUrl != null
                  ? CachedNetworkImageProvider(profile!.photoUrl!)
                  : null,
              child: profile?.photoUrl == null
                  ? const Icon(Icons.person, size: 18, color: AppColors.navy)
                  : null,
            ),
            const SizedBox(width: 10),
            Text('ALU Internships', style: AppTextStyles.heading3()),
          ],
        ),
        actions: [
          _NotificationBell(),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('Your Progress', style: AppTextStyles.heading2()),
          const SizedBox(height: 4),
          Text('Stay on track with your career goals.',
              style: AppTextStyles.bodySmall()),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _StatCard(
                      icon: Icons.send, value: '$applied', label: 'APPLIED')),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      icon: Icons.forum,
                      value: '$interviewing',
                      label: 'INTERVIEWING')),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: AppColors.red, borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$offers',
                          style: AppTextStyles.heading1(color: Colors.white)),
                      Text('OFFERS RECEIVED',
                          style: AppTextStyles.caption(color: Colors.white70)),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const ApplicationsScreen())),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    side: BorderSide.none,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('VIEW OFFERS'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recommended', style: AppTextStyles.heading2()),
                  Text('Based on your skills',
                      style: AppTextStyles.bodySmall()),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DiscoverScreen())),
                child: const Text('View All',
                    style: TextStyle(
                        color: AppColors.red, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (recommended.isEmpty)
            const EmptyState(
              icon: Icons.auto_awesome,
              title: 'Add skills to your profile',
              message:
                  'We\'ll recommend roles that match your skills once your profile has some listed.',
            )
          else
            SizedBox(
              height: 210,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recommended.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final o = recommended[i];
                  return SizedBox(
                    width: 260,
                    child: OpportunityCard(
                      opportunity: o,
                      compact: true,
                      isSaved: oppProvider.savedIds.contains(o.id),
                      onSaveToggle: profile == null
                          ? null
                          : () => oppProvider.toggleSaved(profile.uid, o.id),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) =>
                              OpportunityDetailScreen(opportunityId: o.id))),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 28),
          Text('Saved Opportunities', style: AppTextStyles.heading2()),
          const SizedBox(height: 14),
          if (saved.isEmpty)
            const EmptyState(
              icon: Icons.bookmark_border,
              title: 'Nothing saved yet',
              message:
                  'Bookmark opportunities from Discover to find them here later.',
            )
          else
            ...saved.map(
              (o) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  tileColor: Theme.of(context).cardTheme.color,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.chipBackground,
                    backgroundImage: o.startupLogoUrl != null
                        ? CachedNetworkImageProvider(o.startupLogoUrl!)
                        : null,
                    child: o.startupLogoUrl == null
                        ? const Icon(Icons.business, color: AppColors.navy)
                        : null,
                  ),
                  title: Text(o.title,
                      style: AppTextStyles.body(weight: FontWeight.w600)),
                  subtitle: Text('${o.startupName} • ${o.location}',
                      style: AppTextStyles.bodySmall()),
                  trailing: IconButton(
                    icon: const Icon(Icons.bookmark, color: AppColors.red),
                    onPressed: () =>
                        oppProvider.toggleSaved(profile!.uid, o.id),
                  ),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          OpportunityDetailScreen(opportunityId: o.id))),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: AppColors.navy, borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Skill Up for Success',
                    style: AppTextStyles.heading3(color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  'Complete your profile to unlock more personalized recommendations.',
                  style: AppTextStyles.body(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: profile?.completeness ?? 0,
                    minHeight: 6,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(AppColors.red),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(((profile?.completeness ?? 0) * 100)).round()}% COMPLETED',
                  style: AppTextStyles.caption(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationsProvider>().unreadCount;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none),
          onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsScreen())),
        ),
        if (unread > 0)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.all(3),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              decoration: const BoxDecoration(
                  color: AppColors.red, shape: BoxShape.circle),
              child: Text(
                unread > 9 ? '9+' : '$unread',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatCard(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.red, size: 20),
          const SizedBox(height: 10),
          Text(value, style: AppTextStyles.heading1()),
          Text(label, style: AppTextStyles.caption()),
        ],
      ),
    );
  }
}
