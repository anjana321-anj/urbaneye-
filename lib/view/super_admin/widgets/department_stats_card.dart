import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/department_stats.dart';
import 'package:urban_eye/view/super_admin/widgets/stat_cell.dart';

/// US-70: one department's totals, resolved share and average time.
/// Sprint 6 - US-61: average citizen rating.
class DepartmentStatsCard extends StatelessWidget {
  final DepartmentStats stats;
  final VoidCallback onTap;

  const DepartmentStatsCard({super.key, required this.stats, required this.onTap});

  String _duration(Duration? d) {
    if (d == null) return "-";
    if (d.inDays >= 1) return "${d.inDays}${tr("d")} ${d.inHours % 24}${tr("h")}";
    if (d.inHours >= 1) return "${d.inHours}${tr("h")} ${d.inMinutes % 60}${tr("m")}";
    return "${d.inMinutes}${tr("m")}";
  }

  @override
  Widget build(BuildContext context) {
    final category = Categories.byKey(stats.department);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: category.color.withValues(alpha: 0.12),
                    child: Icon(category.icon, color: category.color, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      category.adminTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textGrey),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  StatCell(label: "Total", value: "${stats.total}", color: AppColors.primary),
                  StatCell(label: "Pending", value: "${stats.pending}", color: AppColors.warning),
                  StatCell(label: "Resolved", value: "${stats.resolved}", color: AppColors.success),
                  StatCell(label: "Overdue", value: "${stats.overdue}", color: AppColors.danger),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: stats.resolvedPercent,
                  minHeight: 8,
                  color: AppColors.success,
                  backgroundColor: AppColors.border,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "${(stats.resolvedPercent * 100).round()}% ${tr("resolved")} · ${tr("Average resolution time")}: ${_duration(stats.averageResolution)}",
                style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
              ),
              // US-61.3 average citizen rating (Sprint 6)
              const SizedBox(height: 4),
              Text(
                stats.averageRating == null
                    ? tr("No citizen ratings yet")
                    : "${tr("Average rating")}: ${stats.averageRating!.toStringAsFixed(1)} / 5 (${stats.ratingCount})",
                style: const TextStyle(fontSize: 12.5, color: AppColors.warning, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
