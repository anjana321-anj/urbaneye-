import 'dart:io';

class ConnectivityService {
  static Future<bool> isOnline() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  static Future<String> getConnectionStatusLabel() async {
    final online = await isOnline();
    return online ? "Online (Connected)" : "Offline (Queuing Reports)";
  }
}
