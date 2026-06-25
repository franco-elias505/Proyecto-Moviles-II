import '../models/app_user.dart';

class SessionService {
  SessionService._();

  static AppUser? currentUser;

  static bool get isLoggedIn => currentUser != null;
  static int get clienteId => currentUser?.id ?? 1;
}
