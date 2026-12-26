import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/repeat_offender.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/repeat_offender_repo.dart';

class RepeatOffenderRepoImpl implements RepeatOffenderRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  Future<List<RepeatOffender>> getRepeatOffenders() async {
    final data = await firestore
        .collection(Collections.reports)
        .where('category', isEqualTo: Categories.parking)
        .get();
    return RepeatOffender.fromReports(
      data.docs.map((d) => ReportModel.fromMap(d.data())).toList(),
    );
  }
}
