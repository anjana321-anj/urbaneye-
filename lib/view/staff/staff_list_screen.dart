import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/staff/staff_form_screen.dart';
import 'package:urban_eye/view/staff/widgets/replace_admin_dialog.dart';
import 'package:urban_eye/view/staff/widgets/staff_tile.dart';
import 'package:urban_eye/viewmodel/staff_view_model.dart';

/// Sprint 1 - US-65 Add department admin by email
/// Sprint 2 - US-66 Deactivate, replace or assign wards to admins
/// The Super Admin uses it for department admins; a Department Admin uses
/// it for the field workers of their own department.
class StaffListScreen extends StatefulWidget {
  final String? department;
  final String role;
  final String title;
  final bool showBack;

  const StaffListScreen({
    super.key,
    this.department,
    required this.role,
    required this.title,
    this.showBack = true,
  });

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  bool get isAdmins => widget.role == Roles.deptAdmin;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() => context
      .read<StaffViewModel>()
      .getStaff(department: widget.department, role: widget.role);

  Future<void> _openForm([StaffModel? existing]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StaffFormScreen(
          existing: existing,
          role: widget.role,
          fixedDepartment: widget.department,
        ),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _toggleActive(StaffViewModel vm, StaffModel staff) async {
    final ok = await vm.setActive(staff, !staff.isActive);
    Fluttertoast.showToast(
      msg: ok ? (staff.isActive ? "Deactivated" : "Activated") : (vm.error ?? "Failed"),
    );
  }

  Future<void> _replace(StaffViewModel vm, StaffModel staff) async {
    final replacement = await pickReplacementAdmin(context, staff, vm.staff);
    if (replacement == null) return;
    final moved = await vm.replace(staff, replacement);
    Fluttertoast.showToast(
      msg: moved == null
          ? (vm.error ?? "Failed")
          : "${staff.name} deactivated · $moved open report(s) moved to ${replacement.name}",
    );
  }

  Future<void> _remove(StaffViewModel vm, StaffModel staff) async {
    final ok = await vm.removeStaff(staff);
    Fluttertoast.showToast(msg: tr(ok ? "Removed" : (vm.error ?? "Failed")));
  }

  Future<void> _onAction(StaffViewModel vm, StaffModel staff, StaffAction action) {
    switch (action) {
      case StaffAction.edit:
        return _openForm(staff);
      case StaffAction.toggleActive:
        return _toggleActive(vm, staff);
      case StaffAction.replace:
        return _replace(vm, staff);
      case StaffAction.remove:
        return _remove(vm, staff);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StaffViewModel>();
    final list = vm.staff.where((s) => s.role == widget.role).toList();

    Widget body;
    if (vm.loading && list.isEmpty) {
      body = const ListTileShimmer();
    } else if (list.isEmpty) {
      body = ListView(
        children: [
          const SizedBox(height: 80),
          EmptyState(
            icon: Icons.group_outlined,
            title: isAdmins ? "No department admins yet" : "No field workers yet",
            message: "Add someone by email - they receive an invitation with the login steps.",
          ),
        ],
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: list.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) => StaffTile(
          staff: list[index],
          canReplace: isAdmins,
          onAction: (action) => _onAction(vm, list[index], action),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        automaticallyImplyLeading: widget.showBack,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(tr(isAdmins ? "Add admin" : "Add field worker")),
      ),
      body: RefreshIndicator(onRefresh: _load, child: body),
    );
  }
}
