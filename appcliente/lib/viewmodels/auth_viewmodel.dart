import '../models/app_user.dart';
import '../models/auth_credentials.dart';
import '../repositories/auth_repository.dart';
import '../services/session_service.dart';

class AuthViewModel {
  AuthViewModel({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = await _repository.signIn(
      LoginCredentials(email: email, password: password),
    );
    SessionService.currentUser = user;
    return user;
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _repository.register(
      RegisterCredentials(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      ),
    );
  }
}
