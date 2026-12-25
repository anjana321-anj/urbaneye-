import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-65 / US-66: a department admin or field worker invited by email.
/// Document id = email (lower case) so duplicate emails are impossible.
class StaffModel {
  String email;
  String name;
  String role; // dept_admin | field_worker
  String department;
  List<int> wards;
  bool isActive;
  bool isDefault; // default admin of the department (US-68)
  String? uid; // filled after the staff member activates their account
  String invitedBy;
  DateTime invitedAt;

  StaffModel({
    required this.email,
    required this.name,
    required this.role,
    required this.department,
    this.wards = const [],
    this.isActive = true,
    this.isDefault = false,
    this.uid,
    required this.invitedBy,
    required this.invitedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'role': role,
      'department': department,
      'wards': wards,
      'isActive': isActive,
      'isDefault': isDefault,
      'uid': uid,
      'invitedBy': invitedBy,
      'invitedAt': Timestamp.fromDate(invitedAt),
    };
  }

  factory StaffModel.fromMap(Map<String, dynamic> map) {
    return StaffModel(
      email: map['email'] as String? ?? '',
      name: map['name'] as String? ?? '',
      role: map['role'] as String? ?? '',
      department: map['department'] as String? ?? '',
      wards: (map['wards'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      isActive: map['isActive'] as bool? ?? true,
      isDefault: map['isDefault'] as bool? ?? false,
      uid: map['uid'] as String?,
      invitedBy: map['invitedBy'] as String? ?? '',
      invitedAt: readDate(map['invitedAt']) ?? DateTime.now(),
    );
  }

  bool coversWard(int ward) => wards.isEmpty || wards.contains(ward);
}
