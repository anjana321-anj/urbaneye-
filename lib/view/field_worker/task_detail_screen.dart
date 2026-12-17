import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/access_denied_screen.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/detail_shimmer.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/status_timeline.dart';
import 'package:urban_eye/view/field_worker/widgets/task_action_bar.dart';
import 'package:urban_eye/view/report/widgets/media_gallery.dart';
import 'package:urban_eye/view/report/widgets/report_info_section.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 3 - US-71: task details; Navigate opens the route, then the
/// worker starts the work and finishes with the after photo.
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
    final worker = context.read<UserViewModel>().currentUser;

    return RoleGuard(
      allowed: const [Roles.fieldWorker],
      child: StreamBuilder<ReportModel?>(
        stream: _stream,
        builder: (context, snapshot) {
          final report = snapshot.data;
          if (report == null || worker == null) {
            return Scaffold(appBar: AppBar(), body: const DetailShimmer());
          }
          // only tasks assigned to this worker
          if (report.assignedWorkerId != worker.id) {
            return const AccessDeniedScreen();
          }

          return Scaffold(
            appBar: AppBar(title: Text(report.trackingId)),
            bottomNavigationBar: TaskActionBar(report: report, worker: worker),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                MediaGallery(report: report),
                const SizedBox(height: 16),
                ReportInfoSection(report: report, reporterLabel: report.publicReporterName),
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
