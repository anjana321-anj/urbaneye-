import 'package:urban_eye/model/report_model.dart';

abstract class RoutingRepo {
  /// US-16: Auto-routes a new report to the correct department admin.
  Future<String?> resolveDepartmentAdmin({
    required String category,
    required int ward,
  });

  /// Sends routing notification to assigned department admin.
  Future<void> notifyDepartmentAdmin(ReportModel report, String adminUid);
}
