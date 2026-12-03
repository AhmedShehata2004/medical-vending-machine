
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        return windows;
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
    apiKey: 'AIzaSyA6gjuzMZhBtfVwt8DHtipyBRUqcX9xzs8',
    appId: '1:175427995194:web:38f564d7a6b6218e861703',
    messagingSenderId: '175427995194',
    projectId: 'my-medical-vm',
    authDomain: 'my-medical-vm.firebaseapp.com',
    storageBucket: 'my-medical-vm.firebasestorage.app',
    measurementId: 'G-MVBL0CZKM1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCz15nkNyoS-CEu495wxyH_hT1eG40byHo',
    appId: '1:175427995194:android:eeba54ba77480f35861703',
    messagingSenderId: '175427995194',
    projectId: 'my-medical-vm',
    storageBucket: 'my-medical-vm.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyClrmsxuC7XrtGx7kYmlHeXA-AXFBxd6rw',
    appId: '1:175427995194:ios:bd7f673589f3cc4f861703',
    messagingSenderId: '175427995194',
    projectId: 'my-medical-vm',
    storageBucket: 'my-medical-vm.firebasestorage.app',
    androidClientId: '175427995194-n3j21k9ennc0drji8hv4den0sdbuf8c8.apps.googleusercontent.com',
    iosClientId: '175427995194-145548ofccgi6mj05svfibcmjr7tao99.apps.googleusercontent.com',
    iosBundleId: 'com.example.myMedicalVendingMachine',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA6gjuzMZhBtfVwt8DHtipyBRUqcX9xzs8',
    appId: '1:175427995194:web:38f564d7a6b6218e861703',
    messagingSenderId: '175427995194',
    projectId: 'my-medical-vm',
    authDomain: 'my-medical-vm.firebaseapp.com',
    storageBucket: 'my-medical-vm.firebasestorage.app',
    measurementId: 'G-MVBL0CZKM1',
  );
}
