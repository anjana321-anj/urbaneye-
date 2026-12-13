import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/staff_view_model.dart';

/// US-65: add / edit an admin email for a department (format validated,
/// duplicates refused, invitation email sent).
/// US-66: limit an admin to selected wards; mark the default admin.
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
    final me = context.read<AuthViewModel>().currentUser!;
    final model = StaffModel(
      email: emailController.text.trim().toLowerCase(),
      name: nameController.text.trim(),
      role: widget.role,
      department: department,
      wards: wards.toList()..sort(),
      isActive: widget.existing?.isActive ?? true,
      isDefault: widget.role == Roles.deptAdmin ? isDefault : false,
      uid: widget.existing?.uid,
      invitedBy: widget.existing?.invitedBy ?? me.id,
      invitedAt: widget.existing?.invitedAt ?? DateTime.now(),
    );
    final ok = widget.existing == null
        ? await vm.addStaff(model)
        : await vm.editStaff(widget.existing!.email, model);
    if (!mounted) return;
    if (ok) {
      showToast(widget.existing == null
          ? "Added · invitation email sent to ${model.email}"
          : "Saved");
      Navigator.pop(context);
    } else {
      showToast(vm.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StaffViewModel>();
    final isAdmin = widget.role == Roles.deptAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null
            ? (isAdmin ? "Add department admin" : "Add field worker")
            : "Edit ${widget.existing!.name}"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(controller: nameController, label: "Full name"),
          const SizedBox(height: 12),
          AppTextField(
            controller: emailController,
            label: "Email",
            hint: "name@kathmandu.gov.np",
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          if (widget.fixedDepartment == null)
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: department,
              decoration: const InputDecoration(labelText: "Department"),
              items: [
                for (final c in Categories.all)
                  DropdownMenuItem(value: c.key, child: Text(c.adminTitle)),
              ],
              onChanged: (v) => setState(() => department = v!),
            )
          else
            Pill("Department: ${Categories.byKey(department).name}",
                color: AppColors.purple),
          if (isAdmin)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: isDefault,
              onChanged: (v) => setState(() => isDefault = v),
              title: const Text("Default admin of this department"),
              subtitle: const Text(
                  "Gets reports from wards that no other admin covers"),
            ),
          SectionTitle("Wards",
              subtitle: wards.isEmpty
                  ? "None selected = all wards"
                  : "${wards.length} ward(s) selected",
              trailing: wards.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () => setState(() => wards.clear()),
                      child: const Text("All wards"),
                    )),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int w = 1; w <= AppRules.totalWards; w++)
                FilterChip(
                  label: Text("$w"),
                  selected: wards.contains(w),
                  onSelected: (_) => setState(() {
                    if (!wards.remove(w)) wards.add(w);
                  }),
                ),
            ],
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
