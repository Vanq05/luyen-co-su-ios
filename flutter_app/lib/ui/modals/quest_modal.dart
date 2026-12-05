import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../domain/models/gu_worm.dart';
import '../../domain/models/quest_def.dart';
import '../../game/co_tien_lo_game.dart';
import '../theme/dark_iron_theme.dart';

class QuestModal extends StatelessWidget {
  const QuestModal({
    super.key,
    required this.game,
    required this.onClose,
  });

  final CoTienLoGame game;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = game.character;
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.78,
        height: MediaQuery.of(context).size.height * 0.80,
        child: DarkIronFrame(
          borderColor: GameConfig.bronzeGold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'NHIỆM VỤ CHÍNH TUYẾN & CỔ TRÙNG',
                    style: TextStyle(
                      color: GameConfig.bronzeGold,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  DarkIronButton(label: 'Đóng', compact: true, onTap: onClose),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: gameQuests.map((q) {
                    final done = c.completedQuests.contains(q.id);
                    final rewardGu = q.rewardGuId != null ? guCatalog[q.rewardGuId] : null;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DarkIronFrame(
                        padding: const EdgeInsets.all(9),
                        borderColor: done ? GameConfig.oliveBright : GameConfig.ironBorder,
                        backgroundColor: GameConfig.ironMid,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${q.title} (Chuyển ${q.rankReq}+)',
                                    style: TextStyle(
                                      color: done ? GameConfig.jadeSpirit : GameConfig.bronzeGold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    q.objective,
                                    style: const TextStyle(color: GameConfig.textBone, fontSize: 11),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Thưởng: ${q.rewardExp} Tu Vi · ${q.rewardStones} Nguyên Thạch${rewardGu != null ? ' · ${rewardGu.name}' : ''}',
                                    style: const TextStyle(color: GameConfig.textMuted, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              color: done ? GameConfig.oliveMp : GameConfig.ironDark,
                              child: Text(
                                done ? 'HOÀN THÀNH' : 'ĐANG MỞ',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
