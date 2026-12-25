import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/services/connectivity_service.dart';
import 'package:urban_eye/services/offline_storage_service.dart';

class AutoSyncService {
  static Future<int> syncPendingReports(ReportRepo reportRepo, UserModel user) async {
    final online = await ConnectivityService.isOnline();
    if (!online) return 0;

    final pendingList = await OfflineStorageService.getPendingReports();
    if (pendingList.isEmpty) return 0;

    int syncedCount = 0;
    for (final pending in pendingList) {
      final draft = ReportDraft(category: pending.category);
      draft.subCategory = pending.subCategory;
      draft.description = pending.description;
      draft.latitude = pending.latitude;
      draft.longitude = pending.longitude;
      draft.address = pending.address;
      draft.ward = pending.ward;
      draft.isAnonymous = pending.isAnonymous;

      try {
        await reportRepo.submitReport(draft, user);
        syncedCount++;
      } catch (_) {
        break;
      }
    }

    if (syncedCount == pendingList.length) {
      await OfflineStorageService.clearPendingReports();
    }
    return syncedCount;
  }
}
