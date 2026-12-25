import 'dart:io';

import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

abstract class ReportRepo {
  Future<String> generateTrackingId(String category);
  Future<ReportModel> submitReport(ReportDraft draft, UserModel user);
  Future<void> saveReportOffline(ReportDraft draft);
  Future<void> editReport(ReportModel report, ReportDraft draft);
  Future<void> withdrawReport(ReportModel report, UserModel user);
  Future<void> reopenReport(
      ReportModel report, String reason, File photo, UserModel user);
  Future<void> rateResolutionQuality(
      ReportModel report, int rating, String feedback, UserModel user);

  Future<List<ReportModel>> getMyReports(String userId);
  Future<ReportModel> getReportById(String id);
  Stream<ReportModel?> watchReport(String id);
  Future<ReportModel?> searchByTrackingId(String trackingId);
}
