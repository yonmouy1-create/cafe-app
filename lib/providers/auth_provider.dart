import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../services/api_client.dart';
import '../services/cafe_api.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthProvider extends ChangeNotifier {
  static const _tokenKey = 'auth_token';

  final CafeApi api;
  final ApiClient client;
  final SharedPreferences prefs;

  AuthStatus status = AuthStatus.unknown;
  AppUser? user;

  AuthProvider(this.api, this.client, this.prefs) {
    client.onUnauthorized = _forceSignOut;
  }

  /// Restore a saved token and validate it with GET /me.
  Future<void> init() async {
    final saved = prefs.getString(_tokenKey);
    if (saved == null) {
      status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }
    client.token = saved;
    try {
      user = await api.me();
      status = AuthStatus.signedIn;
    } on ApiException catch (e) {
      // Only drop the session when the token is really rejected.
      if (e.status == 401) {
        await _clear();
        status = AuthStatus.signedOut;
      } else {
        status = AuthStatus.signedOut;
      }
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final (u, token) = await api.login(email, password);
    await _start(u, token);
  }

  Future<void> register(
      {required String name,
      required String email,
      required String password,
      String? phone}) async {
    final (u, token) = await api.register(
        name: name, email: email, password: password, phone: phone);
    await _start(u, token);
  }

  Future<void> refreshUser() async {
    user = await api.me();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? address,
  }) async {
    user = await api.updateMe(
        name: name, email: email, phone: phone, address: address);
    notifyListeners();
  }

  Future<void> uploadAvatar(List<int> bytes, String filename) async {
    user = await api.uploadAvatar(bytes, filename);
    notifyListeners();
  }

  Future<void> removeAvatar() async {
    user = await api.deleteAvatar();
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {
      // Token may already be invalid; sign out locally anyway.
    }
    await _forceSignOut();
  }

  Future<void> _start(AppUser u, String token) async {
    client.token = token;
    await prefs.setString(_tokenKey, token);
    user = u;
    status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> _clear() async {
    client.token = null;
    await prefs.remove(_tokenKey);
    user = null;
  }

  Future<void> _forceSignOut() async {
    await _clear();
    status = AuthStatus.signedOut;
    notifyListeners();
  }
}