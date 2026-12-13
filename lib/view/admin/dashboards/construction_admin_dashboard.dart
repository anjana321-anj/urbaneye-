import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/department_dashboard_view.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';

/// Sprint 4 - US-47 Construction Admin dashboard
/// Lists only Illegal Construction & Encroachment reports (US-48);
/// verify, reject, assign an inspector (field worker) and update status.
/// Whistleblower (confidential) reports hide the reporter even from the
/// admin - the confidential toggle itself is Sprint 5 (US-50).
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
          extraInfo: (r) => [
            if (r.isConfidential)
              const Pill("Whistleblower",
                  color: AppColors.purple, icon: Icons.shield_outlined),
          ],
          appBarActions: noActions,
        ),
      ),
    );
  }
}
