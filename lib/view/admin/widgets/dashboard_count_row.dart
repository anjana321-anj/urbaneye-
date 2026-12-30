import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/view/common/widgets/count_card.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';

/// US-15.4 / US-22.4: New, In Progress and Resolved count cards.
/// Tapping a card filters the list by that status.
class DashboardCountRow extends StatelessWidget {
  final AdminViewModel vm;

  const DashboardCountRow({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CountCard(
          label: "New",
          count: vm.newCount,
          color: AppColors.info,
          icon: Icons.fiber_new_outlined,
          onTap: () => vm.applyFilter((f) => f.status = ReportStatus.submitted),
        ),
        const SizedBox(width: 8),
        CountCard(
          label: "In Progress",
          count: vm.inProgressCount,
          color: const Color(0xFFEA580C),
          icon: Icons.autorenew,
          onTap: () => vm.applyFilter((f) => f.status = ReportStatus.inProgress),
        ),
        const SizedBox(width: 8),
        CountCard(
          label: "Resolved",
          count: vm.resolvedCount,
          color: AppColors.success,
          icon: Icons.check_circle_outline,
          onTap: () => vm.applyFilter((f) => f.status = ReportStatus.resolved),
        ),
      ],
    );
  }
}
