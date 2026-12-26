import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';

/// US-19 Repeat offender vehicle tracking.
/// All parking reports of one number plate. Only verified violations
/// count (submitted, rejected, withdrawn and merged reports do not).
class PlateHistory {
  final String plateKey;
  final String plateNumber;
  final List<ReportModel> reports; // newest first

  PlateHistory({
    required this.plateKey,
    required this.plateNumber,
    required this.reports,
  });

  static const List<String> _notCounted = [
    ReportStatus.submitted,
    ReportStatus.rejected,
    ReportStatus.withdrawn,
    ReportStatus.merged,
  ];

  static bool isVerifiedViolation(ReportModel r) =>
      !_notCounted.contains(r.status);

  List<ReportModel> get verified => reports.where(isVerifiedViolation).toList();

  int get violationCount => verified.length;

  bool get isRepeatOffender => violationCount >= AppRules.repeatOffenderCount;
}
