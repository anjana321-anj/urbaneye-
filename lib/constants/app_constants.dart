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
}

class Roles {
  static const String citizen = "citizen";
  static const String fieldWorker = "field_worker";
  static const String deptAdmin = "dept_admin";
  static const String superAdmin = "super_admin";

  static String label(String role) {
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
  // US-01 OTP
  static const int otpTimeoutSeconds = 60;
  static const int otpExpiryMinutes = 5;
  static const int otpMaxWrongAttempts = 3;
  static const String nepalCountryCode = "+977";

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

  static bool isInsideMunicipality(double lat, double lng) {
    return lat >= boundaryMinLat &&
        lat <= boundaryMaxLat &&
        lng >= boundaryMinLng &&
        lng <= boundaryMaxLng;
  }
}
