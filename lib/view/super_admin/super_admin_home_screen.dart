import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/dashboards/dashboard_router.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/profile/profile_screen.dart';
import 'package:urban_eye/view/staff/staff_list_screen.dart';
import 'package:urban_eye/view/super_admin/all_reports_screen.dart';

/// Super Admin home (US-02.2):
///  - All reports from every department (US-69)
///  - Open any department dashboard
///  - Department admins: add / edit / deactivate / replace (US-65, US-66)
class SuperAdminHomeScreen extends StatefulWidget {
  const SuperAdminHomeScreen({super.key});

  @override
  State<SuperAdminHomeScreen> createState() => _SuperAdminHomeScreenState();
}

class _SuperAdminHomeScreenState extends State<SuperAdminHomeScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const AllReportsScreen(),
      const _DepartmentsGrid(),
      const StaffListScreen(
        role: Roles.deptAdmin,
        title: "Department admins",
        showBack: false,
      ),
      const ProfileScreen(),
    ];

    return RoleGuard(
      allowed: const [Roles.superAdmin],
      child: Scaffold(
        body: IndexedStack(index: selectedIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (i) => setState(() => selectedIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.all_inbox_outlined), label: "Reports"),
            NavigationDestination(icon: Icon(Icons.apartment_outlined), label: "Departments"),
            NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined), label: "Admins"),
            NavigationDestination(icon: Icon(Icons.person_outline), label: "Profile"),
          ],
        ),
      ),
    );
  }
}

class _DepartmentsGrid extends StatelessWidget {
  const _DepartmentsGrid();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Department dashboards"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final c in Categories.all)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: c.color.withValues(alpha: 0.12),
                  child: Icon(c.icon, color: c.color),
                ),
                title: Text(c.adminTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(c.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => dashboardFor(c.key)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
