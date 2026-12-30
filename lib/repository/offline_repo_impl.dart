import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/repository/offline_repo.dart';

class OfflineRepoImpl implements OfflineRepo {
  static const String _key = "pending_reports";

  Future<List<PendingReport>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => PendingReport.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _writeAll(List<PendingReport> reports) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(reports.map((r) => r.toMap()).toList()),
    );
  }

  /// Photos picked with the camera live in a cache folder that the phone
  /// may clear, so they are copied into the app's own folder first.
  Future<Directory> _folderFor(String id) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory("${docs.path}/pending_reports/$id");
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  @override
  Future<PendingReport> savePending(ReportDraft draft, String userId) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final dir = await _folderFor(id);

    final photoPaths = <String>[];
    for (int i = 0; i < draft.photos.length; i++) {
      final copy = await draft.photos[i].copy("${dir.path}/photo_$i.jpg");
      photoPaths.add(copy.path);
    }
    String? videoPath;
    if (draft.video != null) {
      videoPath = (await draft.video!.copy("${dir.path}/video.mp4")).path;
    }

    final pending = PendingReport.fromDraft(
      id: id,
      userId: userId,
      draft: draft,
      photoPaths: photoPaths,
      videoPath: videoPath,
    );
    final all = await _readAll();
    all.add(pending);
    await _writeAll(all);
    return pending;
  }

  @override
  Future<List<PendingReport>> getPending(String userId) async {
    final all = await _readAll();
    final mine = all.where((r) => r.userId == userId).toList();
    mine.sort((a, b) => a.savedAt.compareTo(b.savedAt)); // oldest first
    return mine;
  }

  @override
  Future<void> updatePending(PendingReport report) async {
    final all = await _readAll();
    final index = all.indexWhere((r) => r.id == report.id);
    if (index >= 0) {
      all[index] = report;
      await _writeAll(all);
    }
  }

  @override
  Future<void> removePending(PendingReport report) async {
    final all = await _readAll();
    all.removeWhere((r) => r.id == report.id);
    await _writeAll(all);
    try {
      final dir = await _folderFor(report.id);
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }
}
