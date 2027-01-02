import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/parking_zone_model.dart';
import 'package:urban_eye/repository/parking_zone_repo.dart';

class ParkingZoneRepoImpl implements ParkingZoneRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _zones =>
      firestore.collection(Collections.parkingZones);

  List<ParkingZoneModel> _toList(QuerySnapshot<Map<String, dynamic>> data) {
    final list = data.docs.map((d) => ParkingZoneModel.fromMap(d.data())).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  @override
  Stream<List<ParkingZoneModel>> watchZones() => _zones.snapshots().map(_toList);

  @override
  Future<List<ParkingZoneModel>> getZones() async => _toList(await _zones.get());

  @override
  Future<void> saveZone(ParkingZoneModel zone) async {
    final doc = zone.id.isEmpty ? _zones.doc() : _zones.doc(zone.id);
    zone.id = doc.id;
    return await doc.set(zone.toMap());
  }

  @override
  Future<void> deleteZone(String id) async => await _zones.doc(id).delete();
}
