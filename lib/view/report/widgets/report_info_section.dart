import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/report/widgets/info_row.dart';

/// Header + details of a report, shared by citizen, admin and field
/// worker detail screens so every role sees the same facts.
class ReportInfoSection extends StatelessWidget {
  final ReportModel report;
  final String reporterLabel;

  const ReportInfoSection({
    super.key,
    required this.report,
    required this.reporterLabel,
  });

  void _openMap() {
    launchUrl(
      Uri.parse("https://www.google.com/maps?q=${report.latitude},${report.longitude}"),
      mode: LaunchMode.externalApplication,
    );
  }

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
                "${category.name} · ${tr(report.subCategory)}",
                style: TextStyle(color: category.color, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {
            Clipboard.setData(ClipboardData(text: report.trackingId));
            Fluttertoast.showToast(msg: tr("Tracking ID copied"));
          },
          child: Row(
            children: [
              Text(
                report.trackingId,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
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
            Pill(ReportStatus.label(report.status), color: ReportStatus.color(report.status)),
            if (report.isUrgent)
              const Pill("URGENT", color: AppColors.danger, icon: Icons.warning_amber_rounded),
            Pill("${tr("Priority")} ${report.priorityScore}", color: AppColors.primary, icon: Icons.trending_up),
            if (report.reportCount > 1)
              Pill(
                "${report.reportCount} ${tr("people reported")}",
                color: AppColors.purple,
                icon: Icons.people_alt_outlined,
              ),
          ],
        ),
        if (report.description.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(report.description, style: const TextStyle(height: 1.4)),
        ],
        const SizedBox(height: 14),
        InfoRow(
          icon: Icons.place_outlined,
          text: "${tr("Ward")} ${report.ward} · ${report.address}",
          onTap: _openMap,
        ),
        InfoRow(icon: Icons.person_outline, text: reporterLabel),
        InfoRow(
          icon: Icons.schedule,
          text: "${tr("Captured")} ${DateFormat('d MMM yyyy, h:mm a').format(report.capturedAt)}",
        ),
        if (report.violationType != null)
          InfoRow(icon: Icons.report_outlined, text: "${tr("Violation")}: ${tr(report.violationType!)}"),
        if (report.plateNumber != null)
          InfoRow(icon: Icons.directions_car_outlined, text: "${tr("Plate")}: ${report.plateNumber}"),
        if (report.wasteTypes.isNotEmpty)
          InfoRow(icon: Icons.recycling, text: "${tr("Waste type")}: ${report.wasteTypes.map(tr).join(', ')}"),
        if (report.poleId != null)
          InfoRow(icon: Icons.lightbulb_outline, text: "${tr("Pole ID")}: ${report.poleId}"),
        if (report.severity != null)
          InfoRow(
            icon: Icons.speed,
            text: "${tr("Severity")}: ${tr(report.severity!)}",
            color: report.severity == Categories.severityDangerous ? AppColors.danger : null,
          ),
        if (report.waterDepth != null)
          InfoRow(
            icon: Icons.water,
            text: "${tr("Water depth")}: ${tr(report.waterDepth!)}",
            color: report.waterDepth == Categories.depthWaist ? AppColors.danger : null,
          ),
        if (report.sharedDepartments.isNotEmpty)
          InfoRow(
            icon: Icons.share_outlined,
            text: "${tr("Also sent to")}: ${report.sharedDepartments.map((d) => Categories.byKey(d).adminTitle).join(', ')}",
          ),
        if (report.isConfidential)
          InfoRow(
            icon: Icons.shield_outlined,
            text: tr("Confidential whistleblower report"),
            color: AppColors.purple,
          ),
        if (report.reopenReason != null)
          InfoRow(
            icon: Icons.replay,
            text: "${tr("Reopened")}: ${report.reopenReason}",
            color: AppColors.warning,
          ),
        if (report.afterPhotoDistance != null)
          InfoRow(
            icon: Icons.verified_outlined,
            text: "${tr("After photo taken")} ${report.afterPhotoDistance!.round()} ${tr("m from the report")}",
            color: AppColors.success,
          ),
        if (report.assignedWorkerName != null)
          InfoRow(
            icon: Icons.engineering_outlined,
            text: "${tr("Field worker")}: ${report.assignedWorkerName}",
          ),
      ],
    );
  }
}
