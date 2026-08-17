import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo;
  AuthProvider({AuthRepository? repository}) : _repo = repository ?? AuthRepository() {
    _restoreSession();
  }

  AppUser? currentUser;
  bool initializing = true;
  String? errorMessage;

  bool get isLoggedIn => currentUser != null;

  Future<void> _restoreSession() async {
    currentUser = await _repo.currentUser();
    initializing = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    errorMessage = null;
    try {
      currentUser = await _repo.login(email: email, password: password);
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required int age,
    required String sex,
    required String purpose,
  }) async {
    errorMessage = null;
    try {
      currentUser = await _repo.register(
        email: email,
        password: password,
        name: name,
        age: age,
        sex: sex,
        purpose: purpose,
      );
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithProvider(String provider) async {
    errorMessage = null;
    try {
      // Mocked OAuth identity — replace with real provider SDK response.
      currentUser = await _repo.signInWithProvider(
        provider: provider,
        email: '${provider.toLowerCase()}.user@timeflow.app',
        name: '$provider User',
      );
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<String?> requestPasswordReset(String email) async {
    errorMessage = null;
    try {
      return await _repo.requestPasswordReset(email);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<bool> resetPassword(String email, String token, String newPassword) async {
    errorMessage = null;
    try {
      await _repo.resetPassword(email: email, token: token, newPassword: newPassword);
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(AppUser user) async {
    currentUser = user;
    notifyListeners();
    await _repo.updateProfile(user);
  }

  Future<void> logout() async {
    await _repo.logout();
    currentUser = null;
    notifyListeners();
  }
}
