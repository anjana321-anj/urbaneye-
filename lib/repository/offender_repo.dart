import 'package:urban_eye/model/repeat_offender.dart';

/// Repeat Offender Vehicle Tracking
abstract class OffenderRepo {
  Future<List<RepeatOffender>> getRepeatOffenders();
}
