import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/services/ocr_service.dart';
import 'package:urban_eye/services/priority_service.dart';
import 'package:urban_eye/viewmodel/report_filter.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Pure logic tests (no Firebase needed):  flutter test
void main() {
  group('US-01 email registration validation', () {
    test('accepts valid emails', () {
      expect(UserViewModel.isValidEmail('ram@gmail.com'), isTrue);
      expect(UserViewModel.isValidEmail('admin@kathmandu.gov.np'), isTrue);
    });
    test('rejects invalid emails', () {
      expect(UserViewModel.isValidEmail('ram@'), isFalse);
      expect(UserViewModel.isValidEmail('ram.gmail.com'), isFalse);
    });
    test('mobile number must be a Nepali 97/98 number', () {
      expect(UserViewModel.isValidContact('9812345678'), isTrue);
      expect(UserViewModel.isValidContact('9612345678'), isFalse);
      expect(UserViewModel.isValidContact('981234567'), isFalse);
    });
  });

  group('US-56 priority score', () {
    test('urgent + dangerous beats minor', () {
      final urgent = PriorityService.calculate(
          isUrgent: true, severity: Categories.severityDangerous);
      final minor = PriorityService.calculate(
          isUrgent: false, severity: Categories.severityMinor);
      expect(urgent, greaterThan(minor));
    });
    test('upvotes and extra reporters raise the score', () {
      final base = PriorityService.calculate(isUrgent: false);
      final more = PriorityService.calculate(
          isUrgent: false, reportCount: 3, upvotes: 5);
      expect(
        more,
        base + 2 * PriorityService.perExtraReporter + 5 * PriorityService.perUpvote,
      );
    });
  });

  group('Urgent sub-categories (US-24, US-31, US-42, US-43)', () {
    test('open manhole / exposed wire / contaminated water are urgent', () {
      expect(Categories.isUrgent(subCategory: 'Open manhole'), isTrue);
      expect(Categories.isUrgent(subCategory: 'Exposed wire'), isTrue);
      expect(Categories.isUrgent(subCategory: 'Contaminated water'), isTrue);
      expect(Categories.isUrgent(subCategory: 'Pothole'), isFalse);
    });
    test('hazardous waste is high priority', () {
      expect(
        Categories.isUrgent(
          subCategory: 'Garbage pile',
          wasteTypes: [Categories.hazardousWaste],
        ),
        isTrue,
      );
    });
  });

  group('US-16 plate parsing', () {
    test('finds an embossed English plate', () {
      expect(OcrService.pickPlate(['NEPAL', 'BA 2 PA 4567']), 'BA 2 PA 4567');
    });
    test('finds a Devanagari plate', () {
      expect(OcrService.pickPlate(['बा २ प ४५६७']), isNotNull);
    });
    test('returns null when nothing looks like a plate', () {
      expect(OcrService.pickPlate(['hello']), isNull);
    });
  });

  test('US-06 ward parsing from address', () {
    expect(LocationService.parseWard('Kathmandu Ward 10, Baneshwor'), 10);
    expect(LocationService.parseWard('Wada No. 4'), 4);
    expect(LocationService.parseWard('Thamel'), isNull);
  });

  test('US-07 municipality boundary', () {
    expect(AppRules.isInsideMunicipality(27.7041, 85.3075), isTrue);
    expect(AppRules.isInsideMunicipality(28.2096, 83.9856), isFalse); // Pokhara
  });

  test('US-25 weekday mapping', () {
    expect(
      ScheduleSlot(day: 'Sunday', startTime: '07:00', endTime: '09:00').weekdayNumber,
      DateTime.sunday,
    );
    expect(
      ScheduleSlot(day: 'Monday', startTime: '07:00', endTime: '09:00').weekdayNumber,
      DateTime.monday,
    );
  });

  test('US-15 In Progress card shows every status it counts', () {
    ReportModel report(String status) => ReportModel(
          id: status,
          trackingId: status,
          category: Categories.parking,
          subCategory: 'Car',
          description: '',
          mediaUrls: const [],
          mediaType: 'photo',
          latitude: 27.7,
          longitude: 85.3,
          address: '',
          ward: 1,
          reporterId: 'u',
          reporterName: 'u',
          status: status,
          capturedAt: DateTime(2026),
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );
    final all = [...ReportStatus.active, 'submitted', 'resolved', 'rejected']
        .map(report)
        .toList();
    final filter = ReportFilter()..showActive();
    expect(filter.isEmpty, isFalse);
    expect(filter.apply(all).map((r) => r.id).toSet(), ReportStatus.active.toSet());
    filter.showStatus(ReportStatus.resolved);
    expect(filter.apply(all).map((r) => r.id), ['resolved']);
    filter.clear();
    expect(filter.apply(all).length, all.length);
  });

  test('US-41 urgent reports on top, then priority', () {
    ReportModel report(String id, bool urgent, int score) => ReportModel(
          id: id,
          trackingId: id,
          category: Categories.water,
          subCategory: 'Pipe leak',
          description: '',
          mediaUrls: const [],
          mediaType: 'photo',
          latitude: 27.7,
          longitude: 85.3,
          address: '',
          ward: 1,
          reporterId: 'u',
          reporterName: 'u',
          isUrgent: urgent,
          priorityScore: score,
          capturedAt: DateTime(2026),
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );
    final filter = ReportFilter()..sortBy = SortBy.priority;
    final sorted = filter.apply(
      [report('a', false, 90), report('b', true, 10), report('c', false, 50)],
      urgentOnTop: true,
    );
    expect(sorted.map((e) => e.id).toList(), ['b', 'a', 'c']);
  });
}
