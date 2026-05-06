import 'auth_service.dart';
import 'firestore_service.dart';

class AppServices {
  AppServices._();

  static final AuthService auth = AuthService();
  static final FirestoreService firestore = FirestoreService();
}
