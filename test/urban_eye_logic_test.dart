import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/services/ocr_service.dart';
import 'package:urban_eye/services/priority_service.dart';
import 'package:urban_eye/viewmodel/report_filter.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';
import 'package:urban_eye/model/building_permit_model.dart';
import 'package:urban_eye/model/plate_history.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/services/flood_cluster_service.dart';
import 'package:urban_eye/services/geo_service.dart';
import 'package:urban_eye/viewmodel/missed_pickup_view_model.dart';
import 'package:urban_eye/viewmodel/offender_view_model.dart';
import 'package:urban_eye/viewmodel/rating_view_model.dart';
import 'package:urban_eye/model/civic_badge.dart';
import 'package:urban_eye/model/sla_config.dart';
import 'package:urban_eye/services/ai_vision_service.dart';
import 'package:urban_eye/services/profanity_filter.dart';
import 'package:urban_eye/viewmodel/points_view_model.dart';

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

  ReportModel make({
    String id = 'r',
    String category = Categories.road,
    String subCategory = 'Pothole',
    String status = 'submitted',
    double lat = 27.7,
    double lng = 85.3,
    String? plate,
    int? rating,
    DateTime? resolvedOn,
  }) {
    final now = DateTime.now();
    return ReportModel(
      id: id,
      trackingId: id,
      category: category,
      subCategory: subCategory,
      description: '',
      mediaUrls: const [],
      mediaType: 'photo',
      latitude: lat,
      longitude: lng,
      address: '',
      ward: 1,
      reporterId: 'u',
      reporterName: 'u',
      status: status,
      plateNumber: plate,
      plateKey: plate == null ? null : ReportModel.plateKeyOf(plate),
      rating: rating,
      timeline: resolvedOn == null
          ? const []
          : [TimelineEntry(status: 'resolved', at: resolvedOn, byId: 'a', byName: 'a')],
      capturedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('US-19 repeat offender', () {
    test('plate key ignores spaces, dashes and case', () {
      expect(ReportModel.plateKeyOf('ba 2 pa-1234'), 'BA2PA1234');
      expect(ReportModel.plateKeyOf('BA2PA1234'), 'BA2PA1234');
    });
    test('only verified reports count; 3 = repeat offender', () {
      final history = PlateHistory(plateKey: 'BA2PA1234', plateNumber: 'BA 2 PA 1234', reports: [
        make(id: '1', category: Categories.parking, status: 'verified', plate: 'BA 2 PA 1234'),
        make(id: '2', category: Categories.parking, status: 'resolved', plate: 'BA2PA1234'),
        make(id: '3', category: Categories.parking, status: 'rejected', plate: 'BA2PA1234'),
        make(id: '4', category: Categories.parking, status: 'submitted', plate: 'BA2PA1234'),
      ]);
      expect(history.violationCount, 2);
      expect(history.isRepeatOffender, isFalse);
      history.reports.add(make(id: '5', category: Categories.parking, status: 'forwarded', plate: 'BA2PA1234'));
      expect(history.isRepeatOffender, isTrue);
    });
    test('dashboard counts violations per plate', () {
      final counts = OffenderViewModel.countByPlate([
        make(id: '1', status: 'verified', plate: 'BA 1 KHA 1'),
        make(id: '2', status: 'verified', plate: 'ba-1-kha-1'),
        make(id: '3', status: 'submitted', plate: 'BA1KHA1'),
      ]);
      expect(counts['BA1KHA1'], 2);
    });
  });

  group('US-28 live truck', () {
    test('GPS only during working hours', () {
      final truck = TruckModel(id: 't', truckNumber: 'BA 2 KHA 1', routeWards: const [1],
          workStart: '06:00', workEnd: '18:00');
      expect(truck.isWorkingTime(DateTime(2026, 1, 1, 7, 30)), isTrue);
      expect(truck.isWorkingTime(DateTime(2026, 1, 1, 5, 59)), isFalse);
      expect(truck.isWorkingTime(DateTime(2026, 1, 1, 18, 0)), isFalse);
    });
    test('ETA uses 15 km/h when the truck stands still', () {
      // 1 km straight = 1.3 km by road at 15 km/h = 5.2 min
      expect(GeoService.etaMinutes(1000, 0), 5);
      expect(GeoService.etaMinutes(10, 0), 1);
    });
    test('distance between two points', () {
      final d = GeoService.distanceMeters(27.7000, 85.3000, 27.7090, 85.3000);
      expect(d, closeTo(1000, 15));
    });
  });

  group('US-29 missed pickup', () {
    final schedule = ScheduleModel(
      ward: 1,
      slots: [ScheduleSlot(day: 'Monday', startTime: '07:00', endTime: '09:00')],
      updatedBy: 'a',
      updatedAt: DateTime(2026),
    );
    test('not available before the slot ends', () {
      // Monday 14 Dec 2026, 08:00 -> slot not finished; earlier Mondays too old
      expect(MissedPickupViewModel.lastPassedSlot(schedule, DateTime(2026, 12, 14, 8)), isNull);
    });
    test('available after the slot ends (same day and up to 2 days later)', () {
      expect(MissedPickupViewModel.lastPassedSlot(schedule, DateTime(2026, 12, 14, 9, 30))?.slot.day, 'Monday');
      expect(MissedPickupViewModel.lastPassedSlot(schedule, DateTime(2026, 12, 16, 10)), isNotNull);
      expect(MissedPickupViewModel.lastPassedSlot(schedule, DateTime(2026, 12, 18, 10)), isNull);
    });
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

  test('US-45 3 waterlogging reports within 300 m = flood-prone area', () {
    final reports = [
      make(id: '1', subCategory: Categories.waterlogging, lat: 27.7000, lng: 85.3000),
      make(id: '2', subCategory: Categories.waterlogging, lat: 27.7005, lng: 85.3004),
      make(id: '3', subCategory: Categories.waterlogging, lat: 27.7010, lng: 85.3002),
      make(id: '4', subCategory: Categories.waterlogging, lat: 27.7500, lng: 85.3500),
    ];
    final areas = FloodClusterService.findAreas(reports);
    expect(areas.length, 1);
    expect(areas.first.reportCount, 3);
  });

  test('US-51 an approved permit past its date is expired', () {
    BuildingPermitModel permit(DateTime until) => BuildingPermitModel(
          permitNumber: 'KMC-1',
          houseNumber: '12',
          ward: 1,
          address: '',
          status: BuildingPermitModel.approved,
          approvedFloors: 3,
          issuedOn: DateTime(2020),
          validUntil: until,
          updatedBy: 'a',
          updatedAt: DateTime(2020),
        );
    expect(permit(DateTime.now().add(const Duration(days: 30))).isValid, isTrue);
    expect(permit(DateTime(2021)).currentStatus, BuildingPermitModel.expired);
  });

  group('US-61 rating', () {
    test('open for 7 days after resolution, once', () {
      final now = DateTime.now();
      expect(make(status: 'resolved', resolvedOn: now.subtract(const Duration(days: 3))).canRate, isTrue);
      expect(make(status: 'resolved', resolvedOn: now.subtract(const Duration(days: 8))).canRate, isFalse);
      expect(make(status: 'resolved', rating: 4, resolvedOn: now).canRate, isFalse);
    });
    test('average of rated reports', () {
      expect(RatingViewModel.averageOf([make(rating: 4), make(rating: 5), make()]), 4.5);
      expect(RatingViewModel.averageOf([make()]), isNull);
    });
  });

  // ======================= Sprint 7 =======================

  group('US-04 abusive words are filtered', () {
    test('English and Nepali words become stars', () {
      expect(ProfanityFilter.clean('this is shit work'), 'this is **** work');
      expect(ProfanityFilter.hasAbuse('Muji, fix the road'), isTrue);
      expect(ProfanityFilter.clean('हरामी काम'), '***** काम');
    });
    test('normal words are not touched', () {
      expect(ProfanityFilter.hasAbuse('Shitake mushrooms near Dickens road'), isFalse);
      expect(ProfanityFilter.clean('Big pothole near school'), 'Big pothole near school');
    });
  });

  test('US-20 tap inside a no-parking zone', () {
    final square = [
      [27.700, 85.300],
      [27.700, 85.310],
      [27.710, 85.310],
      [27.710, 85.300],
    ];
    expect(GeoService.pointInPolygon(27.705, 85.305, square), isTrue);
    expect(GeoService.pointInPolygon(27.720, 85.305, square), isFalse);
  });

  test('US-38 pothole model labels become sub-category + severity', () {
    final s = AiVisionService.fromPotholeLabel('pothole_dangerous', 0.91);
    expect(s.subCategory, 'Pothole');
    expect(s.severity, Categories.severityDangerous);
    expect(AiVisionService.fromPotholeLabel('no_damage', 0.8).hasResult, isFalse);
  });

  group('US-60 civic points and badges', () {
    test('badges at 50, 200 and 500 points', () {
      expect(CivicBadge.unlocked(49), isEmpty);
      expect(CivicBadge.unlocked(50).length, 1);
      expect(CivicBadge.unlocked(500).length, 3);
      expect(CivicBadge.next(120)?.points, 200);
      expect(CivicBadge.next(600), isNull);
    });
    test('10 for verified, 5 more when resolved, 0 when rejected', () {
      final verified = make(status: 'verified')..pointsVerified = true;
      final resolved = make(status: 'resolved')
        ..pointsVerified = true
        ..pointsResolved = true;
      expect(PointsViewModel.pointsFor(verified), 10);
      expect(PointsViewModel.pointsFor(resolved), 15);
      expect(PointsViewModel.pointsFor(make(status: 'rejected')), 0);
    });
  });

  group('US-72 SLA deadlines', () {
    test('sub-category limit wins over the category', () {
      final sla = SlaConfig.defaults();
      expect(sla.hoursFor(Categories.water, 'Open manhole'), 24);
      expect(sla.hoursFor(Categories.water, 'Pipe leak'), 72);
    });
    test('open report past its deadline is overdue', () {
      final late = make(status: 'assigned')
        ..dueAt = DateTime.now().subtract(const Duration(hours: 1));
      final early = make(status: 'assigned')
        ..dueAt = DateTime.now().add(const Duration(hours: 1));
      final closed = make(status: 'resolved')
        ..dueAt = DateTime.now().subtract(const Duration(days: 3));
      expect(late.isOverdue, isTrue);
      expect(early.isOverdue, isFalse);
      expect(closed.isOverdue, isFalse);
    });
  });
}
