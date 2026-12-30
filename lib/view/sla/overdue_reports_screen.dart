import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/admin/admin_report_detail_screen.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/sla_view_model.dart';

/// Sprint 7 - US-72.2 / 72.3: open reports past their SLA deadline,
/// most late first. They are also emailed to the Super Admin by the
/// Cloud Function `slaEscalation`.
class OverdueReportsScreen extends StatefulWidget {
  const OverdueReportsScreen({super.key});

  @override
  State<OverdueReportsScreen> createState() => _OverdueReportsScreenState();
}

class _OverdueReportsScreenState extends State<OverdueReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<SlaViewModel>().loadOverdue(),
    );
  }

  String _late(Duration d) {
    if (d.inDays >= 1) return "${d.inDays} ${tr("day(s) late")}";
    return "${d.inHours} ${tr("hour(s) late")}";
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SlaViewModel>();

    return RoleGuard(
      allowed: const [Roles.superAdmin],
      child: Scaffold(
        appBar: AppBar(title: const TText("Overdue reports")),
        body: RefreshIndicator(
          onRefresh: vm.loadOverdue,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (!vm.overdueLoaded)
                const ReportListShimmer(scrollable: false)
              else if (vm.overdue.isEmpty)
                const EmptyState(
                  icon: Icons.verified_outlined,
                  title: "No overdue reports",
                  message: "Every open report is within its deadline.",
                )
              else
                for (final r in vm.overdue)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReportCard(
                      report: r,
                      extraInfo: [
                        Pill(_late(SlaViewModel.lateBy(r)),
                            color: AppColors.danger, icon: Icons.alarm),
                        if (r.escalated)
                          const Pill("Emailed", color: AppColors.info, icon: Icons.mail_outline),
                      ],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminReportDetailScreen(reportId: r.id),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
