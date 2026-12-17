import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/report/report_detail_screen.dart';

/// Report card of the citizen's own report (shows tracking ID).
class MyReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback onReturn;

  const MyReportCard({super.key, required this.report, required this.onReturn});

  @override
  Widget build(BuildContext context) {
    return ReportCard(
      report: report,
      showReporter: false,
      extraInfo: [
        if (report.isAnonymous)
          const Pill(
            "Anonymous",
            color: AppColors.textGrey,
            icon: Icons.visibility_off_outlined,
          ),
      ],
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ReportDetailScreen(reportId: report.id),
        ),
      ).then((_) => onReturn()),
    );
  }
}
