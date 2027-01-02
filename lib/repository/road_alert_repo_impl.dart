import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/road_alert_model.dart';
import 'package:urban_eye/repository/road_alert_repo.dart';

class RoadAlertRepoImpl implements RoadAlertRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _alerts =>
      firestore.collection(RoadAlertModel.collection);

  /// Live list without expired alerts, soonest first.
  @override
  Stream<List<RoadAlertModel>> watchAlerts() {
    return _alerts.orderBy('startsAt').snapshots().map((data) => data.docs
        .map((d) => RoadAlertModel.fromMap(d.id, d.data()))
        .where((a) => !a.isExpired)
        .toList());
  }

  @override
  Future<void> addAlert(RoadAlertModel alert) => _alerts.add(alert.toMap());

  @override
  Future<void> deleteAlert(String id) => _alerts.doc(id).delete();
}
