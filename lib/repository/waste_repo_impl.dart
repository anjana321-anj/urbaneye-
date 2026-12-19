import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/garbage_request_model.dart';
import 'package:urban_eye/repository/waste_repo.dart';

class WasteRepoImpl implements WasteRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> submitGarbageRequest(GarbageRequestModel request) async {
    await _firestore
        .collection('waste_requests')
        .doc(request.id)
        .set(request.toMap());
  }

  @override
  Future<List<GarbageRequestModel>> fetchWardWasteRequests(int ward) async {
    final snap = await _firestore
        .collection('waste_requests')
        .where('wardNumber', isEqualTo: ward)
        .get();
    return snap.docs.map((doc) => GarbageRequestModel.fromMap(doc.data())).toList();
  }

  @override
  Future<void> updateWasteRequestStatus(String requestId, String status) async {
    await _firestore
        .collection('waste_requests')
        .doc(requestId)
        .update({'status': status});
  }
}
