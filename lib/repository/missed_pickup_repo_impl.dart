import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/missed_pickup_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/missed_pickup_repo.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/routing_repo.dart';

class MissedPickupRepoImpl implements MissedPickupRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final RoutingRepo routingRepo;
  final NotificationRepo notificationRepo;

  MissedPickupRepoImpl({
    required this.routingRepo,
    required this.notificationRepo,
  });

  CollectionReference<Map<String, dynamic>> get _col =>
      firestore.collection(Collections.missedPickups);

  List<MissedPickupModel> _toList(QuerySnapshot<Map<String, dynamic>> data) {
    final list =
        data.docs.map((d) => MissedPickupModel.fromMap(d.data())).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// US-29.2: one complaint per citizen per missed day (fixed document id),
  /// sent to the Waste Admin of the ward.
  @override
  Future<void> submit(MissedPickupModel complaint) async {
    final ref = _col.doc(complaint.id);
    final existing = await ref.get();
    if (existing.exists) {
      throw Exception("You already reported this missed pickup");
    }
    await ref.set(complaint.toMap());

    try {
      final admin = await routingRepo.findAdminFor(Categories.waste, complaint.ward);
      if (admin?.uid != null) {
        await notificationRepo.send(
          userId: admin!.uid!,
          title: "Missed garbage pickup - Ward ${complaint.ward}",
          body:
              "${complaint.citizenName} says the truck did not come on ${complaint.scheduledDay} (${complaint.scheduledSlot}). Please reschedule.",
        );
      }
    } catch (_) {
      // saved; the Waste Admin still sees it in the missed pickup list
    }
  }

  @override
  Stream<List<MissedPickupModel>> watchMine(String citizenId) {
    return _col
        .where('citizenId', isEqualTo: citizenId)
        .snapshots()
        .map(_toList);
  }

  @override
  Stream<List<MissedPickupModel>> watchAll() {
    return _col.snapshots().map(_toList);
  }

  /// US-29.3: the Waste Admin reschedules and the citizen is notified.
  @override
  Future<void> reschedule(
    MissedPickupModel complaint,
    DateTime newTime,
    String note,
    UserModel admin,
  ) async {
    await _col.doc(complaint.id).update({
      'status': MissedPickupModel.rescheduled,
      'rescheduledFor': Timestamp.fromDate(newTime),
      'adminNote': note.trim().isEmpty ? null : note.trim(),
      'handledBy': admin.name,
      'updatedAt': Timestamp.now(),
    });
    final when = DateFormat('EEE, d MMM - h:mm a').format(newTime);
    await notificationRepo.send(
      userId: complaint.citizenId,
      title: "Garbage pickup rescheduled",
      body: "The truck will come on $when."
          "${note.trim().isEmpty ? '' : ' ${note.trim()}'}",
    );
  }
}
