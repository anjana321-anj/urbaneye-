import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';

/// Sprint 4 - US-68.3: Super Admin can reassign a report manually.
Future<void> showReassignAdminSheet(
    BuildContext context, ReportModel report) async {
  final vm = context.read<SuperAdminViewModel>();
  await vm.loadAdmins(report.department);
  if (!context.mounted) return;

  if (vm.admins.isEmpty) {
    showToast("No active admin in this department");
    return;
  }

  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text("Reassign to",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          for (final admin in vm.admins)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined,
                  color: AppColors.primary),
              title: Text(admin.name),
              subtitle: Text(
                  "${admin.email} · ${admin.wards.isEmpty ? 'All wards' : 'Wards ${admin.wards.join(', ')}'}"),
              trailing: admin.id == report.assignedAdminId
                  ? const Icon(Icons.check)
                  : null,
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await vm.reassign(report, admin);
                showToast(ok ? "Reassigned to ${admin.name}" : vm.error);
              },
            ),
        ],
      ),
    ),
  );
}
