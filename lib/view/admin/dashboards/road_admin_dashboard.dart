import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/department_dashboard_view.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/report/widgets/severity_selector.dart';

/// Sprint 2 - US-35 Road Admin dashboard
/// Lists only Road reports with severity; sort by severity and upvotes.
/// Sprint 3 - US-37: Dangerous reports are highlighted in red; the admin
/// can change the severity after inspection (detail screen).
class RoadAdminDashboard extends StatelessWidget {
  final bool showBack;

  const RoadAdminDashboard({super.key, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.road,
      child: DepartmentDashboardView(
        showBack: showBack,
        config: DashboardConfig(
          department: Categories.road,
          title: "Road Admin",
          typeFilterLabel: "Damage type / severity",
          typeOptions: [
            ...Categories.byKey(Categories.road).subCategories,
            ...Categories.severities,
          ],
          sortOptions: const [
            SortBy.priority,
            SortBy.severity,
            SortBy.upvotes,
            SortBy.newest,
          ],
          highlightDangerous: true,
          extraInfo: (r) => [
            if (r.severity != null)
              Pill(r.severity!,
                  color: SeveritySelector.colorOf(r.severity!),
                  icon: Icons.speed),
            Pill("👍 ${r.upvotes}", color: const Color(0xFF6B7280)),
          ],
          appBarActions: noActions,
        ),
      ),
    );
  }
}
