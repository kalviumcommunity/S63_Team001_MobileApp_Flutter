import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration options generated from Firebase Console
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions.currentPlatform is not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDummyAPIKeyForAndroidConfiguration12345',
    appId: '1:553579726932:android:2c95c794e081fb826dc5c1',
    messagingSenderId: '553579726932',
    projectId: 'dynosis-proj',
    storageBucket: 'dynosis-proj.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDummyAPIKeyForiOSConfiguration1234567890',
    appId: '1:553579726932:ios:534a7adf893a4ff56dc5c1',
    messagingSenderId: '553579726932',
    projectId: 'dynosis-proj',
    storageBucket: 'dynosis-proj.appspot.com',
    iosBundleId: 'com.communityspace.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDummyAPIKeyForMacOSConfiguration1234567890',
    appId: '1:553579726932:ios:534a7adf893a4ff56dc5c1',
    messagingSenderId: '553579726932',
    projectId: 'dynosis-proj',
    storageBucket: 'dynosis-proj.appspot.com',
    iosBundleId: 'com.communityspace.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDummyAPIKeyForWebConfiguration123456789',
    appId: '1:553579726932:web:936c54a3f14c13806dc5c1',
    messagingSenderId: '553579726932',
    projectId: 'dynosis-proj',
    storageBucket: 'dynosis-proj.appspot.com',
    authDomain: 'dynosis-proj.firebaseapp.com',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDummyAPIKeyForWindowsConfiguration12345',
    appId: '1:553579726932:web:3f1085536723be966dc5c1',
    messagingSenderId: '553579726932',
    projectId: 'dynosis-proj',
    storageBucket: 'dynosis-proj.appspot.com',
  );
}

