import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/model/report_draft.dart';

/// Feature F02 - General Issue Reporting
/// US-10 Offline report saving with auto-sync.
/// Reports are kept ON THE PHONE (not Firebase) until internet returns.
abstract class OfflineRepo {
  Future<PendingReport> savePending(ReportDraft draft, String userId);
  Future<List<PendingReport>> getPending(String userId);
  Future<void> updatePending(PendingReport report);
  Future<void> removePending(PendingReport report);
}
