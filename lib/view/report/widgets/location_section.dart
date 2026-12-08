import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/report/map_picker_screen.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-06: location filled automatically (lat, lng, ward, nearest address).
/// If GPS is off the user can turn it on or set the location manually.
/// US-07: "Adjust on map" opens the pin-drop screen.
class LocationSection extends StatelessWidget {
  const LocationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle("Location", subtitle: "Required"),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (vm.locationLoading)
                  const Row(
                    children: [
                      SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 10),
                      Text("Finding your location..."),
                    ],
                  )
                else if (draft.hasLocation)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.place, color: AppColors.danger),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(draft.address,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(
                              "${draft.latitude!.toStringAsFixed(5)}, ${draft.longitude!.toStringAsFixed(5)}",
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    vm.locationError ?? "Location not added yet",
                    style: TextStyle(
                        color: vm.locationError != null
                            ? AppColors.danger
                            : AppColors.textGrey),
                  ),
                if (vm.outsideBoundary)
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: AppColors.warning),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "This location is outside Kathmandu Metropolitan City. The report may not be handled.",
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: vm.locationLoading ? null : vm.detectLocation,
                      icon: const Icon(Icons.my_location),
                      label: const Text("Use my location"),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MapPickerScreen()),
                      ),
                      icon: const Icon(Icons.edit_location_alt_outlined),
                      label: Text(draft.hasLocation
                          ? "Adjust on map"
                          : "Set on map"),
                    ),
                    if (vm.locationError != null &&
                        vm.locationError!.contains("GPS"))
                      TextButton.icon(
                        onPressed: LocationService.openLocationSettings,
                        icon: const Icon(Icons.settings),
                        label: const Text("Turn on GPS"),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        WardDropdown(
          value: draft.ward,
          label: "Ward number (auto-filled when found)",
          onChanged: vm.setWard,
        ),
      ],
    );
  }
}
