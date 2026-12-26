import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/services/ocr_service.dart';
import 'package:urban_eye/services/flood_cluster_service.dart';
import 'package:urban_eye/services/geo_service.dart';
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

  // ---------------- Sprint 5 ----------------

  group('US-44 waterlogging depth', () {
    test('waist or above is urgent, knee is not', () {
      expect(
        Categories.isUrgent(
            subCategory: Categories.waterlogging, waterDepth: Categories.depthWaist),
        isTrue,
      );
      expect(
        Categories.isUrgent(
            subCategory: Categories.waterlogging, waterDepth: Categories.depthKnee),
        isFalse,
      );
    });
  });

  test('US-49 debris on road is shared with the Road Admin', () {
    expect(Categories.sharedDepartmentsFor(Categories.debrisOnRoad), [Categories.road]);
    expect(Categories.sharedDepartmentsFor('No safety net'), isEmpty);
  });

  group('US-03 language', () {
    test('English returns the same text', () {
      AppLanguage.code = AppLanguage.english;
      expect(tr('Log In'), 'Log In');
    });
    test('Nepali returns the translation, unknown text stays English', () {
      AppLanguage.code = AppLanguage.nepali;
      expect(tr('Log In'), 'लगइन');
      expect(tr('Some new text'), 'Some new text');
      AppLanguage.code = AppLanguage.english;
    });
  });

  test('US-62 reopen only within 7 days of resolution', () {
    ReportModel resolvedAt(DateTime at) => ReportModel(
          id: 'x',
          trackingId: 'x',
          category: Categories.road,
          subCategory: 'Pothole',
          description: '',
          mediaUrls: const [],
          mediaType: 'photo',
          latitude: 27.7,
          longitude: 85.3,
          address: '',
          ward: 1,
          reporterId: 'u',
          reporterName: 'u',
          status: 'resolved',
          timeline: [TimelineEntry(status: 'resolved', at: at, byId: 'a', byName: 'a')],
          capturedAt: at,
          createdAt: at,
          updatedAt: at,
        );
    expect(resolvedAt(DateTime.now().subtract(const Duration(days: 2))).canReopen, isTrue);
    expect(resolvedAt(DateTime.now().subtract(const Duration(days: 9))).canReopen, isFalse);
  });

  // ======================= Sprint 6 =======================

  ReportModel waterlogging(String id, double lat, double lng) {
    final now = DateTime.now();
    return ReportModel(
      id: id,
      trackingId: id,
      category: Categories.water,
      subCategory: Categories.waterlogging,
      description: '',
      mediaUrls: const [],
      mediaType: 'photo',
      latitude: lat,
      longitude: lng,
      address: '',
      ward: 1,
      reporterId: 'u',
      reporterName: 'u',
      status: 'submitted',
      timeline: const [],
      capturedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('US-45 distance between two points', () {
    final d = GeoService.distanceMeters(27.7000, 85.3000, 27.7090, 85.3000);
    expect(d, closeTo(1000, 15));
  });

  test('US-45 3 waterlogging reports within 300 m = flood-prone area', () {
    final reports = [
      waterlogging('1', 27.7000, 85.3000),
      waterlogging('2', 27.7005, 85.3004),
      waterlogging('3', 27.7010, 85.3002),
      waterlogging('4', 27.7500, 85.3500),
    ];
    final areas = FloodClusterService.findAreas(reports);
    expect(areas.length, 1);
    expect(areas.first.reportCount, 3);
  });

  test('US-45 two waterlogging reports are not enough', () {
    final areas = FloodClusterService.findAreas([
      waterlogging('1', 27.7000, 85.3000),
      waterlogging('2', 27.7005, 85.3004),
    ]);
    expect(areas, isEmpty);
  });

  group('US-32 pole ID', () {
    test('reads the pole ID from the QR text', () {
      expect(PoleModel.idFromQr('UE-POLE:kmc-10-0231'), 'KMC-10-0231');
      expect(PoleModel.idFromQr('KMC-10-0231'), 'KMC-10-0231');
    });
    test('invalid IDs are rejected', () {
      expect(PoleModel.isValidFormat('KMC-10-0231'), isTrue);
      expect(PoleModel.isValidFormat('A'), isFalse);
      expect(PoleModel.isValidFormat('KMC_10?'), isFalse);
    });
  });
}
