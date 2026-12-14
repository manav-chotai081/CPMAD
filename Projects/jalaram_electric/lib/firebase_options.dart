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
        throw UnsupportedError(
          'DefaultFirebaseOptions.android is not configured yet. '
          'Run `flutterfire configure --project=jalaram-electric` to generate native Android options and google-services.json.',
        );
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions.ios is not configured yet. '
          'Run `flutterfire configure --project=jalaram-electric` on macOS.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions.macos is not configured yet. '
          'Run `flutterfire configure --project=jalaram-electric` on macOS.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions.windows is not configured yet. '
          'Run `flutterfire configure --project=jalaram-electric`.',
        );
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
}
