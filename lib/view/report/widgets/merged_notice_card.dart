import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/report/report_detail_screen.dart';

/// US-55: this report was merged into another one; opens the main report.
class MergedNoticeCard extends StatelessWidget {
  final String parentId;

  const MergedNoticeCard({super.key, required this.parentId});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      color: const Color(0xFFF5F3FF),
      child: ListTile(
        leading: const Icon(Icons.merge_type, color: AppColors.purple),
        title: const TText("Merged with a matching report"),
        subtitle: const TText("You get the same status updates."),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ReportDetailScreen(reportId: parentId),
          ),
        ),
      ),
    );
  }
}
