// GENERATED FILE — TEMPLATE PLACEHOLDER.
//
// This stand-in lets the project compile. Replace it with your real config by
// running `flutterfire configure` (pick your `tide-zero2dev` project). Never
// hand-edit real keys and never commit them.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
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
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'tide-zero2dev',
    authDomain: 'tide-zero2dev.firebaseapp.com',
    storageBucket: 'tide-zero2dev.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'tide-zero2dev',
    storageBucket: 'tide-zero2dev.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'tide-zero2dev',
    storageBucket: 'tide-zero2dev.appspot.com',
    iosBundleId: 'com.example.tide',
  );
}
