import 'package:connectivity_plus/connectivity_plus.dart';

/// US-10: tells the app whether the phone has a network connection.
class ConnectivityService {
  static final Connectivity _connectivity = Connectivity();

  static bool _online(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  static Future<bool> isOnline() async {
    try {
      return _online(await _connectivity.checkConnectivity());
    } catch (_) {
      return true; // cannot tell: try to upload, it is saved offline on failure
    }
  }

  /// true when the phone goes online, false when it goes offline.
  static Stream<bool> get onlineChanges =>
      _connectivity.onConnectivityChanged.map(_online).distinct();

  /// Errors that mean "no internet" while uploading (Firebase / socket).
  static bool isNetworkError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('unavailable') ||
        text.contains('network') ||
        text.contains('socket') ||
        text.contains('failed host lookup') ||
        text.contains('timeout') ||
        text.contains('timed out');
  }
}
