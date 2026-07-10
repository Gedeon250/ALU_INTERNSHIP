import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../models/user_profile.dart';
import '../providers/application_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/notifications_provider.dart';
import '../providers/opportunity_provider.dart';
import '../widgets/app_bottom_nav.dart';
import 'admin/admin_dashboard_screen.dart';
import 'applications/applications_screen.dart';
import 'discover/discover_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'startup/startup_dashboard_screen.dart';

/// Hosts the four bottom-nav tabs. For startup accounts, the Home tab
/// becomes the Startup Dashboard; for admin accounts, it becomes the
/// startup verification queue. Applications/notifications listeners
/// are started here (not lazily per-tab) so the unread badge and the
/// live status-change toast work app-wide, not just while the
/// Applications tab happens to be open.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _listenersStarted = false;

  void _maybeStartListeners(UserProfile? profile) {
    if (_listenersStarted || profile == null) return;
    _listenersStarted = true;

    context.read<OpportunityProvider>().listen(studentUid: profile.uid);

    if (profile.role == UserRole.student) {
      context.read<ApplicationProvider>().listenForStudent(profile.uid);
      final notifications = context.read<NotificationsProvider>();
      notifications.listenForStudent(profile.uid);
      notifications.statusChanges.listen(_showStatusChangeToast);
    } else if (profile.role == UserRole.startup) {
      context.read<ApplicationProvider>().listenForStartup(profile.startupId ?? profile.uid);
    }
  }

  void _showStatusChangeToast(JobApplication application) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${application.opportunityTitle}: now ${applicationStatusLabel(application.status)}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    _maybeStartListeners(auth.profile);
    final role = auth.profile?.role;
    final isStartup = role == UserRole.startup;
    final isAdmin = role == UserRole.admin;

    final screens = [
      if (isAdmin)
        const AdminDashboardScreen()
      else if (isStartup)
        const StartupDashboardScreen()
      else
        const HomeScreen(),
      const DiscoverScreen(),
      const ApplicationsScreen(),
      const ProfileScreen(),
    ];

    final (homeLabel, homeIcon, homeIconActive) = switch (role) {
      UserRole.admin => ('Admin', Icons.verified_user_outlined, Icons.verified_user),
      UserRole.startup => ('Postings', Icons.work_outline, Icons.work),
      _ => ('Home', Icons.home_outlined, Icons.home),
    };

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        homeLabel: homeLabel,
        homeIcon: homeIcon,
        homeIconActive: homeIconActive,
      ),
    );
  }
}
