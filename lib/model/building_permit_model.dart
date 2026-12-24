import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-51 Building permit verification lookup.
/// Entered by the Construction Admin; citizens search by permit number,
/// house number or ward. Document id = permit number in capital letters.
class BuildingPermitModel {
  String permitNumber;
  String houseNumber;
  int ward;
  String address;
  String status; // Approved | Expired | Cancelled | Under review
  int approvedFloors;
  DateTime issuedOn;
  DateTime validUntil;
  String updatedBy;
  DateTime updatedAt;

  static const String approved = "Approved";
  static const String underReview = "Under review";
  static const String expired = "Expired";
  static const String cancelled = "Cancelled";
  static const List<String> statuses = [approved, underReview, expired, cancelled];

  BuildingPermitModel({
    required this.permitNumber,
    required this.houseNumber,
    required this.ward,
    required this.address,
    required this.status,
    required this.approvedFloors,
    required this.issuedOn,
    required this.validUntil,
    required this.updatedBy,
    required this.updatedAt,
  });

  /// An approved permit past its validity date counts as expired.
  String get currentStatus {
    if (status == approved && DateTime.now().isAfter(validUntil)) return expired;
    return status;
  }

  bool get isValid => currentStatus == approved;

  static String normalise(String value) =>
      value.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

  Map<String, dynamic> toMap() {
    return {
      'permitNumber': permitNumber,
      'houseNumber': houseNumber,
      'houseKey': normalise(houseNumber),
      'ward': ward,
      'address': address,
      'status': status,
      'approvedFloors': approvedFloors,
      'issuedOn': Timestamp.fromDate(issuedOn),
      'validUntil': Timestamp.fromDate(validUntil),
      'updatedBy': updatedBy,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory BuildingPermitModel.fromMap(Map<String, dynamic> map) {
    return BuildingPermitModel(
      permitNumber: map['permitNumber'] as String? ?? '',
      houseNumber: map['houseNumber'] as String? ?? '',
      ward: (map['ward'] as num?)?.toInt() ?? 0,
      address: map['address'] as String? ?? '',
      status: map['status'] as String? ?? underReview,
      approvedFloors: (map['approvedFloors'] as num?)?.toInt() ?? 0,
      issuedOn: readDate(map['issuedOn']) ?? DateTime.now(),
      validUntil: readDate(map['validUntil']) ?? DateTime.now(),
      updatedBy: map['updatedBy'] as String? ?? '',
      updatedAt: readDate(map['updatedAt']) ?? DateTime.now(),
    );
  }
}
