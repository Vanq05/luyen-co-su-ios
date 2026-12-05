import 'package:flutter/material.dart';

enum GuRole { attack, defense, heal, mobility, support }

enum GuAimType { line, arc, aoe, dash }

class GuWorm {
  const GuWorm({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.rank,
    required this.pathName,
    required this.role,
    required this.aimType,
    required this.projStyle,
    required this.mpCost,
    required this.cooldown,
    required this.damage,
    required this.range,
    required this.color,
    required this.description,
    this.healAmount = 0,
    this.shieldAmount = 0,
    this.mpRestore = 0,
    this.buffDuration = 0,
    this.pierce = 1,
    this.vfxSpriteKey = 'vfx/nguyet-quang',
  });

  final String id;
  final String name;
  final String shortLabel;
  final int rank;
  final String pathName;
  final GuRole role;
  final GuAimType aimType;
  final String projStyle;
  final double mpCost;
  final double cooldown;
  final double damage;
  final double range;
  final Color color;
  final String description;
  final double healAmount;
  final double shieldAmount;
  final double mpRestore;
  final double buffDuration;
  final int pierce;
  final String vfxSpriteKey;
}

class KillerMove {
  const KillerMove({
    required this.id,
    required this.name,
    required this.requiredGuIds,
    required this.mpCost,
    required this.cooldown,
    required this.damageMult,
    required this.color,
    required this.projStyle,
    required this.description,
    this.healBonus = 0,
    this.shieldBonus = 0,
  });

  final String id;
  final String name;
  final List<String> requiredGuIds;
  final double mpCost;
  final double cooldown;
  final double damageMult;
  final Color color;
  final String projStyle;
  final String description;
  final double healBonus;
  final double shieldBonus;
}

const Map<String, GuWorm> guCatalog = {
  'nguyet_quang': GuWorm(
    id: 'nguyet_quang',
    name: 'Nguyệt Quang Cổ',
    shortLabel: 'Nguyệt Quang',
    rank: 1,
    pathName: 'Nguyệt Đạo',
    role: GuRole.attack,
    aimType: GuAimType.line,
    projStyle: 'crescent_moon',
    mpCost: 12,
    cooldown: 1.2,
    damage: 42,
    range: 240,
    pierce: 2,
    color: Color(0xFF5EF2D6),
    vfxSpriteKey: 'vfx/nguyet-quang',
    description:
        'Tụ nguyệt hoa trong lòng bàn tay phóng ra lưỡi liềm ánh trăng bạc xanh sắc bén, xuyên địch cấu rỉa tầm xa.',
  ),
  'hac_thi': GuWorm(
    id: 'hac_thi',
    name: 'Hắc Thỉ Cổ',
    shortLabel: 'Hắc Thỉ',
    rank: 1,
    pathName: 'Lực Đạo',
    role: GuRole.attack,
    aimType: GuAimType.arc,
    projStyle: 'boar_cleave',
    mpCost: 12,
    cooldown: 1.4,
    damage: 58,
    range: 105,
    color: Color(0xFFC98A4B),
    vfxSpriteKey: 'vfx/hit-spark',
    description:
        'Bộc phát lực đạo Hắc Trư cận chiến dồn dập, oanh kích nặng nề đẩy lùi và dứt điểm kẻ địch áp sát.',
  ),
  'bach_thi': GuWorm(
    id: 'bach_thi',
    name: 'Bạch Thỉ Cổ',
    shortLabel: 'Bạch Thỉ',
    rank: 1,
    pathName: 'Lực Đạo',
    role: GuRole.attack,
    aimType: GuAimType.arc,
    projStyle: 'boar_cleave',
    mpCost: 14,
    cooldown: 1.6,
    damage: 66,
    range: 112,
    color: Color(0xFFF2DFC4),
    vfxSpriteKey: 'vfx/hit-spark',
    description:
        'Khắc ấn Bạch Trư Chi Lực gia tăng sức công phá cận chiến, đánh văng mục tiêu trước mặt.',
  ),
  'dong_bi': GuWorm(
    id: 'dong_bi',
    name: 'Đồng Bì Cổ',
    shortLabel: 'Đồng Bì',
    rank: 1,
    pathName: 'Thổ Đạo',
    role: GuRole.defense,
    aimType: GuAimType.aoe,
    projStyle: 'armor_shell',
    mpCost: 11,
    cooldown: 5.5,
    damage: 20,
    range: 80,
    shieldAmount: 85,
    buffDuration: 5.5,
    color: Color(0xFFD49548),
    vfxSpriteKey: 'vfx/hit-spark',
    description:
        'Cường hóa da thịt thành lớp giáp đồng cứng cáp, tạo Khiên 85 HP và giảm sát thương gánh chịu.',
  ),
  'thu_bi': GuWorm(
    id: 'thu_bi',
    name: 'Thú Bì Cổ',
    shortLabel: 'Thú Bì',
    rank: 1,
    pathName: 'Thổ Đạo',
    role: GuRole.defense,
    aimType: GuAimType.aoe,
    projStyle: 'armor_shell',
    mpCost: 10,
    cooldown: 5.5,
    damage: 16,
    range: 76,
    shieldAmount: 65,
    buffDuration: 5.0,
    color: Color(0xFFC89D54),
    vfxSpriteKey: 'vfx/hit-spark',
    description:
        'Luyện da dày như mãnh thú, tạo Khiên hộ thể 65 HP và phản chấn nhẹ kẻ địch cận chiến.',
  ),
  'tieu_sinh_co': GuWorm(
    id: 'tieu_sinh_co',
    name: 'Sinh Cơ Thảo',
    shortLabel: 'Sinh Cơ',
    rank: 1,
    pathName: 'Mộc Đạo',
    role: GuRole.heal,
    aimType: GuAimType.aoe,
    projStyle: 'vitality_ring',
    mpCost: 15,
    cooldown: 4.5,
    damage: 0,
    range: 72,
    healAmount: 78,
    buffDuration: 4.0,
    color: Color(0xFF5FBF8A),
    vfxSpriteKey: 'vfx/hit-spark',
    description:
        'Kích hoạt mầm sinh cơ tức thì hồi phục 78 sinh lực và tỏa vòng linh khí chữa trị quanh thân.',
  ),
  'thanh_phong_luan': GuWorm(
    id: 'thanh_phong_luan',
    name: 'Thanh Phong Luân Cổ',
    shortLabel: 'Thanh Phong',
    rank: 1,
    pathName: 'Phong Đạo',
    role: GuRole.mobility,
    aimType: GuAimType.dash,
    projStyle: 'wind_wheel',
    mpCost: 10,
    cooldown: 2.8,
    damage: 34,
    range: 140,
    color: Color(0xFF6EF5C0),
    vfxSpriteKey: 'vfx/anh-bo',
    description:
        'Vận Thanh Phong Luân dưới chân lướt vọt né đòn theo hướng di chuyển, chém gió dọc đường lướt.',
  ),
  'tuu_trung': GuWorm(
    id: 'tuu_trung',
    name: 'Tửu Trùng',
    shortLabel: 'Tửu Trùng',
    rank: 1,
    pathName: 'Thực Đạo',
    role: GuRole.support,
    aimType: GuAimType.aoe,
    projStyle: 'spirit_wine',
    mpCost: 8,
    cooldown: 5.5,
    damage: 0,
    range: 64,
    mpRestore: 52,
    buffDuration: 6.0,
    color: Color(0xFFF2C14E),
    vfxSpriteKey: 'vfx/hit-spark',
    description:
        'Tinh luyện Chân Nguyên lập tức hồi 52 MP và cường hóa uy lực công kích trong 6 giây.',
  ),
  'quang_vu': GuWorm(
    id: 'quang_vu',
    name: 'Quang Vũ Cổ',
    shortLabel: 'Quang Vũ',
    rank: 2,
    pathName: 'Quang Đạo',
    role: GuRole.heal,
    aimType: GuAimType.aoe,
    projStyle: 'vitality_ring',
    mpCost: 18,
    cooldown: 5.0,
    damage: 25,
    range: 96,
    healAmount: 110,
    color: Color(0xFFFFE588),
    vfxSpriteKey: 'vfx/hit-spark',
    description:
        'Tỏa ánh sáng trị thương rực rỡ hồi 110 sinh lực và đẩy lui ma khí xung quanh.',
  ),
  'ngoc_bi': GuWorm(
    id: 'ngoc_bi',
    name: 'Ngọc Bì Cổ',
    shortLabel: 'Ngọc Bì',
    rank: 2,
    pathName: 'Thổ Đạo',
    role: GuRole.defense,
    aimType: GuAimType.aoe,
    projStyle: 'armor_shell',
    mpCost: 16,
    cooldown: 6.0,
    damage: 28,
    range: 88,
    shieldAmount: 145,
    buffDuration: 6.5,
    color: Color(0xFF7CF7D4),
    vfxSpriteKey: 'vfx/hit-spark',
    description:
        'Ngưng tụ lớp Ngọc Bì sáng bóng tạo Khiên 145 HP cực kỳ bền bỉ trước đòn Boss.',
  ),
  'huyet_nha': GuWorm(
    id: 'huyet_nha',
    name: 'Huyết Nha Cổ',
    shortLabel: 'Huyết Nha',
    rank: 2,
    pathName: 'Huyết Đạo',
    role: GuRole.attack,
    aimType: GuAimType.line,
    projStyle: 'blood_fang',
    mpCost: 16,
    cooldown: 1.5,
    damage: 78,
    range: 250,
    healAmount: 18,
    pierce: 2,
    color: Color(0xFFE04444),
    vfxSpriteKey: 'vfx/huyet-nha',
    description:
        'Bắn ra răng nanh huyết sắc xuyên mục tiêu tầm xa, hút lại một phần tinh huyết hồi máu.',
  ),
  'thanh_doc': GuWorm(
    id: 'thanh_doc',
    name: 'Thanh Độc Cổ',
    shortLabel: 'Thanh Độc',
    rank: 2,
    pathName: 'Độc Đạo',
    role: GuRole.attack,
    aimType: GuAimType.line,
    projStyle: 'poison_dart',
    mpCost: 15,
    cooldown: 1.45,
    damage: 70,
    range: 235,
    pierce: 3,
    color: Color(0xFF6BE055),
    vfxSpriteKey: 'vfx/thanh-doc',
    description:
        'Phóng châm độc xanh biếc xuyên nhiều mục tiêu gây sát thương Độc Đạo ăn mòn.',
  ),
  'bach_cot_kiem': GuWorm(
    id: 'bach_cot_kiem',
    name: 'Bạch Cốt Kiếm Cổ',
    shortLabel: 'Bạch Cốt',
    rank: 3,
    pathName: 'Cốt Đạo',
    role: GuRole.attack,
    aimType: GuAimType.line,
    projStyle: 'bone_spear',
    mpCost: 22,
    cooldown: 1.8,
    damage: 118,
    range: 270,
    pierce: 3,
    color: Color(0xFFEDE6D6),
    vfxSpriteKey: 'vfx/bach-cot-don',
    description:
        'Ngưng tụ thương cốt trắng muốt đâm xuyên hàng loạt địch phía trước với uy lực Tam Chuyển.',
  ),
  'hoa_diem': GuWorm(
    id: 'hoa_diem',
    name: 'Hỏa Thần Cổ',
    shortLabel: 'Hỏa Thần',
    rank: 3,
    pathName: 'Viêm Đạo',
    role: GuRole.attack,
    aimType: GuAimType.aoe,
    projStyle: 'fire_burst',
    mpCost: 24,
    cooldown: 2.2,
    damage: 132,
    range: 145,
    color: Color(0xFFFF7833),
    vfxSpriteKey: 'vfx/hoa-than',
    description:
        'Kích nổ hỏa cầu rực cháy thiêu đốt mọi yêu thú trong phạm vi xung quanh.',
  ),
  'loi_dinh': GuWorm(
    id: 'loi_dinh',
    name: 'Lôi Dực Cổ',
    shortLabel: 'Lôi Dực',
    rank: 4,
    pathName: 'Lôi Đạo',
    role: GuRole.attack,
    aimType: GuAimType.line,
    projStyle: 'lightning_arc',
    mpCost: 28,
    cooldown: 1.9,
    damage: 165,
    range: 290,
    pierce: 4,
    color: Color(0xFF8CD3FF),
    vfxSpriteKey: 'vfx/nguyet-quang',
    description:
        'Triệu hoán luồng lôi điện xanh trắng xé gió xuyên phá đội hình địch với tốc độ cực cao.',
  ),
};

const List<KillerMove> killerMoveCatalog = [
  KillerMove(
    id: 'nguyet_anh_phong_bao',
    name: 'Sát Chiêu: Nguyệt Ảnh Phong Bạo',
    requiredGuIds: ['nguyet_quang', 'thanh_phong_luan'],
    mpCost: 34,
    cooldown: 5.5,
    damageMult: 2.6,
    color: Color(0xFF66FFE6),
    projStyle: 'combo_moon_wind',
    description:
        'Kết hợp Nguyệt Quang Cổ + Thanh Phong Luân: phóng ba lưỡi trăng khuyết quấn luồng gió xoáy xuyên phá.',
  ),
  KillerMove(
    id: 'hac_bach_song_tru',
    name: 'Sát Chiêu: Hắc Bạch Song Trư Phá',
    requiredGuIds: ['hac_thi', 'bach_thi'],
    mpCost: 36,
    cooldown: 6.0,
    damageMult: 3.1,
    color: Color(0xFFF0B866),
    projStyle: 'combo_boar_quake',
    description:
        'Kết hợp Hắc Thỉ + Bạch Thỉ: chấn động lực đạo bùng nổ xung kích 360 độ đánh văng toàn bộ địch gần.',
  ),
  KillerMove(
    id: 'dong_cot_sinh_co',
    name: 'Sát Chiêu: Bất Diệt Đồng Thân',
    requiredGuIds: ['dong_bi', 'tieu_sinh_co'],
    mpCost: 32,
    cooldown: 7.5,
    damageMult: 1.8,
    healBonus: 140,
    shieldBonus: 170,
    color: Color(0xFF8BE8A0),
    projStyle: 'combo_bastion',
    description:
        'Kết hợp Đồng Bì Cổ + Sinh Cơ Thảo: mở vòng hộ thể kim mộc vừa hồi 140 HP vừa dựng khiên 170 HP.',
  ),
  KillerMove(
    id: 'huyet_nguyet_tram',
    name: 'Sát Chiêu: Huyết Nguyệt Ma Trảm',
    requiredGuIds: ['nguyet_quang', 'huyet_nha'],
    mpCost: 42,
    cooldown: 6.5,
    damageMult: 3.4,
    healBonus: 70,
    color: Color(0xFFFF4D6A),
    projStyle: 'combo_blood_moon',
    description:
        'Kết hợp Nguyệt Quang + Huyết Nha: trăng đỏ khổng lồ càn quét kẻ địch và hút máu phản hồi cho Cổ Sư.',
  ),
  KillerMove(
    id: 'loi_hoa_phan_thien',
    name: 'Sát Chiêu: Tam Cổ Phá Thiên Quyết',
    requiredGuIds: ['nguyet_quang', 'hac_thi', 'tuu_trung'],
    mpCost: 48,
    cooldown: 7.0,
    damageMult: 3.8,
    color: Color(0xFFFFD86B),
    projStyle: 'combo_tri_gu',
    description:
        'Tổ hợp 3 Cổ (Nguyệt Quang + Hắc Thỉ + Tửu Trùng): tinh luyện chân nguyên bộc phát kiếm khí trăng vàng.',
  ),
];
