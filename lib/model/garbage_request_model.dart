import 'package:cloud_firestore/cloud_firestore.dart';

/// US-21: Garbage collection request data model.
class GarbageRequestModel {
  final String id;
  final String reporterUid;
  final int wardNumber;
  final String wasteType; // e.g. "Garbage Pile", "Overflowing Bin"
  final String address;
  final bool isHazardous;
  final String status; // Requested, Assigned, Collected
  final DateTime createdAt;

  GarbageRequestModel({
    required this.id,
    required this.reporterUid,
    required this.wardNumber,
    required this.wasteType,
    required this.address,
    this.isHazardous = false,
    this.status = 'Requested',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'reporterUid': reporterUid,
        'wardNumber': wardNumber,
        'wasteType': wasteType,
        'address': address,
        'isHazardous': isHazardous,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory GarbageRequestModel.fromMap(Map<String, dynamic> map) => GarbageRequestModel(
        id: map['id'] ?? '',
        reporterUid: map['reporterUid'] ?? '',
        wardNumber: map['wardNumber'] ?? 1,
        wasteType: map['wasteType'] ?? 'General Waste',
        address: map['address'] ?? '',
        isHazardous: map['isHazardous'] ?? false,
        status: map['status'] ?? 'Requested',
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}
