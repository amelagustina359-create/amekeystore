// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Konfigurasi Firebase untuk Android dan Web.
///
/// Ganti semua nilai 'ISI_...' dengan data dari Firebase Console
/// (Project settings > Your apps), ATAU jalankan `flutterfire configure`
/// yang akan menimpa berkas ini secara otomatis.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase hanya dikonfigurasi untuk Android dan Web.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB8rrZ0vynvlReA05Gei3Wj-fbm72gkuFM',
    appId: '1:898052173375:web:cdefc0e05658179f20d28a',
    messagingSenderId: '898052173375',
    projectId: 'amekey-store',
    authDomain: 'amekey-store.firebaseapp.com',
    storageBucket: 'amekey-store.firebasestorage.app',
    measurementId: 'G-GEX3VLFY9F',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD-3WzuaeBlPWi2U3MJaNk-AUk72TkFIHo',
    appId: '1:898052173375:android:7848d2841e56f22920d28a',
    messagingSenderId: '898052173375',
    projectId: 'amekey-store',
    storageBucket: 'amekey-store.firebasestorage.app',
  );
}
