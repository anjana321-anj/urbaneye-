import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/staff/widgets/ward_chip_selector.dart';
import 'package:urban_eye/view/truck/route_editor_screen.dart';
import 'package:urban_eye/view/truck/widgets/route_summary_tile.dart';
import 'package:urban_eye/view/truck/widgets/working_hours_fields.dart';
import 'package:urban_eye/viewmodel/truck_view_model.dart';

/// Add / edit a garbage truck and its route wards (US-27).
/// Sprint 6 - US-28: working hours and the route drawn on the map.
class TruckFormScreen extends StatefulWidget {
  final TruckModel? existing;

  const TruckFormScreen({super.key, this.existing});

  @override
  State<TruckFormScreen> createState() => _TruckFormScreenState();
}

class _TruckFormScreenState extends State<TruckFormScreen> {
  late TextEditingController numberController;
  late Set<int> wards;
  late String workStart; // US-28.2
  late String workEnd;
  late List<RoutePoint> route; // US-28.3

  @override
  void initState() {
    super.initState();
    numberController = TextEditingController(text: widget.existing?.truckNumber ?? "");
    wards = {...?widget.existing?.routeWards};
    workStart = widget.existing?.workStart ?? AppRules.defaultWorkStart;
    workEnd = widget.existing?.workEnd ?? AppRules.defaultWorkEnd;
    route = [...?widget.existing?.routePoints];
  }

  Future<void> _editRoute() async {
    final result = await Navigator.push<List<RoutePoint>>(
      context,
      MaterialPageRoute(builder: (context) => RouteEditorScreen(initial: route)),
    );
    if (result != null) setState(() => route = result);
  }

  @override
  void dispose() {
    numberController.dispose();
    super.dispose();
  }

  Future<void> _save(TruckViewModel vm) async {
    final e = widget.existing;
    final truck = TruckModel(
      id: e?.id ?? "",
      truckNumber: numberController.text,
      routeWards: wards.toList()..sort(),
      onDuty: e?.onDuty ?? false,
      driverId: e?.driverId,
      driverName: e?.driverName,
      tripId: e?.tripId,
      latitude: e?.latitude,
      longitude: e?.longitude,
      speed: e?.speed ?? 0,
      updatedAt: e?.updatedAt,
      routePoints: route,
      workStart: workStart,
      workEnd: workEnd,
    );
    final ok = await vm.saveTruck(truck);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: tr("Truck saved"));
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not save"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TruckViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? tr("Add truck") : widget.existing!.truckNumber),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(
            controller: numberController,
            label: "Truck number",
            hint: "e.g. BA 2 KHA 1234",
            prefixIcon: Icons.local_shipping_outlined,
          ),
          WardChipSelector(
            title: "Route wards",
            emptyHint: "Select the wards this truck collects from",
            selected: wards,
            onToggle: (ward) => setState(() {
              if (!wards.remove(ward)) wards.add(ward);
            }),
            onClear: () => setState(() => wards.clear()),
          ),
          WorkingHoursFields(
            start: workStart,
            end: workEnd,
            onStartChanged: (value) => setState(() => workStart = value),
            onEndChanged: (value) => setState(() => workEnd = value),
          ),
          RouteSummaryTile(stopCount: route.length, onTap: _editRoute),
          const SizedBox(height: 24),
          PrimaryButton(label: "Save truck", loading: vm.loading, onPressed: () => _save(vm)),
        ],
      ),
    );
  }
}
