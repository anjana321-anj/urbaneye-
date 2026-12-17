import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/view/report/widgets/map_pin_card.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-07: the map opens on the detected location; the user drags the map
/// (the pin stays in the centre) or taps to move it. Address and ward are
/// updated; outside the municipality a warning is shown.
/// Uses OpenStreetMap, so no API key is needed.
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
    final draft = context.read<ReportViewModel>().draft!;
    pin = draft.hasLocation
        ? LatLng(draft.latitude!, draft.longitude!)
        : const LatLng(AppRules.defaultLat, AppRules.defaultLng);
  }

  Future<void> _confirm(ReportViewModel vm) async {
    await vm.setPinLocation(pin.latitude, pin.longitude);
    if (!mounted) return;
    if (vm.outsideBoundary) {
      Fluttertoast.showToast(msg: tr("Warning: location is outside the municipality"));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("Set location")),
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
            child: MapPinCard(
              latitude: pin.latitude,
              longitude: pin.longitude,
              inside: AppRules.isInsideMunicipality(pin.latitude, pin.longitude),
              loading: vm.locationLoading,
              onConfirm: () => _confirm(vm),
            ),
          ),
        ],
      ),
    );
  }
}
