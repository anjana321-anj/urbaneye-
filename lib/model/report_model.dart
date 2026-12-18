import 'package:cloud_firestore/cloud_firestore.dart';

/// US-12: Report data model with "I face this too" upvoting support.
class ReportModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final int ward;
  final String status; // Pending, Assigned, In Progress, Resolved
  final String? photoUrl;
  final String? videoUrl;
  final double latitude;
  final double longitude;
  final int upvoteCount;
  final List<String> upvotedUserIds;
  final DateTime createdAt;

  ReportModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.ward,
    required this.status,
    this.photoUrl,
    this.videoUrl,
    required this.latitude,
    required this.longitude,
    this.upvoteCount = 0,
    List<String>? upvotedUserIds,
    DateTime? createdAt,
  })  : upvotedUserIds = upvotedUserIds ?? [],
        createdAt = createdAt ?? DateTime.now();

  bool hasUserUpvoted(String uid) => upvotedUserIds.contains(uid);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'category': category,
      'ward': ward,
      'status': status,
      'photoUrl': photoUrl,
      'videoUrl': videoUrl,
      'latitude': latitude,
      'longitude': longitude,
      'upvoteCount': upvoteCount,
      'upvotedUserIds': upvotedUserIds,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      ward: map['ward'] ?? 1,
      status: map['status'] ?? 'Pending',
      photoUrl: map['photoUrl'],
      videoUrl: map['videoUrl'],
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      upvoteCount: map['upvoteCount'] ?? 0,
      upvotedUserIds: List<String>.from(map['upvotedUserIds'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
