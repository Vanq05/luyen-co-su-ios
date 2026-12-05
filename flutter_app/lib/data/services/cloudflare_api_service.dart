import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/game_config.dart';
import '../../domain/models/online_models.dart';
import '../../domain/models/player_profile.dart';

class ApiAuthResult {
  ApiAuthResult({
    required this.token,
    required this.profile,
  });

  final String token;
  final AccountProfile profile;
}

class CloudflareApiService {
  CloudflareApiService({String? baseUrl})
      : _baseUrl = (baseUrl ?? GameConfig.defaultWorkerUrl).replaceAll(RegExp(r'/+$'), '');

  final String _baseUrl;

  Future<bool> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/api/health'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return false;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<ApiAuthResult> register({
    required String username,
    required String password,
    required String daoHieu,
    AccountProfile? guestSeed,
  }) async {
    final res = await http
        .post(
          Uri.parse('$_baseUrl/api/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username.trim().toLowerCase(),
            'password': password,
            'daoHieu': daoHieu.trim(),
            if (guestSeed != null) 'snapshot': guestSeed.toSyncPayload(),
          }),
        )
        .timeout(const Duration(seconds: 12));
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 400) {
      throw Exception((data['error'] as String?) ?? 'Đăng ký thất bại.');
    }
    final session = data['session'] as Map<String, dynamic>;
    final account = data['account'] as Map<String, dynamic>;
    return ApiAuthResult(
      token: session['access_token'] as String,
      profile: AccountProfile.fromApiJson(account),
    );
  }

  Future<ApiAuthResult> login({
    required String identifier,
    required String password,
  }) async {
    final res = await http
        .post(
          Uri.parse('$_baseUrl/api/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'identifier': identifier.trim().toLowerCase(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 12));
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 400) {
      throw Exception((data['error'] as String?) ?? 'Sai tài khoản hoặc mật khẩu.');
    }
    final session = data['session'] as Map<String, dynamic>;
    final account = data['account'] as Map<String, dynamic>;
    return ApiAuthResult(
      token: session['access_token'] as String,
      profile: AccountProfile.fromApiJson(account),
    );
  }

  Future<AccountProfile> fetchMe(String token) async {
    final res = await http
        .get(
          Uri.parse('$_baseUrl/api/account/me'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 10));
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 400) {
      throw Exception((data['error'] as String?) ?? 'Phiên đăng nhập hết hạn.');
    }
    return AccountProfile.fromApiJson(data['account'] as Map<String, dynamic>);
  }

  Future<void> syncProfile(String token, AccountProfile profile) async {
    final res = await http
        .put(
          Uri.parse('$_baseUrl/api/account/sync'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(profile.toSyncPayload()),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode >= 400) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception((data['error'] as String?) ?? 'Lưu cloud thất bại.');
    }
  }

  Future<List<LeaderboardEntry>> fetchLeaderboard() async {
    final res = await http
        .get(Uri.parse('$_baseUrl/api/leaderboard'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 400) return [];
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final rows = (data['leaderboard'] as List<dynamic>?) ?? [];
    return rows
        .map((e) => LeaderboardEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<ChatMessage>> fetchRecentChat() async {
    final res = await http
        .get(Uri.parse('$_baseUrl/api/chat'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 400) return [];
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final rows = (data['messages'] as List<dynamic>?) ?? [];
    return rows
        .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> postWorldChat(
    String token, {
    required String senderName,
    required String pathName,
    required String pathColorHex,
    required String message,
    String kind = 'chat',
  }) async {
    await http
        .post(
          Uri.parse('$_baseUrl/api/chat'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'sender_name': senderName,
            'path_name': pathName,
            'path_color': pathColorHex,
            'kind': kind,
            'message': message,
          }),
        )
        .timeout(const Duration(seconds: 8));
  }
}
