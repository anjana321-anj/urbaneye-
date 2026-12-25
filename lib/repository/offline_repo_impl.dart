import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/repository/offline_repo.dart';
import 'package:urban_eye/services/offline_storage_service.dart';

class OfflineRepoImpl implements OfflineRepo {
  @override
  Future<void> saveOffline(PendingReport report) async {
    await OfflineStorageService.savePendingReport(report);
  }

  @override
  Future<List<PendingReport>> fetchPending() async {
    return await OfflineStorageService.getPendingReports();
  }

  @override
  Future<void> clearQueue() async {
    await OfflineStorageService.clearPendingReports();
  }
}
