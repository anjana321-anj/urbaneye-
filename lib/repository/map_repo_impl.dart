import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/map_repo.dart';
import 'package:urban_eye/services/firestore_service.dart';

class MapRepoImpl implements MapRepo {
  final FirebaseFirestore firestore = appFirestore;

  static const List<String> _hidden = [
    ReportStatus.resolved, // US-40.2 resolved reports are removed
    ReportStatus.rejected,
    ReportStatus.withdrawn,
    ReportStatus.merged,
  ];

  List<ReportModel> _toReports(QuerySnapshot<Map<String, dynamic>> data) {
    List<ReportModel> reports = [];
    for (int i = 0; i < data.docs.length; i++) {
      reports.add(ReportModel.fromMap(data.docs[i].data()));
    }
    return reports;
  }

  /// US-40: open road reports (verified and public).
  @override
  Future<List<ReportModel>> getRoadReports() async {
    final data = await firestore
        .collection(Collections.reports)
        .where('category', isEqualTo: Categories.road)
        .get();
    return _toReports(data)
        .where((r) => r.isPublished && !_hidden.contains(r.status))
        .toList();
  }

  /// US-44.3: waterlogging reports stay on the map for 24 hours.
  @override
  Future<List<ReportModel>> getRecentWaterlogging() async {
    final data = await firestore
        .collection(Collections.reports)
        .where('subCategory', isEqualTo: Categories.waterlogging)
        .get();
    final since = DateTime.now()
        .subtract(const Duration(hours: AppRules.waterloggingMapHours));
    return _toReports(data)
        .where((r) =>
            r.createdAt.isAfter(since) &&
            r.status != ReportStatus.rejected &&
            r.status != ReportStatus.withdrawn &&
            !r.isConfidential)
        .toList();
  }
}
