import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../domain/models/realm_stage.dart';
import '../../game/co_tien_lo_game.dart';
import '../theme/dark_iron_theme.dart';

class CultivationModal extends StatefulWidget {
  const CultivationModal({
    super.key,
    required this.game,
    required this.onClose,
  });

  final CoTienLoGame game;
  final VoidCallback onClose;

  @override
  State<CultivationModal> createState() => _CultivationModalState();
}

class _CultivationModalState extends State<CultivationModal> {
  @override
  Widget build(BuildContext context) {
    final c = widget.game.character;
    final stage = getRealmStageInfo(c.realmLevel);
    final apt = aptitudesCatalog[c.aptitudeId] ?? aptitudesCatalog['Binh']!;
    final breakCost = getBreakthroughStoneCost(stage.rank);

    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.72,
        child: DarkIronFrame(
          borderColor: GameConfig.bronzeGold,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TU LUYỆN KHÔNG KHIẾU & ĐỘT PHÁ CẢNH GIỚI',
                    style: TextStyle(
                      color: GameConfig.bronzeGold,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  DarkIronButton(label: 'Đóng', compact: true, onTap: widget.onClose),
                ],
              ),
              const SizedBox(height: 10),
              DarkIronFrame(
                backgroundColor: GameConfig.ironMid,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${c.name} · ${stage.title}',
                      style: TextStyle(
                        color: stage.essenceColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chân nguyên: ${stage.essenceName} · Tư chất: ${apt.name}',
                      style: const TextStyle(color: GameConfig.textMuted, fontSize: 11),
                    ),
                    const SizedBox(height: 8),
                    BeveledStatBar(
                      current: c.cultivationExp.toDouble(),
                      max: stage.nextStageGain.toDouble(),
                      fillColor: GameConfig.oliveMp,
                      highlightColor: GameConfig.oliveBright,
                      label: 'Tu Vi: ${c.cultivationExp} / ${stage.nextStageGain}',
                      height: 16,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Nguyên Thạch hiện có: ${c.primevalStones}',
                      style: const TextStyle(
                        color: GameConfig.bronzeGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (!c.apertureAwakened)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: DarkIronButton(
                          label: 'Khai Khiếu (+120 Tu Vi)',
                          fill: GameConfig.oliveMp,
                          accent: GameConfig.jadeSpirit,
                          onTap: () {
                            widget.game.awakenAperture();
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  Expanded(
                    child: DarkIronButton(
                      label: 'Hấp Thu 10 Nguyên Thạch',
                      onTap: c.primevalStones >= 10
                          ? () {
                              widget.game.cultivateWithStones(10);
                              setState(() {});
                            }
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DarkIronButton(
                      label: 'Hấp Thu 50 Nguyên Thạch',
                      onTap: c.primevalStones >= 50
                          ? () {
                              widget.game.cultivateWithStones(50);
                              setState(() {});
                            }
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DarkIronButton(
                label: stage.isPeak
                    ? 'ĐỘT PHÁ ĐẠI CẢNH GIỚI (Cần $breakCost Nguyên Thạch)'
                    : 'Tích đủ Tu Vi để tự tấn cấp (${stage.nextStageGain} Tu Vi)',
                fill: stage.isPeak ? GameConfig.crimsonHp : GameConfig.ironDark,
                accent: GameConfig.bronzeGold,
                onTap: stage.isPeak
                    ? () {
                        widget.game.attemptBreakthrough();
                        setState(() {});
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
