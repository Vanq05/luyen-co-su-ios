import 'package:flutter/material.dart';

class RealmStageInfo {
  const RealmStageInfo({
    required this.level,
    required this.rank,
    required this.stageIndex,
    required this.title,
    required this.shortRank,
    required this.nextStageGain,
    required this.baseHp,
    required this.baseMp,
    required this.essenceColor,
    required this.essenceName,
  });

  final int level;
  final int rank;
  final int stageIndex;
  final String title;
  final String shortRank;
  final int nextStageGain;
  final double baseHp;
  final double baseMp;
  final Color essenceColor;
  final String essenceName;

  bool get isPeak => stageIndex == 3;
}

class AptitudeInfo {
  const AptitudeInfo({
    required this.id,
    required this.name,
    required this.shortName,
    required this.mpMult,
    required this.mpRegenMult,
    required this.expMult,
    required this.color,
    required this.desc,
  });

  final String id;
  final String name;
  final String shortName;
  final double mpMult;
  final double mpRegenMult;
  final double expMult;
  final Color color;
  final String desc;
}

const Map<int, Color> rankEssenceColors = {
  1: Color(0xFF4ED4C6),
  2: Color(0xFFD95848),
  3: Color(0xFFE6EDF5),
  4: Color(0xFFF2C14E),
  5: Color(0xFFC272FF),
};

const Map<int, String> rankEssenceNames = {
  1: 'Thanh Đồng Chân Nguyên',
  2: 'Xích Thiết Chân Nguyên',
  3: 'Bạch Ngân Chân Nguyên',
  4: 'Hoàng Kim Chân Nguyên',
  5: 'Tử Tinh Chân Nguyên',
};

const List<String> _stageSuffixes = [
  'Sơ Giai',
  'Trung Giai',
  'Cao Giai',
  'Đỉnh Phong',
];

const List<String> _rankNames = [
  'Nhất Chuyển',
  'Nhị Chuyển',
  'Tam Chuyển',
  'Tứ Chuyển',
  'Ngũ Chuyển',
];

List<RealmStageInfo> buildRealmStages() {
  final list = <RealmStageInfo>[];
  for (int r = 1; r <= 5; r++) {
    for (int s = 0; s < 4; s++) {
      final idx = (r - 1) * 4 + s;
      double mult = 1;
      for (int k = 0; k < idx + 1; k++) {
        mult *= 1.42;
      }
      final nextGain = (90 * mult).round();
      list.add(
        RealmStageInfo(
          level: idx + 1,
          rank: r,
          stageIndex: s,
          title: '${_rankNames[r - 1]} ${_stageSuffixes[s]}',
          shortRank: _rankNames[r - 1],
          nextStageGain: nextGain,
          baseHp: 240.0 + idx * 140 + (r - 1) * 260,
          baseMp: 130.0 + idx * 45 + (r - 1) * 110,
          essenceColor: rankEssenceColors[r]!,
          essenceName: rankEssenceNames[r]!,
        ),
      );
    }
  }
  return list;
}

final List<RealmStageInfo> realmStages = buildRealmStages();

RealmStageInfo getRealmStageInfo(int level) {
  final idx = (level - 1).clamp(0, realmStages.length - 1);
  return realmStages[idx];
}

int getBreakthroughStoneCost(int currentRank) {
  switch (currentRank) {
    case 1:
      return 50;
    case 2:
      return 180;
    case 3:
      return 520;
    case 4:
      return 1200;
    default:
      return 2400;
  }
}

const Map<String, AptitudeInfo> aptitudesCatalog = {
  'Giap': AptitudeInfo(
    id: 'Giap',
    name: 'Giáp Đẳng (88% Không Khiếu)',
    shortName: 'Giáp Đẳng',
    mpMult: 1.35,
    mpRegenMult: 1.35,
    expMult: 1.25,
    color: Color(0xFFF2C14E),
    desc: 'Thiên tài trăm năm có một, chân nguyên dồi dào và tốc độ tu luyện vượt trội.',
  ),
  'At': AptitudeInfo(
    id: 'At',
    name: 'Ất Đẳng (72% Không Khiếu)',
    shortName: 'Ất Đẳng',
    mpMult: 1.15,
    mpRegenMult: 1.15,
    expMult: 1.10,
    color: Color(0xFF5EF2D6),
    desc: 'Tư chất thượng hạng của đại gia tộc, dễ dàng bước lên Nhị Tam Chuyển.',
  ),
  'Binh': AptitudeInfo(
    id: 'Binh',
    name: 'Bính Đẳng (46% Không Khiếu)',
    shortName: 'Bính Đẳng',
    mpMult: 1.0,
    mpRegenMult: 1.0,
    expMult: 1.0,
    color: Color(0xFF9FB4CC),
    desc: 'Tư chất phổ thông như Cổ Nguyệt Phương Nguyên, lấy chiến dưỡng tu vượt nghịch cảnh.',
  ),
  'PhamNhan': AptitudeInfo(
    id: 'PhamNhan',
    name: 'Phàm Nhân Nghịch Mệnh (18%)',
    shortName: 'Nghịch Mệnh',
    mpMult: 0.85,
    mpRegenMult: 0.90,
    expMult: 0.95,
    color: Color(0xFFC89B54),
    desc: 'Không khiếu hẹp nhưng ý chí bất khuất, sát thương cận chiến & kỳ ngộ cao hơn.',
  ),
};
