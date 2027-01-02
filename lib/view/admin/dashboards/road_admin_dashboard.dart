import 'package:flutter/material.dart';
import 'package:urban_eye/view/road_closure/road_closures_screen.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/manage_road_alerts_screen.dart';
import 'package:urban_eye/view/admin/widgets/department_dashboard_view.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/report/widgets/severity_selector.dart';

/// Sprint 2 - US-35 Road Admin dashboard: only Road reports with severity;
/// sort by severity and upvotes.
/// Sprint 3 - US-37: Dangerous reports highlighted in red; severity can be
/// changed after inspection (report screen).
/// Sprint 5 - US-49: "Debris on road" construction reports are shared here.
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
          extraInfo: (report) => [
            if (report.severity != null)
              Pill(
                report.severity!,
                color: SeveritySelector.colorOf(report.severity!),
                icon: Icons.speed,
              ),
            if (report.department != Categories.road)
              const Pill(
                "From Construction",
                color: AppColors.purple,
                icon: Icons.share_outlined,
              ),
            Pill(
              "${report.upvotes}",
              color: AppColors.textGrey,
              icon: Icons.thumb_up_outlined,
            ),
          ],
          appBarActions: (context) => [
            IconButton(
              tooltip: "Road closures",
              icon: const Icon(Icons.block),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RoadClosuresScreen()),
              ),
            ),
            IconButton(
              tooltip: "Road alerts",
              icon: const Icon(Icons.campaign_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManageRoadAlertsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
