import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/streetlight_map/widgets/pole_status_style.dart';

/// US-33.2: tapping a pole shows its ID, status and last repair date.
Future<void> showPoleStatusSheet(BuildContext context, PoleModel pole) {
  final format = DateFormat('d MMM yyyy');
  return showModalBottomSheet(
    context: context,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PoleStatusStyle.iconOf(pole.status),
                  color: PoleStatusStyle.colorOf(pole.status), size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  pole.poleId,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                ),
              ),
              Pill(PoleModel.statusLabel(pole.status), color: PoleStatusStyle.colorOf(pole.status)),
            ],
          ),
          const SizedBox(height: 12),
          Text("${tr("Ward")} ${pole.ward}${pole.address.isEmpty ? '' : ' · ${pole.address}'}"),
          const SizedBox(height: 6),
          Text(
            "${tr("Last repair")}: ${pole.lastRepairAt == null ? tr("No repair recorded") : format.format(pole.lastRepairAt!)}",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (pole.statusUpdatedAt != null)
            Text(
              "${tr("Status updated")}: ${DateFormat('d MMM, h:mm a').format(pole.statusUpdatedAt!)}",
              style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
            ),
        ],
      ),
    ),
  );
}
