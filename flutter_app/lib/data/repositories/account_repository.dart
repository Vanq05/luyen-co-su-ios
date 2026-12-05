import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/models/online_models.dart';
import '../../domain/models/player_profile.dart';
import '../services/cloudflare_api_service.dart';
import '../services/local_storage_service.dart';

class AccountRepository extends ChangeNotifier {
  AccountRepository({
    required CloudflareApiService apiService,
    required LocalStorageService storageService,
  })  : _api = apiService,
        _storage = storageService;

  final CloudflareApiService _api;
  final LocalStorageService _storage;

  AccountProfile? _profile;
  String? _token;
  bool _serverReachable = false;
  bool _isBusy = false;
  String? _error;

  AccountProfile? get profile => _profile;
  CharacterSlot? get activeCharacter => _profile?.activeCharacter;
  String? get token => _token;
  bool get serverReachable => _serverReachable;
  bool get isBusy => _isBusy;
  String? get error => _error;
  bool get isLoggedIn => _profile != null;

  Future<void> initialize() async {
    _isBusy = true;
    notifyListeners();
    try {
      _serverReachable = await _api.checkHealth();
      _token = await _storage.loadToken();
      if (_token != null && _token!.isNotEmpty && _serverReachable) {
        try {
          _profile = await _api.fetchMe(_token!);
          await _storage.saveProfile(_profile!);
        } catch (_) {
          _profile = await _storage.loadCachedProfile();
        }
      } else {
        _profile = await _storage.loadCachedProfile();
      }
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> login(String identifier, String password) async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _api.login(identifier: identifier, password: password);
      _token = res.token;
      _profile = res.profile;
      _serverReachable = true;
      await _storage.saveToken(_token);
      await _storage.saveProfile(_profile!);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    required String daoHieu,
  }) async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _api.register(
        username: username,
        password: password,
        daoHieu: daoHieu,
        guestSeed: _profile?.isOfflineGuest == true ? _profile : null,
      );
      _token = res.token;
      _profile = res.profile;
      _serverReachable = true;
      await _storage.saveToken(_token);
      await _storage.saveProfile(_profile!);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> enterOfflineGuest() async {
    final existing = await _storage.loadCachedProfile();
    if (existing != null) {
      _profile = existing;
    } else {
      _profile = AccountProfile(
        userId: 'guest_${DateTime.now().millisecondsSinceEpoch}',
        username: 'tankhach',
        daoHieu: 'Cổ Nguyệt Tán Tu',
        isOfflineGuest: true,
      );
      await _storage.saveProfile(_profile!);
    }
    notifyListeners();
  }

  Future<void> selectOrCreateCharacter(int slotIndex, CharacterSlot slot) async {
    if (_profile == null) return;
    _profile!.characters[slotIndex] = slot;
    _profile!.lastSlot = slotIndex;
    await saveCurrentProfile();
    notifyListeners();
  }

  Future<void> selectSlot(int slotIndex) async {
    if (_profile == null) return;
    _profile!.lastSlot = slotIndex;
    await saveCurrentProfile();
    notifyListeners();
  }

  Future<void> deleteCharacterSlot(int slotIndex) async {
    if (_profile == null) return;
    _profile!.characters[slotIndex] = null;
    await saveCurrentProfile();
    notifyListeners();
  }

  Future<void> saveCurrentProfile() async {
    final p = _profile;
    if (p == null) return;
    await _storage.saveProfile(p);
    if (_token != null && _token!.isNotEmpty && !p.isOfflineGuest) {
      unawaited(
        _api.syncProfile(_token!, p).catchError((_) {}),
      );
    }
  }

  Future<void> logout() async {
    _token = null;
    _profile = null;
    _error = null;
    await _storage.clearAll();
    notifyListeners();
  }

  Future<List<LeaderboardEntry>> getLeaderboard() => _api.fetchLeaderboard();

  Future<List<ChatMessage>> getWorldChat() => _api.fetchRecentChat();

  Future<void> sendWorldChat(String message, {String kind = 'chat'}) async {
    final p = _profile;
    final active = p?.activeCharacter;
    if (p == null || _token == null || _token!.isEmpty) return;
    await _api.postWorldChat(
      _token!,
      senderName: active?.name ?? p.daoHieu,
      pathName: active?.pathName ?? 'Tán Tu',
      pathColorHex: active?.pathColorHex ?? '#5ef2d6',
      message: message,
      kind: kind,
    );
  }
}
