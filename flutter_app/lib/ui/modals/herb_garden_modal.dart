import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../game/co_tien_lo_game.dart';
import '../theme/dark_iron_theme.dart';

class HerbGardenModal extends StatefulWidget {
  const HerbGardenModal({
    super.key,
    required this.game,
    required this.onClose,
  });

  final CoTienLoGame game;
  final VoidCallback onClose;

  @override
  State<HerbGardenModal> createState() => _HerbGardenModalState();
}

class _HerbGardenModalState extends State<HerbGardenModal> {
  @override
  Widget build(BuildContext context) {
    final c = widget.game.character;
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.78,
        height: MediaQuery.of(context).size.height * 0.78,
        child: DarkIronFrame(
          borderColor: GameConfig.bronzeGold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'DƯỢC VIÊN LINH ĐIỀN · THẢO DƯỢC: ${c.herbCount} · NGUYÊN THẠCH: ${c.primevalStones}',
                    style: const TextStyle(
                      color: GameConfig.bronzeGold,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  DarkIronButton(label: 'Đóng', compact: true, onTap: widget.onClose),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 3,
                  childAspectRatio: 1.55,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  children: c.herbPlots.map((plot) {
                    String stageLabel = 'Đất Trống';
                    String actionLabel = 'Gieo Hạt (10 Đá)';
                    if (plot.stage == 1) {
                      stageLabel = 'Mầm Non';
                      actionLabel = 'Tưới Linh Thủy';
                    } else if (plot.stage == 2) {
                      stageLabel = 'Đang Vươn Lá';
                      actionLabel = 'Bón Nguyên Khí';
                    } else if (plot.stage >= 3) {
                      stageLabel = 'Trưởng Thành · Tỏa Quang';
                      actionLabel = 'Thu Hoạch (+2 Thảo Dược)';
                    }

                    return DarkIronFrame(
                      padding: const EdgeInsets.all(8),
                      backgroundColor: GameConfig.ironMid,
                      borderColor: plot.stage >= 3
                          ? GameConfig.jadeSpirit
                          : GameConfig.ironBorder,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Luống ${plot.index + 1}: $stageLabel',
                            style: const TextStyle(
                              color: GameConfig.textBone,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          DarkIronButton(
                            label: actionLabel,
                            compact: true,
                            fill: plot.stage >= 3
                                ? GameConfig.oliveMp
                                : GameConfig.crimsonHp,
                            onTap: () {
                              setState(() {
                                if (plot.stage == 0) {
                                  if (c.primevalStones >= 10) {
                                    c.primevalStones -= 10;
                                    plot.seedId = 'sinh_co_thao';
                                    plot.stage = 1;
                                  }
                                } else if (plot.stage < 3) {
                                  plot.stage += 1;
                                } else {
                                  plot.stage = 0;
                                  plot.seedId = null;
                                  c.herbCount += 2;
                                  c.cultivationExp += 25;
                                }
                              });
                              widget.game.syncGardenPlots();
                            },
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 6),
              DarkIronButton(
                label: 'Luyện 2 Thảo Dược → +45 Tu Vi & Hồi Đầy Máu',
                fill: GameConfig.oliveMp,
                onTap: c.herbCount >= 2
                    ? () {
                        setState(() {
                          c.herbCount -= 2;
                          c.cultivationExp += 45;
                        });
                        widget.game.recomputeMaxStats(restoreFull: true);
                        widget.game.syncGardenPlots();
                        widget.game.showBanner('Luyện hóa Linh Dược thành công!');
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
