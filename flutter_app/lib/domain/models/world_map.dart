import 'package:flutter/material.dart';

class MonsterArchetype {
  const MonsterArchetype({
    required this.id,
    required this.name,
    required this.rank,
    required this.maxHp,
    required this.speed,
    required this.damage,
    required this.expReward,
    required this.stoneReward,
    required this.accentColor,
    this.isBoss = false,
    this.radius = 22,
    this.spriteSize = 64,
    this.attackRange = 54,
    this.skillStyle = 'melee_slam',
  });

  final String id;
  final String name;
  final int rank;
  final double maxHp;
  final double speed;
  final double damage;
  final int expReward;
  final int stoneReward;
  final Color accentColor;
  final bool isBoss;
  final double radius;
  final double spriteSize;
  final double attackRange;
  final String skillStyle;
}

class PortalDef {
  const PortalDef({
    required this.id,
    required this.label,
    required this.x,
    required this.y,
    required this.targetMapId,
    required this.targetX,
    required this.targetY,
    this.minRank = 1,
  });

  final String id;
  final String label;
  final double x;
  final double y;
  final String targetMapId;
  final double targetX;
  final double targetY;
  final int minRank;
}

class NpcDef {
  const NpcDef({
    required this.id,
    required this.name,
    required this.title,
    required this.x,
    required this.y,
    required this.color,
    required this.dialogue,
    this.actionType = 'talk',
  });

  final String id;
  final String name;
  final String title;
  final double x;
  final double y;
  final Color color;
  final String dialogue;
  final String actionType;
}

class WildGuSpot {
  const WildGuSpot({
    required this.guId,
    required this.x,
    required this.y,
    required this.label,
  });

  final String guId;
  final double x;
  final double y;
  final String label;
}

class HerbPlotSpot {
  const HerbPlotSpot({
    required this.plotIndex,
    required this.x,
    required this.y,
    required this.label,
  });

  final int plotIndex;
  final double x;
  final double y;
  final String label;
}

class MonsterSpawnDef {
  const MonsterSpawnDef({
    required this.typeId,
    required this.x,
    required this.y,
  });

  final String typeId;
  final double x;
  final double y;
}

class WaterRegionDef {
  const WaterRegionDef({
    required this.x,
    required this.y,
    required this.rx,
    required this.ry,
  });

  final double x;
  final double y;
  final double rx;
  final double ry;
}

class MapZoneDef {
  const MapZoneDef({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.width,
    required this.height,
    required this.spawnX,
    required this.spawnY,
    required this.isSafeZone,
    required this.hasHerbGarden,
    required this.portals,
    required this.npcs,
    required this.herbPlots,
    required this.monsterSpawns,
    required this.wildGuSpots,
    this.waterRegions = const [],
  });

  final String id;
  final String name;
  final String subtitle;
  final double width;
  final double height;
  final double spawnX;
  final double spawnY;
  final bool isSafeZone;
  final bool hasHerbGarden;
  final List<PortalDef> portals;
  final List<NpcDef> npcs;
  final List<HerbPlotSpot> herbPlots;
  final List<MonsterSpawnDef> monsterSpawns;
  final List<WildGuSpot> wildGuSpots;
  final List<WaterRegionDef> waterRegions;
}

const Map<String, MonsterArchetype> monsterCatalog = {
  'coc_thao_nhan': MonsterArchetype(
    id: 'coc_thao_nhan',
    name: 'Cọc Thảo Nhân',
    rank: 1,
    maxHp: 110,
    speed: 0,
    damage: 0,
    expReward: 14,
    stoneReward: 6,
    accentColor: Color(0xFFD9B25F),
    attackRange: 0,
  ),
  'mong_canh_ma_anh': MonsterArchetype(
    id: 'mong_canh_ma_anh',
    name: 'Mộng Cảnh Ma Ảnh',
    rank: 1,
    maxHp: 190,
    speed: 62,
    damage: 14,
    expReward: 38,
    stoneReward: 18,
    accentColor: Color(0xFFB36BFF),
  ),
  'lon_rung': MonsterArchetype(
    id: 'lon_rung',
    name: 'Lợn Rừng · Dã Trư',
    rank: 1,
    maxHp: 140,
    speed: 68,
    damage: 16,
    expReward: 26,
    stoneReward: 12,
    accentColor: Color(0xFFC97A3A),
  ),
  'ong_mat_rung': MonsterArchetype(
    id: 'ong_mat_rung',
    name: 'Huyết Phong Đàn',
    rank: 1,
    maxHp: 110,
    speed: 82,
    damage: 12,
    expReward: 22,
    stoneReward: 10,
    accentColor: Color(0xFFF2C14E),
  ),
  'lon_rung_vuong': MonsterArchetype(
    id: 'lon_rung_vuong',
    name: 'Lợn Rừng Vương · Bách Thú Vương',
    rank: 1,
    maxHp: 820,
    speed: 74,
    damage: 34,
    expReward: 160,
    stoneReward: 75,
    accentColor: Color(0xFFE69B45),
    isBoss: true,
    radius: 34,
    spriteSize: 96,
    attackRange: 88,
    skillStyle: 'boss_claw_wave',
  ),
  'thien_tri_ngu_vuong': MonsterArchetype(
    id: 'thien_tri_ngu_vuong',
    name: 'Thiên Trì Ngư Vương',
    rank: 2,
    maxHp: 1250,
    speed: 72,
    damage: 42,
    expReward: 260,
    stoneReward: 120,
    accentColor: Color(0xFF4CD6E8),
    isBoss: true,
    radius: 38,
    spriteSize: 112,
    attackRange: 195,
    skillStyle: 'boss_tidal_wave',
  ),
  'thiet_giap_bo_cap': MonsterArchetype(
    id: 'thiet_giap_bo_cap',
    name: 'Thiết Giáp Bọ Cạp',
    rank: 2,
    maxHp: 280,
    speed: 70,
    damage: 26,
    expReward: 48,
    stoneReward: 22,
    accentColor: Color(0xFF9AA8C4),
  ),
  'thiet_giap_hat_vuong': MonsterArchetype(
    id: 'thiet_giap_hat_vuong',
    name: 'Thiết Giáp Hạt Vương',
    rank: 2,
    maxHp: 1080,
    speed: 74,
    damage: 38,
    expReward: 220,
    stoneReward: 110,
    accentColor: Color(0xFF7CA8F0),
    isBoss: true,
    radius: 36,
    spriteSize: 96,
    attackRange: 120,
    skillStyle: 'boss_claw_wave',
  ),
  'hao_dien_lang': MonsterArchetype(
    id: 'hao_dien_lang',
    name: 'Thanh Mao Điện Lang',
    rank: 2,
    maxHp: 310,
    speed: 88,
    damage: 28,
    expReward: 55,
    stoneReward: 26,
    accentColor: Color(0xFFFFE15C),
  ),
  'tam_nha_dien_lang': MonsterArchetype(
    id: 'tam_nha_dien_lang',
    name: 'Tam Nha Điện Lang · Bách Thú Vương',
    rank: 2,
    maxHp: 1150,
    speed: 84,
    damage: 42,
    expReward: 260,
    stoneReward: 120,
    accentColor: Color(0xFFFFE15C),
    isBoss: true,
    radius: 36,
    spriteSize: 96,
    attackRange: 135,
    skillStyle: 'boss_claw_wave',
  ),
  'thach_hau': MonsterArchetype(
    id: 'thach_hau',
    name: 'Ngọc Nhãn Thạch Hầu',
    rank: 2,
    maxHp: 340,
    speed: 78,
    damage: 30,
    expReward: 62,
    stoneReward: 28,
    accentColor: Color(0xFFB6C2CF),
  ),
  'thach_hau_vuong': MonsterArchetype(
    id: 'thach_hau_vuong',
    name: 'Thạch Hầu Vương · Bách Thú Vương',
    rank: 2,
    maxHp: 1650,
    speed: 82,
    damage: 48,
    expReward: 340,
    stoneReward: 155,
    accentColor: Color(0xFFE0B458),
    isBoss: true,
    radius: 38,
    spriteSize: 96,
    attackRange: 145,
    skillStyle: 'boss_claw_wave',
  ),
  'ban_long_thach_ve': MonsterArchetype(
    id: 'ban_long_thach_ve',
    name: 'Thạch Vệ Bàn Long',
    rank: 3,
    maxHp: 620,
    speed: 72,
    damage: 44,
    expReward: 120,
    stoneReward: 55,
    accentColor: Color(0xFF5EF2D6),
  ),
  'van_thu_ban_long': MonsterArchetype(
    id: 'van_thu_ban_long',
    name: 'Vạn Thủ Bàn Long · Thái Cổ Cự Long',
    rank: 4,
    maxHp: 3400,
    speed: 45,
    damage: 66,
    expReward: 720,
    stoneReward: 340,
    accentColor: Color(0xFF5EF2D6),
    isBoss: true,
    radius: 56,
    spriteSize: 192,
    attackRange: 220,
    skillStyle: 'boss_tidal_wave',
  ),
  'huyet_y_quy': MonsterArchetype(
    id: 'huyet_y_quy',
    name: 'Huyết Y Quỷ Cổ Sư',
    rank: 3,
    maxHp: 560,
    speed: 86,
    damage: 44,
    expReward: 110,
    stoneReward: 50,
    accentColor: Color(0xFFE04848),
    isBoss: true,
    radius: 32,
    spriteSize: 96,
  ),
  'dung_nham_giap': MonsterArchetype(
    id: 'dung_nham_giap',
    name: 'Dung Nham Giáp Trùng',
    rank: 3,
    maxHp: 640,
    speed: 74,
    damage: 48,
    expReward: 125,
    stoneReward: 58,
    accentColor: Color(0xFFFF7A33),
  ),
  'van_co_ta_lo_boss': MonsterArchetype(
    id: 'van_co_ta_lo_boss',
    name: 'Vạn Cổ Tà Lộ Ma Tôn',
    rank: 4,
    maxHp: 3200,
    speed: 86,
    damage: 68,
    expReward: 680,
    stoneReward: 320,
    accentColor: Color(0xFFFF4D6A),
    isBoss: true,
    radius: 42,
    spriteSize: 96,
    attackRange: 210,
    skillStyle: 'boss_claw_wave',
  ),
};

final Map<String, MapZoneDef> worldMaps = {
  'hang_ngam_khai_khieu': MapZoneDef(
    id: 'hang_ngam_khai_khieu',
    name: 'Hang Ngầm Sơn Trại · Dòng Suối Nguyên Tuyền',
    subtitle: 'Nghi Thức Khai Khiếu Đại Điển · Đom Đóm Hy Vọng Cổ',
    width: 1120,
    height: 560,
    spawnX: 145,
    spawnY: 240,
    isSafeZone: true,
    hasHerbGarden: false,
    portals: const [
      PortalDef(
        id: 'hang_to_son_trai',
        label: 'Bước Lên Cổ Nguyệt Sơn Trại →',
        x: 820,
        y: 240,
        targetMapId: 'ta_gia_trai',
        targetX: 640,
        targetY: 460,
      ),
    ],
    npcs: const [],
    herbPlots: const [],
    monsterSpawns: const [],
    wildGuSpots: const [],
  ),
  'ta_gia_trai': MapZoneDef(
    id: 'ta_gia_trai',
    name: 'Cổ Nguyệt Sơn Trại',
    subtitle: 'Thanh Mao Sơn · Học Đường & Nhiệm Vụ Đường',
    width: 1320,
    height: 860,
    spawnX: 640,
    spawnY: 460,
    isSafeZone: true,
    hasHerbGarden: true,
    portals: const [],
    npcs: const [],
    herbPlots: const [],
    monsterSpawns: const [],
    wildGuSpots: const [],
  ),
};

void hydrateWorldMapsFromManifest(Map<String, dynamic> manifest) {
  final rawMaps = (manifest['maps'] as Map<String, dynamic>?) ?? {};
  for (final entry in rawMaps.entries) {
    final m = Map<String, dynamic>.from(entry.value as Map);
    final spawn = Map<String, dynamic>.from(m['spawn'] as Map);

    final portals = ((m['portals'] as List<dynamic>?) ?? []).map((raw) {
      final p = Map<String, dynamic>.from(raw as Map);
      return PortalDef(
        id: (p['id'] as String?) ?? 'portal',
        label: (p['label'] as String?) ?? 'Cổng Chuyển Khu',
        x: (p['x'] as num).toDouble(),
        y: (p['y'] as num).toDouble(),
        targetMapId: (p['targetMap'] as String?) ?? 'ta_gia_trai',
        targetX: (p['spawnX'] as num?)?.toDouble() ?? 640,
        targetY: (p['spawnY'] as num?)?.toDouble() ?? 450,
      );
    }).toList();

    final npcs = ((m['npcs'] as List<dynamic>?) ?? []).map((raw) {
      final n = Map<String, dynamic>.from(raw as Map);
      final action = (n['action'] as String?) ?? 'talk';
      return NpcDef(
        id: (n['id'] as String?) ?? 'npc',
        name: (n['name'] as String?) ?? 'Trưởng Lão',
        title: (n['title'] as String?) ?? '',
        x: (n['x'] as num).toDouble(),
        y: (n['y'] as num).toDouble(),
        color: const Color(0xFF5FBF8A),
        dialogue: (n['dialog'] as String?) ?? '',
        actionType: action,
      );
    }).toList();

    final herbPlots = ((m['herbPlots'] as List<dynamic>?) ?? []).map((raw) {
      final h = Map<String, dynamic>.from(raw as Map);
      return HerbPlotSpot(
        plotIndex: (h['plotIndex'] as num?)?.toInt() ?? 0,
        x: (h['x'] as num).toDouble(),
        y: (h['y'] as num).toDouble(),
        label: (h['label'] as String?) ?? 'Ô Dược Điền',
      );
    }).toList();

    final wildGuSpots = ((m['wildGuSpots'] as List<dynamic>?) ?? []).map((raw) {
      final g = Map<String, dynamic>.from(raw as Map);
      return WildGuSpot(
        guId: (g['guId'] as String?) ?? 'nguyet_quang',
        x: (g['x'] as num).toDouble(),
        y: (g['y'] as num).toDouble(),
        label: (g['label'] as String?) ?? 'Ổ Dã Cổ',
      );
    }).toList();

    final monsterSpawns = ((m['monsterSpawns'] as List<dynamic>?) ?? []).map((raw) {
      final s = Map<String, dynamic>.from(raw as Map);
      return MonsterSpawnDef(
        typeId: (s['type'] as String?) ?? 'lon_rung',
        x: (s['x'] as num).toDouble(),
        y: (s['y'] as num).toDouble(),
      );
    }).toList();

    final waterRegions = ((m['waterRegions'] as List<dynamic>?) ?? []).map((raw) {
      final w = Map<String, dynamic>.from(raw as Map);
      return WaterRegionDef(
        x: (w['x'] as num).toDouble(),
        y: (w['y'] as num).toDouble(),
        rx: (w['rx'] as num).toDouble(),
        ry: (w['ry'] as num).toDouble(),
      );
    }).toList();

    worldMaps[entry.key] = MapZoneDef(
      id: entry.key,
      name: (m['name'] as String?) ?? entry.key,
      subtitle: (m['subtitle'] as String?) ?? '',
      width: (m['width'] as num).toDouble(),
      height: (m['height'] as num).toDouble(),
      spawnX: (spawn['x'] as num).toDouble(),
      spawnY: (spawn['y'] as num).toDouble(),
      isSafeZone: (m['isSafeZone'] as bool?) ?? false,
      hasHerbGarden: herbPlots.isNotEmpty,
      portals: portals,
      npcs: npcs,
      herbPlots: herbPlots,
      monsterSpawns: monsterSpawns,
      wildGuSpots: wildGuSpots,
      waterRegions: waterRegions,
    );
  }
}
