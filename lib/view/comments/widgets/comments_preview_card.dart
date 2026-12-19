import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/comments/comments_screen.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// "Comments (N)" row on the report screens; opens the comments (US-59).
class CommentsPreviewCard extends StatelessWidget {
  final ReportModel report;

  const CommentsPreviewCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: ListTile(
        leading: const Icon(Icons.chat_bubble_outline, color: AppColors.primary),
        title: Text("${tr("Comments")} (${report.commentCount})"),
        subtitle: TText(
          report.isPublished
              ? "Share more details or updates about this problem."
              : "Comments open once the report is verified.",
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CommentsScreen(report: report)),
        ),
      ),
    );
  }
}
