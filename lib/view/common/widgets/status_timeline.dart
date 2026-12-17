import 'package:flutter/material.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/view/common/widgets/timeline_event_card.dart';
import 'package:urban_eye/view/common/widgets/timeline_row.dart';

/// US-12: Submitted → Verified → Assigned → In Progress → Resolved.
/// Each completed stage shows date, time and who updated it.
/// Rejected reports show the reason for rejection.
class StatusTimeline extends StatelessWidget {
  final ReportModel report;

  const StatusTimeline({super.key, required this.report});

  static const List<String> _extraEvents = [
    ReportStatus.rejected,
    ReportStatus.withdrawn,
    ReportStatus.forwarded,
    ReportStatus.merged,
  ];

  TimelineEntry? _latest(String status) {
    TimelineEntry? found;
    for (final t in report.timeline) {
      if (t.status == status) found = t;
    }
    return found;
  }

  @override
  Widget build(BuildContext context) {
    const stages = ReportStatus.timelineStages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < stages.length; i++)
          TimelineRow(
            title: ReportStatus.label(stages[i]),
            entry: _latest(stages[i]),
            color: ReportStatus.color(stages[i]),
            isLast: i == stages.length - 1,
          ),
        for (final e in report.timeline)
          if (_extraEvents.contains(e.status)) TimelineEventCard(entry: e),
      ],
    );
  }
}
