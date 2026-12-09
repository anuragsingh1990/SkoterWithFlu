import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../login/model/login_response_model.dart';

class UserStorage {
  UserStorage._();
  static final UserStorage instance = UserStorage._();

  static const _profileKey = 'user_profile';
  static const _tokenKey = 'auth_token';

  final _secure = const FlutterSecureStorage();

  /// Call this right after the login API succeeds.
  Future<void> saveUser(LoginResponse user) async {
    final prefs = await SharedPreferences.getInstance();

    final json = user.toJson()
      ..remove('password') // never persist the password
      ..remove('token'); // token goes to secure storage instead

    await prefs.setString(_profileKey, jsonEncode(json));

    if (user.token != null && user.token!.isNotEmpty) {
      await _secure.write(key: _tokenKey, value: user.token);
    }
  }

  /// Returns the saved user, or null if nobody is logged in.
  Future<LoginResponse?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) return null;

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      map['token'] = await _secure.read(key: _tokenKey);
      return LoginResponse.fromJson(map);
    } catch (_) {
      // Corrupted data: treat as logged out
      await clear();
      return null;
    }
  }

  /// Quick access to the token (e.g. for API request headers).
  Future<String?> getToken() => _secure.read(key: _tokenKey);

  Future<bool> isLoggedIn() async => (await getToken()) != null;

  /// Call on logout.
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    await _secure.delete(key: _tokenKey);
  }
}

/* ------------------------- USAGE -------------------------

// 1) After login API response:
final user = LoginResponse.fromJson(responseJson);
await UserStorage.instance.saveUser(user);

// 2) On app start (e.g. splash screen):
final user = await UserStorage.instance.getUser();
if (user == null) {
  // go to Login screen
} else {
  // go to Home screen
}

// 3) Logout:
await UserStorage.instance.clear();

----------------------------------------------------------- */
