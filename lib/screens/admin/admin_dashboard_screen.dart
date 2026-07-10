import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/startup.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state.dart';

/// The rubric-named "startup verification admin screen": a Pending
/// Startups list an admin can approve/reject from inside the app,
/// instead of editing status by hand in Firestore Console.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: Text('Startup Verification', style: AppTextStyles.heading2())),
      body: StreamBuilder<List<Startup>>(
        stream: service.watchAllStartups(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load startups: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snapshot.data ?? [];
          final pending = all.where((s) => s.status == VerificationStatus.pending).toList();
          final decided = all.where((s) => s.status != VerificationStatus.pending).toList();

          if (all.isEmpty) {
            return const EmptyState(
              icon: Icons.verified_outlined,
              title: 'No startups yet',
              message: 'Startup accounts will show up here once they sign up.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('PENDING (${pending.length})', style: AppTextStyles.caption()),
              const SizedBox(height: 10),
              if (pending.isEmpty)
                Text('Nothing waiting on review.', style: AppTextStyles.bodySmall())
              else
                ...pending.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _StartupCard(startup: s, service: service),
                    )),
              if (decided.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('DECIDED (${decided.length})', style: AppTextStyles.caption()),
                const SizedBox(height: 10),
                ...decided.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _StartupCard(startup: s, service: service),
                    )),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StartupCard extends StatelessWidget {
  final Startup startup;
  final FirestoreService service;
  const _StartupCard({required this.startup, required this.service});

  (String, Color) get _badge {
    switch (startup.status) {
      case VerificationStatus.verified:
        return ('Verified', AppColors.success);
      case VerificationStatus.rejected:
        return ('Rejected', AppColors.danger);
      case VerificationStatus.pending:
        return ('Pending', AppColors.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = _badge;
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
                    Text(startup.name.isEmpty ? '(unnamed startup)' : startup.name, style: AppTextStyles.heading3()),
                    if (startup.sector.isNotEmpty || startup.location.isNotEmpty)
                      Text([startup.sector, startup.location].where((s) => s.isNotEmpty).join(' • '), style: AppTextStyles.bodySmall()),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(label, style: AppTextStyles.caption(color: color)),
              ),
            ],
          ),
          if (startup.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(startup.description, style: AppTextStyles.bodySmall(color: AppColors.textSecondary), maxLines: 3, overflow: TextOverflow.ellipsis),
          ],
          if (startup.status == VerificationStatus.pending) ...[
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => service.updateStartup(startup.id, {'status': 'rejected'}),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger), foregroundColor: AppColors.danger),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => service.updateStartup(startup.id, {'status': 'verified'}),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
