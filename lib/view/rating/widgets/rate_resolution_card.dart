import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/rating/rate_resolution_screen.dart';

/// US-61.2: shown to the reporter for 7 days after resolution.
class RateResolutionCard extends StatelessWidget {
  final ReportModel report;

  const RateResolutionCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final daysLeft =
        AppRules.ratingDays - DateTime.now().difference(report.resolvedAt!).inDays;

    return Card(
      margin: const EdgeInsets.only(top: 16),
      color: AppColors.success.withValues(alpha: 0.06),
      child: ListTile(
        leading: const Icon(Icons.star_rate_rounded, color: AppColors.warning, size: 32),
        title: const TText("How was the work?"),
        subtitle: Text("${tr("Rate the resolution - open for")} $daysLeft ${tr("more day(s).")}"),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RateResolutionScreen(report: report)),
        ),
      ),
    );
  }
}
