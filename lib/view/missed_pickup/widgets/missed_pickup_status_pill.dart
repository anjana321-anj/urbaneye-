import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/missed_pickup_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// US-29: "Waiting for Waste Admin" or "Rescheduled".
class MissedPickupStatusPill extends StatelessWidget {
  final MissedPickupModel complaint;

  const MissedPickupStatusPill({super.key, required this.complaint});

  @override
  Widget build(BuildContext context) {
    return complaint.isOpen
        ? const Pill("Waiting for Waste Admin", color: AppColors.warning, icon: Icons.schedule)
        : const Pill("Rescheduled", color: AppColors.success, icon: Icons.event_available);
  }
}
