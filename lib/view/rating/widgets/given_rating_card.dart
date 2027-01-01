import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/rating/widgets/star_rating_bar.dart';

/// US-61: the rating the reporter gave (shown to the reporter and admins).
class GivenRatingCard extends StatelessWidget {
  final ReportModel report;
  final String title;

  const GivenRatingCard({super.key, required this.report, this.title = "Your rating"});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(tr(title), style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                StarRatingBar(value: report.rating ?? 0, size: 22),
              ],
            ),
            if (report.ratingComment != null) ...[
              const SizedBox(height: 6),
              Text("\"${report.ratingComment}\"", style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
            if (report.ratedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  DateFormat('d MMM yyyy').format(report.ratedAt!),
                  style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
