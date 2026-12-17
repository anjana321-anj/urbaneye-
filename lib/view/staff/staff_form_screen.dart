import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/staff/widgets/ward_chip_selector.dart';
import 'package:urban_eye/viewmodel/staff_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-65: add / edit an admin email for a department (format validated,
/// duplicates refused, invitation email sent).
/// US-66: limit to selected wards; mark the default admin.
class StaffFormScreen extends StatefulWidget {
  final StaffModel? existing;
  final String role;
  final String? fixedDepartment;

  const StaffFormScreen({
    super.key,
    this.existing,
    required this.role,
    this.fixedDepartment,
  });

  @override
  State<StaffFormScreen> createState() => _StaffFormScreenState();
}

class _StaffFormScreenState extends State<StaffFormScreen> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late String department;
  late Set<int> wards;
  late bool isDefault;

  bool get isAdmin => widget.role == Roles.deptAdmin;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    nameController = TextEditingController(text: e?.name ?? "");
    emailController = TextEditingController(text: e?.email ?? "");
    department = e?.department ?? widget.fixedDepartment ?? Categories.all.first.key;
    wards = {...?e?.wards};
    isDefault = e?.isDefault ?? false;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _save(StaffViewModel vm) async {
    final me = context.read<UserViewModel>().currentUser!;
    final e = widget.existing;
    final model = StaffModel(
      email: emailController.text.trim().toLowerCase(),
      name: nameController.text.trim(),
      role: widget.role,
      department: department,
      wards: wards.toList()..sort(),
      isActive: e?.isActive ?? true,
      isDefault: isAdmin ? isDefault : false,
      uid: e?.uid,
      invitedBy: e?.invitedBy ?? me.id,
      invitedAt: e?.invitedAt ?? DateTime.now(),
    );
    final ok = e == null ? await vm.addStaff(model) : await vm.editStaff(e.email, model);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(
        msg: e == null ? "Added · invitation email sent to ${model.email}" : "Saved",
      );
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not save"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StaffViewModel>();
    final title = widget.existing != null
        ? "Edit ${widget.existing!.name}"
        : (isAdmin ? "Add department admin" : "Add field worker");

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(
            controller: nameController,
            label: "Full name",
            prefixIcon: Icons.person_outline,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: emailController,
            label: "Email",
            hint: "name@kathmandu.gov.np",
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
          ),
          const SizedBox(height: 12),
          if (widget.fixedDepartment == null)
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: department,
              decoration: InputDecoration(labelText: tr("Department")),
              items: [
                for (final c in Categories.all)
                  DropdownMenuItem(value: c.key, child: Text(c.adminTitle)),
              ],
              onChanged: (value) => setState(() => department = value!),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: Pill(
                "Department: ${Categories.byKey(department).name}",
                color: AppColors.purple,
              ),
            ),
          if (isAdmin)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: isDefault,
              onChanged: (value) => setState(() => isDefault = value),
              title: const TText("Default admin of this department"),
              subtitle: const TText("Gets reports from wards that no other admin covers"),
            ),
          WardChipSelector(
            selected: wards,
            onToggle: (ward) => setState(() {
              if (!wards.remove(ward)) wards.add(ward);
            }),
            onClear: () => setState(() => wards.clear()),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: widget.existing == null ? "Add & send invitation" : "Save",
            loading: vm.loading,
            onPressed: () => _save(vm),
          ),
        ],
      ),
    );
  }
}
