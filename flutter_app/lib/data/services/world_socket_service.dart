import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../config/game_config.dart';
import '../../domain/models/online_models.dart';

class RemoteSkillEvent {
  const RemoteSkillEvent({
    required this.charKey,
    required this.name,
    required this.x,
    required this.y,
    required this.angle,
    required this.projStyle,
    required this.colorHex,
    required this.label,
  });

  final String charKey;
  final String name;
  final double x;
  final double y;
  final double angle;
  final String projStyle;
  final String colorHex;
  final String label;
}

class WorldSocketService {
  WorldSocketService({String? baseUrl})
      : _baseUrl = (baseUrl ?? GameConfig.defaultWorkerUrl).replaceAll(RegExp(r'/+$'), '');

  final String _baseUrl;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _pingTimer;
  Timer? _reconnectTimer;

  bool connected = false;
  bool _disposed = false;
  String _mapId = 'ta_gia_trai';
  String _charKey = '';
  String _playerName = 'Cổ Sư';

  void Function(List<RemotePlayer> players, List<Map<String, dynamic>> enemies, List<ChatMessage> chat)? onSnapshot;
  void Function(RemotePlayer player)? onPlayerUpdate;
  void Function(String charKey)? onPlayerLeave;
  void Function(RemoteSkillEvent evt)? onRemoteSkill;
  void Function(Map<String, dynamic> data)? onBossSync;
  void Function(Map<String, dynamic> data)? onBossKilled;
  void Function(ChatMessage entry)? onChatMessage;
  void Function(PvpInvite invite)? onPvpInvite;
  void Function(PvpMatchState match)? onPvpStart;
  void Function(Map<String, dynamic> hit)? onPvpHit;
  void Function(Map<String, dynamic> result)? onPvpResult;
  void Function(String message)? onSystemStatus;
  void Function(bool isConnected)? onConnectionChanged;

  void connect({
    required String mapId,
    required String charKey,
    required String playerName,
  }) {
    _disposed = false;
    if (connected && _mapId == mapId && _charKey == charKey) {
      return;
    }
    _mapId = mapId;
    _charKey = charKey;
    _playerName = playerName;
    _openSocket();
  }

  void _openSocket() {
    _cleanupChannel(notify: false);
    if (_disposed) return;

    final wsBase = _baseUrl
        .replaceFirst(RegExp(r'^https://', caseSensitive: false), 'wss://')
        .replaceFirst(RegExp(r'^http://', caseSensitive: false), 'ws://');
    final uri = Uri.parse(
      '$wsBase/ws/world/${Uri.encodeComponent(_mapId)}?charKey=${Uri.encodeComponent(_charKey)}&name=${Uri.encodeComponent(_playerName)}&mapId=${Uri.encodeComponent(_mapId)}',
    );

    try {
      _channel = WebSocketChannel.connect(uri);
      connected = true;
      onConnectionChanged?.call(true);

      _pingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
        _sendJson({'type': 'ping'});
      });

      _sub = _channel!.stream.listen(
        (raw) => _handleMessage(raw),
        onError: (_) => _scheduleReconnect(),
        onDone: () => _scheduleReconnect(),
        cancelOnError: false,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    _cleanupChannel(notify: true);
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), _openSocket);
  }

  void _cleanupChannel({required bool notify}) {
    _pingTimer?.cancel();
    _pingTimer = null;
    _sub?.cancel();
    _sub = null;
    _channel?.sink.close();
    _channel = null;
    final wasConnected = connected;
    connected = false;
    if (notify && wasConnected) {
      onConnectionChanged?.call(false);
    }
  }

  void _handleMessage(dynamic raw) {
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(raw.toString()) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final type = msg['type'] as String? ?? '';
    switch (type) {
      case 'room_snapshot':
        final playersRaw = (msg['players'] as List<dynamic>?) ?? [];
        final players = playersRaw
            .map((e) => RemotePlayer.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((p) => p.charKey != _charKey)
            .toList();
        final enemiesRaw = ((msg['enemies'] as List<dynamic>?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        final chatRaw = ((msg['chat'] as List<dynamic>?) ?? [])
            .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        onSnapshot?.call(players, enemiesRaw, chatRaw);
      case 'player_join':
      case 'player_state':
        final pMap = msg['player'] as Map<String, dynamic>?;
        if (pMap != null) {
          final rp = RemotePlayer.fromJson(pMap);
          if (rp.charKey != _charKey) {
            onPlayerUpdate?.call(rp);
          }
        }
      case 'player_leave':
        final key = msg['charKey'] as String? ?? '';
        if (key.isNotEmpty) onPlayerLeave?.call(key);
      case 'skill_cast':
        final key = msg['charKey'] as String? ?? '';
        if (key != _charKey) {
          onRemoteSkill?.call(
            RemoteSkillEvent(
              charKey: key,
              name: (msg['name'] as String?) ?? 'Cổ Sư',
              x: (msg['x'] as num?)?.toDouble() ?? 0,
              y: (msg['y'] as num?)?.toDouble() ?? 0,
              angle: (msg['angle'] as num?)?.toDouble() ?? 0,
              projStyle: (msg['projStyle'] as String?) ?? 'crescent_moon',
              colorHex: (msg['color'] as String?) ?? '#5ef2d6',
              label: (msg['label'] as String?) ?? '',
            ),
          );
        }
      case 'boss_sync':
        onBossSync?.call(msg);
      case 'boss_killed':
        onBossKilled?.call(msg);
      case 'chat':
        final entry = msg['entry'] as Map<String, dynamic>?;
        if (entry != null) onChatMessage?.call(ChatMessage.fromJson(entry));
      case 'pvp_invite':
        onPvpInvite?.call(
          PvpInvite(
            fromKey: (msg['fromKey'] as String?) ?? '',
            fromName: (msg['fromName'] as String?) ?? 'Đạo Hữu',
            fromRealm: (msg['fromRealm'] as num?)?.toInt() ?? 1,
            fromPath: (msg['fromPath'] as String?) ?? 'Tán Tu',
          ),
        );
      case 'pvp_start':
        final p1 = Map<String, dynamic>.from(msg['p1'] as Map);
        final p2 = Map<String, dynamic>.from(msg['p2'] as Map);
        final amP1 = p1['charKey'] == _charKey;
        final me = amP1 ? p1 : p2;
        final opp = amP1 ? p2 : p1;
        final myMax = (me['maxHp'] as num?)?.toDouble() ?? 300;
        final oppMax = (opp['maxHp'] as num?)?.toDouble() ?? 300;
        onPvpStart?.call(
          PvpMatchState(
            matchId: (msg['matchId'] as String?) ?? '',
            opponentKey: (opp['charKey'] as String?) ?? '',
            opponentName: (opp['name'] as String?) ?? 'Đối Thủ',
            myHp: myMax,
            myMaxHp: myMax,
            opponentHp: oppMax,
            opponentMaxHp: oppMax,
          ),
        );
      case 'pvp_hit':
        onPvpHit?.call(msg);
      case 'pvp_result':
        onPvpResult?.call(msg);
      case 'pvp_status':
      case 'pvp_error':
        final text = msg['message'] as String?;
        if (text != null) onSystemStatus?.call(text);
    }
  }

  void _sendJson(Map<String, dynamic> data) {
    if (!connected || _channel == null) return;
    try {
      _channel!.sink.add(jsonEncode(data));
    } catch (_) {
      // Ignore closed channel
    }
  }

  void sendPresence({
    required String name,
    required String scene,
    required double x,
    required double y,
    required double facing,
    required bool moving,
    required String animState,
    required double hp,
    required double maxHp,
    required int realmLevel,
    required String pathName,
    required String pathColorHex,
  }) {
    _sendJson({
      'type': 'move',
      'name': name,
      'scene': scene,
      'x': x.round(),
      'y': y.round(),
      'facing': double.parse(facing.toStringAsFixed(2)),
      'moving': moving,
      'animState': animState,
      'hp': hp.round(),
      'maxHp': maxHp.round(),
      'realm_level': realmLevel,
      'path_name': pathName,
      'path_color': pathColorHex,
    });
  }

  void sendSkillCast({
    required double x,
    required double y,
    required double angle,
    required String projStyle,
    required String colorHex,
    required String label,
  }) {
    _sendJson({
      'type': 'skill_cast',
      'x': x.round(),
      'y': y.round(),
      'angle': angle,
      'projStyle': projStyle,
      'color': colorHex,
      'label': label,
    });
  }

  void sendEnemyHit({
    required String enemyKey,
    required String typeId,
    required String enemyName,
    required double damage,
    required double maxHp,
    required double x,
    required double y,
    required bool isBoss,
  }) {
    _sendJson({
      'type': 'enemy_hit',
      'enemyKey': enemyKey,
      'typeId': typeId,
      'enemyName': enemyName,
      'damage': damage.round(),
      'maxHp': maxHp.round(),
      'x': x.round(),
      'y': y.round(),
      'isBoss': isBoss,
    });
  }

  void sendChat(String message, {String kind = 'chat'}) {
    _sendJson({'type': 'chat', 'message': message, 'kind': kind});
  }

  void sendPvpChallenge(String targetKey) {
    _sendJson({'type': 'pvp_challenge', 'targetKey': targetKey});
  }

  void sendPvpAccept(String fromKey) {
    _sendJson({'type': 'pvp_accept', 'fromKey': fromKey});
  }

  void sendPvpDecline(String fromKey) {
    _sendJson({'type': 'pvp_decline', 'fromKey': fromKey});
  }

  void sendPvpHit(String matchId, double damage) {
    _sendJson({'type': 'pvp_hit', 'matchId': matchId, 'damage': damage.round()});
  }

  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _cleanupChannel(notify: true);
  }
}
