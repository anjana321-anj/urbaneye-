import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/plate_history.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/offender_repo.dart';

class OffenderRepoImpl implements OffenderRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// Every parking report of the plate, newest first (US-19.3).
  /// `plateKey` is saved on new reports; older ones are matched on the
  /// plate text, so the whole parking list is read once.
  @override
  Future<PlateHistory> getPlateHistory(String plateNumber) async {
    final key = ReportModel.plateKeyOf(plateNumber);
    final data = await firestore
        .collection(Collections.reports)
        .where('category', isEqualTo: Categories.parking)
        .get();

    final reports = <ReportModel>[];
    for (int i = 0; i < data.docs.length; i++) {
      final report = ReportModel.fromMap(data.docs[i].data());
      if (key.isNotEmpty && report.plateKey == key) reports.add(report);
    }
    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return PlateHistory(
      plateKey: key,
      plateNumber: reports.isEmpty
          ? plateNumber.trim().toUpperCase()
          : (reports.first.plateNumber ?? plateNumber),
      reports: reports,
    );
  }
}
