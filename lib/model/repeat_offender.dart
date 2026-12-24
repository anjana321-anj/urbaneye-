import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';

/// One vehicle with all of its verified illegal parking reports.
class RepeatOffender {
  /// A vehicle is a repeat offender from this many reports.
  static const int minViolations = 2;

  final String plateNumber; // as written on the newest report
  final List<ReportModel> reports; // newest first

  RepeatOffender({required this.plateNumber, required this.reports});

  int get violationCount => reports.length;

  DateTime get lastSeen => reports.first.capturedAt;

  /// "BA 2 CHA 1234", "ba2cha-1234" and Nepali digits give the same key.
  static String normalizePlate(String plate) {
    const nepaliDigits = '०१२३४५६७८९';
    var result = plate.toUpperCase().replaceAll(RegExp(r'[\s\-\./]'), '');
    for (var i = 0; i < nepaliDigits.length; i++) {
      result = result.replaceAll(nepaliDigits[i], '$i');
    }
    return result;
  }

  /// Unverified, rejected, withdrawn and merged reports do not count.
  static List<RepeatOffender> fromReports(List<ReportModel> reports) {
    const ignored = [
      ReportStatus.submitted,
      ReportStatus.rejected,
      ReportStatus.withdrawn,
      ReportStatus.merged,
    ];
    final groups = <String, List<ReportModel>>{};

    for (final report in reports) {
      final key = normalizePlate(report.plateNumber ?? '');
      if (key.isEmpty || ignored.contains(report.status)) continue;
      groups.putIfAbsent(key, () => []).add(report);
    }

    final offenders = <RepeatOffender>[];
    for (final list in groups.values) {
      if (list.length < minViolations) continue;
      list.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
      offenders.add(RepeatOffender(
        plateNumber: list.first.plateNumber!,
        reports: list,
      ));
    }

    offenders.sort((a, b) {
      final byCount = b.violationCount.compareTo(a.violationCount);
      return byCount != 0 ? byCount : b.lastSeen.compareTo(a.lastSeen);
    });
    return offenders;
  }
}
