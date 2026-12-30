import 'package:urban_eye/constants/app_language.dart';

/// Firestore collection names and app-wide rules taken from the
/// acceptance criteria in the UrbanEye spreadsheet.
class Collections {
  static const String users = "users";
  static const String staff = "staff"; // invited admins + field workers (US-65, US-66)
  static const String reports = "reports";
  static const String counters = "counters"; // tracking ID numbers (US-11)
  static const String notifications = "notifications"; // in-app centre (US-63)
  static const String mail = "mail"; // Firebase "Trigger Email" extension (US-21, US-65, US-67)
  static const String schedules = "collection_schedules"; // US-25
  static const String settings = "settings";
  static const String comments = "comments"; // sub-collection of a report (US-59)
  static const String trucks = "trucks"; // garbage trucks (US-27, US-28)

  // ---------- Sprint 6 ----------
  static const String missedPickups = "missed_pickups"; // US-29
  static const String poles = "poles"; // street light poles + QR (US-32)
  static const String roadClosures = "road_closures"; // US-39
  static const String floodAreas = "flood_areas"; // US-45
  static const String permits = "building_permits"; // US-51

  // ---------- Sprint 7 ----------
  static const String parkingZones = "parking_zones"; // US-20
  static const String slaDoc = "sla"; // settings/sla  US-72 deadlines
}

class Roles {
  static const String citizen = "citizen";
  static const String fieldWorker = "field_worker";
  static const String deptAdmin = "dept_admin";
  static const String superAdmin = "super_admin";

  static String label(String role) => tr(englishLabel(role));

  /// English role name for data saved in Firestore (timeline).
  static String englishLabel(String role) {
    switch (role) {
      case fieldWorker:
        return "Field Worker";
      case deptAdmin:
        return "Department Admin";
      case superAdmin:
        return "Super Admin";
      default:
        return "Citizen";
    }
  }
}

class AppRules {
  // US-01 email login
  static const int minPasswordLength = 6;

  // US-05 media
  static const int maxPhotos = 5;
  static const int maxPhotoSizeBytes = 5 * 1024 * 1024;
  static const int maxVideoSeconds = 30;

  // US-18 parking gallery photos
  static const int parkingGalleryMaxAgeHours = 24;

  // US-55 duplicates
  static const double duplicateRadiusMeters = 50;
  static const int duplicateDays = 7;

  // Kathmandu Metropolitan City has 32 wards
  static const int totalWards = 32;

  // US-07 approximate Kathmandu Metropolitan City boundary (bounding box)
  static const double boundaryMinLat = 27.660;
  static const double boundaryMaxLat = 27.760;
  static const double boundaryMinLng = 85.260;
  static const double boundaryMaxLng = 85.380;

  // Default map centre (Kathmandu Durbar Square)
  static const double defaultLat = 27.7041;
  static const double defaultLng = 85.3075;

  // US-26 collection reminder time
  static const int reminderHour = 7;
  static const int reminderMinute = 0;

  // ---------- Sprint 5 ----------
  // US-27 garbage truck arrival alert
  static const double truckAlertMeters = 1000;
  static const int truckAlertMinutes = 10;
  static const int truckLocationEverySeconds = 30;

  // US-44 waterlogging stays on the map for 24 hours
  static const int waterloggingMapHours = 24;

  // US-57 after photo must be taken within 100 m of the report
  static const double afterPhotoMaxMeters = 100;

  // US-62 reopen within 7 days of resolution
  static const int reopenDays = 7;

  // US-70 open reports older than this are "overdue"
  static const int overdueDays = 7;

  // ---------- Sprint 6 ----------
  // US-19 a plate with 3 or more verified violations is a repeat offender
  static const int repeatOffenderCount = 3;

  // US-28 live truck: hide trucks that sent nothing for 5 minutes,
  // ETA uses 15 km/h when the truck is standing still
  static const int truckStaleMinutes = 5;
  static const double truckDefaultSpeed = 15 / 3.6; // m/s
  static const String defaultWorkStart = "06:00";
  static const String defaultWorkEnd = "18:00";

  // US-29 missed pickup can be reported up to 2 days after the slot
  static const int missedPickupDays = 2;

  // US-45 3+ waterlogging reports within 300 m = flood-prone area
  static const int floodProneReports = 3;
  static const double floodClusterMeters = 300;

  // US-61 rating is open for 7 days after resolution
  static const int ratingDays = 7;

  // ---------- Sprint 7 ----------
  // US-04 spam and abuse protection
  static const int maxReportsPerHour = 10;
  static const int fakeReportsToFlag = 3;

  // US-38 / US-53 AI suggestion must appear within 5 seconds
  static const int aiTimeoutSeconds = 5;
  static const double aiMinConfidence = 0.5;

  // US-60 civic points and badges
  static const int pointsVerified = 10;
  static const int pointsResolvedBonus = 5;

  static bool isInsideMunicipality(double lat, double lng) {
    return lat >= boundaryMinLat &&
        lat <= boundaryMaxLat &&
        lng >= boundaryMinLng &&
        lng <= boundaryMaxLng;
  }
}
