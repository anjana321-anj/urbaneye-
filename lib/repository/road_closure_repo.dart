import 'package:urban_eye/model/road_closure_model.dart';

/// Feature F06 - Road Condition
/// US-39 Road closure and repair alerts.
abstract class RoadClosureRepo {
  Stream<List<RoadClosureModel>> watchClosures();
  Future<List<RoadClosureModel>> getActiveClosures();
  Future<void> saveClosure(RoadClosureModel closure);
  Future<void> deleteClosure(String id);
}
