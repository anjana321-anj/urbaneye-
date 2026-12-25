import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/report_model.dart';

void main() {
  group('Offline Storage & Rating Tests', () {
    test('ReportDraft initializes with correct default values', () {
      final draft = ReportDraft(category: 'road');
      expect(draft.category, 'road');
      expect(draft.isAnonymous, false);
      expect(draft.isConfidential, false);
    });

    test('PendingReport serialization works correctly', () {
      final now = DateTime.now();
      final pending = PendingReport(
        id: 'p1',
        category: 'waste',
        subCategory: 'Organic',
        description: 'Overflowing bin',
        address: 'Baneshwor',
        ward: 10,
        isAnonymous: false,
        createdAt: now,
      );

      final map = pending.toMap();
      expect(map['category'], 'waste');
      expect(map['ward'], 10);

      final decoded = PendingReport.fromMap(map);
      expect(decoded.id, 'p1');
      expect(decoded.description, 'Overflowing bin');
    });

    test('ReportModel handles rating fields correctly', () {
      final now = DateTime.now();
      final report = ReportModel(
        id: '1',
        trackingId: 'UE-ROD-2026-00001',
        category: 'road',
        subCategory: 'Pothole',
        description: 'Test',
        mediaUrls: [],
        mediaType: 'photo',
        latitude: 27.7,
        longitude: 85.3,
        address: 'Kathmandu',
        ward: 1,
        reporterId: 'u1',
        reporterName: 'Test User',
        capturedAt: now,
        createdAt: now,
        updatedAt: now,
        rating: 5,
        resolutionFeedback: 'Great work!',
        ratedAt: now,
      );

      expect(report.rating, 5);
      expect(report.resolutionFeedback, 'Great work!');
      expect(report.ratedAt, now);
      expect(report.toMap()['rating'], 5);
    });
  });
}
