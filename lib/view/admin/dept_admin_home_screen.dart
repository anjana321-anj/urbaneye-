import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/view/admin/dashboards/dashboard_router.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/profile/profile_screen.dart';
import 'package:urban_eye/view/staff/staff_list_screen.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Department Admin home (US-02.2): own department dashboard,
/// field workers of the department, profile.
class DeptAdminHomeScreen extends StatefulWidget {
  const DeptAdminHomeScreen({super.key});

  @override
  State<DeptAdminHomeScreen> createState() => _DeptAdminHomeScreenState();
}

class _DeptAdminHomeScreenState extends State<DeptAdminHomeScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final department = context.watch<UserViewModel>().currentUser?.department ?? '';

    return RoleGuard(
      allowed: const [Roles.deptAdmin],
      child: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: [
            dashboardFor(department, showBack: false),
            StaffListScreen(
              department: department,
              role: Roles.fieldWorker,
              title: "Field workers",
              showBack: false,
            ),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) => setState(() => selectedIndex = index),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.dashboard_outlined), label: tr("Dashboard")),
            NavigationDestination(icon: const Icon(Icons.engineering_outlined), label: tr("Field workers")),
            NavigationDestination(icon: const Icon(Icons.person_outline), label: tr("Profile")),
          ],
        ),
      ),
    );
  }
}
