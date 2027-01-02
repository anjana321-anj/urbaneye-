import 'package:urban_eye/model/road_alert_model.dart';

/// Road Closure and Repair Alerts
abstract class RoadAlertRepo {
  Stream<List<RoadAlertModel>> watchAlerts();
  Future<void> addAlert(RoadAlertModel alert);
  Future<void> deleteAlert(String id);
}
