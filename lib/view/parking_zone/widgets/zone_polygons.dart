import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/parking_zone_model.dart';

/// US-20.1: no-parking zones drawn as red areas on any map.
class ZonePolygons extends StatelessWidget {
  final List<ParkingZoneModel> zones;

  const ZonePolygons({super.key, required this.zones});

  @override
  Widget build(BuildContext context) {
    return PolygonLayer(
      polygons: [
        for (final z in zones)
          if (z.points.length >= 3)
            Polygon(
              points: z.points.map((p) => LatLng(p.latitude, p.longitude)).toList(),
              color: AppColors.danger.withValues(alpha: 0.25),
              borderColor: AppColors.danger,
              borderStrokeWidth: 2,
            ),
      ],
    );
  }
}
