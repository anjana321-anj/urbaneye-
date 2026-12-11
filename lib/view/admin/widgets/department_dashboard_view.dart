import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/admin/admin_report_detail_screen.dart';
import 'package:urban_eye/view/admin/widgets/assign_worker_sheet.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_filter_sheet.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/notification/notification_bell.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';

/// Shared layout for the six department dashboards:
///  - count cards: New, In Progress, Resolved (US-15.4 / US-22.4)
///  - filters by ward, date, status and department type
///  - sorted by priority score by default (US-56)
///  - long-press to select many reports and assign them at once (US-73)
class DepartmentDashboardView extends StatefulWidget {
  final DashboardConfig config;
  final bool showBack;

  const DepartmentDashboardView({
    super.key,
    required this.config,
    this.showBack = true,
  });

  @override
  State<DepartmentDashboardView> createState() =>
      _DepartmentDashboardViewState();
}

class _DepartmentDashboardViewState extends State<DepartmentDashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final vm = context.read<AdminViewModel>();
    await vm.loadDepartment(widget.config.department,
        urgentFirst: widget.config.urgentOnTop);
    await vm.loadWorkers(widget.config.department);
  }

  Future<void> _bulkAssign(AdminViewModel vm) async {
    final actor = context.read<AuthViewModel>().currentUser!;
    final worker = await pickWorker(context, vm.workers);
    if (worker == null) return;
    final count = vm.selected.length;
    final ok = await vm.bulkAssign(worker, actor);
    showToast(ok ? "$count report(s) assigned to ${worker.name}" : vm.error);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final config = widget.config;
    final reports = vm.department == config.department ? vm.reports : <ReportModel>[];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBack,
        title: vm.selectionMode
            ? Text("${vm.selected.length} selected")
            : Text(config.title),
        leading: vm.selectionMode
            ? IconButton(
                icon: const Icon(Icons.close), onPressed: vm.clearSelection)
            : null,
        actions: [
          IconButton(
            tooltip: "Filter & sort",
            icon: Badge(
              isLabelVisible: !vm.filter.isEmpty,
              smallSize: 8,
              child: const Icon(Icons.tune),
            ),
            onPressed: () => showDashboardFilterSheet(context, config),
          ),
          ...config.appBarActions(context),
          const NotificationBell(),
        ],
      ),
      bottomNavigationBar: vm.selectionMode
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: PrimaryButton(
                  label: "Assign ${vm.selected.length} to a field worker",
                  icon: Icons.engineering_outlined,
                  loading: vm.loading,
                  onPressed: () => _bulkAssign(vm),
                ),
              ),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                CountCard(
                  label: "New",
                  count: vm.newCount,
                  color: AppColors.info,
                  icon: Icons.fiber_new_outlined,
                  onTap: () => vm.applyFilter(
                      (f) => f.status = ReportStatus.submitted),
                ),
                const SizedBox(width: 8),
                CountCard(
                  label: "In Progress",
                  count: vm.inProgressCount,
                  color: const Color(0xFFEA580C),
                  icon: Icons.autorenew,
                  onTap: () => vm.applyFilter(
                      (f) => f.status = ReportStatus.inProgress),
                ),
                const SizedBox(width: 8),
                CountCard(
                  label: "Resolved",
                  count: vm.resolvedCount,
                  color: AppColors.success,
                  icon: Icons.check_circle_outline,
                  onTap: () => vm.applyFilter(
                      (f) => f.status = ReportStatus.resolved),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    "${reports.length} report(s) · sorted by ${vm.filter.sortBy.label}${vm.filter.isEmpty ? '' : ' · filtered'}",
                    style: const TextStyle(color: AppColors.textGrey),
                  ),
                ),
                if (!vm.filter.isEmpty)
                  TextButton(
                    onPressed: () => vm.applyFilter((f) => f.clear()),
                    child: const Text("Clear"),
                  ),
              ],
            ),
            if (!vm.selectionMode && reports.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text("Tip: long-press reports to assign many at once",
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
              ),
            if (vm.loading && reports.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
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
                  child: GestureDetector(
                    onLongPress: () => vm.toggleSelect(report.id),
                    child: ReportCard(
                      report: report,
                      selected: vm.selected.contains(report.id),
                      highlightDangerous: config.highlightDangerous,
                      showReporter: !(config.hideConfidentialReporter &&
                          report.isConfidential),
                      extraInfo: config.extraInfo(report),
                      trailing: vm.selectionMode
                          ? Checkbox(
                              value: vm.selected.contains(report.id),
                              onChanged: (_) => vm.toggleSelect(report.id),
                            )
                          : Text("★ ${report.priorityScore}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary)),
                      onTap: () {
                        if (vm.selectionMode) {
                          vm.toggleSelect(report.id);
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminReportDetailScreen(reportId: report.id),
                          ),
                        ).then((_) => vm.refresh());
                      },
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
