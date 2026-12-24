import 'package:urban_eye/model/plate_history.dart';

/// Feature F03 - Illegal Parking
/// US-19 Repeat offender vehicle tracking.
abstract class OffenderRepo {
  Future<PlateHistory> getPlateHistory(String plateNumber);
}
