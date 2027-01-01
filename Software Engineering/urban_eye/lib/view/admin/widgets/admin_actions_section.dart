import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/admin/widgets/admin_action_tile.dart';
import 'package:urban_eye/view/admin/widgets/assign_worker_sheet.dart';
import 'package:urban_eye/view/admin/widgets/choice_sheet.dart';
import 'package:urban_eye/view/admin/widgets/reject_reason_dialog.dart';
import 'package:urban_eye/view/admin/widgets/verify_reject_buttons.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';

class AdminActionsSection extends StatelessWidget {
  final ReportModel report;
  final UserModel actor;

  const AdminActionsSection({super.key, required this.report, required this.actor});

  void _toast(bool ok, String success, AdminViewModel vm) {
    Fluttertoast.showToast(msg: tr(ok ? success : (vm.error ?? "Something went wrong")));
  }

  Future<void> _verify(AdminViewModel vm) async {
    final ok = await vm.verify(report, actor);
    _toast(ok, "Verified and published to the feed", vm);
  }

  Future<void> _reject(BuildContext context, AdminViewModel vm) async {
    final decision = await askRejectReason(context);
    if (decision == null) return;
    final ok = await vm.reject(report, decision.reason, actor, fake: decision.fake);
    _toast(ok, "Report rejected", vm);
  }

  Future<void> _assign(BuildContext context, AdminViewModel vm) async {
    await vm.loadWorkers(report.department);
    if (!context.mounted) return;
    final worker = await pickWorker(context, vm.workers);
    if (worker == null) return;
    final ok = await vm.assignWorker(report, worker, actor);
    _toast(ok, "Assigned to ${worker.name}", vm);
  }

  Future<void> _changeStatus(BuildContext context, AdminViewModel vm) async {
    final status = await showChoiceSheet(
      context,
      options: ReportStatus.adminSelectable
          .where((s) => s != ReportStatus.rejected && s != ReportStatus.resolved)
          .toList(),
      labelOf: ReportStatus.label,
      colorOf: ReportStatus.color,
      current: report.status,
    );
    if (status == null || status == report.status) return;
    final ok = await vm.changeStatus(report, status, actor);
    _toast(ok, "Status updated", vm);
  }

  Future<void> _resolve(AdminViewModel vm) async {
    final ok = await vm.resolveWithAfterPhoto(report, actor);
    if (ok || (vm.error ?? "").isNotEmpty) {
      _toast(ok, "Marked Resolved with after photo", vm);
    }
  }

  Future<void> _changeSeverity(BuildContext context, AdminViewModel vm) async {
    final severity = await showChoiceSheet(
      context,
      options: Categories.severities,
      labelOf: (s) => s,
      current: report.severity,
    );
    if (severity == null) return;
    final ok = await vm.changeSeverity(report, severity, actor);
    _toast(ok, "Severity changed to $severity", vm);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AdminViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle("Actions"),
        if (report.status == ReportStatus.submitted)
          VerifyRejectButtons(
            onVerify: () => _verify(vm),
            onReject: () => _reject(context, vm),
          ),
        AdminActionTile(
          icon: Icons.engineering_outlined,
          title: report.assignedWorkerName == null
              ? "Assign field worker"
              : "Reassign field worker",
          subtitle: report.assignedWorkerName ?? "Not assigned",
          onTap: () => _assign(context, vm),
        ),
        AdminActionTile(
          icon: Icons.sync_alt,
          title: "Change status",
          subtitle: ReportStatus.label(report.status),
          onTap: () => _changeStatus(context, vm),
        ),
        AdminActionTile(
          icon: Icons.add_a_photo_outlined,
          title: "Mark Resolved (after photo)",
          subtitle: "Take the after photo within 100 m of the report",
          color: AppColors.success,
          onTap: () => _resolve(vm),
        ),
        if (report.category == Categories.road)
          AdminActionTile(
            icon: Icons.speed,
            title: "Change severity (after inspection)",
            subtitle: report.severity ?? "Not rated",
            onTap: () => _changeSeverity(context, vm),
          ),
      ],
    );
  }
}