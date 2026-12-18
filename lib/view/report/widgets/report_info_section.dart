import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';

class ReportInfoSection extends StatelessWidget {
  final ReportModel report;
  const ReportInfoSection({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Tracking ID: ${report.trackingId}", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text("Status: ${report.status}"),
        const SizedBox(height: 8),
        Text("Description: ${report.description}"),
        if (report.reopenReason != null) ...[
          const SizedBox(height: 8),
          Text("Reopened: ${report.reopenReason}", style: const TextStyle(color: Colors.redAccent)),
        ],
      ],
    );
  }
}
