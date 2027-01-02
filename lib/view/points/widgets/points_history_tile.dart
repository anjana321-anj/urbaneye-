import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/viewmodel/points_view_model.dart';

/// US-60.1: one report and the points it earned.
class PointsHistoryTile extends StatelessWidget {
  final PointsEntry entry;

  const PointsHistoryTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final r = entry.report;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.verified_outlined, color: AppColors.success),
        title: Text("${r.trackingId} · ${tr(r.subCategory)}"),
        subtitle: Text(
          r.pointsResolved ? tr("Verified + resolved") : tr("Verified"),
        ),
        trailing: Text(
          "+${entry.points}",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.success,
          ),
        ),
      ),
    );
  }
}
