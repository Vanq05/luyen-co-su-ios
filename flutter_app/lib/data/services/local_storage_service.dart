import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/player_profile.dart';

class LocalStorageService {
  static const String _tokenKey = 'ctl_auth_token';
  static const String _profileKey = 'ctl_account_profile';

  Future<String?> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }

  Future<AccountProfile?> loadCachedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AccountProfile.fromApiJson(
        decoded,
        isOfflineGuest: decoded['is_offline_guest'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(AccountProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final map = profile.toSyncPayload()
      ..['is_offline_guest'] = profile.isOfflineGuest;
    await prefs.setString(_profileKey, jsonEncode(map));
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_profileKey);
  }
}
