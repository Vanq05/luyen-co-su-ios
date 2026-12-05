class QuestDef {
  const QuestDef({
    required this.id,
    required this.rankReq,
    required this.title,
    required this.objective,
    required this.targetMapId,
    required this.rewardExp,
    required this.rewardStones,
    this.rewardGuId,
    this.goalType = 'kill_any',
    this.goalTargetId = '',
    this.goalCount = 1,
  });

  final String id;
  final int rankReq;
  final String title;
  final String objective;
  final String targetMapId;
  final int rewardExp;
  final int rewardStones;
  final String? rewardGuId;
  final String goalType; // 'awaken', 'enter_map', 'kill_type', 'kill_boss', 'harvest'
  final String goalTargetId;
  final int goalCount;
}

const List<QuestDef> gameQuests = [
  QuestDef(
    id: 'mq_01_khai_khieu',
    rankReq: 1,
    title: 'Khai Khiếu Đại Điển',
    objective:
        'Bước qua cầu suối tại Hang Ngầm Khai Khiếu và chạm nút Tương Tác để hấp thu Hy Vọng Cổ.',
    targetMapId: 'hang_ngam_khai_khieu',
    rewardExp: 110,
    rewardStones: 120,
    rewardGuId: 'nguyet_quang',
    goalType: 'awaken',
    goalCount: 1,
  ),
  QuestDef(
    id: 'mq_02_son_trai',
    rankReq: 1,
    title: 'Bước Lên Cổ Nguyệt Sơn Trại',
    objective:
        'Đi qua cổng dịch chuyển phía Đông Hang Ngầm để tiến vào Cổ Nguyệt Sơn Trại.',
    targetMapId: 'ta_gia_trai',
    rewardExp: 90,
    rewardStones: 90,
    rewardGuId: 'tuu_trung',
    goalType: 'enter_map',
    goalTargetId: 'ta_gia_trai',
    goalCount: 1,
  ),
  QuestDef(
    id: 'mq_03_san_da_tru',
    rankReq: 1,
    title: 'Trừ Họa Dã Trư Lâm',
    objective:
        'Qua cổng Đông Sơn Trại sang Rừng Thanh Mao, tiêu diệt 3 Lợn Rừng · Dã Trư.',
    targetMapId: 'vu_linh_ha',
    rewardExp: 150,
    rewardStones: 110,
    rewardGuId: 'hac_thi',
    goalType: 'kill_type',
    goalTargetId: 'lon_rung',
    goalCount: 3,
  ),
  QuestDef(
    id: 'mq_04_ngu_vuong',
    rankReq: 1,
    title: 'Chinh Phạt Thiên Trì Ngư Vương',
    objective:
        'Qua cổng Tây Sơn Trại sang Khê Cốc, hạ gục Boss Thiên Trì Ngư Vương tại hồ Thiên Trì.',
    targetMapId: 'khe_coc',
    rewardExp: 280,
    rewardStones: 220,
    rewardGuId: 'quang_vu',
    goalType: 'kill_type',
    goalTargetId: 'thien_tri_ngu_vuong',
    goalCount: 1,
  ),
  QuestDef(
    id: 'mq_05_thach_hau_vuong',
    rankReq: 2,
    title: 'Trấn Áp Thạch Hầu Vương',
    objective:
        'Tiến xuống Hang Động Thạch Nhũ tiêu diệt Boss Thạch Hầu Vương và tìm Đồng Bì Cổ.',
    targetMapId: 'hang_thach_nhu',
    rewardExp: 380,
    rewardStones: 300,
    rewardGuId: 'ngoc_bi',
    goalType: 'kill_type',
    goalTargetId: 'thach_hau_vuong',
    goalCount: 1,
  ),
  QuestDef(
    id: 'mq_06_ban_long',
    rankReq: 3,
    title: 'Độc Bộ Bí Cảnh Bàn Long',
    objective:
        'Bước vào Bí Cảnh Bàn Long (qua góc Tây Bắc Khê Cốc) và đánh bại Vạn Cổ Tà Lộ Ma Tôn.',
    targetMapId: 'ban_long_bi_canh',
    rewardExp: 720,
    rewardStones: 550,
    rewardGuId: 'hoa_diem',
    goalType: 'kill_type',
    goalTargetId: 'van_co_ta_lo_boss',
    goalCount: 1,
  ),
];
