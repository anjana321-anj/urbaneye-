import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

enum StaffAction { edit, toggleActive, replace, remove }

/// One admin / field worker with status labels and a menu (US-65, US-66).
class StaffTile extends StatelessWidget {
  final StaffModel staff;
  final bool canReplace;
  final ValueChanged<StaffAction> onAction;

  const StaffTile({
    super.key,
    required this.staff,
    required this.canReplace,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final color = staff.isActive ? AppColors.primary : AppColors.textGrey;
    final isAdmin = staff.role == Roles.deptAdmin;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(
            isAdmin ? Icons.admin_panel_settings_outlined : Icons.engineering_outlined,
            color: color,
          ),
        ),
        title: Text(
          staff.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: staff.isActive ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(staff.email),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Pill(Categories.byKey(staff.department).name, color: AppColors.purple),
                Pill(
                  staff.wards.isEmpty ? "All wards" : "${tr("Wards")} ${staff.wards.join(', ')}",
                  color: AppColors.info,
                ),
                if (staff.isDefault) const Pill("Default", color: AppColors.success),
                if (staff.uid == null) const Pill("Invited", color: AppColors.warning),
                if (!staff.isActive) const Pill("Deactivated", color: AppColors.danger),
              ],
            ),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<StaffAction>(
          onSelected: onAction,
          itemBuilder: (context) => [
            const PopupMenuItem(value: StaffAction.edit, child: TText("Edit / wards")),
            PopupMenuItem(
              value: StaffAction.toggleActive,
              child: Text(tr(staff.isActive ? "Deactivate" : "Activate")),
            ),
            if (canReplace && staff.isActive)
              const PopupMenuItem(value: StaffAction.replace, child: TText("Replace with...")),
            const PopupMenuItem(
              value: StaffAction.remove,
              child: TText("Remove", style: TextStyle(color: AppColors.danger)),
            ),
          ],
        ),
      ),
    );
  }
}
