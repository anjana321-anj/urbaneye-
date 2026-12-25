import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/missed_pickup_model.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/missed_pickup/missed_pickup_form_screen.dart';
import 'package:urban_eye/view/missed_pickup/widgets/missed_pickup_status_pill.dart';
import 'package:urban_eye/viewmodel/missed_pickup_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-29 on the collection schedule screen.
/// The "Truck did not come?" button appears only after a collection slot
/// has ended (US-29.1). The latest complaint and its status are shown.
class MissedPickupCard extends StatefulWidget {
  final ScheduleModel? schedule;
  final int? ward;

  const MissedPickupCard({super.key, required this.schedule, required this.ward});

  @override
  State<MissedPickupCard> createState() => _MissedPickupCardState();
}

class _MissedPickupCardState extends State<MissedPickupCard> {
  Stream<List<MissedPickupModel>>? _stream;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserViewModel>().currentUser;
    if (user != null) {
      _stream = context.read<MissedPickupViewModel>().watchMine(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final passed = MissedPickupViewModel.lastPassedSlot(widget.schedule, DateTime.now());

    return StreamBuilder<List<MissedPickupModel>>(
      stream: _stream,
      builder: (context, snapshot) {
        final mine = snapshot.data ?? <MissedPickupModel>[];
        final latest = mine.isEmpty ? null : mine.first;
        final alreadySent = passed != null &&
            mine.any((c) =>
                DateUtils.isSameDay(c.scheduledDate, passed.date));

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.report_gmailerrorred, color: AppColors.danger),
                    SizedBox(width: 8),
                    Expanded(
                      child: TText(
                        "Truck did not come?",
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (passed == null || widget.ward == null)
                  const TText(
                    "You can complain after a collection time has passed.",
                    style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                  )
                else if (alreadySent)
                  Text(
                    "${tr("Complaint sent for")} ${tr(passed.slot.day)} ${passed.slot.timeSlot}",
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                  )
                else
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              MissedPickupFormScreen(passed: passed, ward: widget.ward!),
                        ),
                      ),
                      icon: const Icon(Icons.campaign_outlined),
                      label: Text(
                        "${tr("Report missed pickup")} (${tr(passed.slot.day)} ${passed.slot.timeSlot})",
                      ),
                    ),
                  ),
                if (latest != null) ...[
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "${tr("Last complaint")}: ${tr(latest.scheduledDay)} ${DateFormat('d MMM').format(latest.scheduledDate)}",
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      MissedPickupStatusPill(complaint: latest),
                    ],
                  ),
                  if (latest.rescheduledFor != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        "${tr("New pickup")}: ${DateFormat('EEE, d MMM - h:mm a').format(latest.rescheduledFor!)}"
                        "${latest.adminNote == null ? '' : '\n${latest.adminNote}'}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
