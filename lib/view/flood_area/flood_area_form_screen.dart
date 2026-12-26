import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/osm_tile_layer.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/flood_area/widgets/radius_slider.dart';
import 'package:urban_eye/viewmodel/flood_area_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 6 - US-45.2 (Water & Drainage Admin): tap the map to place a
/// flood-prone area, set its size and name.
class FloodAreaFormScreen extends StatefulWidget {
  const FloodAreaFormScreen({super.key});

  @override
  State<FloodAreaFormScreen> createState() => _FloodAreaFormScreenState();
}

class _FloodAreaFormScreenState extends State<FloodAreaFormScreen> {
  final TextEditingController nameController = TextEditingController();
  LatLng centre = const LatLng(AppRules.defaultLat, AppRules.defaultLng);
  double radius = 200;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> _save(FloodAreaViewModel vm) async {
    final admin = context.read<UserViewModel>().currentUser!;
    final ok = await vm.addArea(
      name: nameController.text,
      latitude: centre.latitude,
      longitude: centre.longitude,
      radiusMeters: radius,
      admin: admin,
    );
    if (!mounted) return;
    Fluttertoast.showToast(msg: ok ? tr("Flood-prone area added") : tr(vm.error ?? "Failed"));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FloodAreaViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("Add flood-prone area")),
      body: Column(
        children: [
          SizedBox(
            height: 300,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: centre,
                initialZoom: 14.5,
                onTap: (tapPosition, point) => setState(() => centre = point),
              ),
              children: [
                const OsmTileLayer(),
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: centre,
                      radius: radius,
                      useRadiusInMeter: true,
                      color: AppColors.info.withValues(alpha: 0.25),
                      borderColor: AppColors.info,
                      borderStrokeWidth: 2,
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
                const TText(
                  "Tap the map to move the area.",
                  style: TextStyle(color: AppColors.textGrey),
                ),
                const SizedBox(height: 8),
                RadiusSlider(value: radius, onChanged: (value) => setState(() => radius = value)),
                AppTextField(
                  controller: nameController,
                  label: "Area name",
                  hint: "e.g. Balkhu chowk",
                  prefixIcon: Icons.flood_outlined,
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: "Save area",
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
