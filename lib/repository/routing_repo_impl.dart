import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/routing_repo.dart';

/// US-16: Automatically routes submitted reports to the corresponding department admin.
class RoutingRepoImpl implements RoutingRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationRepo? notificationRepo;

  RoutingRepoImpl({this.notificationRepo});

  @override
  Future<String?> resolveDepartmentAdmin({
    required String category,
    required int ward,
  }) async {
    try {
      final String department = _mapCategoryToDepartment(category);
      final query = await _firestore
          .collection(Collections.users)
          .where('role', isEqualTo: Roles.deptAdmin)
          .where('department', isEqualTo: department)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return query.docs.first.id;
      }
    } catch (e) {
      debugPrint('Error resolving department admin: $e');
    }
    return null;
  }

  @override
  Future<void> notifyDepartmentAdmin(ReportModel report, String adminUid) async {
    if (notificationRepo == null) return;
    await notificationRepo!.sendNotification(
      userId: adminUid,
      title: 'New ${report.category} Report in Ward ${report.ward}',
      body: 'A new report "${report.title}" requires department review.',
      reportId: report.id,
    );
  }

  String _mapCategoryToDepartment(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('garbage') || lower.contains('waste') || lower.contains('bin')) {
      return Departments.wasteManagement;
    }
    if (lower.contains('road') || lower.contains('pothole')) {
      return Departments.roadInfrastructure;
    }
    return Departments.wasteManagement;
  }
}
