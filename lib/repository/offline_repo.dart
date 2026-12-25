import 'package:urban_eye/model/pending_report.dart';

abstract class OfflineRepo {
  Future<void> saveOffline(PendingReport report);
  Future<List<PendingReport>> fetchPending();
  Future<void> clearQueue();
}
