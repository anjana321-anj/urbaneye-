import 'dart:io';

import 'package:urban_eye/model/report_draft.dart';

/// US-10 Offline report saving with auto-sync.
/// A report the citizen submitted without internet. It is kept on the
/// phone (photos copied to the app folder, details in SharedPreferences)
/// with the label "Pending upload" and uploaded when internet returns.
/// The original capture time and GPS location are kept (US-10.4).
class PendingReport {
  String id;
  String userId;
  String category;
  String subCategory;
  String description;
  List<String> photoPaths;
  String? videoPath;
  double? latitude;
  double? longitude;
  String address;
  int? ward;
  bool isAnonymous;
  bool isConfidential;
  String? violationType;
  String plateNumber;
  List<String> wasteTypes;
  String poleId;
  String? severity;
  String? waterDepth;
  DateTime capturedAt;
  DateTime savedAt;
  String? lastError;

  PendingReport({
    required this.id,
    required this.userId,
    required this.category,
    required this.subCategory,
    required this.description,
    required this.photoPaths,
    this.videoPath,
    this.latitude,
    this.longitude,
    required this.address,
    this.ward,
    this.isAnonymous = false,
    this.isConfidential = false,
    this.violationType,
    this.plateNumber = '',
    this.wasteTypes = const [],
    this.poleId = '',
    this.severity,
    this.waterDepth,
    required this.capturedAt,
    required this.savedAt,
    this.lastError,
  });

  /// Copy of the form; [photoPaths] / [videoPath] are the saved copies.
  factory PendingReport.fromDraft({
    required String id,
    required String userId,
    required ReportDraft draft,
    required List<String> photoPaths,
    String? videoPath,
  }) {
    return PendingReport(
      id: id,
      userId: userId,
      category: draft.category,
      subCategory: draft.subCategory,
      description: draft.description,
      photoPaths: photoPaths,
      videoPath: videoPath,
      latitude: draft.latitude,
      longitude: draft.longitude,
      address: draft.address,
      ward: draft.ward,
      isAnonymous: draft.isAnonymous,
      isConfidential: draft.isConfidential,
      violationType: draft.violationType,
      plateNumber: draft.plateNumber,
      wasteTypes: List<String>.from(draft.wasteTypes),
      poleId: draft.poleId,
      severity: draft.severity,
      waterDepth: draft.waterDepth,
      capturedAt: draft.capturedAt,
      savedAt: DateTime.now(),
    );
  }

  /// Back to a draft so the normal submit code uploads it.
  ReportDraft toDraft() {
    final d = ReportDraft(category: category)
      ..subCategory = subCategory
      ..description = description
      ..photos = photoPaths.map((p) => File(p)).toList()
      ..video = videoPath == null ? null : File(videoPath!)
      ..latitude = latitude
      ..longitude = longitude
      ..address = address
      ..ward = ward
      ..isAnonymous = isAnonymous
      ..isConfidential = isConfidential
      ..violationType = violationType
      ..plateNumber = plateNumber
      ..wasteTypes = List<String>.from(wasteTypes)
      ..poleId = poleId
      ..severity = severity
      ..waterDepth = waterDepth
      ..capturedAt = capturedAt;
    return d;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'category': category,
      'subCategory': subCategory,
      'description': description,
      'photoPaths': photoPaths,
      'videoPath': videoPath,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'ward': ward,
      'isAnonymous': isAnonymous,
      'isConfidential': isConfidential,
      'violationType': violationType,
      'plateNumber': plateNumber,
      'wasteTypes': wasteTypes,
      'poleId': poleId,
      'severity': severity,
      'waterDepth': waterDepth,
      'capturedAt': capturedAt.toIso8601String(),
      'savedAt': savedAt.toIso8601String(),
      'lastError': lastError,
    };
  }

  factory PendingReport.fromMap(Map<String, dynamic> map) {
    List<String> strings(dynamic v) =>
        (v as List<dynamic>? ?? []).map((e) => e.toString()).toList();

    return PendingReport(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      category: map['category'] as String? ?? '',
      subCategory: map['subCategory'] as String? ?? '',
      description: map['description'] as String? ?? '',
      photoPaths: strings(map['photoPaths']),
      videoPath: map['videoPath'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      address: map['address'] as String? ?? '',
      ward: (map['ward'] as num?)?.toInt(),
      isAnonymous: map['isAnonymous'] as bool? ?? false,
      isConfidential: map['isConfidential'] as bool? ?? false,
      violationType: map['violationType'] as String?,
      plateNumber: map['plateNumber'] as String? ?? '',
      wasteTypes: strings(map['wasteTypes']),
      poleId: map['poleId'] as String? ?? '',
      severity: map['severity'] as String?,
      waterDepth: map['waterDepth'] as String?,
      capturedAt: DateTime.tryParse(map['capturedAt'] as String? ?? '') ?? DateTime.now(),
      savedAt: DateTime.tryParse(map['savedAt'] as String? ?? '') ?? DateTime.now(),
      lastError: map['lastError'] as String?,
    );
  }
}
