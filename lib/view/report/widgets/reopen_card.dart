import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/report/reopen_report_screen.dart';

/// US-62: shown to the reporter for 7 days after the report is resolved.
class ReopenCard extends StatelessWidget {
  final ReportModel report;

  const ReopenCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final daysLeft =
        AppRules.reopenDays - DateTime.now().difference(report.resolvedAt!).inDays;

    return Card(
      margin: const EdgeInsets.only(top: 16),
      color: AppColors.warning.withValues(alpha: 0.08),
      child: ListTile(
        leading: const Icon(Icons.replay, color: AppColors.warning),
        title: const TText("Not satisfied with the work?"),
        subtitle: Text("${tr("You can reopen this report for")} $daysLeft ${tr("more day(s).")}"),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ReopenReportScreen(report: report)),
        ),
      ),
    );
  }
}
