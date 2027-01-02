import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/parking_zone_rules.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/parking_zone_model.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/osm_tile_layer.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/parking_zone/widgets/zone_polygons.dart';
import 'package:urban_eye/viewmodel/parking_zone_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 7 - US-20.2 (Parking Admin): add or edit a no-parking zone.
/// Tap the corners of the area on the map, then give it a name and rules.
class ParkingZoneEditorScreen extends StatefulWidget {
  final ParkingZoneModel? existing;

  const ParkingZoneEditorScreen({super.key, this.existing});

  @override
  State<ParkingZoneEditorScreen> createState() => _ParkingZoneEditorScreenState();
}

class _ParkingZoneEditorScreenState extends State<ParkingZoneEditorScreen> {
  late TextEditingController nameController;
  late TextEditingController rulesController;
  late List<LatLng> corners;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    nameController = TextEditingController(text: e?.name ?? "");
    rulesController = TextEditingController(text: e?.rules ?? "");
    corners = [...?e?.points.map((p) => LatLng(p.latitude, p.longitude))];
  }

  @override
  void dispose() {
    nameController.dispose();
    rulesController.dispose();
    super.dispose();
  }

  ParkingZoneModel _zone(String updatedBy) => ParkingZoneModel(
        id: widget.existing?.id ?? "",
        name: nameController.text,
        rules: rulesController.text,
        points: corners.map((p) => ParkingZonePoint(p.latitude, p.longitude)).toList(),
        updatedBy: updatedBy,
        updatedAt: DateTime.now(),
      );

  Future<void> _save(ParkingZoneViewModel vm) async {
    final admin = context.read<UserViewModel>().currentUser!;
    final ok = await vm.saveZone(_zone(admin.name));
    if (!mounted) return;
    Fluttertoast.showToast(msg: ok ? tr("Zone saved") : tr(vm.error ?? "Could not save"));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ParkingZoneViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? tr("Add no-parking zone") : widget.existing!.name),
        actions: [
          IconButton(
            tooltip: tr("Undo"),
            onPressed: corners.isEmpty ? null : () => setState(() => corners.removeLast()),
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: tr("Clear"),
            onPressed: corners.isEmpty ? null : () => setState(() => corners.clear()),
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 320,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: corners.isNotEmpty
                    ? corners.first
                    : const LatLng(AppRules.defaultLat, AppRules.defaultLng),
                initialZoom: 17,
                onTap: (tapPosition, point) => setState(() => corners.add(point)),
              ),
              children: [
                const OsmTileLayer(),
                ZonePolygons(zones: [_zone("")]),
                MarkerLayer(
                  markers: [
                    for (final c in corners)
                      Marker(
                        point: c,
                        width: 16,
                        height: 16,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  "${corners.length} ${tr("corners")} · ${tr("Tap the corners of the no-parking area")}",
                  style: const TextStyle(color: AppColors.textGrey),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: nameController,
                  label: "Zone name",
                  hint: "e.g. New Road gate",
                  prefixIcon: Icons.do_not_disturb_on_outlined,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: rulesController,
                  label: "Rules",
                  hint: "e.g. No parking 8 AM - 8 PM. Vehicles will be towed.",
                  maxLines: 3,
                  maxLength: ParkingZoneRules.maxRulesLength,
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: "Save zone",
                  icon: Icons.save_outlined,
                  loading: vm.loading,
                  onPressed: () => _save(vm),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
