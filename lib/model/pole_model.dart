import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-32 QR code / pole ID scan.
/// Every street light pole has an ID (e.g. KMC-10-0231) printed on it as
/// text and as a QR code. Document id = pole ID in capital letters.
/// US-33 (Sprint 7): working / faulty / under repair status for the map.
class PoleModel {
  String poleId;
  double latitude;
  double longitude;
  int ward;
  String address;
  String addedBy;
  DateTime createdAt;

  // US-33 street light status map (Sprint 7)
  String status; // working | faulty | under_repair
  DateTime? lastRepairAt;
  String? lastReportId;
  DateTime? statusUpdatedAt;

  static const String working = "working";
  static const String faulty = "faulty";
  static const String underRepair = "under_repair";
  static const List<String> statuses = [working, faulty, underRepair];

  /// English label, shown with tr().
  static String statusLabel(String status) {
    switch (status) {
      case faulty:
        return "Faulty";
      case underRepair:
        return "Under repair";
      default:
        return "Working";
    }
  }

  /// Text stored inside the printed QR code.
  static const String qrPrefix = "UE-POLE:";

  PoleModel({
    required this.poleId,
    required this.latitude,
    required this.longitude,
    required this.ward,
    required this.address,
    required this.addedBy,
    required this.createdAt,
    this.status = working,
    this.lastRepairAt,
    this.lastReportId,
    this.statusUpdatedAt,
  });

  String get qrData => "$qrPrefix$poleId";

  /// Pole ID from a scanned QR ("UE-POLE:KMC-10-0231" or "KMC-10-0231").
  static String idFromQr(String raw) {
    var value = raw.trim();
    if (value.toUpperCase().startsWith(qrPrefix)) {
      value = value.substring(qrPrefix.length);
    }
    return normalise(value);
  }

  static String normalise(String id) =>
      id.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

  /// KMC-10-0231 style: letters, numbers and dashes, 4 to 30 characters.
  static bool isValidFormat(String id) =>
      RegExp(r'^[A-Z0-9][A-Z0-9-]{2,28}[A-Z0-9]$').hasMatch(normalise(id));

  Map<String, dynamic> toMap() {
    return {
      'poleId': poleId,
      'latitude': latitude,
      'longitude': longitude,
      'ward': ward,
      'address': address,
      'addedBy': addedBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
      'lastRepairAt': lastRepairAt == null ? null : Timestamp.fromDate(lastRepairAt!),
      'lastReportId': lastReportId,
      'statusUpdatedAt':
          statusUpdatedAt == null ? null : Timestamp.fromDate(statusUpdatedAt!),
    };
  }

  factory PoleModel.fromMap(Map<String, dynamic> map) {
    return PoleModel(
      poleId: map['poleId'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      ward: (map['ward'] as num?)?.toInt() ?? 0,
      address: map['address'] as String? ?? '',
      addedBy: map['addedBy'] as String? ?? '',
      createdAt: readDate(map['createdAt']) ?? DateTime.now(),
      status: map['status'] as String? ?? working,
      lastRepairAt: readDate(map['lastRepairAt']),
      lastReportId: map['lastReportId'] as String?,
      statusUpdatedAt: readDate(map['statusUpdatedAt']),
    );
  }
}
