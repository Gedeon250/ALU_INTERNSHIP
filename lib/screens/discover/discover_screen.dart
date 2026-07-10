import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/opportunity_card.dart';
import '../../widgets/shimmer_card.dart';
import 'opportunity_detail_screen.dart';
import 'startups_showcase_screen.dart';

const _categories = ['All Roles', 'Software', 'Marketing', 'Design', 'Research', 'Business'];

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final oppProvider = context.watch<OpportunityProvider>();
    final auth = context.watch<AppAuthProvider>();
    final opportunities = oppProvider.opportunities;

    return Scaffold(
      appBar: AppBar(
        title: Text('Discover', style: AppTextStyles.heading2()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _searchController,
            onChanged: oppProvider.setSearchQuery,
            decoration: const InputDecoration(
              hintText: 'Search roles, startups, or skills...',
              prefixIcon: Icon(Icons.search, color: AppColors.navy),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final cat = _categories[i];
                final selected = oppProvider.selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => oppProvider.setCategory(cat),
                  selectedColor: AppColors.red,
                  backgroundColor: AppColors.chipBackground,
                  labelStyle: AppTextStyles.bodySmall(
                    color: selected ? Colors.white : AppColors.navy,
                    weight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
                  showCheckmark: false,
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Featured Opportunities', style: AppTextStyles.heading2()),
              Text('${opportunities.length} found', style: AppTextStyles.bodySmall()),
            ],
          ),
          const SizedBox(height: 14),
          if (oppProvider.errorMessage != null)
            EmptyState(
              icon: Icons.error_outline,
              title: 'Could not load opportunities',
              message: oppProvider.errorMessage!,
            )
          else if (oppProvider.isLoading)
            const Column(children: [ShimmerOpportunityCard(), ShimmerOpportunityCard(), ShimmerOpportunityCard()])
          else if (opportunities.isEmpty)
            const EmptyState(
              icon: Icons.search_off,
              title: 'No opportunities found',
              message: 'Try a different search term or category.',
            )
          else
            ...opportunities.map(
              (o) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: OpportunityCard(
                  opportunity: o,
                  isSaved: oppProvider.savedIds.contains(o.id),
                  onSaveToggle: auth.profile == null ? null : () => oppProvider.toggleSaved(auth.profile!.uid, o.id),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OpportunityDetailScreen(opportunityId: o.id))),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.navy, AppColors.navyDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Startup Showcase', style: AppTextStyles.heading2(color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  'Discover how ALU founders are building the future of the continent.',
                  style: AppTextStyles.body(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StartupsShowcaseScreen())),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Text('Explore Founders'), SizedBox(width: 6), Icon(Icons.arrow_forward, size: 16)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
