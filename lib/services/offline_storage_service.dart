import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/pending_report.dart';

class OfflineStorageService {
  static Future<void> savePendingReport(PendingReport report) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(Collections.offlineReports) ?? [];
    list.add(jsonEncode(report.toMap()));
    await prefs.setStringList(Collections.offlineReports, list);
  }

  static Future<List<PendingReport>> getPendingReports() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(Collections.offlineReports) ?? [];
    return list.map((e) => PendingReport.fromMap(jsonDecode(e))).toList();
  }

  static Future<void> clearPendingReports() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(Collections.offlineReports);
  }
}
