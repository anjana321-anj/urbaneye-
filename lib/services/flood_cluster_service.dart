import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/services/geo_service.dart';

/// US-45.1: areas with repeated waterlogging reports are marked flood-prone.
/// Reports within 300 m of each other form one group; a group with 3 or
/// more reports becomes an automatic flood-prone area.
/// Pure Dart (no Firebase), so it is covered by the unit tests.
class FloodClusterService {
  static List<FloodAreaModel> findAreas(
    List<ReportModel> waterlogging, {
    int minReports = AppRules.floodProneReports,
    double clusterMeters = AppRules.floodClusterMeters,
  }) {
    final groups = <List<ReportModel>>[];

    for (final report in waterlogging) {
      List<ReportModel>? home;
      for (final group in groups) {
        final c = _centre(group);
        final d = GeoService.distanceMeters(
            c[0], c[1], report.latitude, report.longitude);
        if (d <= clusterMeters) {
          home = group;
          break;
        }
      }
      if (home == null) {
        groups.add([report]);
      } else {
        home.add(report);
      }
    }

    final areas = <FloodAreaModel>[];
    for (final group in groups) {
      if (group.length < minReports) continue;
      final c = _centre(group);
      double radius = 100;
      for (final r in group) {
        final d = GeoService.distanceMeters(c[0], c[1], r.latitude, r.longitude);
        if (d + 50 > radius) radius = d + 50;
      }
      final first = group.first;
      areas.add(FloodAreaModel(
        id: "auto_${c[0].toStringAsFixed(4)}_${c[1].toStringAsFixed(4)}",
        name: first.address.isEmpty ? "Ward ${first.ward}" : first.address,
        latitude: c[0],
        longitude: c[1],
        radiusMeters: radius,
        source: FloodAreaModel.auto,
        reportCount: group.length,
        createdAt: group
            .map((r) => r.createdAt)
            .reduce((a, b) => a.isBefore(b) ? a : b),
      ));
    }
    return areas;
  }

  /// Average position of a group of reports: [lat, lng].
  static List<double> _centre(List<ReportModel> group) {
    double lat = 0, lng = 0;
    for (final r in group) {
      lat += r.latitude;
      lng += r.longitude;
    }
    return [lat / group.length, lng / group.length];
  }
}
