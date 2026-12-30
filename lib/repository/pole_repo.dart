import 'package:urban_eye/model/pole_model.dart';

/// Feature F05 - Street Light
/// US-32 QR code / pole ID scan (poles are managed by the Streetlight Admin).
/// US-33 Streetlight status map: watchPoles() updates live.
abstract class PoleRepo {
  Future<PoleModel?> getPole(String poleId);
  Stream<List<PoleModel>> watchPoles();
  Future<void> savePole(PoleModel pole);
  Future<void> deletePole(String poleId);

  // US-33 street light status map (Sprint 7)
  Future<void> markFaulty(String poleId, String reportId);
}
