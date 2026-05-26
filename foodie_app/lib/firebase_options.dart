import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('DefaultFirebaseOptions have not been configured for web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAJ2ldMK1O2w2K5JhDpRyNHpMu4ur0wVGU',
    appId: '1:394797439195:android:45255533962803d4db14fe',
    messagingSenderId: '394797439195',
    projectId: 'foodie-app-603a3',
    storageBucket: 'foodie-app-603a3.firebasestorage.app',
  );
}