import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/view/report/map_picker_screen.dart';
import 'package:urban_eye/view/report/widgets/boundary_warning.dart';
import 'package:urban_eye/view/report/widgets/location_summary.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-06: lat, lng, ward and nearest address are filled automatically;
/// if GPS is off the user can turn it on or set the location manually.
/// US-07: "Adjust on map" opens the pin-drop screen.
class LocationSection extends StatelessWidget {
  const LocationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;
    final gpsOff = (vm.locationError ?? "").contains("GPS");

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
                LocationSummary(
                  loading: vm.locationLoading,
                  address: draft.hasLocation ? draft.address : null,
                  latitude: draft.latitude,
                  longitude: draft.longitude,
                  error: vm.locationError,
                ),
                if (vm.outsideBoundary) const BoundaryWarning(),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: vm.locationLoading ? null : vm.detectLocation,
                      icon: const Icon(Icons.my_location),
                      label: const TText("Use my location"),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const MapPickerScreen()),
                      ),
                      icon: const Icon(Icons.edit_location_alt_outlined),
                      label: Text(tr(draft.hasLocation ? "Adjust on map" : "Set on map")),
                    ),
                    if (gpsOff)
                      TextButton.icon(
                        onPressed: LocationService.openLocationSettings,
                        icon: const Icon(Icons.settings),
                        label: const TText("Turn on GPS"),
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
