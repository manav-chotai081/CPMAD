import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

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
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDKp4FPny3fMgva1yHes6DRFvMaONFKjMU',
    appId: '1:975296395936:web:2b6e6ec4a766870ae727c5',
    messagingSenderId: '975296395936',
    projectId: 'experiment-11-student-portal',
    authDomain: 'experiment-11-student-portal.firebaseapp.com',
    storageBucket: 'experiment-11-student-portal.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDKp4FPny3fMgva1yHes6DRFvMaONFKjMU',
    appId: '1:975296395936:android:2b6e6ec4a766870ae727c5',
    messagingSenderId: '975296395936',
    projectId: 'experiment-11-student-portal',
    storageBucket: 'experiment-11-student-portal.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDKp4FPny3fMgva1yHes6DRFvMaONFKjMU',
    appId: '1:975296395936:ios:2b6e6ec4a766870ae727c5',
    messagingSenderId: '975296395936',
    projectId: 'experiment-11-student-portal',
    storageBucket: 'experiment-11-student-portal.firebasestorage.app',
    iosBundleId: 'com.example.studentManagementApp',
  );
}
