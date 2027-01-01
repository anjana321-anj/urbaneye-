import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/road_closure_model.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/view/common/point_picker_screen.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/view/road_closure/widgets/closure_dates_card.dart';
import 'package:urban_eye/view/staff/widgets/ward_chip_selector.dart';
import 'package:urban_eye/viewmodel/road_closure_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 6 - US-39 (Road Admin): post a road closure with road name,
/// reason, start and end date. Citizens of the selected nearby wards get
/// a notification and the road is shown on the city map until the end date.
class RoadClosureFormScreen extends StatefulWidget {
  const RoadClosureFormScreen({super.key});

  @override
  State<RoadClosureFormScreen> createState() => _RoadClosureFormScreenState();
}

class _RoadClosureFormScreenState extends State<RoadClosureFormScreen> {
  final TextEditingController roadController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();
  DateTime start = DateTime.now();
  DateTime end = DateTime.now().add(const Duration(days: 3));
  int? ward;
  Set<int> nearby = {};
  LatLng? point;

  @override
  void dispose() {
    roadController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickPoint() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (context) => PointPickerScreen(title: "Closed road", initial: point),
      ),
    );
    if (result == null) return;
    setState(() => point = result);
    final place = await LocationService.reverseGeocode(result.latitude, result.longitude);
    if (!mounted) return;
    setState(() {
      if (roadController.text.trim().isEmpty && place.address.isNotEmpty) {
        roadController.text = place.address.split(',').first;
      }
      if (ward == null && place.ward != null) {
        ward = place.ward;
        nearby.add(place.ward!);
      }
    });
  }

  Future<void> _save(RoadClosureViewModel vm) async {
    if (point == null) {
      Fluttertoast.showToast(msg: tr("Mark the closed road on the map"));
      return;
    }
    final admin = context.read<UserViewModel>().currentUser!;
    final closure = RoadClosureModel(
      id: "",
      roadName: roadController.text,
      reason: reasonController.text,
      startDate: DateTime(start.year, start.month, start.day),
      endDate: DateTime(end.year, end.month, end.day),
      latitude: point!.latitude,
      longitude: point!.longitude,
      ward: ward ?? 0,
      nearbyWards: nearby.toList()..sort(),
      createdBy: admin.id,
      createdByName: admin.name,
      createdAt: DateTime.now(),
    );
    final ok = await vm.saveClosure(closure);
    if (!mounted) return;
    Fluttertoast.showToast(
      msg: ok ? tr("Closure posted - nearby wards are being notified") : tr(vm.error ?? "Failed"),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RoadClosureViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("Post road closure")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.place_outlined, color: AppColors.danger),
              title: Text(
                point == null
                    ? tr("Mark the road on the map")
                    : "${point!.latitude.toStringAsFixed(5)}, ${point!.longitude.toStringAsFixed(5)}",
              ),
              trailing: const Icon(Icons.map_outlined),
              onTap: _pickPoint,
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: roadController,
            label: "Road name",
            hint: "e.g. Tripureshwor - Thapathali road",
            prefixIcon: Icons.add_road,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: reasonController,
            label: "Reason",
            hint: "e.g. Drainage pipe repair",
            maxLines: 2,
            maxLength: 200,
          ),
          const SectionTitle("Dates"),
          ClosureDatesCard(
            start: start,
            end: end,
            onStartChanged: (value) => setState(() {
              start = value;
              if (end.isBefore(start)) end = start;
            }),
            onEndChanged: (value) => setState(() => end = value),
          ),
          const SizedBox(height: 12),
          WardDropdown(
            value: ward,
            label: "Ward of the road",
            onChanged: (value) => setState(() {
              ward = value;
              if (value != null) nearby.add(value);
            }),
          ),
          WardChipSelector(
            title: "Wards to alert",
            emptyHint: "Select the nearby wards whose citizens get the alert",
            selected: nearby,
            onToggle: (w) => setState(() {
              if (!nearby.remove(w)) nearby.add(w);
            }),
            onClear: () => setState(() => nearby.clear()),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: "Post and alert citizens",
            icon: Icons.campaign_outlined,
            loading: vm.loading,
            onPressed: () => _save(vm),
          ),
        ],
      ),
    );
  }
}
