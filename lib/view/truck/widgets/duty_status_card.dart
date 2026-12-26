import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// Shown while the driver is on duty: truck, last shared time, stop button.
class DutyStatusCard extends StatelessWidget {
  final TruckModel truck;
  final DateTime? lastSent;
  final VoidCallback onStop;

  const DutyStatusCard({
    super.key,
    required this.truck,
    required this.lastSent,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.success.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.gps_fixed, color: AppColors.success),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "${tr("On duty")}: ${truck.truckNumber}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text("${tr("Route wards")}: ${truck.routeWards.join(', ')}"),
            const SizedBox(height: 4),
            Text("${tr("Working hours")}: ${truck.workingHours}"), // US-28.2
            const SizedBox(height: 4),
            Text(
              lastSent == null
                  ? tr("Waiting for GPS...")
                  : "${tr("Location shared at")} ${DateFormat('h:mm:ss a').format(lastSent!)}",
              style: const TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 8),
            const TText(
              "Keep this screen open while driving. Citizens see the truck live and are alerted when it is about 1 km or 10 minutes away. Sharing stops after working hours.",
              style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: "End duty",
              icon: Icons.stop_circle_outlined,
              color: AppColors.danger,
              onPressed: onStop,
            ),
          ],
        ),
      ),
    );
  }
}
