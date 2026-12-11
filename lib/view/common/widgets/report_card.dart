import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';

/// Card used in the public feed, My Reports and the admin dashboards.
/// Shows photo, category, location, status and reporter name or
/// "Anonymous Citizen" - never phone numbers or emails (US-14).
class ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback? onTap;
  final bool showReporter;
  final bool highlightDangerous; // US-37 road dashboard
  final Widget? trailing; // e.g. upvote button or checkbox
  final List<Widget> extraInfo; // department specific details
  final bool selected;

  const ReportCard({
    super.key,
    required this.report,
    this.onTap,
    this.showReporter = true,
    this.highlightDangerous = false,
    this.trailing,
    this.extraInfo = const [],
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final category = Categories.byKey(report.category);
    final dangerous = highlightDangerous &&
        report.severity == Categories.severityDangerous;

    return Card(
      color: dangerous
          ? const Color(0xFFFEF2F2)
          : (selected ? const Color(0xFFEFF6FF) : Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: dangerous
              ? AppColors.danger
              : (selected ? AppColors.primary : AppColors.border),
          width: dangerous || selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              report.mediaType == 'video'
                  ? Container(
                      height: 84,
                      width: 84,
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.play_circle_outline,
                          color: Colors.white, size: 36),
                    )
                  : NetImage(
                      report.coverImage,
                      height: 84,
                      width: 84,
                      radius: BorderRadius.circular(10),
                      fallbackIcon: category.icon,
                    ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(category.icon, size: 16, color: category.color),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            "${category.name} · ${report.subCategory}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: category.color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.description.isEmpty
                          ? report.subCategory
                          : report.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Ward ${report.ward} · ${report.address}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Pill(ReportStatus.label(report.status),
                            color: ReportStatus.color(report.status)),
                        if (report.isUrgent)
                          const Pill("URGENT",
                              color: AppColors.danger,
                              icon: Icons.warning_amber_rounded),
                        if (report.reportCount > 1)
                          Pill("${report.reportCount} reporters",
                              color: AppColors.purple,
                              icon: Icons.people_alt_outlined),
                        ...extraInfo,
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (showReporter)
                          Expanded(
                            child: Text(
                              "${report.publicReporterName} · ${DateFormat('d MMM, h:mm a').format(report.createdAt)}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11.5, color: AppColors.textGrey),
                            ),
                          )
                        else
                          Expanded(
                            child: Text(
                              "${report.trackingId} · ${DateFormat('d MMM, h:mm a').format(report.createdAt)}",
                              style: const TextStyle(
                                  fontSize: 11.5, color: AppColors.textGrey),
                            ),
                          ),
                        if (trailing != null) trailing!,
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// US-15 / US-22: count cards for New, In Progress and Resolved.
class CountCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const CountCard({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 8),
                Text("$count",
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: color)),
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
