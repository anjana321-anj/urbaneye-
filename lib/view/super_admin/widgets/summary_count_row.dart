import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/count_card.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';

/// Total, pending, resolved and urgent counts for the whole city.
class SummaryCountRow extends StatelessWidget {
  final SuperAdminViewModel vm;

  const SummaryCountRow({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CountCard(
          label: "Total",
          count: vm.total,
          color: AppColors.primary,
          icon: Icons.all_inbox_outlined,
        ),
        const SizedBox(width: 8),
        CountCard(
          label: "Pending",
          count: vm.pending,
          color: AppColors.warning,
          icon: Icons.pending_actions,
        ),
        const SizedBox(width: 8),
        CountCard(
          label: "Resolved",
          count: vm.resolved,
          color: AppColors.success,
          icon: Icons.check_circle_outline,
        ),
        const SizedBox(width: 8),
        CountCard(
          label: "Urgent",
          count: vm.urgent,
          color: AppColors.danger,
          icon: Icons.warning_amber_rounded,
        ),
      ],
    );
  }
}
