// PLACEHOLDER - replace this whole file by running, in the project folder:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// flutterfire generates the real file for your own Firebase project and
// also downloads android/app/google-services.json.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Urban Eye is a mobile app (Android / iOS).');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Run flutterfire configure for this platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB4IvE4lI7G6SlxCaCo4GvISwKRgZQL6Z8',
    appId: '1:660373814840:android:a0fc0761fc8c8a8c35f0cd',
    messagingSenderId: '660373814840',
    projectId: 'gen-lang-client-0413588980',
    storageBucket: 'gen-lang-client-0413588980.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_FLUTTERFIRE_CONFIGURE',
    appId: 'REPLACE_WITH_FLUTTERFIRE_CONFIGURE',
    messagingSenderId: 'REPLACE_WITH_FLUTTERFIRE_CONFIGURE',
    projectId: 'REPLACE_WITH_FLUTTERFIRE_CONFIGURE',
    storageBucket: 'REPLACE_WITH_FLUTTERFIRE_CONFIGURE',
    iosBundleId: 'com.urbaneye.app',
  );
}
