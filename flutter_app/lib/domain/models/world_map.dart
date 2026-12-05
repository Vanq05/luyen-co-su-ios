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
    required this.spriteKey,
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
  final String spriteKey;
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

class MapZoneDef {
  const MapZoneDef({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.width,
    required this.height,
    required this.spawnX,
    required this.spawnY,
    required this.groundBase,
    required this.groundAccent,
    required this.fogTint,
    required this.isSafeZone,
    required this.hasHerbGarden,
    required this.portals,
    required this.npcs,
    required this.monsterSpawns,
    required this.wildGuSpots,
    this.waterRect,
    this.bridgeRect,
  });

  final String id;
  final String name;
  final String subtitle;
  final double width;
  final double height;
  final double spawnX;
  final double spawnY;
  final Color groundBase;
  final Color groundAccent;
  final Color fogTint;
  final bool isSafeZone;
  final bool hasHerbGarden;
  final List<PortalDef> portals;
  final List<NpcDef> npcs;
  final List<MonsterSpawnDef> monsterSpawns;
  final List<WildGuSpot> wildGuSpots;
  final Rect? waterRect;
  final Rect? bridgeRect;
}

const Map<String, MonsterArchetype> monsterCatalog = {
  'mong_canh_ma_anh': MonsterArchetype(
    id: 'mong_canh_ma_anh',
    name: 'Mộng Cảnh Ma Ảnh',
    rank: 1,
    maxHp: 190,
    speed: 62,
    damage: 14,
    expReward: 38,
    stoneReward: 18,
    spriteKey: 'enemies/oan-linh-co-trung',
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
    spriteKey: 'enemies/doc-nhan-thiem',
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
    spriteKey: 'enemies/huyet-phong-dan',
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
    spriteKey: 'enemies/thiet-giap-bo-cap',
    accentColor: Color(0xFFE69B45),
    isBoss: true,
    radius: 34,
    spriteSize: 104,
    attackRange: 88,
    skillStyle: 'boss_charge_quake',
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
    spriteKey: 'enemies/boss-ngo-cong',
    accentColor: Color(0xFF4CD6E8),
    isBoss: true,
    radius: 38,
    spriteSize: 112,
    attackRange: 185,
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
    spriteKey: 'enemies/thiet-giap-bo-cap',
    accentColor: Color(0xFF9AA8C4),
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
    spriteKey: 'enemies/ngo-cong-dot',
    accentColor: Color(0xFFFFE15C),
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
    spriteKey: 'enemies/bach-cot-khoi-loi',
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
    spriteKey: 'enemies/boss-mac-vo-tam',
    accentColor: Color(0xFFE0B458),
    isBoss: true,
    radius: 38,
    spriteSize: 112,
    attackRange: 145,
    skillStyle: 'boss_stone_slam',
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
    spriteKey: 'enemies/huyet-y-quy-co-su',
    accentColor: Color(0xFFE04848),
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
    spriteKey: 'enemies/dung-nham-giap-trung',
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
    spriteKey: 'enemies/boss-van-co-ta-lo',
    accentColor: Color(0xFFFF4D6A),
    isBoss: true,
    radius: 42,
    spriteSize: 120,
    attackRange: 210,
    skillStyle: 'boss_crimson_storm',
  ),
};

final Map<String, MapZoneDef> worldMaps = {
  'hang_ngam_khai_khieu': MapZoneDef(
    id: 'hang_ngam_khai_khieu',
    name: 'Hang Ngầm Khai Khiếu',
    subtitle: 'Dòng Suối Nguyên Tuyền · Nơi Đom Đóm Hy Vọng Cổ Bay Lên',
    width: 1400,
    height: 900,
    spawnX: 300,
    spawnY: 460,
    groundBase: const Color(0xFF1A2229),
    groundAccent: const Color(0xFF26333D),
    fogTint: const Color(0x28102030),
    isSafeZone: false,
    hasHerbGarden: false,
    waterRect: const Rect.fromLTWH(560, 120, 260, 680),
    bridgeRect: const Rect.fromLTWH(540, 410, 300, 90),
    portals: const [
      PortalDef(
        id: 'p_hang_to_son_trai',
        label: 'Lên Cổ Nguyệt Sơn Trại',
        x: 1180,
        y: 455,
        targetMapId: 'ta_gia_trai',
        targetX: 640,
        targetY: 460,
      ),
    ],
    npcs: const [
      NpcDef(
        id: 'npc_gia_lao_khai_khieu',
        name: 'Gia Lão Học Đường',
        title: 'Chủ Trì Khai Khiếu',
        x: 920,
        y: 380,
        color: Color(0xFFC89B54),
        dialogue:
            'Bước qua cầu suối Nguyên Tuyền, chạm nút Tương Tác để hấp thu Hy Vọng Cổ khai mở Không Khiếu, sau đó đi cổng Đông lên Cổ Nguyệt Sơn Trại.',
        actionType: 'cultivate',
      ),
    ],
    monsterSpawns: const [
      MonsterSpawnDef(typeId: 'mong_canh_ma_anh', x: 760, y: 260),
      MonsterSpawnDef(typeId: 'mong_canh_ma_anh', x: 1020, y: 620),
    ],
    wildGuSpots: const [
      WildGuSpot(
        guId: 'nguyet_quang',
        x: 690,
        y: 455,
        label: 'Thu Phục Nguyệt Quang Cổ',
      ),
    ],
  ),
  'ta_gia_trai': MapZoneDef(
    id: 'ta_gia_trai',
    name: 'Cổ Nguyệt Sơn Trại',
    subtitle: 'Gia Tộc Thanh Mao Sơn · Khu An Toàn & Dược Viên Linh Điền',
    width: 1600,
    height: 1100,
    spawnX: 680,
    spawnY: 500,
    groundBase: const Color(0xFF1F2722),
    groundAccent: const Color(0xFF2D382F),
    fogTint: const Color(0x220D1411),
    isSafeZone: true,
    hasHerbGarden: true,
    waterRect: const Rect.fromLTWH(340, 260, 120, 620),
    bridgeRect: const Rect.fromLTWH(320, 480, 160, 96),
    portals: const [
      PortalDef(
        id: 'p_trai_to_khecoc',
        label: 'Cổng Tây → Khê Cốc (Ngư Vương)',
        x: 130,
        y: 520,
        targetMapId: 'khe_coc',
        targetX: 1180,
        targetY: 480,
      ),
      PortalDef(
        id: 'p_trai_to_vulinh',
        label: 'Cổng Đông → Rừng Thanh Mao',
        x: 1460,
        y: 520,
        targetMapId: 'vu_linh_ha',
        targetX: 180,
        targetY: 460,
      ),
      PortalDef(
        id: 'p_trai_to_loidai',
        label: 'Lôi Đài Tỷ Thí PvP',
        x: 800,
        y: 160,
        targetMapId: 'loi_dai',
        targetX: 650,
        targetY: 560,
      ),
      PortalDef(
        id: 'p_trai_to_hang',
        label: 'Lối Xuống Hang Khai Khiếu',
        x: 800,
        y: 950,
        targetMapId: 'hang_ngam_khai_khieu',
        targetX: 1080,
        targetY: 455,
      ),
    ],
    npcs: const [
      NpcDef(
        id: 'npc_truong_lao_nhiem_vu',
        name: 'Tộc Trưởng Cổ Nguyệt',
        title: 'Phát Nhiệm Vụ Sơn Trại',
        x: 780,
        y: 410,
        color: Color(0xFFF2C14E),
        dialogue:
            'Cổ Sư gia tộc muốn đột phá cảnh giới hãy tích lũy Nguyên Thạch và săn Bách Thú Vương tại Rừng Thanh Mao hoặc Thiên Trì Ngư Vương ở Khê Cốc.',
        actionType: 'quest',
      ),
      NpcDef(
        id: 'npc_duoc_su',
        name: 'Dược Viên Lão Nhân',
        title: 'Quản Lý Linh Điền',
        x: 1090,
        y: 740,
        color: Color(0xFF6BE055),
        dialogue:
            'Gieo trồng Sinh Cơ Thảo và Linh Dược tại Dược Viên Linh Điền để thu hoạch thảo dược tu luyện và luyện Cổ.',
        actionType: 'garden',
      ),
    ],
    monsterSpawns: const [],
    wildGuSpots: const [
      WildGuSpot(guId: 'tuu_trung', x: 1210, y: 270, label: 'Tửu Trùng Gốc Đào'),
      WildGuSpot(
        guId: 'tieu_sinh_co',
        x: 610,
        y: 830,
        label: 'Sinh Cơ Thảo Bãi Nam',
      ),
    ],
  ),
  'khe_coc': MapZoneDef(
    id: 'khe_coc',
    name: 'Khê Cốc · Hồ Thiên Trì',
    subtitle: 'Bờ Hồ Lạnh Giá · Nơi Thiên Trì Ngư Vương Tuần Du',
    width: 1500,
    height: 1000,
    spawnX: 1180,
    spawnY: 480,
    groundBase: const Color(0xFF17252B),
    groundAccent: const Color(0xFF213740),
    fogTint: const Color(0x280A1922),
    isSafeZone: false,
    hasHerbGarden: false,
    waterRect: const Rect.fromLTWH(240, 220, 440, 460),
    bridgeRect: const Rect.fromLTWH(640, 400, 120, 90),
    portals: const [
      PortalDef(
        id: 'p_khecoc_to_trai',
        label: 'Về Cổ Nguyệt Sơn Trại',
        x: 1350,
        y: 480,
        targetMapId: 'ta_gia_trai',
        targetX: 240,
        targetY: 520,
      ),
      PortalDef(
        id: 'p_khecoc_to_banlong',
        label: 'Bí Cảnh Bàn Long (Tam Chuyển)',
        x: 190,
        y: 190,
        targetMapId: 'ban_long_bi_canh',
        targetX: 260,
        targetY: 520,
        minRank: 2,
      ),
    ],
    npcs: const [
      NpcDef(
        id: 'npc_ngu_phu',
        name: 'Lão Ngư Ông Khê Cốc',
        title: 'Người Canh Hồ Thiên Trì',
        x: 1040,
        y: 620,
        color: Color(0xFF5EF2D6),
        dialogue:
            'Thiên Trì Ngư Vương chuẩn bị quẫy đuôi tạo sóng thủy triều thường tụ quang xanh sáng rực vài nhịp — hãy chạm Lướt để né kịp thời!',
        actionType: 'talk',
      ),
    ],
    monsterSpawns: const [
      MonsterSpawnDef(typeId: 'ong_mat_rung', x: 960, y: 280),
      MonsterSpawnDef(typeId: 'ong_mat_rung', x: 860, y: 720),
      MonsterSpawnDef(typeId: 'thiet_giap_bo_cap', x: 740, y: 660),
      MonsterSpawnDef(typeId: 'thien_tri_ngu_vuong', x: 460, y: 450),
    ],
    wildGuSpots: const [
      WildGuSpot(
        guId: 'thanh_phong_luan',
        x: 210,
        y: 780,
        label: 'Thanh Phong Luân Triền Tây',
      ),
    ],
  ),
  'vu_linh_ha': MapZoneDef(
    id: 'vu_linh_ha',
    name: 'Rừng Cây Thanh Mao',
    subtitle: 'Dã Trư Lâm & Thung Lũng Điện Lang · Bãi Săn Nhất/Nhị Chuyển',
    width: 1600,
    height: 1060,
    spawnX: 200,
    spawnY: 460,
    groundBase: const Color(0xFF1D2419),
    groundAccent: const Color(0xFF2B3522),
    fogTint: const Color(0x2810160E),
    isSafeZone: false,
    hasHerbGarden: false,
    portals: const [
      PortalDef(
        id: 'p_vulinh_to_trai',
        label: 'Về Cổ Nguyệt Sơn Trại',
        x: 110,
        y: 460,
        targetMapId: 'ta_gia_trai',
        targetX: 1340,
        targetY: 520,
      ),
      PortalDef(
        id: 'p_vulinh_to_thachnhu',
        label: 'Xuống Hang Thạch Nhũ',
        x: 1380,
        y: 860,
        targetMapId: 'hang_thach_nhu',
        targetX: 240,
        targetY: 480,
      ),
    ],
    npcs: const [],
    monsterSpawns: const [
      MonsterSpawnDef(typeId: 'lon_rung', x: 480, y: 310),
      MonsterSpawnDef(typeId: 'lon_rung', x: 560, y: 640),
      MonsterSpawnDef(typeId: 'hao_dien_lang', x: 960, y: 340),
      MonsterSpawnDef(typeId: 'hao_dien_lang', x: 1020, y: 720),
      MonsterSpawnDef(typeId: 'lon_rung_vuong', x: 1220, y: 460),
    ],
    wildGuSpots: const [
      WildGuSpot(guId: 'hac_thi', x: 640, y: 240, label: 'Hắc Thỉ Cổ Dã Trư Lâm'),
      WildGuSpot(
        guId: 'huyet_nha',
        x: 1360,
        y: 230,
        label: 'Huyết Nha Cổ Mỏ Đá Cũ',
      ),
    ],
  ),
  'hang_thach_nhu': MapZoneDef(
    id: 'hang_thach_nhu',
    name: 'Hang Động Thạch Nhũ',
    subtitle: 'Thạch Hầu Quật · Nơi Luyện Giáp Đồng Bì & Thạch Hầu Vương',
    width: 1450,
    height: 980,
    spawnX: 220,
    spawnY: 480,
    groundBase: const Color(0xFF1F1D24),
    groundAccent: const Color(0xFF2E2A36),
    fogTint: const Color(0x2E120F18),
    isSafeZone: false,
    hasHerbGarden: false,
    portals: const [
      PortalDef(
        id: 'p_hang_to_vulinh',
        label: 'Lên Rừng Thanh Mao',
        x: 120,
        y: 480,
        targetMapId: 'vu_linh_ha',
        targetX: 1260,
        targetY: 820,
      ),
    ],
    npcs: const [],
    monsterSpawns: const [
      MonsterSpawnDef(typeId: 'thach_hau', x: 560, y: 310),
      MonsterSpawnDef(typeId: 'thach_hau', x: 620, y: 670),
      MonsterSpawnDef(typeId: 'thiet_giap_bo_cap', x: 860, y: 460),
      MonsterSpawnDef(typeId: 'thach_hau_vuong', x: 1140, y: 490),
    ],
    wildGuSpots: const [
      WildGuSpot(guId: 'dong_bi', x: 460, y: 220, label: 'Đồng Bì Cổ Mỏ Thạch Nhũ'),
    ],
  ),
  'loi_dai': MapZoneDef(
    id: 'loi_dai',
    name: 'Lôi Đài Tỷ Thí Cổ Nguyệt',
    subtitle: 'Đấu Trường Thực Chiến Online · Thách Đấu Cổ Sư Toàn Server',
    width: 1300,
    height: 900,
    spawnX: 650,
    spawnY: 560,
    groundBase: const Color(0xFF241A1A),
    groundAccent: const Color(0xFF362424),
    fogTint: const Color(0x20150A0A),
    isSafeZone: true,
    hasHerbGarden: false,
    portals: const [
      PortalDef(
        id: 'p_loidai_to_trai',
        label: 'Rời Lôi Đài → Sơn Trại',
        x: 650,
        y: 800,
        targetMapId: 'ta_gia_trai',
        targetX: 800,
        targetY: 260,
      ),
    ],
    npcs: const [
      NpcDef(
        id: 'npc_chu_loi_dai',
        name: 'Chấp Sự Lôi Đài',
        title: 'Trọng Tài Tỷ Thí',
        x: 650,
        y: 230,
        color: Color(0xFFD93838),
        dialogue:
            'Mở bảng Online / PvP ở góc trên phải để gửi lời thách đấu trực tiếp với Cổ Sư khác đang trực tuyến tại Lôi Đài!',
        actionType: 'online',
      ),
    ],
    monsterSpawns: const [],
    wildGuSpots: const [],
  ),
  'ban_long_bi_canh': MapZoneDef(
    id: 'ban_long_bi_canh',
    name: 'Bí Cảnh Bàn Long Sơn',
    subtitle: 'Địa Huyệt Huyết Đạo & Viêm Ma · Nơi Trấn Thủ Vạn Cổ Tà Lộ',
    width: 1550,
    height: 1020,
    spawnX: 250,
    spawnY: 520,
    groundBase: const Color(0xFF211619),
    groundAccent: const Color(0xFF331F23),
    fogTint: const Color(0x301A0B0E),
    isSafeZone: false,
    hasHerbGarden: false,
    portals: const [
      PortalDef(
        id: 'p_banlong_to_khecoc',
        label: 'Thoát Bí Cảnh → Khê Cốc',
        x: 130,
        y: 520,
        targetMapId: 'khe_coc',
        targetX: 280,
        targetY: 260,
      ),
    ],
    npcs: const [],
    monsterSpawns: const [
      MonsterSpawnDef(typeId: 'huyet_y_quy', x: 640, y: 310),
      MonsterSpawnDef(typeId: 'dung_nham_giap', x: 680, y: 710),
      MonsterSpawnDef(typeId: 'huyet_y_quy', x: 960, y: 390),
      MonsterSpawnDef(typeId: 'van_co_ta_lo_boss', x: 1260, y: 510),
    ],
    wildGuSpots: const [
      WildGuSpot(
        guId: 'bach_cot_kiem',
        x: 920,
        y: 780,
        label: 'Bạch Cốt Kiếm Cổ Tàn Tích',
      ),
    ],
  ),
};
