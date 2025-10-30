// lib/firebase_options.dart
// Auto-generated style file (manually created using your Firebase config)

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Contains default [FirebaseOptions] for each platform (Web, Android, iOS, Desktop)
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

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
        return linux;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBmCB6chc8QGkKMl6Uy1WRTDM4Cb4-Alb8',
    appId: '1:643166684705:web:b215b743390d9cd8bbc560',
    messagingSenderId: '643166684705',
    projectId: 'babyama-e71f5',
    authDomain: 'babyama-e71f5.firebaseapp.com',
    storageBucket: 'babyama-e71f5.appspot.com',
    measurementId: 'G-YC2MV6H4LV',
  );

  /// Web configuration (from your Firebase web app)

  /// Android configuration
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyBmCB6chc8QGkKMl6Uy1WRTDM4Cb4-Alb8",
    appId: "1:643166684705:android:b215b743390d9cd8bbc560",
    messagingSenderId: "643166684705",
    projectId: "babyama-e71f5",
    storageBucket: 'babyama-e71f5.appspot.com',
  );

  /// iOS configuration (you can fill when iOS app registered in Firebase)
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyBmCB6chc8QGkKMl6Uy1WRTDM4Cb4-Alb8",
    appId: "1:643166684705:ios:b215b743390d9cd8bbc560",
    messagingSenderId: "643166684705",
    projectId: "babyama-e71f5",
    storageBucket: 'babyama-e71f5.appspot.com',
    iosBundleId: "com.babyama.app",
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBInDq-VXgSNV6sQeHXIwYXuzrEFWdBfMU',
    appId: '1:643166684705:ios:9c0d1d156acd1703bbc560',
    messagingSenderId: '643166684705',
    projectId: 'babyama-e71f5',
    storageBucket: 'babyama-e71f5.appspot.com',
    iosBundleId: 'com.example.babyamaAdmin',
  );

  /// macOS (optional)

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBmCB6chc8QGkKMl6Uy1WRTDM4Cb4-Alb8',
    appId: '1:643166684705:web:ccfbc319a46eb631bbc560',
    messagingSenderId: '643166684705',
    projectId: 'babyama-e71f5',
    authDomain: 'babyama-e71f5.firebaseapp.com',
    storageBucket: 'babyama-e71f5.appspot.com',
    measurementId: 'G-W24H3EDNDL',
  );

  /// Windows (optional)

  /// Linux (optional)
  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: "AIzaSyBmCB6chc8QGkKMl6Uy1WRTDM4Cb4-Alb8",
    appId: "1:643166684705:linux:b215b743390d9cd8bbc560",
    messagingSenderId: "643166684705",
    projectId: "babyama-e71f5",
    storageBucket: 'babyama-e71f5.appspot.com',
  );
}