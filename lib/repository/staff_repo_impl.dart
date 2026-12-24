import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/repository/staff_repo.dart';
import 'package:urban_eye/services/firestore_service.dart';

class StaffRepoImpl implements StaffRepo {
  final FirebaseFirestore firestore = appFirestore;

  @override
  Future<List<StaffModel>> getStaff({String? department, String? role}) async {
    Query<Map<String, dynamic>> query = firestore.collection(Collections.staff);
    if (department != null) {
      query = query.where('department', isEqualTo: department);
    }
    if (role != null) {
      query = query.where('role', isEqualTo: role);
    }
    final data = await query.get();

    List<StaffModel> all = [];
    for (int i = 0; i < data.docs.length; i++) {
      all.add(StaffModel.fromMap(data.docs[i].data()));
    }
    all.sort((a, b) => a.department.compareTo(b.department));
    return all;
  }

  /// US-65: email is validated in the ViewModel; the document id is the
  /// email so duplicates are refused here. An invitation email with the
  /// login link is queued for the Trigger Email extension.
  @override
  Future<void> addStaff(StaffModel model) async {
    final email = model.email.trim().toLowerCase();
    final ref = firestore.collection(Collections.staff).doc(email);
    final existing = await ref.get();
    if (existing.exists) {
      throw Exception("This email is already added.");
    }
    model.email = email;
    await ref.set(model.toMap());
    await _sendInvite(model);
  }

  Future<void> _sendInvite(StaffModel model) async {
    final department = Categories.byKey(model.department).nameEn;
    await firestore.collection(Collections.mail).add({
      'to': [model.email],
      'type': 'staff_invite',
      'createdAt': FieldValue.serverTimestamp(),
      'message': {
        'subject': "You are invited to Urban Eye as ${Roles.englishLabel(model.role)}",
        'html': '''
<h2>Welcome to Urban Eye, ${model.name}</h2>
<p>You have been added as <b>${Roles.englishLabel(model.role)}</b> for <b>$department</b>.</p>
<p>Wards: ${model.wards.isEmpty ? 'All wards' : model.wards.join(', ')}</p>
<p>To log in:</p>
<ol>
  <li>Install / open the Urban Eye app: <a href="https://urbaneye.app/login">https://urbaneye.app/login</a></li>
  <li>Tap <b>Staff login</b> then <b>First time? Activate account</b>.</li>
  <li>Use this email (${model.email}) and choose a password.</li>
</ol>
''',
      },
    });
  }

  @override
  Future<void> editStaff(String oldEmail, StaffModel model) async {
    final newEmail = model.email.trim().toLowerCase();
    model.email = newEmail;

    if (newEmail == oldEmail) {
      await firestore
          .collection(Collections.staff)
          .doc(newEmail)
          .update(model.toMap());
    } else {
      final exists =
          await firestore.collection(Collections.staff).doc(newEmail).get();
      if (exists.exists) throw Exception("This email is already added.");
      model.uid = null; // new email must activate again
      await firestore.collection(Collections.staff).doc(oldEmail).delete();
      await firestore.collection(Collections.staff).doc(newEmail).set(model.toMap());
      await _sendInvite(model);
    }
    await _syncUser(model);
  }

  @override
  Future<void> removeStaff(StaffModel model) async {
    await firestore.collection(Collections.staff).doc(model.email).delete();
    if (model.uid != null) {
      await firestore
          .collection(Collections.users)
          .doc(model.uid)
          .update({'isActive': false});
    }
  }

  /// US-66: deactivated admins cannot log in (checked after login).
  @override
  Future<void> setActive(StaffModel model, bool active) async {
    await firestore
        .collection(Collections.staff)
        .doc(model.email)
        .update({'isActive': active});
    if (model.uid != null) {
      await firestore
          .collection(Collections.users)
          .doc(model.uid)
          .update({'isActive': active});
    }
  }

  /// US-66: admins can be limited to selected wards.
  @override
  Future<void> updateWards(StaffModel model, List<int> wards) async {
    await firestore
        .collection(Collections.staff)
        .doc(model.email)
        .update({'wards': wards});
    if (model.uid != null) {
      await firestore
          .collection(Collections.users)
          .doc(model.uid)
          .update({'wards': wards});
    }
  }

  /// US-66: open reports of a deactivated admin move to the replacement.
  @override
  Future<int> moveOpenReports(StaffModel from, StaffModel to) async {
    if (from.uid == null) return 0;
    final data = await firestore
        .collection(Collections.reports)
        .where('assignedAdminId', isEqualTo: from.uid)
        .get();

    final batch = firestore.batch();
    int moved = 0;
    for (final doc in data.docs) {
      final status = doc.data()['status'] as String? ?? '';
      if (!ReportStatus.open.contains(status)) continue;
      batch.update(doc.reference, {
        'assignedAdminId': to.uid,
        'assignedAdminEmail': to.email,
        'assignedAdminName': to.name,
      });
      moved++;
    }
    await batch.commit();
    return moved;
  }

  Future<void> _syncUser(StaffModel model) async {
    if (model.uid == null) return;
    await firestore.collection(Collections.users).doc(model.uid).update({
      'name': model.name,
      'department': model.department,
      'wards': model.wards,
      'isActive': model.isActive,
      'isDefaultAdmin': model.isDefault,
    });
  }
}
