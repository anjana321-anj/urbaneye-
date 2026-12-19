import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';

/// A possible duplicate with its distance from the main report (US-55).
class DuplicateCard extends StatelessWidget {
  final ReportModel parent;
  final ReportModel duplicate;
  final bool selected;
  final VoidCallback onToggle;

  const DuplicateCard({
    super.key,
    required this.parent,
    required this.duplicate,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final meters = LocationService.distanceInMeters(
      parent.latitude,
      parent.longitude,
      duplicate.latitude,
      duplicate.longitude,
    ).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ReportCard(
        report: duplicate,
        selected: selected,
        extraInfo: [Pill("$meters ${tr("m away")}", color: AppColors.info)],
        trailing: Checkbox(value: selected, onChanged: (_) => onToggle()),
        onTap: onToggle,
      ),
    );
  }
}
