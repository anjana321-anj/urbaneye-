import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';

/// US-71: Navigate + "Start work" (In Progress) or "After photo" (Resolved).
class TaskActionBar extends StatelessWidget {
  final ReportModel report;
  final UserModel worker;

  const TaskActionBar({super.key, required this.report, required this.worker});

  Future<void> _start(FieldWorkerViewModel vm) async {
    final ok = await vm.startWork(report, worker);
    Fluttertoast.showToast(msg: tr(ok ? "Status: In Progress" : (vm.error ?? "Failed")));
  }

  Future<void> _finish(FieldWorkerViewModel vm) async {
    final ok = await vm.completeTask(report, worker);
    if (ok) {
      Fluttertoast.showToast(msg: tr("Marked resolved"));
    } else if ((vm.error ?? "").isNotEmpty) {
      Fluttertoast.showToast(msg: tr(vm.error!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FieldWorkerViewModel>();
    final canStart = [ReportStatus.assigned, ReportStatus.verified].contains(report.status);
    final canFinish = report.status == ReportStatus.inProgress;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: () => vm.navigateTo(report),
                icon: const Icon(Icons.directions),
                label: const TText("Navigate"),
              ),
            ),
            if (canStart || canFinish) const SizedBox(width: 10),
            if (canStart)
              Expanded(
                child: PrimaryButton(
                  label: "Start work",
                  loading: vm.loading,
                  onPressed: () => _start(vm),
                ),
              ),
            if (canFinish)
              Expanded(
                child: PrimaryButton(
                  label: "After photo",
                  icon: Icons.photo_camera,
                  color: AppColors.success,
                  loading: vm.loading,
                  onPressed: () => _finish(vm),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
