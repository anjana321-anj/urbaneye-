import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/department_dashboard_view.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/permit/manage_permits_screen.dart';

/// Sprint 4 - US-47 Construction Admin dashboard
/// Only Illegal Construction & Encroachment reports (US-48); verify,
/// reject, assign an inspector (field worker), update status.
/// Whistleblower reports hide the reporter even from the admin.
/// Sprint 5: US-49 unsafe construction sub-categories,
///           US-50 confidential whistleblower mode.
/// Sprint 6 - US-51: building permits for the citizen lookup (app bar).
class ConstructionAdminDashboard extends StatelessWidget {
  final bool showBack;

  const ConstructionAdminDashboard({super.key, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.construction,
      child: DepartmentDashboardView(
        showBack: showBack,
        config: DashboardConfig(
          department: Categories.construction,
          title: "Construction Admin",
          typeFilterLabel: "Encroachment type",
          typeOptions: Categories.byKey(Categories.construction).subCategories,
          hideConfidentialReporter: true,
          extraInfo: (report) => [
            if (report.subCategory == Categories.debrisOnRoad)
              const Pill("Shared with Road Admin", color: AppColors.info, icon: Icons.share_outlined),
            if (report.isConfidential)
              const Pill(
                "Whistleblower",
                color: AppColors.purple,
                icon: Icons.shield_outlined,
              ),
          ],
          appBarActions: (context) => [
            IconButton(
              tooltip: "Building permits",
              icon: const Icon(Icons.apartment_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManagePermitsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
