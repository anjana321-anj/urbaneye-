import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/city_map/city_map_screen.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/dashboard/widgets/category_filter_bar.dart';
import 'package:urban_eye/view/dashboard/widgets/feed_filter_sheet.dart';
import 'package:urban_eye/view/common/widgets/filter_icon_button.dart';
import 'package:urban_eye/view/dashboard/widgets/feed_greeting.dart';
import 'package:urban_eye/view/dashboard/widgets/upvote_button.dart';
import 'package:urban_eye/view/notification/widgets/notification_bell.dart';
import 'package:urban_eye/view/report/report_detail_screen.dart';
import 'package:urban_eye/view/report/track_report_screen.dart';
import 'package:urban_eye/viewmodel/feed_view_model.dart';

/// US-14: verified reports with the reporter's name or "Anonymous Citizen";
/// filter by category, ward and status.  US-58: "I face this too" upvote.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedViewModel>().getFeed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FeedViewModel>();
    final feed = vm.feed;

    return Scaffold(
      appBar: AppBar(
        title: const TText("City Feed"),
        actions: [
          IconButton(
            tooltip: "City map",
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CityMapScreen()),
            ),
          ),
          IconButton(
            tooltip: "Track by ID",
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TrackReportScreen()),
            ),
          ),
          FilterIconButton(
            active: vm.hasFilters,
            onPressed: () => showFeedFilterSheet(context),
          ),
          const NotificationBell(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.getFeed,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: FeedGreeting()),
            const SliverToBoxAdapter(child: CategoryFilterBar()),
            if (vm.loading && feed.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: ReportListShimmer(scrollable: false),
                ),
              )
            else if (feed.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.dynamic_feed_outlined,
                  title: "No verified reports yet",
                  message:
                      "Verified problems in the city appear here. Check before reporting to avoid duplicates.",
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList.separated(
                  itemCount: feed.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final report = feed[index];
                    return ReportCard(
                      report: report,
                      trailing: UpvoteButton(report: report),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReportDetailScreen(reportId: report.id),
                        ),
                      ).then((_) => vm.getFeed()),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
