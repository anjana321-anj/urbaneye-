import 'package:flutter/material.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/dashboards/dashboard_router.dart';
import 'package:urban_eye/view/super_admin/widgets/department_tile.dart';

/// Super Admin can open any of the six department dashboards.
class DepartmentsScreen extends StatelessWidget {
  const DepartmentsScreen({super.key});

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
          for (final category in Categories.all)
            DepartmentTile(
              category: category,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => dashboardFor(category.key)),
              ),
            ),
        ],
      ),
    );
  }
}
