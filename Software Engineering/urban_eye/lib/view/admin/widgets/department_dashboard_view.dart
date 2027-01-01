import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/admin/admin_report_detail_screen.dart';
import 'package:urban_eye/view/admin/widgets/assign_worker_sheet.dart';
import 'package:urban_eye/view/admin/widgets/bulk_assign_bar.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_count_row.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_filter_sheet.dart';
import 'package:urban_eye/view/admin/widgets/score_badge.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/filter_icon_button.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/notification/widgets/notification_bell.dart';
import 'package:urban_eye/view/rating/widgets/rating_summary_card.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Shared layout of the six department dashboards:
///  - count cards: New, In Progress, Resolved (US-15.4 / US-22.4)
///  - filters by ward, date, status and department type
///  - sorted by priority score by default (US-56)
///  - long-press to select many reports and assign them at once (US-73)
///  - average citizen rating of resolved work (US-61, Sprint 6)
class DepartmentDashboardView extends StatefulWidget {
  final DashboardConfig config;
  final bool showBack;

  const DepartmentDashboardView({
    super.key,
    required this.config,
    this.showBack = true,
  });

  @override
  State<DepartmentDashboardView> createState() => _DepartmentDashboardViewState();
}

class _DepartmentDashboardViewState extends State<DepartmentDashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final vm = context.read<AdminViewModel>();
    await vm.loadDepartment(
      widget.config.department,
      urgentFirst: widget.config.urgentOnTop,
    );
    await vm.loadWorkers(widget.config.department);
  }

  Future<void> _bulkAssign(AdminViewModel vm) async {
    final actor = context.read<UserViewModel>().currentUser!;
    final worker = await pickWorker(context, vm.workers);
    if (worker == null) return;
    final count = vm.selected.length;
    final ok = await vm.bulkAssign(worker, actor);
    Fluttertoast.showToast(
      msg: ok ? "$count report(s) assigned to ${worker.name}" : (vm.error ?? "Failed"),
    );
  }

  void _openReport(AdminViewModel vm, ReportModel report) {
    if (vm.selectionMode) {
      vm.toggleSelect(report.id);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminReportDetailScreen(reportId: report.id),
      ),
    ).then((_) => vm.refresh());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final config = widget.config;
    final reports =
        vm.department == config.department ? vm.reports : <ReportModel>[];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBack,
        title: Text(vm.selectionMode ? "${vm.selected.length} ${tr("selected")}" : tr(config.title)),
        leading: vm.selectionMode
            ? IconButton(icon: const Icon(Icons.close), onPressed: vm.clearSelection)
            : null,
        actions: [
          FilterIconButton(
            active: !vm.filter.isEmpty,
            onPressed: () => showDashboardFilterSheet(context, config),
          ),
          ...config.appBarActions(context),
          const NotificationBell(),
        ],
      ),
      bottomNavigationBar: vm.selectionMode
          ? BulkAssignBar(
              count: vm.selected.length,
              loading: vm.loading,
              onAssign: () => _bulkAssign(vm),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DashboardCountRow(vm: vm),
            // US-61.3 average citizen rating (Sprint 6)
            RatingSummaryCard(average: vm.averageRating, count: vm.ratedCount),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    "${reports.length} ${tr("report(s)")} · ${tr("sorted by")} ${vm.filter.sortBy.label}"
                    "${vm.filter.isEmpty ? '' : ' · ${tr("filtered")}'}",
                    style: const TextStyle(color: AppColors.textGrey),
                  ),
                ),
                if (!vm.filter.isEmpty)
                  TextButton(
                    onPressed: () => vm.applyFilter((f) => f.clear()),
                    child: const TText("Clear"),
                  ),
              ],
            ),
            if (!vm.selectionMode && reports.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: TText(
                  "Tip: long-press reports to assign many at once",
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            if (vm.loading && reports.isEmpty)
              const ReportListShimmer(scrollable: false)
            else if (reports.isEmpty)
              const EmptyState(
                icon: Icons.inbox_outlined,
                title: "No reports here",
                message: "New reports for this department appear automatically.",
              )
            else
              for (final report in reports)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ReportCard(
                    report: report,
                    selected: vm.selected.contains(report.id),
                    highlightDangerous: config.highlightDangerous,
                    showReporter:
                        !(config.hideConfidentialReporter && report.isConfidential),
                    extraInfo: config.extraInfo(report),
                    trailing: vm.selectionMode
                        ? Checkbox(
                            value: vm.selected.contains(report.id),
                            onChanged: (_) => vm.toggleSelect(report.id),
                          )
                        : ScoreBadge(score: report.priorityScore),
                    onTap: () => _openReport(vm, report),
                    onLongPress: () => vm.toggleSelect(report.id),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
