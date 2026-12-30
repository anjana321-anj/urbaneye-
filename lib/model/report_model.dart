import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/model/user_model.dart';

/// The main document of Urban Eye, stored in `reports`.
/// Comments next to each field say which user story needs it.
class ReportModel {
  String id;
  String trackingId; // US-11  UE-<CATEGORY>-<YEAR>-<NUMBER>

  // what
  String category; // US-08 (also the department key)
  String subCategory; // US-08
  String description;
  List<String> mediaUrls; // US-05
  String mediaType; // photo | video
  String? afterPhotoUrl; // US-57 / US-71 "after" photo
  double? afterPhotoDistance; // US-57 metres from the report location

  // where (US-06, US-07)
  double latitude;
  double longitude;
  String address;
  int ward;

  // who
  String reporterId;
  String reporterName;
  bool isAnonymous; // US-09
  bool isConfidential; // US-50 whistleblower: hidden from everyone
  List<String> reporterIds; // US-55 every reporter of a merged issue
  int reportCount; // US-55 number of people who reported it

  // workflow
  String status;
  List<TimelineEntry> timeline; // US-12
  String? rejectReason; // US-12 / US-15
  bool isPublished; // US-14 only verified reports are public
  String? assignedAdminId; // US-68
  String? assignedAdminEmail; // US-67
  String? assignedAdminName;
  String? assignedWorkerId; // US-71 / US-73
  String? assignedWorkerName;
  String? mergedInto; // US-55
  DateTime? forwardedAt; // US-21

  // category specific fields
  String? violationType; // US-17 parking
  String? plateNumber; // US-16 parking OCR
  String? plateKey; // US-19 plate without spaces/dashes, to count violations
  List<String> wasteTypes; // US-24 waste
  String? poleId; // US-30 street light
  String? severity; // US-37 road
  String? waterDepth; // US-44 waterlogging
  List<String> sharedDepartments; // US-49 debris on road -> also Road Admin

  // US-62 reopen
  String? reopenReason;
  String? reopenPhotoUrl;
  int reopenCount;

  // US-59 comments
  int commentCount;

  // Sprint 7
  DateTime? dueAt; // US-72 SLA deadline
  bool escalated; // US-72 sent to the Super Admin
  bool rejectedAsFake; // US-04 counts towards flagging the account
  bool pointsVerified; // US-60 10 points already given
  bool pointsResolved; // US-60 5 bonus points already given

  // US-61 rate resolution quality (1 - 5 stars)
  int? rating;
  String? ratingComment;
  DateTime? ratedAt;

  // priority (US-56) + engagement (US-58)
  bool isUrgent;
  int priorityScore;
  int upvotes;
  List<String> upvoterIds;

  DateTime capturedAt; // original capture time (watermark, US-18)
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
    this.plateKey,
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
    this.ratingComment,
    this.ratedAt,
    this.dueAt,
    this.escalated = false,
    this.rejectedAsFake = false,
    this.pointsVerified = false,
    this.pointsResolved = false,
    this.isUrgent = false,
    this.priorityScore = 0,
    this.upvotes = 0,
    this.upvoterIds = const [],
    required this.capturedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Department is decided by the category (US-68).
  String get department => category;

  /// US-09 / US-14 / US-50: name the public sees.
  String get publicReporterName =>
      (isAnonymous || isConfidential) ? "Anonymous Citizen" : reporterName;

  /// Time of the latest "Resolved" step of the timeline.
  DateTime? get resolvedAt {
    DateTime? at;
    for (final t in timeline) {
      if (t.status == 'resolved') at = t.at;
    }
    return at;
  }

  /// US-62: the reporter can reopen within 7 days of resolution.
  bool get canReopen {
    final at = resolvedAt;
    return status == 'resolved' &&
        at != null &&
        DateTime.now().difference(at).inDays < AppRules.reopenDays;
  }

  /// US-72: open and past its SLA deadline. Reports from before Sprint 7
  /// have no deadline and use the old 7-day rule.
  bool get isOverdue {
    if (!isOpen) return false;
    final due = dueAt ?? createdAt.add(const Duration(days: AppRules.overdueDays));
    return DateTime.now().isAfter(due);
  }

  /// US-61: the reporter can rate the work once, within 7 days of resolution.
  bool get canRate {
    final at = resolvedAt;
    return status == 'resolved' &&
        rating == null &&
        at != null &&
        DateTime.now().difference(at).inDays < AppRules.ratingDays;
  }

  /// US-19: "BA 2 PA 1234", "ba-2-pa-1234" and "BA2PA1234" are the same plate.
  static String plateKeyOf(String plate) =>
      plate.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\u0900-\u097F]'), '');

  /// US-49: department of the report or a department it is shared with.
  bool belongsTo(String? departmentKey) =>
      departmentKey != null &&
      (department == departmentKey || sharedDepartments.contains(departmentKey));

  /// US-13: edit / withdraw only while still "Submitted".
  bool get canEditOrWithdraw => status == ReportStatus.submitted;

  bool get isOpen => ReportStatus.open.contains(status);

  String? get coverImage =>
      mediaType == 'photo' && mediaUrls.isNotEmpty ? mediaUrls.first : null;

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
      'plateKey': plateKey,
      'wasteTypes': wasteTypes,
      'poleId': poleId,
      'severity': severity,
      'waterDepth': waterDepth,
      'sharedDepartments': sharedDepartments,
      'reopenReason': reopenReason,
      'reopenPhotoUrl': reopenPhotoUrl,
      'reopenCount': reopenCount,
      'commentCount': commentCount,
      'dueAt': dueAt == null ? null : Timestamp.fromDate(dueAt!),
      'escalated': escalated,
      'rejectedAsFake': rejectedAsFake,
      'pointsVerified': pointsVerified,
      'pointsResolved': pointsResolved,
      'rating': rating,
      'ratingComment': ratingComment,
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
      plateKey: map['plateKey'] as String? ??
          (map['plateNumber'] == null ? null : plateKeyOf(map['plateNumber'] as String)),
      wasteTypes: strings(map['wasteTypes']),
      poleId: map['poleId'] as String?,
      severity: map['severity'] as String?,
      waterDepth: map['waterDepth'] as String?,
      sharedDepartments: strings(map['sharedDepartments']),
      reopenReason: map['reopenReason'] as String?,
      reopenPhotoUrl: map['reopenPhotoUrl'] as String?,
      reopenCount: (map['reopenCount'] as num?)?.toInt() ?? 0,
      commentCount: (map['commentCount'] as num?)?.toInt() ?? 0,
      dueAt: readDate(map['dueAt']),
      escalated: map['escalated'] as bool? ?? false,
      rejectedAsFake: map['rejectedAsFake'] as bool? ?? false,
      pointsVerified: map['pointsVerified'] as bool? ?? false,
      pointsResolved: map['pointsResolved'] as bool? ?? false,
      rating: (map['rating'] as num?)?.toInt(),
      ratingComment: map['ratingComment'] as String?,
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
