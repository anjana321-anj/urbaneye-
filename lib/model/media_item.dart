import 'dart:io';

enum MediaType { photo, video }

/// Model representing attached photo or video media for a report.
class MediaItem {
  final String id;
  final File file;
  final MediaType type;
  final String? thumbnailUrl;
  final int sizeBytes;
  final DateTime createdAt;

  MediaItem({
    required this.id,
    required this.file,
    required this.type,
    this.thumbnailUrl,
    required this.sizeBytes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isVideo => type == MediaType.video;
  bool get isPhoto => type == MediaType.photo;
}
