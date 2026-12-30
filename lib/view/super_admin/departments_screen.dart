import 'package:flutter/material.dart';
import 'package:urban_eye/view/sla/sla_settings_screen.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/admin/dashboards/dashboard_router.dart';
import 'package:urban_eye/view/admin/widgets/date_range_button.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/super_admin/widgets/department_stats_card.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';

/// Sprint 5 - US-70 Department-wise dashboard
///  - total, pending, resolved and overdue reports for each department
///  - average resolution time per department
///  - filter by date range
/// Tapping a department opens its dashboard.
class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<SuperAdminViewModel>();
      if (vm.total == 0) vm.getAllReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    final stats = vm.departmentStats;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const TText("Department-wise dashboard"),
        actions: [
          // US-72.1 SLA deadlines per category (Sprint 7)
          IconButton(
            tooltip: tr("SLA deadlines"),
            icon: const Icon(Icons.timer_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SlaSettingsScreen()),
            ).then((_) => vm.getAllReports()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.getAllReports,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DateRangeButton(range: vm.statsRange, onChanged: vm.setStatsRange),
            if (vm.statsRange != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => vm.setStatsRange(null),
                  child: const TText("Show all dates"),
                ),
              ),
            const SizedBox(height: 8),
            const TText(
              "Overdue = past the SLA deadline (set with the timer icon). Tap a department to open its dashboard.",
              style: TextStyle(color: AppColors.textGrey, fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            if (vm.loading && vm.total == 0)
              const ReportListShimmer(count: 6, scrollable: false)
            else
              for (final s in stats)
                DepartmentStatsCard(
                  stats: s,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => dashboardFor(s.department)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
