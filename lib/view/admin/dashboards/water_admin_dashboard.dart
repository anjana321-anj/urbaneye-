import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/department_dashboard_view.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/flood_area/flood_areas_screen.dart';

/// Sprint 3 - US-41 Water & Drainage Admin dashboard
/// Only Water & Drainage reports; open manhole and contaminated water
/// reports are shown at the top as urgent; verify, reject, assign, update.
/// Sprint 5 - US-44: waterlogging depth (waist or above = urgent).
/// Sprint 6 - US-45: flood-prone areas (app bar).
class WaterAdminDashboard extends StatelessWidget {
  final bool showBack;

  const WaterAdminDashboard({super.key, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.water,
      child: DepartmentDashboardView(
        showBack: showBack,
        config: DashboardConfig(
          department: Categories.water,
          title: "Water & Drainage Admin",
          typeFilterLabel: "Problem type",
          typeOptions: Categories.byKey(Categories.water).subCategories,
          urgentOnTop: true,
          extraInfo: (report) => [
            Pill(
              report.subCategory,
              color: report.isUrgent ? AppColors.danger : const Color(0xFF0891B2),
              icon: Icons.water_drop_outlined,
            ),
            if (report.waterDepth != null)
              Pill(
                report.waterDepth!,
                color: report.waterDepth == Categories.depthWaist
                    ? AppColors.danger
                    : AppColors.warning,
                icon: Icons.water,
              ),
          ],
          appBarActions: (context) => [
            IconButton(
              tooltip: "Flood-prone areas",
              icon: const Icon(Icons.flood_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FloodAreasScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
