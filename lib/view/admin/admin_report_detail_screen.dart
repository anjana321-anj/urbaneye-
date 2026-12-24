import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/admin/widgets/admin_actions_section.dart';
import 'package:urban_eye/view/admin/widgets/reporter_info.dart';
import 'package:urban_eye/view/comments/widgets/comments_preview_card.dart';
import 'package:urban_eye/view/common/access_denied_screen.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/detail_shimmer.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/status_timeline.dart';
import 'package:urban_eye/view/offender/widgets/plate_history_tile.dart';
import 'package:urban_eye/view/rating/widgets/given_rating_card.dart';
import 'package:urban_eye/view/report/widgets/media_gallery.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Report screen for Department Admins and the Super Admin:
/// reporter (US-09), actions (AdminActionsSection) and the full
/// timeline (US-12, US-69), comments with moderation (US-59).
/// Sprint 6: plate violation history (US-19), citizen rating (US-61).
/// Updates live from Firestore.
class AdminReportDetailScreen extends StatefulWidget {
  final String reportId;

  const AdminReportDetailScreen({super.key, required this.reportId});

  @override
  State<AdminReportDetailScreen> createState() => _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  late final Stream<ReportModel?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ReportViewModel>().watchReport(widget.reportId);
  }

  static const List<String> _closed = [
    ReportStatus.resolved,
    ReportStatus.rejected,
    ReportStatus.withdrawn,
    ReportStatus.merged,
  ];

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      child: StreamBuilder<ReportModel?>(
        stream: _stream,
        builder: (context, snapshot) {
          final report = snapshot.data;
          if (report == null) {
            return Scaffold(
              appBar: AppBar(),
              body: snapshot.connectionState == ConnectionState.waiting
                  ? const DetailShimmer()
                  : const EmptyState(icon: Icons.search_off, title: "Report not found"),
            );
          }

          final actor = context.read<UserViewModel>().currentUser!;
          // US-02.4: Department Admins only see their own department
          // (or reports shared with it, US-49)
          if (actor.isDeptAdmin && !report.belongsTo(actor.department)) {
            return const AccessDeniedScreen();
          }
          final loading = context.watch<AdminViewModel>().loading;

          return Scaffold(
            appBar: AppBar(title: Text(report.trackingId)),
            body: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    MediaGallery(report: report),
                    const SizedBox(height: 16),
                    ReporterInfo(report: report),
                    if (report.assignedAdminName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          "${tr("Assigned admin")}: ${report.assignedAdminName}",
                          style: const TextStyle(color: AppColors.textGrey),
                        ),
                      ),
                    if (report.forwardedAt != null)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Pill(
                          "Forwarded to traffic police",
                          color: AppColors.info,
                          icon: Icons.local_police_outlined,
                        ),
                      ),
                    // US-19 violation history of the vehicle (Sprint 6)
                    if (report.category == Categories.parking && report.plateNumber != null)
                      PlateHistoryTile(plateNumber: report.plateNumber!),
                    // US-61 citizen rating of the work (Sprint 6)
                    if (report.rating != null)
                      GivenRatingCard(report: report, title: "Citizen rating"),
                    if (!_closed.contains(report.status))
                      AdminActionsSection(report: report, actor: actor),
                    if (!report.isConfidential) CommentsPreviewCard(report: report),
                    const SectionTitle("Status timeline"),
                    StatusTimeline(report: report),
                    const SizedBox(height: 40),
                  ],
                ),
                if (loading)
                  Container(
                    color: Colors.black12,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
