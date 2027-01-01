import 'package:flutter/material.dart';
import 'package:urban_eye/view/admin/dashboards/waste_admin_dashboard.dart';

Widget dashboardFor(String department, {bool showBack = true}) {
  return WasteAdminDashboard(showBack: showBack);
}