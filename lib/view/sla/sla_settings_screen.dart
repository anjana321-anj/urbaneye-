import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/sla/widgets/sla_hours_tile.dart';
import 'package:urban_eye/viewmodel/sla_view_model.dart';

/// Sprint 7 - US-72.1 (Super Admin): resolution time per category, with
/// shorter limits for urgent sub-categories (e.g. open manhole 24 hours).
/// Saving gives every open report its new deadline.
class SlaSettingsScreen extends StatefulWidget {
  const SlaSettingsScreen({super.key});

  @override
  State<SlaSettingsScreen> createState() => _SlaSettingsScreenState();
}

class _SlaSettingsScreenState extends State<SlaSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<SlaViewModel>().loadSla(),
    );
  }

  Future<void> _save(SlaViewModel vm) async {
    final count = await vm.saveSla();
    if (!mounted) return;
    Fluttertoast.showToast(
      msg: count == null
          ? tr(vm.error ?? "Could not save")
          : "${tr("Deadlines saved")} · $count ${tr("open report(s) updated")}",
    );
  }

  Future<void> _addSubCategory(SlaViewModel vm) async {
    final all = Categories.all.expand((c) => c.subCategories).toList()
      ..removeWhere(vm.sla.subCategoryHours.containsKey);
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => ListView(
        children: [
          for (final sub in all)
            ListTile(title: Text(tr(sub)), onTap: () => Navigator.pop(context, sub)),
        ],
      ),
    );
    if (picked != null) vm.setSubCategoryHours(picked, 24);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SlaViewModel>();
    final sla = vm.sla;

    return RoleGuard(
      allowed: const [Roles.superAdmin],
      child: Scaffold(
        appBar: AppBar(title: const TText("SLA deadlines")),
        body: !vm.slaLoaded
            ? const ListTileShimmer()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const TText(
                    "Reports not resolved in this time are marked Overdue and escalated to the Super Admin by email and a dashboard alert.",
                    style: TextStyle(color: AppColors.textGrey),
                  ),
                  const SectionTitle("Per category"),
                  for (final c in Categories.all)
                    SlaHoursTile(
                      title: c.name,
                      icon: c.icon,
                      color: c.color,
                      hours: sla.hoursFor(c.key, ""),
                      onChanged: (h) => vm.setCategoryHours(c.key, h),
                    ),
                  SectionTitle(
                    "Urgent sub-categories",
                    subtitle: "These override the category time",
                    trailing: IconButton(
                      onPressed: () => _addSubCategory(vm),
                      icon: const Icon(Icons.add),
                    ),
                  ),
                  for (final entry in sla.subCategoryHours.entries)
                    SlaHoursTile(
                      title: tr(entry.key),
                      icon: Icons.priority_high,
                      color: AppColors.danger,
                      hours: entry.value,
                      onChanged: (h) => vm.setSubCategoryHours(entry.key, h),
                      onRemove: () => vm.setSubCategoryHours(entry.key, null),
                    ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: "Save deadlines",
                    icon: Icons.save_outlined,
                    loading: vm.loading,
                    onPressed: () => _save(vm),
                  ),
                ],
              ),
      ),
    );
  }
}
