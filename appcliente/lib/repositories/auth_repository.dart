import '../models/app_user.dart';
import '../models/auth_credentials.dart';
import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository([AuthService? service]) : _service = service ?? AuthService();

  final AuthService _service;

  Future<AppUser> signIn(LoginCredentials credentials) {
    return _service.signIn(credentials);
  }

  Future<void> register(RegisterCredentials credentials) {
    return _service.register(credentials);
  }
}
