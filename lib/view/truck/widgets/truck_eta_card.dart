import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/services/geo_service.dart';
import 'package:urban_eye/viewmodel/truck_view_model.dart';

/// US-28.3: truck number, distance and estimated arrival time at home.
class TruckEtaCard extends StatelessWidget {
  final TruckModel truck;
  final double? homeLatitude;
  final double? homeLongitude;
  final bool servesMyWard;

  const TruckEtaCard({
    super.key,
    required this.truck,
    required this.homeLatitude,
    required this.homeLongitude,
    required this.servesMyWard,
  });

  @override
  Widget build(BuildContext context) {
    final hasHome = homeLatitude != null && homeLongitude != null;
    final eta = hasHome ? TruckViewModel.etaTo(truck, homeLatitude!, homeLongitude!) : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.success.withValues(alpha: 0.12),
              child: const Icon(Icons.local_shipping, color: AppColors.success),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    truck.truckNumber,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${tr("Route wards")}: ${truck.routeWards.join(', ')}",
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                  ),
                  Text(
                    "${tr("Updated")} ${DateFormat('h:mm:ss a').format(truck.updatedAt!)}",
                    style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                  if (!servesMyWard)
                    Text(
                      tr("This truck does not serve your ward"),
                      style: const TextStyle(fontSize: 12, color: AppColors.warning),
                    ),
                ],
              ),
            ),
            if (eta != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "~${eta.minutes} ${tr("min")}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    GeoService.formatDistance(eta.meters),
                    style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                ],
              )
            else
              SizedBox(
                width: 90,
                child: Text(
                  tr("Turn on the truck alert to see arrival time"),
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
