import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform. '
          'Run `flutterfire configure` from the project root.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCUCmP8agvBy_h4aYmw9UHfLXo6Uxdinik',
    appId: '1:743429909210:web:45409c03585608de1413e3',
    messagingSenderId: '743429909210',
    projectId: 'alu-internships-v2',
    authDomain: 'alu-internships-v2.firebaseapp.com',
    storageBucket: 'alu-internships-v2.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAB3YFiqhX2whN11DEXj_2rtX76fcbOj5Q',
    appId: '1:743429909210:android:f7b5368affda5aa61413e3',
    messagingSenderId: '743429909210',
    projectId: 'alu-internships-v2',
    storageBucket: 'alu-internships-v2.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDQcge4npJ5Ba939LAEA2Dw9gKTMbLbDy0',
    appId: '1:743429909210:ios:b1dc2965bff31ab71413e3',
    messagingSenderId: '743429909210',
    projectId: 'alu-internships-v2',
    storageBucket: 'alu-internships-v2.firebasestorage.app',
    androidClientId: '743429909210-fn1nmb8r354v8j2f19s8ojvuo5j5mlqt.apps.googleusercontent.com',
    iosClientId: '743429909210-aijike1mvdd4go14845el5hkut0ei5tr.apps.googleusercontent.com',
    iosBundleId: 'com.example.aluInternships',
  );
}
