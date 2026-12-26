import 'package:urban_eye/model/pole_model.dart';

/// Feature F05 - Street Light
/// US-32 QR code / pole ID scan (poles are managed by the Streetlight Admin).
abstract class PoleRepo {
  Future<PoleModel?> getPole(String poleId);
  Stream<List<PoleModel>> watchPoles();
  Future<void> savePole(PoleModel pole);
  Future<void> deletePole(String poleId);
}
