import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/building_permit_model.dart';
import 'package:urban_eye/repository/permit_repo.dart';

class PermitRepoImpl implements PermitRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      firestore.collection(Collections.permits);

  List<BuildingPermitModel> _toList(QuerySnapshot<Map<String, dynamic>> data) {
    final list =
        data.docs.map((d) => BuildingPermitModel.fromMap(d.data())).toList();
    list.sort((a, b) => a.permitNumber.compareTo(b.permitNumber));
    return list;
  }

  @override
  Future<List<BuildingPermitModel>> searchByPermitNumber(String number) async {
    final id = BuildingPermitModel.normalise(number);
    if (id.isEmpty) return [];
    final snap = await _col.doc(id).get();
    final data = snap.data();
    return data == null ? [] : [BuildingPermitModel.fromMap(data)];
  }

  @override
  Future<List<BuildingPermitModel>> searchByHouseNumber(String houseNumber) async {
    final key = BuildingPermitModel.normalise(houseNumber);
    if (key.isEmpty) return [];
    return _toList(await _col.where('houseKey', isEqualTo: key).get());
  }

  @override
  Future<List<BuildingPermitModel>> searchByWard(int ward) async {
    return _toList(await _col.where('ward', isEqualTo: ward).get());
  }

  @override
  Stream<List<BuildingPermitModel>> watchAll() {
    return _col.snapshots().map(_toList);
  }

  @override
  Future<void> savePermit(BuildingPermitModel permit) async {
    permit.permitNumber = BuildingPermitModel.normalise(permit.permitNumber);
    return await _col.doc(permit.permitNumber).set(permit.toMap());
  }

  @override
  Future<void> deletePermit(String permitNumber) async {
    return await _col.doc(BuildingPermitModel.normalise(permitNumber)).delete();
  }
}
