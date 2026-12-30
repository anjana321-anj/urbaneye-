import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/view/admin/admin_report_detail_screen.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/offender/widgets/plate_summary_card.dart';
import 'package:urban_eye/view/offender/widgets/violation_tile.dart';
import 'package:urban_eye/viewmodel/offender_view_model.dart';

/// Sprint 6 - US-19 Repeat offender vehicle tracking
/// Total verified violations, "Repeat Offender" mark and the full
/// violation history of one number plate (Parking Admin / Super Admin).
class PlateHistoryScreen extends StatefulWidget {
  final String plateNumber;

  const PlateHistoryScreen({super.key, required this.plateNumber});

  @override
  State<PlateHistoryScreen> createState() => _PlateHistoryScreenState();
}

class _PlateHistoryScreenState extends State<PlateHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<OffenderViewModel>().loadHistory(widget.plateNumber),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OffenderViewModel>();
    final history = vm.history;

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      child: Scaffold(
        appBar: AppBar(title: const TText("Violation history")),
        body: RefreshIndicator(
          onRefresh: () => vm.loadHistory(widget.plateNumber),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (vm.loading || history == null)
                const ReportListShimmer(count: 4, scrollable: false)
              else ...[
                PlateSummaryCard(history: history),
                const SectionTitle(
                  "All reports of this plate",
                  subtitle: "Newest first. Only verified reports count as violations.",
                ),
                if (history.reports.isEmpty)
                  const EmptyState(
                    icon: Icons.directions_car_outlined,
                    title: "No reports for this plate",
                  )
                else
                  for (final report in history.reports)
                    ViolationTile(
                      report: report,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AdminReportDetailScreen(reportId: report.id),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
