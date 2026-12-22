import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for android - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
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
    apiKey: 'AIzaSyDMMSFuSt3SXQnPqO0QbJPZVhH3CcuXWhk',
    appId: '1:862442070396:web:afea34797ace5d58fb44f9',
    messagingSenderId: '862442070396',
    projectId: 'boby-english',
    storageBucket: 'boby-english.firebasestorage.app',
    authDomain: 'boby-english.firebaseapp.com',
    measurementId: 'G-RVHR5M5JVP',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAtwrvnFvSZfF6DNKn7EG0p4M8jNRreRIQ',
    appId: '1:862442070396:ios:5fd6a55a88fc7ee9fb44f9',
    messagingSenderId: '862442070396',
    projectId: 'boby-english',
    storageBucket: 'boby-english.firebasestorage.app',
    iosBundleId: 'com.cabelloenrique.boby',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAtwrvnFvSZfF6DNKn7EG0p4M8jNRreRIQ',
    appId: '1:862442070396:ios:5fd6a55a88fc7ee9fb44f9',
    messagingSenderId: '862442070396',
    projectId: 'boby-english',
    storageBucket: 'boby-english.firebasestorage.app',
    iosBundleId: 'com.cabelloenrique.boby',
  );
}
