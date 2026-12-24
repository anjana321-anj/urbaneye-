import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';

/// Sprint 4 - US-68.3: Super Admin reassigns a report manually.
Future<void> showReassignAdminSheet(BuildContext context, ReportModel report) async {
  final vm = context.read<SuperAdminViewModel>();
  await vm.loadAdmins(report.department);
  if (!context.mounted) return;

  if (vm.admins.isEmpty) {
    Fluttertoast.showToast(msg: tr("No active admin in this department"));
    return;
  }

  final admin = await showModalBottomSheet<UserModel>(
    context: context,
    backgroundColor: Colors.white,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: TText(
              "Reassign to",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          for (final a in vm.admins)
            ListTile(
              leading: const Icon(
                Icons.admin_panel_settings_outlined,
                color: AppColors.primary,
              ),
              title: Text(a.name),
              subtitle: Text(
                "${a.email} · ${a.wards.isEmpty ? 'All wards' : 'Wards ${a.wards.join(', ')}'}",
              ),
              trailing: a.id == report.assignedAdminId ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, a),
            ),
        ],
      ),
    ),
  );
  if (admin == null) return;
  final ok = await vm.reassign(report, admin);
  Fluttertoast.showToast(
    msg: ok ? "Reassigned to ${admin.name}" : (vm.error ?? "Could not reassign"),
  );
}
