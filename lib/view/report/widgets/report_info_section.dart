import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';

/// Header + details of a report. Used by citizen, admin and field worker
/// detail screens so every role sees the same facts.
class ReportInfoSection extends StatelessWidget {
  final ReportModel report;
  final String reporterLabel;

  const ReportInfoSection({
    super.key,
    required this.report,
    required this.reporterLabel,
  });

  @override
  Widget build(BuildContext context) {
    final category = Categories.byKey(report.category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(category.icon, color: category.color, size: 20),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                "${category.name} · ${report.subCategory}",
                style: TextStyle(
                    color: category.color, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // US-11 tracking ID (tap to copy)
        InkWell(
          onTap: () {
            Clipboard.setData(ClipboardData(text: report.trackingId));
            showToast("Tracking ID copied");
          },
          child: Row(
            children: [
              Text(report.trackingId,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(width: 6),
              const Icon(Icons.copy, size: 16, color: AppColors.textGrey),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Pill(ReportStatus.label(report.status),
                color: ReportStatus.color(report.status)),
            if (report.isUrgent)
              const Pill("URGENT",
                  color: AppColors.danger, icon: Icons.warning_amber_rounded),
            Pill("Priority ${report.priorityScore}",
                color: AppColors.primary, icon: Icons.trending_up),
            if (report.reportCount > 1)
              Pill("${report.reportCount} people reported",
                  color: AppColors.purple, icon: Icons.people_alt_outlined),
          ],
        ),
        if (report.description.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(report.description, style: const TextStyle(height: 1.4)),
        ],
        const SizedBox(height: 14),
        _row(Icons.place_outlined, "Ward ${report.ward} · ${report.address}",
            onTap: () => launchUrl(
                  Uri.parse(
                      "https://www.google.com/maps?q=${report.latitude},${report.longitude}"),
                  mode: LaunchMode.externalApplication,
                )),
        _row(Icons.person_outline, reporterLabel),
        _row(Icons.schedule,
            "Captured ${DateFormat('d MMM yyyy, h:mm a').format(report.capturedAt)}"),
        // category specific details
        if (report.violationType != null)
          _row(Icons.report_outlined, "Violation: ${report.violationType}"),
        if (report.plateNumber != null)
          _row(Icons.directions_car_outlined, "Plate: ${report.plateNumber}"),
        if (report.wasteTypes.isNotEmpty)
          _row(Icons.recycling, "Waste type: ${report.wasteTypes.join(', ')}"),
        if (report.poleId != null)
          _row(Icons.lightbulb_outline, "Pole ID: ${report.poleId}"),
        if (report.severity != null)
          _row(Icons.speed, "Severity: ${report.severity}",
              color: report.severity == Categories.severityDangerous
                  ? AppColors.danger
                  : null),
        if (report.assignedWorkerName != null)
          _row(Icons.engineering_outlined,
              "Field worker: ${report.assignedWorkerName}"),
      ],
    );
  }

  Widget _row(IconData icon, String text, {VoidCallback? onTap, Color? color}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color ?? AppColors.textGrey),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: TextStyle(
                      color: color ?? AppColors.textDark,
                      decoration: onTap != null ? TextDecoration.underline : null)),
            ),
          ],
        ),
      ),
    );
  }
}
