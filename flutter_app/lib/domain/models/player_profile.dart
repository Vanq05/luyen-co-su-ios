class HerbPlotState {
  HerbPlotState({
    required this.index,
    this.seedId,
    this.stage = 0, // 0: empty, 1: sprout, 2: growing, 3: ripe
    this.plantedAtMs = 0,
  });

  final int index;
  String? seedId;
  int stage;
  int plantedAtMs;

  Map<String, dynamic> toJson() => {
        'index': index,
        'seedId': seedId,
        'stage': stage,
        'plantedAtMs': plantedAtMs,
      };

  factory HerbPlotState.fromJson(Map<String, dynamic> json) => HerbPlotState(
        index: (json['index'] as num?)?.toInt() ?? 0,
        seedId: json['seedId'] as String?,
        stage: (json['stage'] as num?)?.toInt() ?? 0,
        plantedAtMs: (json['plantedAtMs'] as num?)?.toInt() ?? 0,
      );
}

class CharacterSlot {
  CharacterSlot({
    required this.slotIndex,
    required this.name,
    required this.aptitudeId,
    required this.vitalGuId,
    required this.pathName,
    required this.pathColorHex,
    this.realmLevel = 1,
    this.cultivationExp = 0,
    this.primevalStones = 120,
    this.bossesSlain = 0,
    this.monstersSlain = 0,
    this.honorPoints = 0,
    this.herbCount = 3,
    this.currentMapId = 'hang_ngam_khai_khieu',
    this.posX = 300,
    this.posY = 460,
    this.unlockedGuIds = const ['nguyet_quang', 'tieu_sinh_co'],
    this.equippedGuIds = const ['nguyet_quang', 'tieu_sinh_co', '', ''],
    this.activeKillerMoveId = 'nguyet_anh_phong_bao',
    this.completedQuests = const [],
    this.apertureAwakened = false,
    List<HerbPlotState>? herbPlots,
  }) : herbPlots = herbPlots ??
            List.generate(6, (i) => HerbPlotState(index: i, stage: i == 0 ? 3 : 0, seedId: i == 0 ? 'sinh_co_thao' : null));

  final int slotIndex;
  String name;
  String aptitudeId;
  String vitalGuId;
  String pathName;
  String pathColorHex;
  int realmLevel;
  int cultivationExp;
  int primevalStones;
  int bossesSlain;
  int monstersSlain;
  int honorPoints;
  int herbCount;
  String currentMapId;
  double posX;
  double posY;
  List<String> unlockedGuIds;
  List<String> equippedGuIds;
  String activeKillerMoveId;
  List<String> completedQuests;
  bool apertureAwakened;
  List<HerbPlotState> herbPlots;

  factory CharacterSlot.createNew({
    required int slotIndex,
    required String name,
    required String aptitudeId,
    required String vitalGuId,
    required String pathName,
    required String pathColorHex,
  }) {
    final starterUnlocked = <String>{
      vitalGuId,
      'nguyet_quang',
      'thanh_phong_luan',
      'tieu_sinh_co',
    }.toList();
    final equipped = List<String>.filled(4, '');
    for (int i = 0; i < starterUnlocked.length && i < 4; i++) {
      equipped[i] = starterUnlocked[i];
    }
    return CharacterSlot(
      slotIndex: slotIndex,
      name: name,
      aptitudeId: aptitudeId,
      vitalGuId: vitalGuId,
      pathName: pathName,
      pathColorHex: pathColorHex,
      unlockedGuIds: starterUnlocked,
      equippedGuIds: equipped,
      activeKillerMoveId: 'nguyet_anh_phong_bao',
    );
  }

  Map<String, dynamic> toJson() => {
        'slotIndex': slotIndex,
        'name': name,
        'aptitude': aptitudeId,
        'vitalGuId': vitalGuId,
        'path_name': pathName,
        'path_color': pathColorHex,
        'realm_level': realmLevel,
        'cultivation_exp': cultivationExp,
        'primeval_stones': primevalStones,
        'bosses_slain': bossesSlain,
        'monsters_slain': monstersSlain,
        'honor_points': honorPoints,
        'herb_count': herbCount,
        'currentMapId': currentMapId,
        'posX': posX,
        'posY': posY,
        'unlockedGuIds': unlockedGuIds,
        'equippedGuIds': equippedGuIds,
        'activeKillerMoveId': activeKillerMoveId,
        'completedQuests': completedQuests,
        'apertureAwakened': apertureAwakened,
        'herbPlots': herbPlots.map((p) => p.toJson()).toList(),
      };

  factory CharacterSlot.fromJson(Map<String, dynamic> json, int index) {
    final rawPlots = json['herbPlots'] as List<dynamic>?;
    final rawEquipped = (json['equippedGuIds'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        ['nguyet_quang', 'tieu_sinh_co', '', ''];
    while (rawEquipped.length < 4) {
      rawEquipped.add('');
    }
    return CharacterSlot(
      slotIndex: (json['slotIndex'] as num?)?.toInt() ?? index,
      name: (json['name'] as String?) ?? 'Cổ Sư ${index + 1}',
      aptitudeId: (json['aptitude'] as String?) ?? 'Binh',
      vitalGuId: (json['vitalGuId'] as String?) ?? 'nguyet_quang',
      pathName: (json['path_name'] as String?) ?? 'Nguyệt Đạo',
      pathColorHex: (json['path_color'] as String?) ?? '#5ef2d6',
      realmLevel: (json['realm_level'] as num?)?.toInt() ?? 1,
      cultivationExp: (json['cultivation_exp'] as num?)?.toInt() ?? 0,
      primevalStones: (json['primeval_stones'] as num?)?.toInt() ?? 120,
      bossesSlain: (json['bosses_slain'] as num?)?.toInt() ?? 0,
      monstersSlain: (json['monsters_slain'] as num?)?.toInt() ?? 0,
      honorPoints: (json['honor_points'] as num?)?.toInt() ?? 0,
      herbCount: (json['herb_count'] as num?)?.toInt() ?? 3,
      currentMapId: (json['currentMapId'] as String?) ?? 'hang_ngam_khai_khieu',
      posX: (json['posX'] as num?)?.toDouble() ?? 300,
      posY: (json['posY'] as num?)?.toDouble() ?? 460,
      unlockedGuIds: (json['unlockedGuIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          ['nguyet_quang', 'tieu_sinh_co'],
      equippedGuIds: rawEquipped.take(4).toList(),
      activeKillerMoveId:
          (json['activeKillerMoveId'] as String?) ?? 'nguyet_anh_phong_bao',
      completedQuests: (json['completedQuests'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      apertureAwakened: (json['apertureAwakened'] as bool?) ?? false,
      herbPlots: rawPlots
          ?.map((e) => HerbPlotState.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class AccountProfile {
  AccountProfile({
    required this.userId,
    required this.username,
    required this.daoHieu,
    required this.isOfflineGuest,
    this.lastSlot = 0,
    List<CharacterSlot?>? characters,
  }) : characters = characters ?? [null, null, null];

  final String userId;
  final String username;
  final String daoHieu;
  final bool isOfflineGuest;
  int lastSlot;
  final List<CharacterSlot?> characters;

  CharacterSlot? get activeCharacter =>
      (lastSlot >= 0 && lastSlot < characters.length) ? characters[lastSlot] : null;

  Map<String, dynamic> toSyncPayload() {
    final active = activeCharacter;
    return {
      'user_id': userId,
      'username': username,
      'dao_hieu': active?.name ?? daoHieu,
      'realm_level': active?.realmLevel ?? 1,
      'cultivation_exp': active?.cultivationExp ?? 0,
      'bosses_slain': active?.bossesSlain ?? 0,
      'honor_points': active?.honorPoints ?? 0,
      'last_slot': lastSlot,
      'characters': characters.map((c) => c?.toJson()).toList(),
    };
  }

  factory AccountProfile.fromApiJson(
    Map<String, dynamic> json, {
    bool isOfflineGuest = false,
  }) {
    final rawChars = json['characters'] as List<dynamic>?;
    final slots = List<CharacterSlot?>.filled(3, null);
    if (rawChars != null) {
      for (int i = 0; i < 3 && i < rawChars.length; i++) {
        final item = rawChars[i];
        if (item is Map) {
          slots[i] = CharacterSlot.fromJson(
            Map<String, dynamic>.from(item),
            i,
          );
        }
      }
    }
    return AccountProfile(
      userId: (json['user_id'] as String?) ?? 'guest',
      username: (json['username'] as String?) ?? 'khach',
      daoHieu: (json['dao_hieu'] as String?) ?? 'Vô Danh Cổ Sư',
      isOfflineGuest: isOfflineGuest,
      lastSlot: (json['last_slot'] as num?)?.toInt() ?? 0,
      characters: slots,
    );
  }
}
