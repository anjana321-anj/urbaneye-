import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';

/// US-19.1 / 19.2 on the Parking Admin dashboard: plate + number of
/// verified violations, red "Repeat Offender" from 3 violations.
class RepeatOffenderPill extends StatelessWidget {
  final ReportModel report;

  const RepeatOffenderPill({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final key = report.plateKey;
    if (key == null || key.isEmpty) return const SizedBox.shrink();
    final count = context.watch<AdminViewModel>().violationsByPlate[key] ?? 0;
    final repeat = count >= AppRules.repeatOffenderCount;

    return Pill(
      repeat
          ? "${tr("Repeat Offender")} · $count"
          : "${report.plateNumber} · $count ${tr("violation(s)")}",
      color: repeat ? AppColors.danger : AppColors.textGrey,
      icon: repeat ? Icons.warning_amber : Icons.directions_car_outlined,
    );
  }
}
