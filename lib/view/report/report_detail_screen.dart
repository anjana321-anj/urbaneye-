import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/report/widgets/reopen_card.dart';
import 'package:urban_eye/view/report/widgets/report_info_section.dart';

class ReportDetailScreen extends StatelessWidget {
  final ReportModel report;
  const ReportDetailScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Report ${report.trackingId}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReportInfoSection(report: report),
            const SizedBox(height: 24),
            if (report.canReopen) ReopenCard(report: report),
          ],
        ),
      ),
    );
  }
}
