import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/profile/profile_screen.dart';
import 'package:urban_eye/view/staff/staff_list_screen.dart';
import 'package:urban_eye/view/super_admin/all_reports_screen.dart';
import 'package:urban_eye/view/super_admin/departments_screen.dart';

/// Super Admin home (US-02.2):
///  - all reports from every department (US-69)
///  - department-wise dashboard + any department dashboard (US-70)
///  - department admins: add / edit / deactivate / replace (US-65, US-66)
class SuperAdminHomeScreen extends StatefulWidget {
  const SuperAdminHomeScreen({super.key});

  @override
  State<SuperAdminHomeScreen> createState() => _SuperAdminHomeScreenState();
}

class _SuperAdminHomeScreenState extends State<SuperAdminHomeScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.superAdmin],
      child: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: const [
            AllReportsScreen(),
            DepartmentsScreen(),
            StaffListScreen(
              role: Roles.deptAdmin,
              title: "Department admins",
              showBack: false,
            ),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) => setState(() => selectedIndex = index),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.all_inbox_outlined), label: tr("Reports")),
            NavigationDestination(icon: const Icon(Icons.insights_outlined), label: tr("Departments")),
            NavigationDestination(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              label: tr("Admins"),
            ),
            NavigationDestination(icon: const Icon(Icons.person_outline), label: tr("Profile")),
          ],
        ),
      ),
    );
  }
}
