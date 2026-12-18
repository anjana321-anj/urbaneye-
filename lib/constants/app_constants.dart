class Collections {
  static const String users = "users";
  static const String reports = "reports";
  static const String notifications = "notifications";
  static const String staff = "staff";
}

class Roles {
  static const String citizen = "citizen";
  static const String deptAdmin = "deptAdmin";
  static const String fieldWorker = "fieldWorker";
  static const String superAdmin = "superAdmin";
}

class Departments {
  static const String wasteManagement = "Waste Management";
  static const String roadInfrastructure = "Road & Infrastructure";
  static const String waterSupply = "Water & Sanitation";
}

class AppRules {
  static const int otpTimeoutSeconds = 60;
  static const int otpMaxWrongAttempts = 3;
  static const int otpExpiryMinutes = 5;
  static const String nepalCountryCode = "+977";
  static const int reminderHour = 7;
  static const int reminderMinute = 0;
}
