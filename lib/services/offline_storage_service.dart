import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/report_draft.dart';

class OfflineStorageService {
  static Future<void> saveDraftOffline(ReportDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(Collections.offlineReports) ?? [];
    final map = {
      'category': draft.category,
      'subCategory': draft.subCategory,
      'description': draft.description,
      'latitude': draft.latitude,
      'longitude': draft.longitude,
      'address': draft.address,
      'ward': draft.ward,
      'isAnonymous': draft.isAnonymous,
      'createdAt': DateTime.now().toIso8601String(),
    };
    list.add(jsonEncode(map));
    await prefs.setStringList(Collections.offlineReports, list);
  }

  static Future<List<Map<String, dynamic>>> getOfflineReports() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(Collections.offlineReports) ?? [];
    return list.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  static Future<void> clearOfflineReports() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(Collections.offlineReports);
  }
}
