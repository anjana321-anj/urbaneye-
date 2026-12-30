import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/parking_zone_model.dart';

/// US-20: one no-parking zone in the Parking Admin list.
class ZoneTile extends StatelessWidget {
  final ParkingZoneModel zone;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ZoneTile({super.key, required this.zone, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.danger.withValues(alpha: 0.12),
          child: const Icon(Icons.do_not_disturb_on_outlined, color: AppColors.danger),
        ),
        title: Text(zone.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          "${zone.rules}\n${zone.points.length} ${tr("corners")}",
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: tr("Remove"),
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, color: AppColors.textGrey),
        ),
      ),
    );
  }
}
