import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// A lightweight local auth layer that mimics an OAuth-style
/// login/logout + registration + forgot-password flow using
/// SharedPreferences as the store.
///
/// NOTE: This is a self-contained mock so the app is fully functional
/// offline. To wire up real OAuth, swap the sign-in methods here for
/// e.g. `google_sign_in` / `sign_in_with_apple` and point
/// [register]/[login] at your backend instead of local storage.
class AuthRepository {
  static const _kUsers = 'auth.users'; // email -> {password, profile}
  static const _kSession = 'auth.currentEmail';
  static const _kResetTokens = 'auth.resetTokens';

  Future<Map<String, dynamic>> _readUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kUsers);
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _writeUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUsers, jsonEncode(users));
  }

  String _hash(String password) => password.hashCode.toString();

  /// Registers a new account with the onboarding survey fields.
  Future<AppUser> register({
    required String email,
    required String password,
    required String name,
    required int age,
    required String sex,
    required String purpose,
  }) async {
    final users = await _readUsers();
    final key = email.trim().toLowerCase();
    if (users.containsKey(key)) {
      throw Exception('An account with this email already exists.');
    }
    final user = AppUser(email: key, name: name, age: age, sex: sex, purpose: purpose);
    users[key] = {
      'password': _hash(password),
      'profile': user.toJson(),
    };
    await _writeUsers(users);
    await _setSession(key);
    return user;
  }

  Future<AppUser> login({required String email, required String password}) async {
    final users = await _readUsers();
    final key = email.trim().toLowerCase();
    final record = users[key];
    if (record == null || record['password'] != _hash(password)) {
      throw Exception('Incorrect email or password.');
    }
    await _setSession(key);
    return AppUser.fromJson(Map<String, dynamic>.from(record['profile']));
  }

  /// Simulates an OAuth provider sign-in (e.g. Google/Apple) by creating
  /// or reusing a local account tied to the provider email.
  Future<AppUser> signInWithProvider({
    required String provider,
    required String email,
    required String name,
  }) async {
    final users = await _readUsers();
    final key = email.trim().toLowerCase();
    if (!users.containsKey(key)) {
      final user = AppUser(email: key, name: name);
      users[key] = {'password': _hash('oauth:$provider'), 'profile': user.toJson()};
      await _writeUsers(users);
    }
    await _setSession(key);
    final profile = users[key]['profile'];
    return AppUser.fromJson(Map<String, dynamic>.from(profile));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSession);
  }

  Future<void> _setSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSession, email);
  }

  Future<AppUser?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_kSession);
    if (email == null) return null;
    final users = await _readUsers();
    final record = users[email];
    if (record == null) return null;
    return AppUser.fromJson(Map<String, dynamic>.from(record['profile']));
  }

  Future<void> updateProfile(AppUser user) async {
    final users = await _readUsers();
    final key = user.email.trim().toLowerCase();
    if (!users.containsKey(key)) return;
    users[key]['profile'] = user.toJson();
    await _writeUsers(users);
  }

  /// Generates a mock password-reset token, "sent" to the user's email.
  /// Returns the token so the UI can show it (in place of an email inbox).
  Future<String> requestPasswordReset(String email) async {
    final users = await _readUsers();
    final key = email.trim().toLowerCase();
    if (!users.containsKey(key)) {
      throw Exception('No account found for this email.');
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kResetTokens);
    final tokens = raw == null ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
    final token = (DateTime.now().millisecondsSinceEpoch % 900000 + 100000).toString();
    tokens[key] = token;
    await prefs.setString(_kResetTokens, jsonEncode(tokens));
    return token;
  }

  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kResetTokens);
    final tokens = raw == null ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
    final key = email.trim().toLowerCase();
    if (tokens[key] != token) {
      throw Exception('Invalid or expired reset code.');
    }
    final users = await _readUsers();
    if (!users.containsKey(key)) throw Exception('No account found.');
    users[key]['password'] = _hash(newPassword);
    await _writeUsers(users);
    tokens.remove(key);
    await prefs.setString(_kResetTokens, jsonEncode(tokens));
  }
}
