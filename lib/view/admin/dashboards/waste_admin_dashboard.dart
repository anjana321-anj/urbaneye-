import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/department_dashboard_view.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/missed_pickup/missed_pickups_admin_screen.dart';
import 'package:urban_eye/view/schedule/manage_schedule_screen.dart';
import 'package:urban_eye/view/truck/manage_trucks_screen.dart';

/// Sprint 2 - US-22 Waste Admin dashboard
/// Only Waste reports; verify, reject, assign to a field worker, update
/// status; filters by ward, waste type (US-24), date and status; count
/// cards. The calendar icon opens the ward collection schedules (US-25),
/// the truck icon the garbage trucks and their routes (US-27, Sprint 5).
/// Sprint 6: missed pickup complaints (US-29), truck working hours and
/// route for live tracking (US-28, in the truck form).
class WasteAdminDashboard extends StatelessWidget {
  final bool showBack;

  const WasteAdminDashboard({super.key, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.waste,
      child: DepartmentDashboardView(
        showBack: showBack,
        config: DashboardConfig(
          department: Categories.waste,
          title: "Waste Admin",
          typeFilterLabel: "Waste type",
          typeOptions: [
            ...Categories.wasteTypes,
            ...Categories.byKey(Categories.waste).subCategories,
          ],
          extraInfo: (report) => [
            for (final type in report.wasteTypes)
              Pill(
                type,
                color: type == Categories.hazardousWaste
                    ? AppColors.danger
                    : AppColors.success,
              ),
          ],
          appBarActions: (context) => [
            IconButton(
              tooltip: "Missed pickups",
              icon: const Icon(Icons.event_busy_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MissedPickupsAdminScreen()),
              ),
            ),
            IconButton(
              tooltip: "Garbage trucks",
              icon: const Icon(Icons.local_shipping_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManageTrucksScreen()),
              ),
            ),
            IconButton(
              tooltip: "Collection schedules",
              icon: const Icon(Icons.calendar_month_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManageScheduleScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
