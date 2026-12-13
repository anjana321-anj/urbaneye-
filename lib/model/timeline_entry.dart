import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-12: one step of the status timeline (date, time and who updated it).
class TimelineEntry {
  String status;
  DateTime at;
  String byId;
  String byName;
  String? remark; // reject reason, assignment note, etc.

  TimelineEntry({
    required this.status,
    required this.at,
    required this.byId,
    required this.byName,
    this.remark,
  });

  Map<String, dynamic> toMap() {
    return {
      'status': status,
      'at': Timestamp.fromDate(at),
      'byId': byId,
      'byName': byName,
      'remark': remark,
    };
  }

  factory TimelineEntry.fromMap(Map<String, dynamic> map) {
    return TimelineEntry(
      status: map['status'] as String? ?? '',
      at: readDate(map['at']) ?? DateTime.now(),
      byId: map['byId'] as String? ?? '',
      byName: map['byName'] as String? ?? '',
      remark: map['remark'] as String?,
    );
  }
}
