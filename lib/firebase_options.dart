// File generated based on Firebase project configuration.
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBBR-Yj0OqZdE_WpOmC4L5IwMaCJK9RaEM',
    authDomain: 'keikoucan-log.firebaseapp.com',
    projectId: 'keikoucan-log',
    storageBucket: 'keikoucan-log.firebasestorage.app',
    messagingSenderId: '509323700579',
    appId: '1:509323700579:web:3d37fbab0aff026b098b56',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA4dmSto7az-8dpclz5WovCVkeWdBovI3Q',
    appId: '1:509323700579:android:a1b7601be212e8e3098b56',
    messagingSenderId: '509323700579',
    projectId: 'keikoucan-log',
    storageBucket: 'keikoucan-log.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDp_heX5K7ORwZo4w5WQy_Lkk11vExHWTA',
    appId: '1:509323700579:ios:1373dc9b3cc856fc098b56',
    messagingSenderId: '509323700579',
    projectId: 'keikoucan-log',
    storageBucket: 'keikoucan-log.firebasestorage.app',
    iosBundleId: 'com.example.kaikoucanApp',
  );
}
