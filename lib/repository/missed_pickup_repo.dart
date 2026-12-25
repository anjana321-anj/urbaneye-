import 'package:urban_eye/model/missed_pickup_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Feature F04 - Waste Management
/// US-29 Missed pickup complaint.
abstract class MissedPickupRepo {
  Future<void> submit(MissedPickupModel complaint);
  Stream<List<MissedPickupModel>> watchMine(String citizenId);
  Stream<List<MissedPickupModel>> watchAll();
  Future<void> reschedule(
    MissedPickupModel complaint,
    DateTime newTime,
    String note,
    UserModel admin,
  );
}
