import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/road_closure_model.dart';
import 'package:urban_eye/repository/road_closure_repo.dart';

/// Saving a new closure triggers the Cloud Function `roadClosureAlert`,
/// which notifies citizens of the nearby wards (US-39.2).
class RoadClosureRepoImpl implements RoadClosureRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      firestore.collection(Collections.roadClosures);

  List<RoadClosureModel> _toList(QuerySnapshot<Map<String, dynamic>> data) {
    final list =
        data.docs.map((d) => RoadClosureModel.fromMap(d.data())).toList();
    list.sort((a, b) => a.startDate.compareTo(b.startDate));
    return list;
  }

  @override
  Stream<List<RoadClosureModel>> watchClosures() {
    return _col.snapshots().map(_toList);
  }

  /// US-39.3: only closures whose end date has not passed.
  @override
  Future<List<RoadClosureModel>> getActiveClosures() async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final data = await _col
        .where('endDate', isGreaterThan: Timestamp.fromDate(yesterday))
        .get();
    return _toList(data).where((c) => c.isActive).toList();
  }

  @override
  Future<void> saveClosure(RoadClosureModel closure) async {
    final doc = closure.id.isEmpty ? _col.doc() : _col.doc(closure.id);
    closure.id = doc.id;
    return await doc.set(closure.toMap());
  }

  @override
  Future<void> deleteClosure(String id) async {
    return await _col.doc(id).delete();
  }
}
