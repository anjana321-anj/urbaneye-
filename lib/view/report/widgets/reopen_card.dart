import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/report/reopen_report_screen.dart';

class ReopenCard extends StatelessWidget {
  final ReportModel report;
  const ReopenCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final resolvedAt = report.resolvedAt ?? report.updatedAt;
    final daysLeft = AppRules.reopenDays - DateTime.now().difference(resolvedAt).inDays;

    return Card(
      color: Colors.amber.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Not satisfied with the resolution?", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("You can reopen this report for $daysLeft more day(s)."),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ReopenReportScreen(report: report)),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text("Reopen Report"),
            ),
          ],
        ),
      ),
    );
  }
}
