import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/staff_model.dart';

/// Feature F12 - Admin Panel & Routing
/// US-67 Auto-forward report to department admin (email + dashboard)
/// US-68 Auto-assignment by location (ward) and category
abstract class RoutingRepo {
  /// Category decides the department, ward decides the admin.
  /// Falls back to the department's default admin.
  Future<StaffModel?> findAdminFor(String category, int ward);

  /// Sends the email (photo, map link, category, description, tracking ID)
  /// and an in-app/push notification to the admin.
  Future<void> forwardToAdmin(ReportModel report, StaffModel admin);
}
