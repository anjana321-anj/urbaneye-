import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/viewmodel/map_view_model.dart';

/// Turn the map layers on or off (US-40.3).
class MapLayerPanel extends StatelessWidget {
  const MapLayerPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MapViewModel>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Wrap(
          spacing: 8,
          children: [
            FilterChip(
              avatar: const Icon(Icons.add_road, size: 18, color: AppColors.textDark),
              label: Text("${tr("Road conditions")} (${vm.showRoad ? vm.roadReports.length : 0})"),
              selected: vm.showRoad,
              onSelected: vm.toggleRoad,
            ),
            FilterChip(
              avatar: const Icon(Icons.water, size: 18, color: AppColors.accent),
              label: Text("${tr("Waterlogging (24 h)")} (${vm.showWater ? vm.waterReports.length : 0})"),
              selected: vm.showWater,
              onSelected: vm.toggleWater,
            ),
            FilterChip(
              avatar: const Icon(Icons.do_not_disturb_on_outlined, size: 18, color: AppColors.danger),
              label: Text("${tr("No-parking zones")} (${vm.zoneCount})"),
              selected: vm.showZones,
              onSelected: vm.toggleZones,
            ),
          ],
        ),
      ),
    );
  }
}
