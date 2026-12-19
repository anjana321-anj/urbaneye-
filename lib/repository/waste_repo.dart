import 'package:urban_eye/model/garbage_request_model.dart';

abstract class WasteRepo {
  Future<void> submitGarbageRequest(GarbageRequestModel request);
  Future<List<GarbageRequestModel>> fetchWardWasteRequests(int ward);
  Future<void> updateWasteRequestStatus(String requestId, String status);
}
