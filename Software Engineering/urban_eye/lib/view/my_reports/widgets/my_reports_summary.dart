import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/count_card.dart';

/// Three small counters on top of My Reports: total, open, resolved.
class MyReportsSummary extends StatelessWidget {
  final List<ReportModel> reports;

  const MyReportsSummary({super.key, required this.reports});

  @override
  Widget build(BuildContext context) {
    final open = reports.where((r) => r.isOpen).length;
    final resolved =
        reports.where((r) => r.status == ReportStatus.resolved).length;

    return Row(
      children: [
        CountCard(
          label: "Reported",
          count: reports.length,
          color: AppColors.primary,
          icon: Icons.assignment_outlined,
        ),
        const SizedBox(width: 8),
        CountCard(
          label: "Open",
          count: open,
          color: AppColors.warning,
          icon: Icons.pending_actions,
        ),
        const SizedBox(width: 8),
        CountCard(
          label: "Resolved",
          count: resolved,
          color: AppColors.success,
          icon: Icons.check_circle_outline,
        ),
      ],
    );
  }
}
