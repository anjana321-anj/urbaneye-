import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/plate_history.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// US-19.1 / 19.2: plate number, total verified violations and the
/// "Repeat Offender" mark (3 or more).
class PlateSummaryCard extends StatelessWidget {
  final PlateHistory history;

  const PlateSummaryCard({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final repeat = history.isRepeatOffender;
    final color = repeat ? AppColors.danger : AppColors.primary;

    return Card(
      color: color.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.textDark, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                history.plateNumber,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${history.violationCount} ${tr("verified violation(s)")}",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${history.reports.length} ${tr("report(s) in total")}",
                    style: const TextStyle(color: AppColors.textGrey, fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  repeat
                      ? const Pill("Repeat Offender", color: AppColors.danger, icon: Icons.warning_amber)
                      : Text(
                          "${tr("Repeat Offender from")} ${AppRules.repeatOffenderCount} ${tr("violations")}",
                          style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
