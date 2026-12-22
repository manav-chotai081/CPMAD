import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
          'DefaultFirebaseOptions.linux is not configured yet. '
          'Run `flutterfire configure --project=jalaram-electric`.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAb3okh8W3PODSVYSh9E9kbSiqoDEkhEGE',
    appId: '1:364597689367:web:9ded43c0c4ced09bedb052',
    messagingSenderId: '364597689367',
    projectId: 'jalaram-electric',
    authDomain: 'jalaram-electric.firebaseapp.com',
    storageBucket: 'jalaram-electric.firebasestorage.app',
    measurementId: 'G-86FD8WD2P6',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDNPueHZKvN2MUU7grK5e3g_RXrtkFXw68',
    appId: '1:364597689367:ios:cab68896ef1ca011edb052',
    messagingSenderId: '364597689367',
    projectId: 'jalaram-electric',
    storageBucket: 'jalaram-electric.firebasestorage.app',
    iosClientId: '364597689367-8j99bflvrb0mlmau24ighkle34gjqft9.apps.googleusercontent.com',
    iosBundleId: 'com.example.jalaramElectric',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDNPueHZKvN2MUU7grK5e3g_RXrtkFXw68',
    appId: '1:364597689367:ios:cab68896ef1ca011edb052',
    messagingSenderId: '364597689367',
    projectId: 'jalaram-electric',
    storageBucket: 'jalaram-electric.firebasestorage.app',
    iosClientId: '364597689367-8j99bflvrb0mlmau24ighkle34gjqft9.apps.googleusercontent.com',
    iosBundleId: 'com.example.jalaramElectric',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBr3z2trKta-IkA9cjuCVHUndth7VsyvQM',
    appId: '1:364597689367:android:3250ec6c17295fc1edb052',
    messagingSenderId: '364597689367',
    projectId: 'jalaram-electric',
    storageBucket: 'jalaram-electric.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAb3okh8W3PODSVYSh9E9kbSiqoDEkhEGE',
    appId: '1:364597689367:web:3011219d5fb8dc21edb052',
    messagingSenderId: '364597689367',
    projectId: 'jalaram-electric',
    authDomain: 'jalaram-electric.firebaseapp.com',
    storageBucket: 'jalaram-electric.firebasestorage.app',
    measurementId: 'G-TLKHFQJZQC',
  );
}
