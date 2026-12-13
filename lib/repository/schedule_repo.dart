import 'package:urban_eye/model/schedule_model.dart';

/// Feature F04 - Waste Management
/// US-25 Ward-wise collection schedule
/// US-26 Collection day reminder notification (uses the same schedule)
abstract class ScheduleRepo {
  Future<ScheduleModel?> getSchedule(int ward);
  Future<List<ScheduleModel>> getAllSchedules();
  Future<void> saveSchedule(ScheduleModel model);
}
