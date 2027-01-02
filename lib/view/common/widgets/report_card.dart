import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/report_thumbnail.dart';

/// Card used in the public feed, My Reports and the admin dashboards.
/// Shows photo, category, location, status and the reporter name or
/// "Anonymous Citizen" - never phone numbers or emails (US-14).
class ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showReporter;
  final bool highlightDangerous; // US-37 road dashboard
  final Widget? trailing; // upvote button, checkbox, score...
  final List<Widget> extraInfo; // department specific details
  final bool selected;

  const ReportCard({
    super.key,
    required this.report,
    this.onTap,
    this.onLongPress,
    this.showReporter = true,
    this.highlightDangerous = false,
    this.trailing,
    this.extraInfo = const [],
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final category = Categories.byKey(report.category);
    final dangerous =
        highlightDangerous && report.severity == Categories.severityDangerous;
    final borderColor = dangerous
        ? AppColors.danger
        : (selected ? AppColors.primary : AppColors.border);

    return Card(
      color: dangerous
          ? const Color(0xFFFEF2F2)
          : (selected ? const Color(0xFFEFF6FF) : Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: dangerous || selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReportThumbnail(report: report, icon: category.icon),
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
                            "${category.name} · ${tr(report.subCategory)}",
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
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${tr("Ward")} ${report.ward} · ${report.address}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Pill(
                          ReportStatus.label(report.status),
                          color: ReportStatus.color(report.status),
                        ),
                        if (report.isUrgent)
                          const Pill(
                            "URGENT",
                            color: AppColors.danger,
                            icon: Icons.warning_amber_rounded,
                          ),
                        // US-72.2 past the SLA deadline (Sprint 7)
                        if (report.isOverdue)
                          const Pill(
                            "Overdue",
                            color: AppColors.danger,
                            icon: Icons.timer_off_outlined,
                          ),
                        if (report.reportCount > 1)
                          Pill(
                            "${report.reportCount} ${tr("reporters")}",
                            color: AppColors.purple,
                            icon: Icons.people_alt_outlined,
                          ),
                        ...extraInfo,
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "${showReporter ? tr(report.publicReporterName) : report.trackingId}"
                            " · ${DateFormat('d MMM, h:mm a').format(report.createdAt)}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textGrey,
                            ),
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
