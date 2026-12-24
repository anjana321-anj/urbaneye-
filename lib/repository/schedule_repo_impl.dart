import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/repository/schedule_repo.dart';
import 'package:urban_eye/services/firestore_service.dart';

class ScheduleRepoImpl implements ScheduleRepo {
  final FirebaseFirestore firestore = appFirestore;

  @override
  Future<ScheduleModel?> getSchedule(int ward) async {
    final snap = await firestore
        .collection(Collections.schedules)
        .doc("ward_$ward")
        .get();
    final data = snap.data();
    if (data == null) return null;
    return ScheduleModel.fromMap(data);
  }

  @override
  Future<List<ScheduleModel>> getAllSchedules() async {
    final data = await firestore.collection(Collections.schedules).get();
    final all = data.docs.map((d) => ScheduleModel.fromMap(d.data())).toList();
    all.sort((a, b) => a.ward.compareTo(b.ward));
    return all;
  }

  /// US-25: Waste Admin adds and edits the schedule for each ward.
  @override
  Future<void> saveSchedule(ScheduleModel model) async {
    return await firestore
        .collection(Collections.schedules)
        .doc("ward_${model.ward}")
        .set(model.toMap());
  }
}
