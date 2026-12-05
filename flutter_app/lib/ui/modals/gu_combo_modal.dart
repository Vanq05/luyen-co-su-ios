import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../domain/models/gu_worm.dart';
import '../../game/co_tien_lo_game.dart';
import '../theme/dark_iron_theme.dart';

class GuComboModal extends StatefulWidget {
  const GuComboModal({
    super.key,
    required this.game,
    required this.onClose,
  });

  final CoTienLoGame game;
  final VoidCallback onClose;

  @override
  State<GuComboModal> createState() => _GuComboModalState();
}

class _GuComboModalState extends State<GuComboModal> {
  int _selectedSlot = 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.game.character;
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.84,
        height: MediaQuery.of(context).size.height * 0.84,
        child: DarkIronFrame(
          borderColor: GameConfig.bronzeGold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'KHÔNG KHIẾU CỔ TRÙNG & SÁT CHIÊU TỔ HỢP',
                    style: TextStyle(
                      color: GameConfig.bronzeGold,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  DarkIronButton(label: 'Đóng', compact: true, onTap: widget.onClose),
                ],
              ),
              const SizedBox(height: 8),
              // 4 Active Touch Slots
              Row(
                children: List.generate(4, (i) {
                  final gu = guCatalog[c.equippedGuIds[i]];
                  final isSel = _selectedSlot == i;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 3 ? 6 : 0),
                      child: DarkIronButton(
                        compact: true,
                        label: 'Ô ${i + 1}: ${gu?.shortLabel ?? 'Trống'}',
                        fill: isSel ? GameConfig.crimsonHp : GameConfig.ironMid,
                        accent: isSel ? GameConfig.bronzeGold : GameConfig.ironBorder,
                        onTap: () => setState(() => _selectedSlot = i),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  children: [
                    // Left: Unlocked Gu Worms
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cổ Đã Thu Phục (Chạm để gắn vào Ô ${_selectedSlot + 1}):',
                            style: const TextStyle(color: GameConfig.textMuted, fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: ListView(
                              children: c.unlockedGuIds.map((guId) {
                                final gu = guCatalog[guId];
                                if (gu == null) return const SizedBox.shrink();
                                final equippedAt = c.equippedGuIds.indexOf(guId);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        if (equippedAt >= 0) {
                                          c.equippedGuIds[equippedAt] = '';
                                        }
                                        c.equippedGuIds[_selectedSlot] = guId;
                                      });
                                      widget.game.repository.saveCurrentProfile();
                                      widget.game.hud.triggerNotify();
                                    },
                                    child: DarkIronFrame(
                                      padding: const EdgeInsets.all(8),
                                      borderColor: equippedAt == _selectedSlot
                                          ? GameConfig.bronzeGold
                                          : GameConfig.ironBorder,
                                      backgroundColor: GameConfig.ironMid,
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/baked/gu_icons/${gu.id}.png',
                                            width: 28,
                                            height: 28,
                                            filterQuality: FilterQuality.none,
                                            errorBuilder: (_, __, ___) => Container(
                                              width: 28,
                                              height: 28,
                                              color: gu.color,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${gu.name} (Chuyển ${gu.rank} · ${gu.pathName})',
                                                  style: const TextStyle(
                                                    color: GameConfig.textBone,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                Text(
                                                  '${gu.mpCost.round()} MP · Hồi ${gu.cooldown}s — ${gu.description}',
                                                  style: const TextStyle(
                                                    color: GameConfig.textMuted,
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Right: Multi-Cổ Killer Moves
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sát Chiêu Kết Hợp 2–3 Cổ (Gắn vào nút Sát Chiêu):',
                            style: TextStyle(color: GameConfig.textMuted, fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: ListView(
                              children: killerMoveCatalog.map((km) {
                                final ready = km.requiredGuIds
                                    .every((id) => c.unlockedGuIds.contains(id));
                                final active = c.activeKillerMoveId == km.id;
                                final reqNames = km.requiredGuIds
                                    .map((id) => guCatalog[id]?.shortLabel ?? id)
                                    .join(' + ');
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: InkWell(
                                    onTap: ready
                                        ? () {
                                            setState(() => c.activeKillerMoveId = km.id);
                                            widget.game.repository.saveCurrentProfile();
                                            widget.game.hud.triggerNotify();
                                          }
                                        : null,
                                    child: DarkIronFrame(
                                      padding: const EdgeInsets.all(8),
                                      borderColor: active
                                          ? GameConfig.bronzeGold
                                          : (ready
                                              ? GameConfig.oliveBright
                                              : GameConfig.ironBorder),
                                      backgroundColor:
                                          active ? const Color(0xFF2B1D1E) : GameConfig.ironMid,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  km.name,
                                                  style: TextStyle(
                                                    color: ready
                                                        ? GameConfig.bronzeGold
                                                        : GameConfig.textMuted,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                active
                                                    ? 'ĐANG DÙNG'
                                                    : (ready ? 'ĐỦ CỔ' : 'THIẾU CỔ'),
                                                style: TextStyle(
                                                  color: active
                                                      ? GameConfig.jadeSpirit
                                                      : (ready
                                                          ? GameConfig.oliveBright
                                                          : GameConfig.crimsonBright),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Tổ hợp: $reqNames · ${km.mpCost.round()} MP',
                                            style: const TextStyle(
                                              color: GameConfig.textBone,
                                              fontSize: 10,
                                            ),
                                          ),
                                          Text(
                                            km.description,
                                            style: const TextStyle(
                                              color: GameConfig.textMuted,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
