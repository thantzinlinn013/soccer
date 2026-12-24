import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Firebase project `soccer-field-ledger` (Android app
/// `com.soccerfieldledger.app`). Values mirror `google-services.json`; passing
/// them explicitly avoids relying on the Google Services Gradle plugin.
///
/// iOS is not configured yet (no Apple Developer account / APNs key).
class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBgYgxq-v5vWeZ8hlT4CPZ0UDaYRACrfuM',
    appId: '1:260850699229:android:b230d24810680e5b350434',
    messagingSenderId: '260850699229',
    projectId: 'soccer-field-ledger',
    storageBucket: 'soccer-field-ledger.firebasestorage.app',
  );
}
