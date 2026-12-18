import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/services/watermark_service.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';

void main() {
  group('US-01 Nepali mobile validation', () {
    test('accepts 98/97 numbers with 10 digits', () {
      expect(AuthViewModel.isValidNepaliMobile('9812345678'), isTrue);
      expect(AuthViewModel.isValidNepaliMobile('9741234567'), isTrue);
    });
    test('rejects wrong numbers', () {
      expect(AuthViewModel.isValidNepaliMobile('981234567'), isFalse);
      expect(AuthViewModel.isValidNepaliMobile('9612345678'), isFalse);
      expect(AuthViewModel.isValidNepaliMobile('01-4123456'), isFalse);
    });
  });

  group('US-07 Watermark formatting', () {
    test('formats timestamp and GPS coordinates correctly', () {
      final now = DateTime(2026, 12, 9, 14, 30);
      final watermark = WatermarkService.generateWatermarkText(
        dateTime: now,
        latitude: 27.7172,
        longitude: 85.3240,
        ward: 4,
      );
      expect(watermark, contains('2026-12-09 14:30:00'));
      expect(watermark, contains('Ward 4'));
    });
  });

  group('US-12 Upvote feature', () {
    test('tracks upvote count and user state', () {
      final report = ReportModel(
        id: 'rep_01',
        userId: 'user_1',
        title: 'Overflowing garbage bin',
        description: 'Bin near market is full',
        category: ReportCategories.overflowingBin,
        ward: 4,
        status: 'Pending',
        latitude: 27.7,
        longitude: 85.3,
        upvoteCount: 3,
        upvotedUserIds: ['user_2', 'user_3', 'user_4'],
      );

      expect(report.upvoteCount, equals(3));
      expect(report.hasUserUpvoted('user_2'), isTrue);
      expect(report.hasUserUpvoted('user_99'), isFalse);
    });
  });

  group('US-26 Waste Schedule parsing', () {
    test('parses collection slots correctly', () {
      final slot = CollectionSlot(
        dayName: 'Monday',
        weekdayNumber: 1,
        timeSlot: '07:00 AM - 09:00 AM',
        wasteType: 'Organic Waste',
      );
      expect(slot.weekdayNumber, equals(1));
      expect(slot.wasteType, equals('Organic Waste'));
    });
  });

  group('SortByOption label extension', () {
    test('returns correct human readable label', () {
      expect(SortByOption.mostUpvoted.label, contains('Upvoted'));
    });
  });
}
