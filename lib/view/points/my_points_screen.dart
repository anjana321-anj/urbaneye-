import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/civic_badge.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/points/widgets/badge_tile.dart';
import 'package:urban_eye/view/points/widgets/how_to_earn_card.dart';
import 'package:urban_eye/view/points/widgets/points_history_tile.dart';
import 'package:urban_eye/view/points/widgets/points_summary_card.dart';
import 'package:urban_eye/viewmodel/points_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 7 - US-60 Civic points and badges (citizen)
///  1. 10 points per verified report, 5 bonus points when resolved
///  2. badges unlock at 50, 200 and 500 points
///  3. rejected or fake reports earn no points
class MyPointsScreen extends StatefulWidget {
  const MyPointsScreen({super.key});

  @override
  State<MyPointsScreen> createState() => _MyPointsScreenState();
}

class _MyPointsScreenState extends State<MyPointsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final user = context.read<UserViewModel>().currentUser;
    if (user != null) await context.read<PointsViewModel>().load(user.id);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PointsViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("My points and badges")),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PointsSummaryCard(points: vm.points),
            const SectionTitle("Badges"),
            Row(
              children: [
                for (final badge in CivicBadge.all)
                  BadgeTile(badge: badge, unlocked: badge.isUnlocked(vm.points)),
              ],
            ),
            const SizedBox(height: 8),
            const HowToEarnCard(),
            const SectionTitle("Points history"),
            if (vm.loading && vm.history.isEmpty)
              const ListTileShimmer(count: 3, scrollable: false)
            else if (vm.history.isEmpty)
              const EmptyState(
                icon: Icons.emoji_events_outlined,
                title: "No points yet",
                message: "Report a real problem. You get points when it is verified.",
              )
            else
              for (final entry in vm.history) PointsHistoryTile(entry: entry),
          ],
        ),
      ),
    );
  }
}
