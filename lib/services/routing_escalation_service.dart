import 'package:flutter/foundation.dart';

/// US-16: Escalates unassigned waste reports to Super Admin if pending > 24 hrs.
class RoutingEscalationService {
  static bool shouldEscalate({
    required DateTime createdAt,
    required String status,
  }) {
    if (status != 'Pending') return false;
    final hours = DateTime.now().difference(createdAt).inHours;
    return hours >= 24;
  }

  static void logEscalation(String reportId, int wardNumber) {
    debugPrint('ESCALATION NOTICE: Report $reportId in Ward $wardNumber unassigned for 24+ hours.');
  }
}
