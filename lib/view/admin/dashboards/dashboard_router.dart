import 'package:flutter/material.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/dashboards/construction_admin_dashboard.dart';
import 'package:urban_eye/view/admin/dashboards/streetlight_admin_dashboard.dart';

/// Picks the right dashboard for a department (category key).
Widget dashboardFor(String department, {bool showBack = true}) {
  switch (department) {
    case Categories.streetLight:
      return StreetlightAdminDashboard(showBack: showBack);
    default:
      return ConstructionAdminDashboard(showBack: showBack);
  }
}
