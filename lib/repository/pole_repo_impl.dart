import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/repository/pole_repo.dart';

class PoleRepoImpl implements PoleRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _poles =>
      firestore.collection(Collections.poles);

  @override
  Future<PoleModel?> getPole(String poleId) async {
    final id = PoleModel.normalise(poleId);
    if (id.isEmpty) return null;
    final snap = await _poles.doc(id).get();
    final data = snap.data();
    return data == null ? null : PoleModel.fromMap(data);
  }

  @override
  Stream<List<PoleModel>> watchPoles() {
    return _poles.snapshots().map((data) {
      final list = data.docs.map((d) => PoleModel.fromMap(d.data())).toList();
      list.sort((a, b) => a.poleId.compareTo(b.poleId));
      return list;
    });
  }

  @override
  Future<void> savePole(PoleModel pole) async {
    pole.poleId = PoleModel.normalise(pole.poleId);
    return await _poles.doc(pole.poleId).set(pole.toMap());
  }

  /// US-33: a citizen report turns the pole yellow ("Faulty") on the map.
  @override
  Future<void> markFaulty(String poleId, String reportId) async {
    final id = PoleModel.normalise(poleId);
    if (id.isEmpty) return;
    return await _poles.doc(id).update({
      'status': PoleModel.faulty,
      'lastReportId': reportId,
      'statusUpdatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> deletePole(String poleId) async {
    return await _poles.doc(PoleModel.normalise(poleId)).delete();
  }
}
