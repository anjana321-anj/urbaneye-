import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/osm_tile_layer.dart';
import 'package:urban_eye/view/common/widgets/shimmer_box.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/streetlight_map/widgets/pole_status_legend.dart';
import 'package:urban_eye/view/streetlight_map/widgets/pole_status_marker.dart';
import 'package:urban_eye/view/streetlight_map/widgets/pole_status_sheet.dart';
import 'package:urban_eye/viewmodel/pole_view_model.dart';

/// Sprint 7 - US-33 Streetlight status map
///  1. working lights are green, faulty yellow, under repair orange
///  2. tapping a pole shows its ID, status and last repair date
///  3. the map updates as soon as the admin changes a status (live stream)
class StreetlightMapScreen extends StatefulWidget {
  const StreetlightMapScreen({super.key});

  @override
  State<StreetlightMapScreen> createState() => _StreetlightMapScreenState();
}

class _StreetlightMapScreenState extends State<StreetlightMapScreen> {
  late final Stream<List<PoleModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<PoleViewModel>().watchPoles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TText("Street lights")),
      body: StreamBuilder<List<PoleModel>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerBox(height: 320, radius: 16),
            );
          }
          final poles = snapshot.data!;
          if (poles.isEmpty) {
            return const EmptyState(
              icon: Icons.lightbulb_outline,
              title: "No street lights on the map yet",
              message: "The Streetlight Admin adds poles with their QR codes.",
            );
          }
          return Stack(
            children: [
              FlutterMap(
                options: const MapOptions(
                  initialCenter: LatLng(AppRules.defaultLat, AppRules.defaultLng),
                  initialZoom: 14,
                ),
                children: [
                  const OsmTileLayer(),
                  MarkerLayer(
                    markers: [
                      for (final pole in poles)
                        Marker(
                          point: LatLng(pole.latitude, pole.longitude),
                          width: 32,
                          height: 32,
                          child: PoleStatusMarker(
                            pole: pole,
                            onTap: () => showPoleStatusSheet(context, pole),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Positioned(bottom: 16, left: 12, child: PoleStatusLegend(poles: poles)),
            ],
          );
        },
      ),
    );
  }
}
