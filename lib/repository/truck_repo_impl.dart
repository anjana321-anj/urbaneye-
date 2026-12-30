import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/truck_repo.dart';

class TruckRepoImpl implements TruckRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _trucks =>
      firestore.collection(Collections.trucks);

  @override
  Stream<List<TruckModel>> watchTrucks() {
    return _trucks.snapshots().map((data) {
      final list = data.docs.map((d) => TruckModel.fromMap(d.data())).toList();
      list.sort((a, b) => a.truckNumber.compareTo(b.truckNumber));
      return list;
    });
  }

  /// US-28: trucks on duty, for the citizen's live map.
  @override
  Stream<List<TruckModel>> watchLiveTrucks() {
    return _trucks.where('onDuty', isEqualTo: true).snapshots().map((data) =>
        data.docs.map((d) => TruckModel.fromMap(d.data())).toList());
  }

  @override
  Future<void> saveTruck(TruckModel truck) async {
    final doc = truck.id.isEmpty ? _trucks.doc() : _trucks.doc(truck.id);
    truck.id = doc.id;
    return await doc.set(truck.toMap(), SetOptions(merge: true));
  }

  @override
  Future<void> deleteTruck(String truckId) async {
    return await _trucks.doc(truckId).delete();
  }

  /// A new tripId means every citizen can be alerted once for this trip.
  @override
  Future<void> startDuty(TruckModel truck, UserModel driver) async {
    return await _trucks.doc(truck.id).update({
      'onDuty': true,
      'driverId': driver.id,
      'driverName': driver.name,
      'tripId': "${truck.id}_${DateTime.now().millisecondsSinceEpoch}",
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> updateLocation(
      String truckId, double latitude, double longitude, double speed) async {
    return await _trucks.doc(truckId).update({
      'latitude': latitude,
      'longitude': longitude,
      'speed': speed,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> endDuty(TruckModel truck) async {
    return await _trucks.doc(truck.id).update({
      'onDuty': false,
      'updatedAt': Timestamp.now(),
    });
  }
}
