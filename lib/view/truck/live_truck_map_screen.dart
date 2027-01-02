import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/osm_tile_layer.dart';
import 'package:urban_eye/view/common/widgets/shimmer_box.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/truck/widgets/truck_eta_card.dart';
import 'package:urban_eye/view/truck/widgets/truck_map_marker.dart';
import 'package:urban_eye/viewmodel/truck_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 6 - US-28 Live garbage truck tracking (citizen)
///  1. truck location updates at least every 30 seconds while on duty
///  2. only shared during working hours (driver side, TruckViewModel)
///  3. map shows the truck route and the estimated arrival time
/// Trucks of the citizen's ward are listed first.
class LiveTruckMapScreen extends StatefulWidget {
  const LiveTruckMapScreen({super.key});

  @override
  State<LiveTruckMapScreen> createState() => _LiveTruckMapScreenState();
}

class _LiveTruckMapScreenState extends State<LiveTruckMapScreen> {
  late final Stream<List<TruckModel>> _stream;
  final MapController mapController = MapController();
  String? selectedId;

  @override
  void initState() {
    super.initState();
    _stream = context.read<TruckViewModel>().watchLiveTrucks();
  }

  TruckModel? _selected(List<TruckModel> trucks) {
    for (final t in trucks) {
      if (t.id == selectedId) return t;
    }
    return trucks.isEmpty ? null : trucks.first;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserViewModel>().currentUser;
    final homeLat = user?.homeLatitude;
    final homeLng = user?.homeLongitude;
    final myWard = user?.homeWard;

    return Scaffold(
      appBar: AppBar(title: const TText("Garbage truck - live")),
      body: StreamBuilder<List<TruckModel>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerBox(height: 320, radius: 16),
            );
          }
          // trucks of my ward first
          final trucks = [...snapshot.data!]
            ..sort((a, b) {
              final am = a.routeWards.contains(myWard) ? 0 : 1;
              final bm = b.routeWards.contains(myWard) ? 0 : 1;
              return am.compareTo(bm);
            });
          if (trucks.isEmpty) {
            return const EmptyState(
              icon: Icons.local_shipping_outlined,
              title: "No truck is on duty now",
              message: "Trucks appear here during their working hours while the driver shares the location.",
            );
          }
          final selected = _selected(trucks)!;

          return Stack(
            children: [
              FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  initialCenter: LatLng(selected.latitude!, selected.longitude!),
                  initialZoom: 14.5,
                ),
                children: [
                  const OsmTileLayer(),
                  PolylineLayer(
                    polylines: [
                      if (selected.routePoints.length > 1)
                        Polyline(
                          points: selected.routePoints
                              .map((p) => LatLng(p.latitude, p.longitude))
                              .toList(),
                          strokeWidth: 5,
                          color: AppColors.success.withValues(alpha: 0.7),
                        ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      if (homeLat != null && homeLng != null)
                        Marker(
                          point: LatLng(homeLat, homeLng),
                          width: 36,
                          height: 36,
                          child: const Icon(Icons.home, color: AppColors.primary, size: 32),
                        ),
                      for (final t in trucks)
                        Marker(
                          point: LatLng(t.latitude!, t.longitude!),
                          width: 44,
                          height: 44,
                          child: TruckMapMarker(
                            selected: t.id == selected.id,
                            onTap: () => setState(() => selectedId = t.id),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 16,
                child: TruckEtaCard(
                  truck: selected,
                  homeLatitude: homeLat,
                  homeLongitude: homeLng,
                  servesMyWard: myWard == null || selected.routeWards.contains(myWard),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: FloatingActionButton.small(
                  heroTag: "center_truck",
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: () => mapController.move(
                    LatLng(selected.latitude!, selected.longitude!),
                    15,
                  ),
                  child: const Icon(Icons.center_focus_strong),
                ),
              ),
              const Positioned(
                top: 12,
                left: 12,
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: TText(
                      "Updates every 30 seconds",
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
