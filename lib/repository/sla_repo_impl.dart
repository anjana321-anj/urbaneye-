import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/sla_config.dart';
import 'package:urban_eye/repository/sla_repo.dart';

class SlaRepoImpl implements SlaRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _doc =>
      firestore.collection(Collections.settings).doc(Collections.slaDoc);

  /// Defaults are used until the Super Admin saves the first time.
  @override
  Future<SlaConfig> getSla() async {
    try {
      final snap = await _doc.get();
      return SlaConfig.fromMap(snap.data());
    } catch (_) {
      return SlaConfig.defaults();
    }
  }

  @override
  Future<void> saveSla(SlaConfig sla) async => await _doc.set(sla.toMap());

  /// Gives every open report a deadline from the new times.
  @override
  Future<int> applyToOpenReports(SlaConfig sla) async {
    final data = await firestore
        .collection(Collections.reports)
        .where('status', whereIn: ReportStatus.open)
        .get();
    var batch = firestore.batch();
    int count = 0, inBatch = 0;
    for (final doc in data.docs) {
      final r = ReportModel.fromMap(doc.data());
      final due = sla.dueFrom(r.createdAt, r.category, r.subCategory);
      batch.update(doc.reference, {
        'dueAt': Timestamp.fromDate(due),
        // a report that is no longer late can be escalated again later
        if (due.isAfter(DateTime.now())) 'escalated': false,
      });
      count++;
      inBatch++;
      if (inBatch == 450) {
        await batch.commit();
        batch = firestore.batch();
        inBatch = 0;
      }
    }
    if (inBatch > 0) await batch.commit();
    return count;
  }

  /// US-72.2 / 72.3 for the Super Admin dashboard alert.
  @override
  Future<List<ReportModel>> getOverdueReports() async {
    final data = await firestore
        .collection(Collections.reports)
        .where('status', whereIn: ReportStatus.open)
        .get();
    final list = data.docs
        .map((d) => ReportModel.fromMap(d.data()))
        .where((r) => r.isOverdue)
        .toList();
    list.sort((a, b) => (a.dueAt ?? a.createdAt).compareTo(b.dueAt ?? b.createdAt));
    return list;
  }
}
