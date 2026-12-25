import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/model/user_model.dart';

class ReportModel {
  String id;
  String trackingId;
  String category;
  String subCategory;
  String description;
  List<String> mediaUrls;
  String mediaType;
  String? afterPhotoUrl;
  double? afterPhotoDistance;
  double latitude;
  double longitude;
  String address;
  int ward;
  String reporterId;
  String reporterName;
  bool isAnonymous;
  bool isConfidential;
  List<String> reporterIds;
  int reportCount;
  String status;
  List<TimelineEntry> timeline;
  String? rejectReason;
  bool isPublished;
  String? assignedAdminId;
  String? assignedAdminEmail;
  String? assignedAdminName;
  String? assignedWorkerId;
  String? assignedWorkerName;
  String? mergedInto;
  DateTime? forwardedAt;
  String? violationType;
  String? plateNumber;
  List<String> wasteTypes;
  String? poleId;
  String? severity;
  String? waterDepth;
  List<String> sharedDepartments;

  // US-62 reopen
  String? reopenReason;
  String? reopenPhotoUrl;
  int reopenCount;
  int commentCount;
  int? rating;
  String? resolutionFeedback;
  DateTime? ratedAt;

  bool isUrgent;
  int priorityScore;
  int upvotes;
  List<String> upvoterIds;
  DateTime capturedAt;
  DateTime createdAt;
  DateTime updatedAt;

  ReportModel({
    required this.id,
    required this.trackingId,
    required this.category,
    required this.subCategory,
    required this.description,
    required this.mediaUrls,
    required this.mediaType,
    this.afterPhotoUrl,
    this.afterPhotoDistance,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.ward,
    required this.reporterId,
    required this.reporterName,
    this.isAnonymous = false,
    this.isConfidential = false,
    this.reporterIds = const [],
    this.reportCount = 1,
    this.status = ReportStatus.submitted,
    this.timeline = const [],
    this.rejectReason,
    this.isPublished = false,
    this.assignedAdminId,
    this.assignedAdminEmail,
    this.assignedAdminName,
    this.assignedWorkerId,
    this.assignedWorkerName,
    this.mergedInto,
    this.forwardedAt,
    this.violationType,
    this.plateNumber,
    this.wasteTypes = const [],
    this.poleId,
    this.severity,
    this.waterDepth,
    this.sharedDepartments = const [],
    this.reopenReason,
    this.reopenPhotoUrl,
    this.reopenCount = 0,
    this.commentCount = 0,
    this.rating,
    this.resolutionFeedback,
    this.ratedAt,
    this.isUrgent = false,
    this.priorityScore = 0,
    this.upvotes = 0,
    this.upvoterIds = const [],
    required this.capturedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  String get department => category;

  String get publicReporterName =>
      (isAnonymous || isConfidential) ? "Anonymous Citizen" : reporterName;

  DateTime? get resolvedAt {
    DateTime? at;
    for (final t in timeline) {
      if (t.status == 'resolved') at = t.at;
    }
    return at;
  }

  /// US-62: reporter can reopen within 7 days of resolution.
  bool get canReopen {
    final at = resolvedAt;
    return status == 'resolved' &&
        at != null &&
        DateTime.now().difference(at).inDays < AppRules.reopenDays;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trackingId': trackingId,
      'category': category,
      'department': department,
      'subCategory': subCategory,
      'description': description,
      'mediaUrls': mediaUrls,
      'mediaType': mediaType,
      'afterPhotoUrl': afterPhotoUrl,
      'afterPhotoDistance': afterPhotoDistance,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'ward': ward,
      'reporterId': reporterId,
      'reporterName': reporterName,
      'isAnonymous': isAnonymous,
      'isConfidential': isConfidential,
      'reporterIds': reporterIds,
      'reportCount': reportCount,
      'status': status,
      'timeline': timeline.map((t) => t.toMap()).toList(),
      'rejectReason': rejectReason,
      'isPublished': isPublished,
      'assignedAdminId': assignedAdminId,
      'assignedAdminEmail': assignedAdminEmail,
      'assignedAdminName': assignedAdminName,
      'assignedWorkerId': assignedWorkerId,
      'assignedWorkerName': assignedWorkerName,
      'mergedInto': mergedInto,
      'forwardedAt': forwardedAt == null ? null : Timestamp.fromDate(forwardedAt!),
      'violationType': violationType,
      'plateNumber': plateNumber,
      'wasteTypes': wasteTypes,
      'poleId': poleId,
      'severity': severity,
      'waterDepth': waterDepth,
      'sharedDepartments': sharedDepartments,
      'reopenReason': reopenReason,
      'reopenPhotoUrl': reopenPhotoUrl,
      'reopenCount': reopenCount,
      'commentCount': commentCount,
      'rating': rating,
      'resolutionFeedback': resolutionFeedback,
      'ratedAt': ratedAt == null ? null : Timestamp.fromDate(ratedAt!),
      'isUrgent': isUrgent,
      'priorityScore': priorityScore,
      'upvotes': upvotes,
      'upvoterIds': upvoterIds,
      'capturedAt': Timestamp.fromDate(capturedAt),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    List<String> strings(dynamic v) =>
        (v as List<dynamic>? ?? []).map((e) => e.toString()).toList();

    DateTime? readDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    return ReportModel(
      id: map['id'] as String? ?? '',
      trackingId: map['trackingId'] as String? ?? '',
      category: map['category'] as String? ?? '',
      subCategory: map['subCategory'] as String? ?? '',
      description: map['description'] as String? ?? '',
      mediaUrls: strings(map['mediaUrls']),
      mediaType: map['mediaType'] as String? ?? 'photo',
      afterPhotoUrl: map['afterPhotoUrl'] as String?,
      afterPhotoDistance: (map['afterPhotoDistance'] as num?)?.toDouble(),
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      address: map['address'] as String? ?? '',
      ward: (map['ward'] as num?)?.toInt() ?? 0,
      reporterId: map['reporterId'] as String? ?? '',
      reporterName: map['reporterName'] as String? ?? '',
      isAnonymous: map['isAnonymous'] as bool? ?? false,
      isConfidential: map['isConfidential'] as bool? ?? false,
      reporterIds: strings(map['reporterIds']),
      reportCount: (map['reportCount'] as num?)?.toInt() ?? 1,
      status: map['status'] as String? ?? ReportStatus.submitted,
      timeline: (map['timeline'] as List<dynamic>? ?? [])
          .map((e) => TimelineEntry.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      rejectReason: map['rejectReason'] as String?,
      isPublished: map['isPublished'] as bool? ?? false,
      assignedAdminId: map['assignedAdminId'] as String?,
      assignedAdminEmail: map['assignedAdminEmail'] as String?,
      assignedAdminName: map['assignedAdminName'] as String?,
      assignedWorkerId: map['assignedWorkerId'] as String?,
      assignedWorkerName: map['assignedWorkerName'] as String?,
      mergedInto: map['mergedInto'] as String?,
      forwardedAt: readDate(map['forwardedAt']),
      violationType: map['violationType'] as String?,
      plateNumber: map['plateNumber'] as String?,
      wasteTypes: strings(map['wasteTypes']),
      poleId: map['poleId'] as String?,
      severity: map['severity'] as String?,
      waterDepth: map['waterDepth'] as String?,
      sharedDepartments: strings(map['sharedDepartments']),
      reopenReason: map['reopenReason'] as String?,
      reopenPhotoUrl: map['reopenPhotoUrl'] as String?,
      reopenCount: (map['reopenCount'] as num?)?.toInt() ?? 0,
      commentCount: (map['commentCount'] as num?)?.toInt() ?? 0,
      rating: (map['rating'] as num?)?.toInt(),
      resolutionFeedback: map['resolutionFeedback'] as String?,
      ratedAt: readDate(map['ratedAt']),
      isUrgent: map['isUrgent'] as bool? ?? false,
      priorityScore: (map['priorityScore'] as num?)?.toInt() ?? 0,
      upvotes: (map['upvotes'] as num?)?.toInt() ?? 0,
      upvoterIds: strings(map['upvoterIds']),
      capturedAt: readDate(map['capturedAt']) ?? DateTime.now(),
      createdAt: readDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: readDate(map['updatedAt']) ?? DateTime.now(),
    );
  }
}
