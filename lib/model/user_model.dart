import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';

/// US-01 / US-02: every account logs in with email and has exactly one role.
class UserModel {
  String id;
  String name;
  String contact; // phone number, never shown publicly (US-14)
  String email;
  String role; // citizen | field_worker | dept_admin | super_admin
  String? department; // category key, only for dept_admin / field_worker
  List<int> wards; // wards an admin covers (US-66). Empty = all wards
  int? homeWard; // citizen's ward (US-25)
  bool isActive; // US-66 deactivated admins cannot log in
  bool isDefaultAdmin; // US-68 fallback admin of a department
  String? fcmToken; // US-63 push notifications
  bool truckAlerts; // US-27 garbage truck arrival alerts
  double? homeLatitude; // US-27 where to measure the truck distance from
  double? homeLongitude;

  // US-60 civic points (Sprint 7)
  int points;

  // US-04 spam and abuse protection (Sprint 7)
  int fakeCount; // reports rejected as fake
  bool flaggedForReview; // 3+ fake reports
  bool isBlocked; // blocked by the Super Admin: cannot submit reports
  String? blockReason;

  DateTime createdAt;

  //named argument constructor
  UserModel({
    required this.id,
    required this.name,
    required this.contact,
    required this.email,
    required this.role,
    this.department,
    this.wards = const [],
    this.homeWard,
    this.isActive = true,
    this.isDefaultAdmin = false,
    this.fcmToken,
    this.truckAlerts = false,
    this.homeLatitude,
    this.homeLongitude,
    this.points = 0,
    this.fakeCount = 0,
    this.flaggedForReview = false,
    this.isBlocked = false,
    this.blockReason,
    required this.createdAt,
  });

  bool get isCitizen => role == Roles.citizen;
  bool get isFieldWorker => role == Roles.fieldWorker;
  bool get isDeptAdmin => role == Roles.deptAdmin;
  bool get isSuperAdmin => role == Roles.superAdmin;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'contact': contact,
      'email': email,
      'role': role,
      'department': department,
      'wards': wards,
      'homeWard': homeWard,
      'isActive': isActive,
      'isDefaultAdmin': isDefaultAdmin,
      'fcmToken': fcmToken,
      'truckAlerts': truckAlerts,
      'homeLatitude': homeLatitude,
      'homeLongitude': homeLongitude,
      'points': points,
      'fakeCount': fakeCount,
      'flaggedForReview': flaggedForReview,
      'isBlocked': isBlocked,
      'blockReason': blockReason,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      contact: map['contact'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: map['role'] as String? ?? Roles.citizen,
      department: map['department'] as String?,
      wards: (map['wards'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      homeWard: (map['homeWard'] as num?)?.toInt(),
      isActive: map['isActive'] as bool? ?? true,
      isDefaultAdmin: map['isDefaultAdmin'] as bool? ?? false,
      fcmToken: map['fcmToken'] as String?,
      truckAlerts: map['truckAlerts'] as bool? ?? false,
      homeLatitude: (map['homeLatitude'] as num?)?.toDouble(),
      homeLongitude: (map['homeLongitude'] as num?)?.toDouble(),
      points: (map['points'] as num?)?.toInt() ?? 0,
      fakeCount: (map['fakeCount'] as num?)?.toInt() ?? 0,
      flaggedForReview: map['flaggedForReview'] as bool? ?? false,
      isBlocked: map['isBlocked'] as bool? ?? false,
      blockReason: map['blockReason'] as String?,
      createdAt: readDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  UserModel copyWith({
    String? name,
    int? homeWard,
    String? email,
    String? contact,
    bool? truckAlerts,
    double? homeLatitude,
    double? homeLongitude,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      contact: contact ?? this.contact,
      email: email ?? this.email,
      role: role,
      department: department,
      wards: wards,
      homeWard: homeWard ?? this.homeWard,
      isActive: isActive,
      isDefaultAdmin: isDefaultAdmin,
      fcmToken: fcmToken,
      truckAlerts: truckAlerts ?? this.truckAlerts,
      homeLatitude: homeLatitude ?? this.homeLatitude,
      homeLongitude: homeLongitude ?? this.homeLongitude,
      points: points,
      fakeCount: fakeCount,
      flaggedForReview: flaggedForReview,
      isBlocked: isBlocked,
      blockReason: blockReason,
      createdAt: createdAt,
    );
  }
}

/// Reads a Firestore Timestamp / millis / ISO string into a DateTime.
DateTime? readDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  return null;
}
