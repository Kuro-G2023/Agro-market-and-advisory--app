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
            'DefaultFirebaseOptions are not supported for linux');
      default:
        throw UnsupportedError(
            'DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCLZ_YlFmraEnuUqQXFwvolgcGaBBLUVao',
    appId: '1:820823879282:web:54f3428b1b7bd827e15ceb',
    messagingSenderId: '820823879282',
    projectId: 'agro-market-and-advisory-app',
    authDomain: 'agro-market-and-advisory-app.firebaseapp.com',
    storageBucket: 'agro-market-and-advisory-app.firebasestorage.app',
    measurementId: 'G-Y2N29ZJW7W',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBDrtLDcrrwunaY3ToN7CfK7ybsWZ_WE5M',
    appId: '1:820823879282:android:2b7aec820e93720ce15ceb',
    messagingSenderId: '820823879282',
    projectId: 'agro-market-and-advisory-app',
    storageBucket: 'agro-market-and-advisory-app.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDcDFrVO7-DLe9Dv1ICdWV--SEsz2hHmnE',
    appId: '1:820823879282:ios:0ab79f024ef0c64ee15ceb',
    messagingSenderId: '820823879282',
    projectId: 'agro-market-and-advisory-app',
    storageBucket: 'agro-market-and-advisory-app.firebasestorage.app',
    iosBundleId: 'com.example.agromarketAdvisoryApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDcDFrVO7-DLe9Dv1ICdWV--SEsz2hHmnE',
    appId: '1:820823879282:ios:0ab79f024ef0c64ee15ceb',
    messagingSenderId: '820823879282',
    projectId: 'agro-market-and-advisory-app',
    storageBucket: 'agro-market-and-advisory-app.firebasestorage.app',
    iosBundleId: 'com.example.agromarketAdvisoryApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCLZ_YlFmraEnuUqQXFwvolgcGaBBLUVao',
    appId: '1:820823879282:web:4f8413945a7e0332e15ceb',
    messagingSenderId: '820823879282',
    projectId: 'agro-market-and-advisory-app',
    authDomain: 'agro-market-and-advisory-app.firebaseapp.com',
    storageBucket: 'agro-market-and-advisory-app.firebasestorage.app',
    measurementId: 'G-72VR55XBNT',
  );
}