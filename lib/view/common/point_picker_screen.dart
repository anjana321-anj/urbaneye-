import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:latlong2/latlong.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/view/common/widgets/osm_tile_layer.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// Pick one place on the map (Sprint 6, used by admins for poles US-32,
/// road closures US-39 and flood-prone areas US-45).
/// Drag the map (the pin stays in the centre) or tap; returns a LatLng.
class PointPickerScreen extends StatefulWidget {
  final String title;
  final LatLng? initial;

  const PointPickerScreen({super.key, required this.title, this.initial});

  @override
  State<PointPickerScreen> createState() => _PointPickerScreenState();
}

class _PointPickerScreenState extends State<PointPickerScreen> {
  final MapController mapController = MapController();
  late LatLng pin;
  bool locating = false;

  @override
  void initState() {
    super.initState();
    pin = widget.initial ?? const LatLng(AppRules.defaultLat, AppRules.defaultLng);
  }

  Future<void> _myLocation() async {
    setState(() => locating = true);
    try {
      final result = await LocationService.getCurrentLocation();
      final point = LatLng(result.latitude, result.longitude);
      setState(() => pin = point);
      mapController.move(point, 17);
    } on Exception catch (e) {
      Fluttertoast.showToast(msg: tr(e.toString().replaceFirst("Exception: ", "")));
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(widget.title)),
        actions: [
          IconButton(
            tooltip: tr("My location"),
            onPressed: locating ? null : _myLocation,
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: pin,
              initialZoom: 16,
              onTap: (tapPosition, point) {
                setState(() => pin = point);
                mapController.move(point, mapController.camera.zoom);
              },
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture) setState(() => pin = camera.center);
              },
            ),
            children: const [OsmTileLayer()],
          ),
          const IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Icon(Icons.location_pin, size: 48, color: AppColors.danger),
              ),
            ),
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
                      "${pin.latitude.toStringAsFixed(5)}, ${pin.longitude.toStringAsFixed(5)}",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    const TText(
                      "Drag the map or tap to move the pin",
                      style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 10),
                    PrimaryButton(
                      label: "Use this place",
                      icon: Icons.check,
                      onPressed: () => Navigator.pop(context, pin),
                    ),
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
