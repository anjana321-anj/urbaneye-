import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/view/common/point_picker_screen.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/view/pole/widgets/pole_qr_card.dart';
import 'package:urban_eye/viewmodel/pole_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 6 - US-32 (Streetlight Admin): add a pole with its ID, ward and
/// map position. After saving, its QR code can be printed.
/// Sprint 7 - US-33: status and last repair date for the street light map.
class PoleFormScreen extends StatefulWidget {
  final PoleModel? existing;

  const PoleFormScreen({super.key, this.existing});

  @override
  State<PoleFormScreen> createState() => _PoleFormScreenState();
}

class _PoleFormScreenState extends State<PoleFormScreen> {
  late TextEditingController idController;
  late TextEditingController addressController;
  int? ward;
  LatLng? point;
  PoleModel? saved;
  late String status; // US-33 (Sprint 7)
  DateTime? lastRepairAt;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    idController = TextEditingController(text: e?.poleId ?? "");
    addressController = TextEditingController(text: e?.address ?? "");
    ward = e?.ward;
    point = e == null ? null : LatLng(e.latitude, e.longitude);
    saved = e;
    status = e?.status ?? PoleModel.working;
    lastRepairAt = e?.lastRepairAt;
  }

  Future<void> _pickRepairDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: lastRepairAt ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => lastRepairAt = picked);
  }

  @override
  void dispose() {
    idController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> _pickPoint() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (context) => PointPickerScreen(title: "Pole location", initial: point),
      ),
    );
    if (result == null) return;
    setState(() => point = result);
    final place = await LocationService.reverseGeocode(result.latitude, result.longitude);
    if (!mounted) return;
    setState(() {
      if (addressController.text.trim().isEmpty) addressController.text = place.address;
      ward ??= place.ward;
    });
  }

  Future<void> _save(PoleViewModel vm) async {
    if (point == null) {
      Fluttertoast.showToast(msg: tr("Set the pole location on the map"));
      return;
    }
    final admin = context.read<UserViewModel>().currentUser!;
    final pole = PoleModel(
      poleId: idController.text,
      latitude: point!.latitude,
      longitude: point!.longitude,
      ward: ward ?? 0,
      address: addressController.text.trim(),
      addedBy: admin.name,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
      status: status,
      lastRepairAt: lastRepairAt,
      lastReportId: widget.existing?.lastReportId,
      statusUpdatedAt: status == widget.existing?.status
          ? widget.existing?.statusUpdatedAt
          : DateTime.now(),
    );
    final ok = await vm.savePole(pole);
    if (!mounted) return;
    Fluttertoast.showToast(msg: ok ? tr("Pole saved") : tr(vm.error ?? "Could not save"));
    if (ok) setState(() => saved = pole);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PoleViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? tr("Add pole") : widget.existing!.poleId),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (saved != null) PoleQrCard(pole: saved!),
          AppTextField(
            controller: idController,
            label: "Pole ID",
            hint: "e.g. KMC-10-0231",
            prefixIcon: Icons.qr_code_2,
          ),
          const SizedBox(height: 12),
          WardDropdown(value: ward, onChanged: (value) => setState(() => ward = value)),
          const SectionTitle("Location"),
          Card(
            child: ListTile(
              leading: const Icon(Icons.place_outlined, color: AppColors.danger),
              title: Text(
                point == null
                    ? tr("Not set")
                    : "${point!.latitude.toStringAsFixed(5)}, ${point!.longitude.toStringAsFixed(5)}",
              ),
              subtitle: const TText("Tap to set on the map"),
              trailing: const Icon(Icons.map_outlined),
              onTap: _pickPoint,
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: addressController,
            label: "Address",
            hint: "Street or landmark",
            prefixIcon: Icons.signpost_outlined,
          ),
          // US-33: status shown on the street light map
          const SectionTitle("Status"),
          Wrap(
            spacing: 8,
            children: [
              for (final s in PoleModel.statuses)
                ChoiceChip(
                  label: Text(tr(PoleModel.statusLabel(s))),
                  selected: status == s,
                  onSelected: (_) => setState(() {
                    status = s;
                    if (s == PoleModel.working && widget.existing?.status != s) {
                      lastRepairAt = DateTime.now();
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickRepairDate,
            icon: const Icon(Icons.build_outlined),
            label: Text(
              "${tr("Last repair")}: ${lastRepairAt == null ? tr("Not set") : "${lastRepairAt!.day}/${lastRepairAt!.month}/${lastRepairAt!.year}"}",
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: "Save pole",
            icon: Icons.save_outlined,
            loading: vm.loading,
            onPressed: () => _save(vm),
          ),
        ],
      ),
    );
  }
}
