import 'package:flutter/material.dart';
import 'package:urban_eye/view/parking_zone/parking_zones_screen.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/traffic_police_settings_screen.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/repeat_offenders_screen.dart';
import 'package:urban_eye/view/admin/widgets/department_dashboard_view.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/offender/plate_search_screen.dart';
import 'package:urban_eye/view/offender/widgets/repeat_offender_pill.dart';

/// Sprint 2 - US-15 Parking Admin dashboard
/// Only Illegal Parking reports with photo, plate number, location and
/// time; filters by ward, date, status and violation type (US-17); count
/// cards. Forward to traffic police (US-21) is on the report screen.
/// Sprint 6 - US-19: violations per plate, "Repeat Offender" from 3,
/// plate search and history.
class ParkingAdminDashboard extends StatelessWidget {
  final bool showBack;

  const ParkingAdminDashboard({super.key, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.parking,
      child: DepartmentDashboardView(
        showBack: showBack,
        config: DashboardConfig(
          department: Categories.parking,
          title: "Parking Admin",
          typeFilterLabel: "Violation type",
          typeOptions: Categories.violationTypes,
          extraInfo: (report) => [
            Pill(
              report.plateNumber ?? "No plate",
              color: AppColors.textDark,
              icon: Icons.directions_car,
            ),
            if (report.violationType != null)
              Pill(report.violationType!, color: AppColors.info),
            RepeatOffenderPill(report: report), // US-19
          ],
          appBarActions: (context) => [
            IconButton(
              tooltip: "No-parking zones",
              icon: const Icon(Icons.do_not_disturb_on_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ParkingZonesScreen()),
              ),
            ),
            IconButton(
              tooltip: "Repeat offenders",
              icon: const Icon(Icons.warning_amber_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RepeatOffendersScreen()),
              ),
            ),
            IconButton(
              tooltip: "Search number plate",
              icon: const Icon(Icons.manage_search),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PlateSearchScreen()),
              ),
            ),
            IconButton(
              tooltip: "Traffic police email",
              icon: const Icon(Icons.local_police_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TrafficPoliceSettingsScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
