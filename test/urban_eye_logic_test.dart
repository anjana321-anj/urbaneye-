import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';

void main() {
  group('US-62 Reopen Issue Logic Tests', () {
    test('canReopen is true if resolved within 7 days', () {
      final resolvedAt = DateTime.now().subtract(const Duration(days: 3));
      final report = ReportModel(
        id: '1',
        trackingId: 'UE-ROD-2026-00001',
        category: 'road',
        subCategory: 'pothole',
        description: 'Test pothole',
        mediaUrls: [],
        mediaType: 'photo',
        latitude: 27.7,
        longitude: 85.3,
        address: 'Kathmandu',
        ward: 1,
        reporterId: 'user1',
        reporterName: 'John',
        status: 'resolved',
        timeline: [
          TimelineEntry(status: 'resolved', at: resolvedAt, byId: 'admin1', byName: 'Admin')
        ],
        capturedAt: resolvedAt,
        createdAt: resolvedAt,
        updatedAt: resolvedAt,
      );

      expect(report.canReopen, isTrue);
    });

    test('canReopen is false if resolved more than 7 days ago', () {
      final resolvedAt = DateTime.now().subtract(const Duration(days: 8));
      final report = ReportModel(
        id: '1',
        trackingId: 'UE-ROD-2026-00001',
        category: 'road',
        subCategory: 'pothole',
        description: 'Test pothole',
        mediaUrls: [],
        mediaType: 'photo',
        latitude: 27.7,
        longitude: 85.3,
        address: 'Kathmandu',
        ward: 1,
        reporterId: 'user1',
        reporterName: 'John',
        status: 'resolved',
        timeline: [
          TimelineEntry(status: 'resolved', at: resolvedAt, byId: 'admin1', byName: 'Admin')
        ],
        capturedAt: resolvedAt,
        createdAt: resolvedAt,
        updatedAt: resolvedAt,
      );

      expect(report.canReopen, isFalse);
    });
  });
}
