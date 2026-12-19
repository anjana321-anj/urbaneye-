import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/timeline_entry.dart';

/// Extra event outside the 5 main stages: rejected (with reason),
/// withdrawn, forwarded to police, merged.
class TimelineEventCard extends StatelessWidget {
  final TimelineEntry entry;

  const TimelineEventCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = ReportStatus.color(entry.status);
    final remark = entry.remark ?? '';

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      width: double.infinity,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ReportStatus.label(entry.status),
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
          if (remark.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(entry.status == ReportStatus.rejected ? "${tr("Reason")}: $remark" : remark),
          ],
          const SizedBox(height: 4),
          Text(
            "${DateFormat('d MMM yyyy, h:mm a').format(entry.at)} · ${tr(entry.byName)}",
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}
