import '../firebase_options.dart';

class AppEnvironment {
  AppEnvironment._();

  static bool get hasFirebaseConfig {
    final options = DefaultFirebaseOptions.currentPlatform;

    return !options.apiKey.startsWith('REPLACE_') &&
        !options.appId.startsWith('REPLACE_') &&
        !options.projectId.startsWith('REPLACE_') &&
        options.apiKey.isNotEmpty &&
        options.appId.isNotEmpty &&
        options.projectId.isNotEmpty;
  }

  static bool firebaseReady = false;
}
