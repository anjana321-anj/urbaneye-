import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';

/// US-12: Submitted → Verified → Assigned → In Progress → Resolved.
/// Each completed stage shows date, time and who updated it.
/// Rejected reports show the reason for rejection.
class StatusTimeline extends StatelessWidget {
  final ReportModel report;

  const StatusTimeline({super.key, required this.report});

  TimelineEntry? _latest(String status) {
    TimelineEntry? found;
    for (final t in report.timeline) {
      if (t.status == status) found = t;
    }
    return found;
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];

    for (int i = 0; i < ReportStatus.timelineStages.length; i++) {
      final stage = ReportStatus.timelineStages[i];
      final entry = _latest(stage);
      rows.add(_TimelineRow(
        title: ReportStatus.label(stage),
        entry: entry,
        done: entry != null,
        color: ReportStatus.color(stage),
        isLast: i == ReportStatus.timelineStages.length - 1,
      ));
    }

    // extra events that are not one of the five main stages
    final extras = report.timeline.where((t) => [
          ReportStatus.rejected,
          ReportStatus.withdrawn,
          ReportStatus.forwarded,
          ReportStatus.merged,
        ].contains(t.status));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...rows,
        for (final e in extras)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(
              color: ReportStatus.color(e.status).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: ReportStatus.color(e.status).withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ReportStatus.label(e.status),
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: ReportStatus.color(e.status))),
                const SizedBox(height: 4),
                if (e.remark != null && e.remark!.isNotEmpty)
                  Text(
                    e.status == ReportStatus.rejected
                        ? "Reason: ${e.remark}"
                        : e.remark!,
                  ),
                const SizedBox(height: 4),
                Text(
                  "${DateFormat('d MMM yyyy, h:mm a').format(e.at)} · ${e.byName}",
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final String title;
  final TimelineEntry? entry;
  final bool done;
  final Color color;
  final bool isLast;

  const _TimelineRow({
    required this.title,
    required this.entry,
    required this.done,
    required this.color,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  height: 22,
                  width: 22,
                  decoration: BoxDecoration(
                    color: done ? color : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: done ? color : AppColors.border, width: 2),
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: done ? color : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: done ? AppColors.textDark : AppColors.textGrey)),
                  if (entry != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      "${DateFormat('d MMM yyyy, h:mm a').format(entry!.at)} · ${entry!.byName}",
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textGrey),
                    ),
                    if (entry!.remark != null && entry!.remark!.isNotEmpty)
                      Text(entry!.remark!,
                          style: const TextStyle(fontSize: 12.5)),
                  ] else
                    const Text("Pending",
                        style:
                            TextStyle(fontSize: 12, color: AppColors.textGrey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
