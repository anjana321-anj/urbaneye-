import 'dart:io';

import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Feature F02 - General Issue Reporting (citizen side) and the category
/// specific reporting stories of F03 - F08.
/// US-05 photo/video  US-06 GPS  US-07 pin  US-08 category  US-09 anonymous
/// US-11 tracking ID  US-12 timeline  US-13 edit/withdraw
/// US-16 OCR plate  US-17 violation type  US-18 watermark
/// US-23 waste  US-24 waste type  US-31 street light  US-36 road
/// US-37 severity  US-42 water  US-43 drain/manhole  US-48 encroachment
/// Sprint 5: US-44 waterlogging depth  US-49 unsafe construction
/// US-50 confidential whistleblower  US-62 reopen if not satisfied
/// Sprint 7: US-04 spam limits + word filter, US-72 SLA deadline,
/// US-33 pole marked faulty
abstract class ReportRepo {
  Future<String> generateTrackingId(String category);
  Future<ReportModel> submitReport(ReportDraft draft, UserModel user);
  Future<void> editReport(ReportModel report, ReportDraft draft);
  Future<void> withdrawReport(ReportModel report, UserModel user);
  Future<void> reopenReport(
      ReportModel report, String reason, File photo, UserModel user);

  Future<List<ReportModel>> getMyReports(String userId);
  Future<ReportModel> getReportById(String id);
  Stream<ReportModel?> watchReport(String id);
  Future<ReportModel?> searchByTrackingId(String trackingId);
}
