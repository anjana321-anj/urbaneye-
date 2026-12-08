import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/common/widgets/status_timeline.dart';
import 'package:urban_eye/view/report/widgets/media_gallery.dart';
import 'package:urban_eye/view/report/widgets/report_info_section.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Sprint 3 - US-71: Navigate button opens the route; worker changes the
/// status to In Progress and uploads the after photo to finish.
class TaskDetailScreen extends StatefulWidget {
  final String reportId;

  const TaskDetailScreen({super.key, required this.reportId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late final Stream<ReportModel?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ReportViewModel>().watchReport(widget.reportId);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FieldWorkerViewModel>();
    final worker = context.read<AuthViewModel>().currentUser;

    return RoleGuard(
      allowed: const [Roles.fieldWorker],
      child: StreamBuilder<ReportModel?>(
        stream: _stream,
        builder: (context, snapshot) {
          final report = snapshot.data;
          if (report == null || worker == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          // only tasks assigned to this worker
          if (report.assignedWorkerId != worker.id) {
            return const AccessDeniedScreen();
          }

          final canStart = [ReportStatus.assigned, ReportStatus.verified]
              .contains(report.status);
          final canFinish = report.status == ReportStatus.inProgress;

          return Scaffold(
            appBar: AppBar(title: Text(report.trackingId)),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50)),
                        onPressed: () => vm.navigateTo(report),
                        icon: const Icon(Icons.directions),
                        label: const Text("Navigate"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (canStart)
                      Expanded(
                        child: PrimaryButton(
                          label: "Start work",
                          loading: vm.loading,
                          onPressed: () async {
                            final ok = await vm.startWork(report, worker);
                            showToast(ok ? "Status: In Progress" : vm.error);
                          },
                        ),
                      ),
                    if (canFinish)
                      Expanded(
                        child: PrimaryButton(
                          label: "After photo",
                          icon: Icons.photo_camera,
                          color: AppColors.success,
                          loading: vm.loading,
                          onPressed: () async {
                            final ok = await vm.completeTask(report, worker);
                            if (ok) showToast("Marked resolved");
                            if (!ok && vm.error != null && vm.error!.isNotEmpty) {
                              showToast(vm.error);
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                MediaGallery(report: report),
                const SizedBox(height: 16),
                ReportInfoSection(
                  report: report,
                  reporterLabel: report.publicReporterName,
                ),
                const SectionTitle("Status timeline"),
                StatusTimeline(report: report),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}
