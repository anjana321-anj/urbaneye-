import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/collection_schedule.dart';

/// US-25: ward-wise garbage collection schedules.
/// Citizens read them; the Waste Management admin (or Super Admin) edits them.
class ScheduleService {
  final _col = FirebaseFirestore.instance.collection('collection_schedules');

  /// Live schedule of one ward (null until the Waste Admin publishes one).
  Stream<CollectionSchedule?> watchWard(int ward) => _col
      .doc(CollectionSchedule.docId(ward))
      .snapshots()
      .map((d) => d.exists ? CollectionSchedule.fromMap(d.data()!) : null);

  /// All published schedules keyed by ward number.
  Stream<Map<int, CollectionSchedule>> watchAll() => _col.snapshots().map((q) {
        final all = q.docs.map((d) => CollectionSchedule.fromMap(d.data()));
        return {for (final s in all) s.ward: s};
      });

  /// Validates then saves (replaces) the schedule of a ward.
  Future<void> save(int ward, List<ScheduleSlot> slots, {required String updatedBy}) async {
    final problem = CollectionSchedule.validate(slots);
    if (problem != null) throw Exception(problem);
    await _col
        .doc(CollectionSchedule.docId(ward))
        .set(CollectionSchedule(ward: ward, slots: slots, updatedBy: updatedBy).toMap());
  }
}
