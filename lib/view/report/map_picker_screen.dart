import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-07: map opens centred on the auto-detected location; the user drags
/// the map (pin stays in the centre) or taps anywhere to set the location.
/// Address and ward update when the pin moves; outside the municipality
/// boundary a warning is shown. Uses OpenStreetMap (no API key needed).
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final MapController mapController = MapController();
  late LatLng pin;

  @override
  void initState() {
    super.initState();
    final d = context.read<ReportViewModel>().draft!;
    pin = d.hasLocation
        ? LatLng(d.latitude!, d.longitude!)
        : const LatLng(AppRules.defaultLat, AppRules.defaultLng);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final inside = AppRules.isInsideMunicipality(pin.latitude, pin.longitude);

    return Scaffold(
      appBar: AppBar(title: const Text("Set location")),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: pin,
              initialZoom: 17,
              onTap: (tapPosition, point) {
                setState(() => pin = point);
                mapController.move(point, mapController.camera.zoom);
              },
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture) setState(() => pin = camera.center);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.urbaneye.app',
              ),
            ],
          ),
          // pin fixed in the middle of the map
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
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${pin.latitude.toStringAsFixed(5)}, ${pin.longitude.toStringAsFixed(5)}",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (!inside)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          "Outside Kathmandu Metropolitan City boundary",
                          style: TextStyle(color: AppColors.warning),
                        ),
                      ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: "Use this location",
                      loading: vm.locationLoading,
                      onPressed: () async {
                        await vm.setPinLocation(pin.latitude, pin.longitude);
                        if (!context.mounted) return;
                        if (vm.outsideBoundary) {
                          showToast("Warning: location is outside the municipality");
                        }
                        Navigator.pop(context);
                      },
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
