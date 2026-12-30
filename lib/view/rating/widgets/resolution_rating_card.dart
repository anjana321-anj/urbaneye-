import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';

class ResolutionRatingCard extends StatelessWidget {
  final ReportModel report;

  const ResolutionRatingCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    if (report.rating == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Resolution Quality Rating", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < report.rating! ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 20,
                );
              }),
            ),
            if (report.resolutionFeedback != null && report.resolutionFeedback!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text("\"${report.resolutionFeedback}\"", style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
          ],
        ),
      ),
    );
  }
}
