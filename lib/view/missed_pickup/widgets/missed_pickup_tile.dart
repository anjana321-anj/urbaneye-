import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/missed_pickup_model.dart';
import 'package:urban_eye/view/missed_pickup/widgets/missed_pickup_status_pill.dart';

/// US-29.2: one complaint in the Waste Admin list.
class MissedPickupTile extends StatelessWidget {
  final MissedPickupModel complaint;
  final VoidCallback? onReschedule;

  const MissedPickupTile({super.key, required this.complaint, this.onReschedule});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "${tr("Ward")} ${complaint.ward} · ${complaint.citizenName}",
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                MissedPickupStatusPill(complaint: complaint),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              "${tr("Missed")}: ${tr(complaint.scheduledDay)} ${DateFormat('d MMM').format(complaint.scheduledDate)} (${complaint.scheduledSlot})",
            ),
            Text(
              complaint.address,
              style: const TextStyle(color: AppColors.textGrey),
            ),
            if (complaint.note.isNotEmpty)
              Text(
                "\"${complaint.note}\"",
                style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5),
              ),
            if (complaint.rescheduledFor != null)
              Text(
                "${tr("New pickup")}: ${DateFormat('EEE, d MMM - h:mm a').format(complaint.rescheduledFor!)}"
                " · ${complaint.handledBy ?? ''}",
                style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w600),
              ),
            if (onReschedule != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onReschedule,
                  icon: const Icon(Icons.edit_calendar_outlined),
                  label: Text(complaint.isOpen ? tr("Reschedule") : tr("Change time")),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
