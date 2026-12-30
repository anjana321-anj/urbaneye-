import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/admin/admin_report_detail_screen.dart';
import 'package:urban_eye/view/comments/widgets/comments_preview_card.dart';
import 'package:urban_eye/view/common/widgets/detail_shimmer.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/status_timeline.dart';
import 'package:urban_eye/view/dashboard/widgets/upvote_button.dart';
import 'package:urban_eye/view/field_worker/task_detail_screen.dart';
import 'package:urban_eye/view/rating/widgets/given_rating_card.dart';
import 'package:urban_eye/view/rating/widgets/rate_resolution_card.dart';
import 'package:urban_eye/view/report/widgets/edit_withdraw_buttons.dart';
import 'package:urban_eye/view/report/widgets/media_gallery.dart';
import 'package:urban_eye/view/report/widgets/merged_notice_card.dart';
import 'package:urban_eye/view/report/widgets/reopen_card.dart';
import 'package:urban_eye/view/report/widgets/report_info_section.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Citizen / public view of a report:
/// US-12 status timeline, US-13 edit or withdraw while "Submitted",
/// US-58 upvote, US-59 comments, US-62 reopen, US-61 rating (Sprint 6).
/// Staff are sent to their own detail screen (US-02).
class ReportDetailScreen extends StatefulWidget {
  final String reportId;

  const ReportDetailScreen({super.key, required this.reportId});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  late final Stream<ReportModel?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ReportViewModel>().watchReport(widget.reportId);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserViewModel>().currentUser;
    if (user != null && (user.isDeptAdmin || user.isSuperAdmin)) {
      return AdminReportDetailScreen(reportId: widget.reportId);
    }
    if (user != null && user.isFieldWorker) {
      return TaskDetailScreen(reportId: widget.reportId);
    }

    return Scaffold(
      appBar: AppBar(title: const TText("Report details")),
      body: StreamBuilder<ReportModel?>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyState(
              icon: Icons.lock_outline,
              title: "This report cannot be opened",
            );
          }
          final report = snapshot.data;
          if (report == null) {
            return snapshot.connectionState == ConnectionState.waiting
                ? const DetailShimmer()
                : const EmptyState(icon: Icons.search_off, title: "Report not found");
          }

          final mine = user != null && report.reporterIds.contains(user.id);
          final reporterLabel = !mine
              ? report.publicReporterName
              : (report.isConfidential
                  ? "You (confidential - hidden from everyone)"
                  : (report.isAnonymous ? "You (shown as Anonymous Citizen)" : "You"));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MediaGallery(report: report),
              const SizedBox(height: 16),
              ReportInfoSection(report: report, reporterLabel: reporterLabel),
              if (report.status == ReportStatus.merged && report.mergedInto != null)
                MergedNoticeCard(parentId: report.mergedInto!),
              if (report.isPublished && !mine) ...[
                const SizedBox(height: 16),
                UpvoteButton(report: report, large: true),
              ],
              if (mine && report.canReopen) ReopenCard(report: report),
              // US-61 rate the work within 7 days of resolution (Sprint 6)
              if (mine && report.canRate) RateResolutionCard(report: report),
              if (mine && report.rating != null) GivenRatingCard(report: report),
              if (!report.isConfidential) CommentsPreviewCard(report: report),
              const SectionTitle("Status timeline"),
              StatusTimeline(report: report),
              if (mine && report.canEditOrWithdraw) ...[
                const SizedBox(height: 20),
                EditWithdrawButtons(report: report),
              ],
              const SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }
}
