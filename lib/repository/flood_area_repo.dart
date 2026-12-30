import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Feature F07 - Water & Drainage
/// US-45 Flood-prone area map.
abstract class FloodAreaRepo {
  /// Automatic areas (from waterlogging reports) + admin areas,
  /// without the ones the admin removed.
  Future<List<FloodAreaModel>> getFloodProneAreas();
  Future<void> addArea(FloodAreaModel area);
  Future<void> removeArea(FloodAreaModel area, UserModel admin);
}
