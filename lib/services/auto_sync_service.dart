import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/services/connectivity_service.dart';
import 'package:urban_eye/services/offline_storage_service.dart';

class AutoSyncService {
  static Future<void> syncPendingReports(ReportRepo reportRepo, UserModel user) async {
    final online = await ConnectivityService.isOnline();
    if (!online) return;

    final offlineList = await OfflineStorageService.getOfflineReports();
    if (offlineList.isEmpty) return;

    for (final map in offlineList) {
      final draft = ReportDraft(category: map['category'] as String);
      draft.subCategory = map['subCategory'] as String? ?? '';
      draft.description = map['description'] as String? ?? '';
      draft.latitude = map['latitude'] as double?;
      draft.longitude = map['longitude'] as double?;
      draft.address = map['address'] as String? ?? '';
      draft.ward = map['ward'] as int?;
      draft.isAnonymous = map['isAnonymous'] as bool? ?? false;

      try {
        await reportRepo.submitReport(draft, user);
      } catch (_) {
        // Retry later
      }
    }

    await OfflineStorageService.clearOfflineReports();
  }
}
