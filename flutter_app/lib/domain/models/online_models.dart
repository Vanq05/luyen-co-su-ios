class RemotePlayer {
  RemotePlayer({
    required this.charKey,
    required this.name,
    required this.scene,
    required this.x,
    required this.y,
    required this.facing,
    required this.moving,
    required this.animState,
    required this.hp,
    required this.maxHp,
    required this.realmLevel,
    required this.pathName,
    required this.pathColorHex,
  });

  final String charKey;
  String name;
  String scene;
  double x;
  double y;
  double facing;
  bool moving;
  String animState;
  double hp;
  double maxHp;
  int realmLevel;
  String pathName;
  String pathColorHex;

  factory RemotePlayer.fromJson(Map<String, dynamic> json) => RemotePlayer(
        charKey: (json['charKey'] as String?) ?? '',
        name: (json['name'] as String?) ?? 'Cổ Sư',
        scene: (json['scene'] as String?) ?? 'ta_gia_trai',
        x: (json['x'] as num?)?.toDouble() ?? 640,
        y: (json['y'] as num?)?.toDouble() ?? 460,
        facing: (json['facing'] as num?)?.toDouble() ?? 0,
        moving: (json['moving'] as bool?) ?? false,
        animState: (json['animState'] as String?) ?? 'idle',
        hp: (json['hp'] as num?)?.toDouble() ?? 100,
        maxHp: (json['maxHp'] as num?)?.toDouble() ?? 100,
        realmLevel: (json['realm_level'] as num?)?.toInt() ?? 1,
        pathName: (json['path_name'] as String?) ?? 'Nguyệt Đạo',
        pathColorHex: (json['path_color'] as String?) ?? '#5ef2d6',
      );
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderName,
    required this.pathName,
    required this.pathColorHex,
    required this.kind,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String senderName;
  final String pathName;
  final String pathColorHex;
  final String kind;
  final String message;
  final int createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: (json['id'] ?? '').toString(),
        senderName: (json['sender_name'] as String?) ?? 'Cổ Sư',
        pathName: (json['path_name'] as String?) ?? 'Tán Tu',
        pathColorHex: (json['path_color'] as String?) ?? '#5ef2d6',
        kind: (json['kind'] as String?) ?? 'chat',
        message: (json['message'] as String?) ?? '',
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      );
}

class LeaderboardEntry {
  LeaderboardEntry({
    required this.name,
    required this.pathName,
    required this.realmLevel,
    required this.cultivationExp,
    required this.bossesSlain,
    required this.honorPoints,
  });

  final String name;
  final String pathName;
  final int realmLevel;
  final int cultivationExp;
  final int bossesSlain;
  final int honorPoints;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        name: (json['name'] as String?) ?? 'Vô Danh',
        pathName: (json['path_name'] as String?) ?? 'Tán Tu',
        realmLevel: (json['realm_level'] as num?)?.toInt() ?? 1,
        cultivationExp: (json['cultivation_exp'] as num?)?.toInt() ?? 0,
        bossesSlain: (json['bosses_slain'] as num?)?.toInt() ?? 0,
        honorPoints: (json['honor_points'] as num?)?.toInt() ?? 0,
      );
}

class PvpInvite {
  const PvpInvite({
    required this.fromKey,
    required this.fromName,
    required this.fromRealm,
    required this.fromPath,
  });

  final String fromKey;
  final String fromName;
  final int fromRealm;
  final String fromPath;
}

class PvpMatchState {
  PvpMatchState({
    required this.matchId,
    required this.opponentKey,
    required this.opponentName,
    required this.myHp,
    required this.myMaxHp,
    required this.opponentHp,
    required this.opponentMaxHp,
  });

  final String matchId;
  final String opponentKey;
  final String opponentName;
  double myHp;
  final double myMaxHp;
  double opponentHp;
  final double opponentMaxHp;
}
