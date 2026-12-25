import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-29 Missed pickup complaint.
/// Linked to the ward schedule slot that was missed and sent to the
/// Waste Admin, who reschedules it; the citizen is then notified.
class MissedPickupModel {
  String id; // "<citizenId>_<yyyyMMdd>" = one complaint per missed day
  String citizenId;
  String citizenName;
  int ward;
  String scheduledDay; // e.g. "Monday"
  String scheduledSlot; // e.g. "07:00 - 09:00"
  DateTime scheduledDate; // the day the truck should have come
  String address;
  String note;
  String status; // open | rescheduled
  DateTime? rescheduledFor;
  String? adminNote;
  String? handledBy;
  DateTime createdAt;
  DateTime updatedAt;

  static const String open = "open";
  static const String rescheduled = "rescheduled";

  MissedPickupModel({
    required this.id,
    required this.citizenId,
    required this.citizenName,
    required this.ward,
    required this.scheduledDay,
    required this.scheduledSlot,
    required this.scheduledDate,
    required this.address,
    this.note = '',
    this.status = open,
    this.rescheduledFor,
    this.adminNote,
    this.handledBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOpen => status == open;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'citizenId': citizenId,
      'citizenName': citizenName,
      'ward': ward,
      'scheduledDay': scheduledDay,
      'scheduledSlot': scheduledSlot,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'address': address,
      'note': note,
      'status': status,
      'rescheduledFor':
          rescheduledFor == null ? null : Timestamp.fromDate(rescheduledFor!),
      'adminNote': adminNote,
      'handledBy': handledBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory MissedPickupModel.fromMap(Map<String, dynamic> map) {
    return MissedPickupModel(
      id: map['id'] as String? ?? '',
      citizenId: map['citizenId'] as String? ?? '',
      citizenName: map['citizenName'] as String? ?? '',
      ward: (map['ward'] as num?)?.toInt() ?? 0,
      scheduledDay: map['scheduledDay'] as String? ?? '',
      scheduledSlot: map['scheduledSlot'] as String? ?? '',
      scheduledDate: readDate(map['scheduledDate']) ?? DateTime.now(),
      address: map['address'] as String? ?? '',
      note: map['note'] as String? ?? '',
      status: map['status'] as String? ?? open,
      rescheduledFor: readDate(map['rescheduledFor']),
      adminNote: map['adminNote'] as String?,
      handledBy: map['handledBy'] as String?,
      createdAt: readDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: readDate(map['updatedAt']) ?? DateTime.now(),
    );
  }
}
