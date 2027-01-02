import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/my_reports/widgets/my_report_card.dart';
import 'package:urban_eye/view/my_reports/widgets/my_reports_summary.dart';
import 'package:urban_eye/view/notification/widgets/notification_bell.dart';
import 'package:urban_eye/view/offline/widgets/pending_uploads_banner.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-11.2: tracking ID shown in "My Reports".
/// Also lists reports merged into another issue (US-55).
/// Sprint 6 - US-10: reports saved offline are shown as "Pending upload".
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final user = context.read<UserViewModel>().currentUser;
    if (user != null) {
      await context.read<ReportViewModel>().getMyReports(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final reports = vm.myReports;

    Widget body;
    if (vm.loading && reports.isEmpty) {
      body = const ReportListShimmer();
    } else if (reports.isEmpty) {
      body = ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          PendingUploadsBanner(), // US-10
          SizedBox(height: 60),
          EmptyState(
            icon: Icons.assignment_outlined,
            title: "You have not reported anything yet",
            message: "Tap the camera button to report a problem.",
          ),
        ],
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: reports.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              children: [
                const PendingUploadsBanner(), // US-10 saved while offline
                MyReportsSummary(reports: reports),
              ],
            );
          }
          return MyReportCard(report: reports[index - 1], onReturn: _load);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const TText("My Reports"),
        actions: const [NotificationBell()],
      ),
      body: RefreshIndicator(onRefresh: _load, child: body),
    );
  }
}
