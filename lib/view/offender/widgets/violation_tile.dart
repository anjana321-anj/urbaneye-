import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/plate_history.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// US-19.3: one entry of the violation history of a plate.
class ViolationTile extends StatelessWidget {
  final ReportModel report;
  final VoidCallback onTap;

  const ViolationTile({super.key, required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final counted = PlateHistory.isVerifiedViolation(report);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          counted ? Icons.gavel : Icons.hourglass_empty,
          color: counted ? AppColors.danger : AppColors.textGrey,
        ),
        title: Text(tr(report.violationType ?? report.subCategory)),
        subtitle: Text(
          "${DateFormat('d MMM yyyy, h:mm a').format(report.capturedAt)}\n"
          "${tr("Ward")} ${report.ward} · ${report.trackingId}",
        ),
        isThreeLine: true,
        trailing: Pill(
          ReportStatus.label(report.status),
          color: ReportStatus.color(report.status),
        ),
      ),
    );
  }
}
