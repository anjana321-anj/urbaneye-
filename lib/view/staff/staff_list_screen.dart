import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/staff/staff_form_screen.dart';
import 'package:urban_eye/viewmodel/staff_view_model.dart';

/// Sprint 1 - US-65 Add department admin by email
/// Sprint 2 - US-66 Deactivate, replace or assign wards to admins
/// Super Admin uses it for department admins (all departments);
/// a Department Admin uses it for the field workers of their department.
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
        builder: (_) => StaffFormScreen(
          existing: existing,
          role: widget.role,
          fixedDepartment: widget.department,
        ),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _replace(StaffViewModel vm, StaffModel oldAdmin) async {
    final candidates = vm.staff
        .where((s) =>
            s.email != oldAdmin.email &&
            s.department == oldAdmin.department &&
            s.isActive)
        .toList();
    if (candidates.isEmpty) {
      showToast("Add the replacement admin first");
      return;
    }
    final replacement = await showDialog<StaffModel>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text("Replace ${oldAdmin.name} with"),
        children: [
          for (final c in candidates)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, c),
              child: Text("${c.name} (${c.email})"),
            ),
        ],
      ),
    );
    if (replacement == null) return;
    final moved = await vm.replace(oldAdmin, replacement);
    showToast(moved == null
        ? vm.error
        : "${oldAdmin.name} deactivated · $moved open report(s) moved to ${replacement.name}");
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StaffViewModel>();
    final list = vm.staff.where((s) => s.role == widget.role).toList();
    final isAdmins = widget.role == Roles.deptAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        automaticallyImplyLeading: widget.showBack,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(isAdmins ? "Add admin" : "Add field worker"),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: vm.loading && list.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : list.isEmpty
                ? ListView(children: [
                    const SizedBox(height: 80),
                    EmptyState(
                      icon: Icons.group_outlined,
                      title: isAdmins ? "No department admins yet" : "No field workers yet",
                      message: "Add someone by email - they receive an invitation with the login steps.",
                    ),
                  ])
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final s = list[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: (s.isActive ? AppColors.primary : AppColors.textGrey)
                                .withValues(alpha: 0.12),
                            child: Icon(
                              isAdmins ? Icons.admin_panel_settings_outlined : Icons.engineering_outlined,
                              color: s.isActive ? AppColors.primary : AppColors.textGrey,
                            ),
                          ),
                          title: Text(s.name,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: s.isActive ? null : TextDecoration.lineThrough)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.email),
                              const SizedBox(height: 4),
                              Wrap(spacing: 6, runSpacing: 4, children: [
                                Pill(Categories.byKey(s.department).name, color: AppColors.purple),
                                Pill(s.wards.isEmpty ? "All wards" : "Wards ${s.wards.join(', ')}",
                                    color: AppColors.info),
                                if (s.isDefault) const Pill("Default", color: AppColors.success),
                                if (s.uid == null) const Pill("Invited", color: AppColors.warning),
                                if (!s.isActive) const Pill("Deactivated", color: AppColors.danger),
                              ]),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              switch (value) {
                                case 'edit':
                                  await _openForm(s);
                                  break;
                                case 'toggle':
                                  final ok = await vm.setActive(s, !s.isActive);
                                  showToast(ok ? (s.isActive ? "Deactivated" : "Activated") : vm.error);
                                  break;
                                case 'replace':
                                  await _replace(vm, s);
                                  break;
                                case 'remove':
                                  final ok = await vm.removeStaff(s);
                                  showToast(ok ? "Removed" : vm.error);
                                  break;
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(value: 'edit', child: Text("Edit / wards")),
                              PopupMenuItem(
                                  value: 'toggle',
                                  child: Text(s.isActive ? "Deactivate" : "Activate")),
                              if (isAdmins && s.isActive)
                                const PopupMenuItem(value: 'replace', child: Text("Replace with...")),
                              const PopupMenuItem(
                                  value: 'remove',
                                  child: Text("Remove", style: TextStyle(color: AppColors.danger))),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
