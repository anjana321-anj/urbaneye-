import 'package:urban_eye/model/repeat_offender.dart';

/// Repeat Offender Vehicle Tracking
abstract class RepeatOffenderRepo {
  Future<List<RepeatOffender>> getRepeatOffenders();
}
