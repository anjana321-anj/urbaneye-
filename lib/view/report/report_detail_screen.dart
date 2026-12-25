import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/view/report/widgets/rate_resolution_dialog.dart';
import 'package:urban_eye/view/report/widgets/reopen_card.dart';
import 'package:urban_eye/view/report/widgets/report_info_section.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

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
            if (report.status == 'resolved') ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  final user = Provider.of<AuthViewModel>(context, listen: false).currentUser;
                  if (user == null) return;
                  await showDialog(
                    context: context,
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => ReportViewModel(reportRepo: context.read<ReportRepo>()),
                      child: RateResolutionDialog(report: report, user: user),
                    ),
                  );
                },
                icon: const Icon(Icons.star, color: Colors.amber),
                label: Text(report.rating != null ? "Rated (${report.rating} / 5 Stars)" : "Rate Resolution Quality"),
              ),
              if (report.resolutionFeedback != null && report.resolutionFeedback!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text("Your Feedback: ${report.resolutionFeedback}", style: const TextStyle(fontStyle: FontStyle.italic)),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
