import 'package:fluttertoast/fluttertoast.dart';

void showToast(String? msg) {
  if (msg != null && msg.isNotEmpty) {
    Fluttertoast.showToast(msg: msg);
  }
}

class AppRules {
  static const int reopenDays = 7;
  static const int duplicateDays = 7;
  static const double duplicateRadiusMeters = 50;
  static const int waterloggingMapHours = 24;
  static const int totalWards = 35;
  static const int truckLocationEverySeconds = 10;
  static const int minPasswordLength = 6;
  static const double defaultLat = 27.7172;
  static const double defaultLng = 85.3240;
}

class Collections {
  static const String reports = 'reports';
  static const String counters = 'counters';
  static const String notifications = 'notifications';
  static const String offlineReports = 'offline_reports_queue';
  static const String users = 'users';
  static const String settings = 'settings';
  static const String mail = 'mail';
}
