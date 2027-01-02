import 'package:flutter/material.dart';
import 'package:urban_eye/view/account_review/account_review_screen.dart';
import 'package:urban_eye/view/sla/widgets/overdue_alert_banner.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/view/admin/admin_report_detail_screen.dart';
import 'package:urban_eye/view/admin/widgets/score_badge.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/filter_icon_button.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/notification/widgets/notification_bell.dart';
import 'package:urban_eye/view/super_admin/widgets/all_reports_filter_sheet.dart';
import 'package:urban_eye/view/super_admin/widgets/summary_count_row.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';

/// Sprint 4 - US-69 Super Admin copy of all reports
/// All reports across departments; filters by department, ward, status,
/// date and priority; opens any report with its full timeline.
class AllReportsScreen extends StatefulWidget {
  const AllReportsScreen({super.key});

  @override
  State<AllReportsScreen> createState() => _AllReportsScreenState();
}

class _AllReportsScreenState extends State<AllReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<SuperAdminViewModel>().getAllReports(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    final reports = vm.reports;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const TText("All reports"),
        actions: [
          // US-04 flagged / blocked accounts (Sprint 7)
          IconButton(
            tooltip: tr("Account review"),
            icon: const Icon(Icons.shield_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AccountReviewScreen()),
            ),
          ),
          FilterIconButton(
            active: !vm.filter.isEmpty,
            onPressed: () => showAllReportsFilterSheet(context),
          ),
          const NotificationBell(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.getAllReports,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const OverdueAlertBanner(), // US-72.3 (Sprint 7)
            SummaryCountRow(vm: vm),
            const SizedBox(height: 12),
            Text(
              "${reports.length} ${tr("report(s)")} · ${tr("sorted by")} ${vm.filter.sortBy.label}",
              style: const TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 8),
            if (vm.loading && reports.isEmpty)
              const ReportListShimmer(scrollable: false)
            else if (reports.isEmpty)
              const EmptyState(icon: Icons.inbox_outlined, title: "No reports")
            else
              for (final report in reports)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ReportCard(
                    report: report,
                    highlightDangerous: true,
                    extraInfo: [
                      Pill(
                        Categories.byKey(report.department).adminTitle,
                        color: AppColors.textGrey,
                      ),
                    ],
                    trailing: ScoreBadge(score: report.priorityScore),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminReportDetailScreen(reportId: report.id),
                      ),
                    ).then((_) => vm.getAllReports()),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
