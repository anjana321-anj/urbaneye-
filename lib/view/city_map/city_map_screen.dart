import 'package:flutter/material.dart';
import 'package:urban_eye/view/alerts/road_alerts_screen.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/city_map/widgets/closure_map_marker.dart';
import 'package:urban_eye/view/city_map/widgets/map_layer_panel.dart';
import 'package:urban_eye/view/city_map/widgets/map_legend.dart';
import 'package:urban_eye/view/city_map/widgets/map_report_sheet.dart';
import 'package:urban_eye/view/city_map/widgets/report_map_marker.dart';
import 'package:urban_eye/view/common/widgets/osm_tile_layer.dart';
import 'package:urban_eye/view/common/widgets/shimmer_box.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/flood_area/widgets/flood_area_sheet.dart';
import 'package:urban_eye/view/parking_zone/widgets/zone_info_sheet.dart';
import 'package:urban_eye/view/parking_zone/widgets/zone_polygons.dart';
import 'package:urban_eye/view/streetlight_map/streetlight_map_screen.dart';
import 'package:urban_eye/view/road_closure/widgets/closure_map_sheet.dart';
import 'package:urban_eye/viewmodel/map_view_model.dart';

/// Main city map (Sprint 5)
/// US-40 Road condition layer: markers coloured by severity, resolved
///       reports removed, layer can be turned on or off
/// US-44 Waterlogging reports shown on the map for 24 hours
/// Sprint 6:
/// US-39 Closed roads shown until their end date
/// US-45 Flood-prone areas (circles), layer can be turned on or off
/// Sprint 7:
/// US-20 No-parking zones as red areas; tap a zone for its name and rules
/// US-33 Street light status map (app bar icon)
class CityMapScreen extends StatefulWidget {
  const CityMapScreen({super.key});

  @override
  State<CityMapScreen> createState() => _CityMapScreenState();
}

class _CityMapScreenState extends State<CityMapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<MapViewModel>().loadLayers(),
    );
  }

  void _openReport(ReportModel report) {
    showMapReportSheet(context, report);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MapViewModel>();

    final markers = <Marker>[
      for (final r in vm.roadReports)
        Marker(
          point: LatLng(r.latitude, r.longitude),
          width: 40,
          height: 40,
          child: ReportMapMarker.road(report: r, onTap: () => _openReport(r)),
        ),
      for (final r in vm.waterReports)
        Marker(
          point: LatLng(r.latitude, r.longitude),
          width: 40,
          height: 40,
          child: ReportMapMarker.water(report: r, onTap: () => _openReport(r)),
        ),
      for (final c in vm.closures)
        Marker(
          point: LatLng(c.latitude, c.longitude),
          width: 38,
          height: 38,
          child: ClosureMapMarker(onTap: () => showClosureMapSheet(context, c)),
        ),
      for (final z in vm.zones)
        if (z.points.length >= 3)
          Marker(
            point: LatLng(z.centre.latitude, z.centre.longitude),
            width: 30,
            height: 30,
            child: GestureDetector(
              onTap: () => showZoneInfoSheet(context, z),
              child: const Icon(Icons.do_not_disturb_on, color: AppColors.danger, size: 26),
            ),
          ),
      for (final a in vm.floodAreas)
        Marker(
          point: LatLng(a.latitude, a.longitude),
          width: 34,
          height: 34,
          child: GestureDetector(
            onTap: () => showFloodAreaSheet(context, a),
            child: const Icon(Icons.flood, color: AppColors.info, size: 30),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const TText("City Map"),
        actions: [
          IconButton(
            tooltip: "Road alerts",
            icon: const Icon(Icons.campaign_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RoadAlertsScreen()),
            ),
          ),
          IconButton(
            tooltip: tr("Street lights"),
            icon: const Icon(Icons.lightbulb_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const StreetlightMapScreen()),
            ),
          ),
          IconButton(
            onPressed: vm.loadLayers,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: const LatLng(AppRules.defaultLat, AppRules.defaultLng),
              initialZoom: 13.5,
              // US-20.3 tap inside a no-parking zone
              onTap: (tapPosition, point) {
                final zone = vm.zoneAt(point.latitude, point.longitude);
                if (zone != null) showZoneInfoSheet(context, zone);
              },
            ),
            children: [
              const OsmTileLayer(),
              ZonePolygons(zones: vm.zones), // US-20 red no-parking areas
              // US-45 flood-prone areas as blue circles
              CircleLayer(
                circles: [
                  for (final a in vm.floodAreas)
                    CircleMarker(
                      point: LatLng(a.latitude, a.longitude),
                      radius: a.radiusMeters,
                      useRadiusInMeter: true,
                      color: AppColors.info.withValues(alpha: 0.2),
                      borderColor: AppColors.info,
                      borderStrokeWidth: 2,
                    ),
                ],
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          const Positioned(top: 12, left: 12, right: 12, child: MapLayerPanel()),
          const Positioned(bottom: 16, left: 12, child: MapLegend()),
          if (vm.loading)
            const Positioned(
              top: 80,
              left: 0,
              right: 0,
              child: Center(child: ShimmerBox(height: 28, width: 160, radius: 14)),
            ),
        ],
      ),
    );
  }
}
