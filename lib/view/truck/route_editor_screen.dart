import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/view/common/widgets/osm_tile_layer.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// Sprint 6 - US-28.3: the Waste Admin taps the map to draw the truck
/// route stop by stop. Citizens see this route on the live map.
class RouteEditorScreen extends StatefulWidget {
  final List<RoutePoint> initial;

  const RouteEditorScreen({super.key, required this.initial});

  @override
  State<RouteEditorScreen> createState() => _RouteEditorScreenState();
}

class _RouteEditorScreenState extends State<RouteEditorScreen> {
  late List<LatLng> points;

  @override
  void initState() {
    super.initState();
    points = widget.initial.map((p) => LatLng(p.latitude, p.longitude)).toList();
  }

  void _save() {
    Navigator.pop(
      context,
      points.map((p) => RoutePoint(p.latitude, p.longitude)).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TText("Draw truck route"),
        actions: [
          IconButton(
            tooltip: tr("Undo"),
            onPressed: points.isEmpty ? null : () => setState(() => points.removeLast()),
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: tr("Clear"),
            onPressed: points.isEmpty ? null : () => setState(() => points.clear()),
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: points.isNotEmpty
                  ? points.first
                  : const LatLng(AppRules.defaultLat, AppRules.defaultLng),
              initialZoom: 14.5,
              onTap: (tapPosition, point) => setState(() => points.add(point)),
            ),
            children: [
              const OsmTileLayer(),
              PolylineLayer(
                polylines: [
                  Polyline(points: points, strokeWidth: 5, color: AppColors.success),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (int i = 0; i < points.length; i++)
                    Marker(
                      point: points[i],
                      width: 26,
                      height: 26,
                      child: CircleAvatar(
                        backgroundColor: i == 0 ? AppColors.primaryDark : AppColors.success,
                        child: Text(
                          "${i + 1}",
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "${points.length} ${tr("stop(s)")} · ${tr("Tap the map in the order the truck drives")}",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    PrimaryButton(label: "Save route", icon: Icons.check, onPressed: _save),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
