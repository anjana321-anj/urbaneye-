import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/building_permit_model.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/viewmodel/permit_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 6 - US-51 (Construction Admin): add or edit a building permit
/// so citizens can look it up.
class PermitFormScreen extends StatefulWidget {
  final BuildingPermitModel? existing;

  const PermitFormScreen({super.key, this.existing});

  @override
  State<PermitFormScreen> createState() => _PermitFormScreenState();
}

class _PermitFormScreenState extends State<PermitFormScreen> {
  late TextEditingController numberController;
  late TextEditingController houseController;
  late TextEditingController addressController;
  late TextEditingController floorsController;
  int? ward;
  late String status;
  late DateTime issuedOn;
  late DateTime validUntil;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    numberController = TextEditingController(text: e?.permitNumber ?? "");
    houseController = TextEditingController(text: e?.houseNumber ?? "");
    addressController = TextEditingController(text: e?.address ?? "");
    floorsController = TextEditingController(text: e == null ? "" : "${e.approvedFloors}");
    ward = e?.ward;
    status = e?.status ?? BuildingPermitModel.approved;
    issuedOn = e?.issuedOn ?? DateTime.now();
    validUntil = e?.validUntil ?? DateTime.now().add(const Duration(days: 730));
  }

  @override
  void dispose() {
    numberController.dispose();
    houseController.dispose();
    addressController.dispose();
    floorsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime current, ValueChanged<DateTime> onPicked) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => onPicked(picked));
  }

  Future<void> _save(PermitViewModel vm) async {
    final admin = context.read<UserViewModel>().currentUser!;
    final permit = BuildingPermitModel(
      permitNumber: numberController.text,
      houseNumber: houseController.text.trim(),
      ward: ward ?? 0,
      address: addressController.text.trim(),
      status: status,
      approvedFloors: int.tryParse(floorsController.text.trim()) ?? 0,
      issuedOn: issuedOn,
      validUntil: validUntil,
      updatedBy: admin.name,
      updatedAt: DateTime.now(),
    );
    final ok = await vm.savePermit(permit);
    if (!mounted) return;
    Fluttertoast.showToast(msg: ok ? tr("Permit saved") : tr(vm.error ?? "Could not save"));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PermitViewModel>();
    final format = DateFormat('d MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? tr("Add permit") : widget.existing!.permitNumber),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(
            controller: numberController,
            label: "Permit number",
            hint: "e.g. KMC-2081-0456",
            prefixIcon: Icons.badge_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: houseController,
            label: "House number",
            prefixIcon: Icons.home_outlined,
          ),
          const SizedBox(height: 12),
          WardDropdown(value: ward, onChanged: (value) => setState(() => ward = value)),
          const SizedBox(height: 12),
          AppTextField(
            controller: addressController,
            label: "Address",
            prefixIcon: Icons.signpost_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: floorsController,
            label: "Approved floors",
            keyboardType: TextInputType.number,
            prefixIcon: Icons.stairs_outlined,
          ),
          const SectionTitle("Status"),
          Wrap(
            spacing: 8,
            children: [
              for (final s in BuildingPermitModel.statuses)
                ChoiceChip(
                  label: Text(tr(s)),
                  selected: status == s,
                  onSelected: (_) => setState(() => status = s),
                ),
            ],
          ),
          const SectionTitle("Dates"),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDate(issuedOn, (d) => issuedOn = d),
                  child: Text("${tr("Issued")} ${format.format(issuedOn)}"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDate(validUntil, (d) => validUntil = d),
                  child: Text("${tr("Valid until")} ${format.format(validUntil)}"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: "Save permit",
            icon: Icons.save_outlined,
            loading: vm.loading,
            onPressed: () => _save(vm),
          ),
        ],
      ),
    );
  }
}
