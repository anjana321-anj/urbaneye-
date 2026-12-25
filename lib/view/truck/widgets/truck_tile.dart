import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// One garbage truck: number, route wards, on-duty state.
/// Shows edit/delete for the admin or "Start duty" for the driver.
class TruckTile extends StatelessWidget {
  final TruckModel truck;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onStartDuty;

  const TruckTile({
    super.key,
    required this.truck,
    this.onEdit,
    this.onDelete,
    this.onStartDuty,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.success.withValues(alpha: 0.12),
          child: const Icon(Icons.local_shipping, color: AppColors.success),
        ),
        title: Text(truck.truckNumber, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${tr("Route wards")}: ${truck.routeWards.join(', ')}"),
            Text("${tr("Working hours")}: ${truck.workingHours}"),
            const SizedBox(height: 4),
            truck.onDuty
                ? Pill(
                    "${tr("On duty")} · ${truck.driverName ?? ''}",
                    color: AppColors.success,
                    icon: Icons.gps_fixed,
                  )
                : const Pill("Off duty", color: AppColors.textGrey),
          ],
        ),
        isThreeLine: true,
        trailing: onStartDuty != null
            ? FilledButton(onPressed: onStartDuty, child: Text(tr("Start duty")))
            : (onEdit != null
                ? PopupMenuButton<String>(
                    onSelected: (value) => value == 'edit' ? onEdit!() : onDelete?.call(),
                    itemBuilder: (context) => [
                      PopupMenuItem(value: 'edit', child: Text(tr("Edit"))),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(tr("Remove"), style: const TextStyle(color: AppColors.danger)),
                      ),
                    ],
                  )
                : null),
      ),
    );
  }
}
