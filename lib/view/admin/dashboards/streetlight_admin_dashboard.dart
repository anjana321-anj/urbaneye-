import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/department_dashboard_view.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/streetlight_map/streetlight_map_screen.dart';
import 'package:urban_eye/view/pole/manage_poles_screen.dart';

/// Sprint 3 - US-30 Streetlight Admin dashboard
/// Only Street Light reports with pole ID and location; verify, reject,
/// assign, update status; filters by ward, fault type, date and status.
/// Sprint 6 - US-32: poles and their QR codes (app bar).
/// Sprint 7 - US-33: live street light status map (app bar).
class StreetlightAdminDashboard extends StatelessWidget {
  final bool showBack;

  const StreetlightAdminDashboard({super.key, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.streetLight,
      child: DepartmentDashboardView(
        showBack: showBack,
        config: DashboardConfig(
          department: Categories.streetLight,
          title: "Streetlight Admin",
          typeFilterLabel: "Fault type",
          typeOptions: Categories.byKey(Categories.streetLight).subCategories,
          extraInfo: (report) => [
            Pill(
              report.poleId ?? "No pole ID",
              color: AppColors.warning,
              icon: Icons.lightbulb_outline,
            ),
          ],
          appBarActions: (context) => [
            IconButton(
              tooltip: "Street light map",
              icon: const Icon(Icons.map_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StreetlightMapScreen()),
              ),
            ),
            IconButton(
              tooltip: "Poles and QR codes",
              icon: const Icon(Icons.qr_code_2),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManagePolesScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
