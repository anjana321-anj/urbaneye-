import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/spam_repo.dart';

class SpamRepoImpl implements SpamRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final NotificationRepo notificationRepo;

  SpamRepoImpl({required this.notificationRepo});

  CollectionReference<Map<String, dynamic>> get _users =>
      firestore.collection(Collections.users);

  List<UserModel> _toUsers(QuerySnapshot<Map<String, dynamic>> data) =>
      data.docs.map((d) => UserModel.fromMap(d.data())).toList();

  /// US-04.1 + US-04.3 (also enforced by the Firestore rules for blocking).
  @override
  Future<void> checkCanSubmit(String userId) async {
    final snap = await _users.doc(userId).get();
    final data = snap.data();
    if (data != null && UserModel.fromMap(data).isBlocked) {
      throw Exception(
          "Your account is blocked and cannot submit reports. Contact the municipality.");
    }
    final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
    final recent = await firestore
        .collection(Collections.reports)
        .where('reporterId', isEqualTo: userId)
        .where('createdAt', isGreaterThan: Timestamp.fromDate(hourAgo))
        .count()
        .get();
    if ((recent.count ?? 0) >= AppRules.maxReportsPerHour) {
      throw Exception(
          "You can submit up to ${AppRules.maxReportsPerHour} reports per hour. Please try again later.");
    }
  }

  /// US-04.2: count fake reports; flag the account at 3.
  @override
  Future<void> recordFakeReport(String reporterId) async {
    final ref = _users.doc(reporterId);
    await firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final count = ((snap.data()?['fakeCount'] as num?)?.toInt() ?? 0) + 1;
      tx.update(ref, {
        'fakeCount': count,
        if (count >= AppRules.fakeReportsToFlag) 'flaggedForReview': true,
      });
    });
  }

  @override
  Stream<List<UserModel>> watchFlagged() => _users
      .where('flaggedForReview', isEqualTo: true)
      .snapshots()
      .map(_toUsers);

  @override
  Stream<List<UserModel>> watchBlocked() =>
      _users.where('isBlocked', isEqualTo: true).snapshots().map(_toUsers);

  @override
  Future<UserModel?> findByEmail(String email) async {
    final data = await _users
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();
    return data.docs.isEmpty ? null : UserModel.fromMap(data.docs.first.data());
  }

  /// US-04.3: Super Admin blocks / unblocks; the user is told why.
  @override
  Future<void> setBlocked(
      UserModel user, bool blocked, String reason, UserModel admin) async {
    await _users.doc(user.id).update({
      'isBlocked': blocked,
      'blockReason': blocked ? reason.trim() : null,
      if (!blocked) 'flaggedForReview': false,
    });
    await notificationRepo.send(
      userId: user.id,
      title: blocked ? "Your account is blocked" : "Your account is unblocked",
      body: blocked
          ? "You cannot submit new reports. Reason: ${reason.trim()}"
          : "You can submit reports again. Please report real problems only.",
    );
  }

  @override
  Future<void> clearFlag(UserModel user) async {
    await _users.doc(user.id).update({'flaggedForReview': false});
  }
}
