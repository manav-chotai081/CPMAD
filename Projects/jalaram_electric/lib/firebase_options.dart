import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return web;
      case TargetPlatform.iOS:
        return web;
      case TargetPlatform.macOS:
        return web;
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.linux:
        return web;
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

