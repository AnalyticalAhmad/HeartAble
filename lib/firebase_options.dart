// Generated from the Firebase app registrations for heartable-9ba2f.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
            'Firebase is configured only for Android, iOS, and web.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDPHElxYHwaT8RYrGoe6cQevS_36zPQyXA',
    appId: '1:1097094159797:web:043085335abb48a8d24dfc',
    messagingSenderId: '1097094159797',
    projectId: 'heartable-9ba2f',
    authDomain: 'heartable-9ba2f.firebaseapp.com',
    storageBucket: 'heartable-9ba2f.firebasestorage.app',
    measurementId: 'G-5X5E0GXCSD',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBJpWDtHMnzhYwBOekKJcjf_y3eSrbJijY',
    appId: '1:1097094159797:android:da7f100419ebfc86d24dfc',
    messagingSenderId: '1097094159797',
    projectId: 'heartable-9ba2f',
    storageBucket: 'heartable-9ba2f.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA_4D1v2gakSYUVJyo0_En91WOA5nKc6YM',
    appId: '1:1097094159797:ios:6f1938abb7d22838d24dfc',
    messagingSenderId: '1097094159797',
    projectId: 'heartable-9ba2f',
    storageBucket: 'heartable-9ba2f.firebasestorage.app',
    iosBundleId: 'com.example.heartable',
  );
}
