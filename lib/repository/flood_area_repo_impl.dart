import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/flood_area_repo.dart';
import 'package:urban_eye/services/flood_cluster_service.dart';
import 'package:urban_eye/services/geo_service.dart';

class FloodAreaRepoImpl implements FloodAreaRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _areas =>
      firestore.collection(Collections.floodAreas);

  @override
  Future<List<FloodAreaModel>> getFloodProneAreas() async {
    // 1. every waterlogging report (not rejected / withdrawn / confidential)
    final data = await firestore
        .collection(Collections.reports)
        .where('subCategory', isEqualTo: Categories.waterlogging)
        .get();
    final reports = data.docs
        .map((d) => ReportModel.fromMap(d.data()))
        .where((r) =>
            r.status != ReportStatus.rejected &&
            r.status != ReportStatus.withdrawn &&
            !r.isConfidential)
        .toList();
    final autoAreas = FloodClusterService.findAreas(reports);

    // 2. areas added or removed by the Water & Drainage Admin
    final saved = (await _areas.get())
        .docs
        .map((d) => FloodAreaModel.fromMap(d.data()))
        .toList();
    final removed = saved.where((a) => a.hidden).toList();
    final added = saved.where((a) => !a.hidden).toList();

    bool isRemoved(FloodAreaModel area) => removed.any((r) =>
        GeoService.distanceMeters(
            r.latitude, r.longitude, area.latitude, area.longitude) <=
        r.radiusMeters);

    return [
      ...autoAreas.where((a) => !isRemoved(a)),
      ...added,
    ];
  }

  @override
  Future<void> addArea(FloodAreaModel area) async {
    final doc = _areas.doc();
    area.id = doc.id;
    return await doc.set(area.toMap());
  }

  /// Admin areas are deleted; an automatic area is hidden by saving a
  /// "removed" marker at its place (US-45.2).
  @override
  Future<void> removeArea(FloodAreaModel area, UserModel admin) async {
    if (!area.isAuto) {
      return await _areas.doc(area.id).delete();
    }
    final doc = _areas.doc();
    final marker = FloodAreaModel(
      id: doc.id,
      name: area.name,
      latitude: area.latitude,
      longitude: area.longitude,
      radiusMeters: area.radiusMeters,
      source: FloodAreaModel.auto,
      reportCount: area.reportCount,
      hidden: true,
      createdBy: admin.name,
      createdAt: DateTime.now(),
    );
    return await doc.set(marker.toMap());
  }
}
