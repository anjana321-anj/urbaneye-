import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/report/report_detail_screen.dart';

/// Bottom sheet with the report card when a marker is tapped.
void showMapReportSheet(BuildContext context, ReportModel report) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: ReportCard(
          report: report,
          onTap: () {
            Navigator.pop(sheetContext);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ReportDetailScreen(reportId: report.id),
              ),
            );
          },
        ),
      ),
    ),
  );
}
