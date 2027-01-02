import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/building_permit_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// US-51.2: Approved (green), Under review (orange), Expired / Cancelled (red).
class PermitStatusPill extends StatelessWidget {
  final String status;

  const PermitStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case BuildingPermitModel.approved:
        return Pill(status, color: AppColors.success, icon: Icons.verified_outlined);
      case BuildingPermitModel.underReview:
        return Pill(status, color: AppColors.warning, icon: Icons.hourglass_top);
      default:
        return Pill(status, color: AppColors.danger, icon: Icons.gpp_bad_outlined);
    }
  }
}
