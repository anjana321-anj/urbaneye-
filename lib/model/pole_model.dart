import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-32 QR code / pole ID scan.
/// Every street light pole has an ID (e.g. KMC-10-0231) printed on it as
/// text and as a QR code. Document id = pole ID in capital letters.
class PoleModel {
  String poleId;
  double latitude;
  double longitude;
  int ward;
  String address;
  String addedBy;
  DateTime createdAt;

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
    );
  }
}
