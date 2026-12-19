import 'package:urban_eye/model/report_model.dart';

/// Main city map layers (Sprint 5)
/// US-40 Road condition layer (markers coloured by severity)
/// US-44 Waterlogging reports shown on the map for 24 hours
abstract class MapRepo {
  Future<List<ReportModel>> getRoadReports();
  Future<List<ReportModel>> getRecentWaterlogging();
}
