import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/parking_zone_model.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// US-20.3: tapping a zone shows its name and rules.
Future<void> showZoneInfoSheet(BuildContext context, ParkingZoneModel zone) {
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
              const Icon(Icons.do_not_disturb_on, color: AppColors.danger, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  zone.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const TText(
            "No-parking zone",
            style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(zone.rules, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 12),
          const TText(
            "Saw a vehicle parked here? Report it under Illegal Parking.",
            style: TextStyle(color: AppColors.textGrey, fontSize: 12.5),
          ),
        ],
      ),
    ),
  );
}
