import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/services/world_socket_service.dart';
import '../../domain/models/gu_worm.dart';
import '../../domain/models/realm_stage.dart';
import '../../domain/models/world_map.dart';
import '../../game/co_tien_lo_game.dart';
import '../modals/cultivation_modal.dart';
import '../modals/gu_combo_modal.dart';
import '../modals/herb_garden_modal.dart';
import '../modals/online_pvp_modal.dart';
import '../modals/quest_modal.dart';
import '../theme/dark_iron_theme.dart';
import '../widgets/virtual_joystick.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.repository,
    required this.onBackToGate,
  });

  final AccountRepository repository;
  final VoidCallback onBackToGate;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final WorldSocketService _socketService;
  late final CoTienLoGame _game;

  bool _showGuModal = false;
  bool _showCultModal = false;
  bool _showQuestModal = false;
  bool _showGardenModal = false;
  bool _showOnlineModal = false;

  @override
  void initState() {
    super.initState();
    _socketService = WorldSocketService();
    _game = CoTienLoGame(
      repository: widget.repository,
      socketService: _socketService,
    );
    _game.hud.addListener(_onHudTick);
  }

  void _onHudTick() {
    if (!mounted) return;
    if (_game.hud.openCultivationModal) {
      _game.hud.openCultivationModal = false;
      _openOnly('cult');
    } else if (_game.hud.openQuestModal) {
      _game.hud.openQuestModal = false;
      _openOnly('quest');
    } else if (_game.hud.openGardenModal) {
      _game.hud.openGardenModal = false;
      _openOnly('garden');
    } else if (_game.hud.openOnlineModal) {
      _game.hud.openOnlineModal = false;
      _openOnly('online');
    }
  }

  void _openOnly(String which) {
    setState(() {
      _showGuModal = which == 'gu';
      _showCultModal = which == 'cult';
      _showQuestModal = which == 'quest';
      _showGardenModal = which == 'garden';
      _showOnlineModal = which == 'online';
    });
  }

  void _closeAllModals() {
    setState(() {
      _showGuModal = false;
      _showCultModal = false;
      _showQuestModal = false;
      _showGardenModal = false;
      _showOnlineModal = false;
    });
  }

  @override
  void dispose() {
    _game.hud.removeListener(_onHudTick);
    _socketService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameConfig.bgDeep,
      body: Stack(
        children: [
          Positioned.fill(child: GameWidget(game: _game)),
          ListenableBuilder(
            listenable: _game.hud,
            builder: (context, _) {
              final hud = _game.hud;
              final c = _game.character;
              final stage = getRealmStageInfo(c.realmLevel);

              return SafeArea(
                child: Stack(
                  children: [
                    // TOP LEFT: Circular Avatar + Crimson HP / Olive MP / Nguyên Thạch
                    Positioned(
                      top: 8,
                      left: 10,
                      child: _buildStatusCluster(hud, c.name, stage, c.primevalStones),
                    ),

                    // TOP CENTER: Boss HP Bar, PvP Match Bar, Invite, or Banner
                    Positioned(
                      top: 8,
                      left: 250,
                      right: 250,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hud.activeBoss != null)
                            _buildBossBar(hud.activeBoss!, hud.activeBossHp),
                          if (hud.activePvpMatch != null)
                            _buildPvpBar(hud.activePvpMatch!),
                          if (hud.pendingPvpInvite != null)
                            _buildPvpInviteBanner(hud.pendingPvpInvite!),
                          if (hud.bannerMessage.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: DarkIronFrame(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                borderColor: GameConfig.bronzeGold,
                                child: Text(
                                  hud.bannerMessage,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: GameConfig.bronzeGold,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // TOP RIGHT: Pixel Minimap + 5 Dark Iron Action Tabs
                    Positioned(
                      top: 8,
                      right: 10,
                      child: _buildTopRightCluster(hud),
                    ),

                    // BOTTOM LEFT: Touch Joystick + Compact World Chat Strip
                    Positioned(
                      bottom: 10,
                      left: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hud.recentChat.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              constraints: const BoxConstraints(maxWidth: 230),
                              color: const Color(0xAA0E1216),
                              child: Text(
                                '${hud.recentChat.last.senderName}: ${hud.recentChat.last.message}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: GameConfig.textBone, fontSize: 10),
                              ),
                            ),
                          VirtualJoystick(
                            onChanged: _game.setMoveVector,
                          ),
                        ],
                      ),
                    ),

                    // BOTTOM RIGHT: Touch Skill Cluster & Contextual Interact Button
                    Positioned(
                      bottom: 10,
                      right: 14,
                      child: _buildTouchCombatCluster(hud),
                    ),

                    // NPC Dialogue Popover
                    if (hud.activeDialogueNpc != null)
                      Center(
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.56,
                          child: DarkIronFrame(
                            borderColor: GameConfig.bronzeGold,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '${hud.activeDialogueNpc!.name} (${hud.activeDialogueNpc!.title})',
                                  style: const TextStyle(
                                    color: GameConfig.bronzeGold,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  hud.activeDialogueNpc!.dialogue,
                                  style: const TextStyle(
                                    color: GameConfig.textBone,
                                    fontSize: 11.5,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                DarkIronButton(
                                  label: 'Đã Hiểu',
                                  compact: true,
                                  fill: GameConfig.crimsonHp,
                                  onTap: () {
                                    hud.activeDialogueNpc = null;
                                    hud.triggerNotify();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Modals
                    if (_showGuModal)
                      GuComboModal(game: _game, onClose: _closeAllModals),
                    if (_showCultModal)
                      CultivationModal(game: _game, onClose: _closeAllModals),
                    if (_showQuestModal)
                      QuestModal(game: _game, onClose: _closeAllModals),
                    if (_showGardenModal)
                      HerbGardenModal(game: _game, onClose: _closeAllModals),
                    if (_showOnlineModal)
                      OnlinePvpModal(game: _game, onClose: _closeAllModals),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCluster(
    HudViewModel hud,
    String charName,
    RealmStageInfo stage,
    int stones,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Bronze Circular Avatar Frame
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: GameConfig.ironDark,
            border: Border.all(color: GameConfig.bronzeGold, width: 2.5),
            boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 4)],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/baked/characters/player_portrait.png',
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 174,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    color: hud.socketConnected
                        ? const Color(0xFF56E39F)
                        : const Color(0xFFE09F3E),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '$charName · ${stage.shortRank}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GameConfig.textBone,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        shadows: [Shadow(color: Colors.black, offset: Offset(1, 1))],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              BeveledStatBar(
                current: hud.hp,
                max: hud.maxHp,
                fillColor: GameConfig.crimsonHp,
                highlightColor: GameConfig.crimsonBright,
                label:
                    'HP ${hud.hp.round()}/${hud.maxHp.round()}${hud.shieldHp > 0 ? ' (+${hud.shieldHp.round()})' : ''}',
                height: 13,
              ),
              const SizedBox(height: 3),
              BeveledStatBar(
                current: hud.mp,
                max: hud.maxMp,
                fillColor: GameConfig.oliveMp,
                highlightColor: GameConfig.oliveBright,
                label: 'Chân Nguyên ${hud.mp.round()}/${hud.maxMp.round()}',
                height: 12,
              ),
              const SizedBox(height: 2),
              Text(
                'Nguyên thạch: $stones · ${hud.mapName}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: GameConfig.bronzeGold,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black, offset: Offset(1, 1))],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBossBar(MonsterArchetype boss, double hp) {
    return DarkIronFrame(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      borderColor: GameConfig.crimsonBright,
      child: Column(
        children: [
          Text(
            boss.name,
            style: const TextStyle(
              color: GameConfig.bronzeGold,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          BeveledStatBar(
            current: hp,
            max: boss.maxHp,
            fillColor: GameConfig.crimsonHp,
            highlightColor: GameConfig.crimsonBright,
            label: '${hp.round()} / ${boss.maxHp.round()}',
            height: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildPvpBar(dynamic match) {
    return DarkIronFrame(
      padding: const EdgeInsets.all(6),
      borderColor: GameConfig.bronzeGold,
      child: Row(
        children: [
          Expanded(
            child: BeveledStatBar(
              current: match.myHp as double,
              max: match.myMaxHp as double,
              fillColor: GameConfig.oliveMp,
              highlightColor: GameConfig.jadeSpirit,
              label: 'Ta: ${(match.myHp as double).round()}',
              height: 12,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'VS',
              style: TextStyle(color: GameConfig.bronzeGold, fontSize: 10, fontWeight: FontWeight.w900),
            ),
          ),
          Expanded(
            child: BeveledStatBar(
              current: match.opponentHp as double,
              max: match.opponentMaxHp as double,
              fillColor: GameConfig.crimsonHp,
              highlightColor: GameConfig.crimsonBright,
              label: '${match.opponentName}: ${(match.opponentHp as double).round()}',
              height: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPvpInviteBanner(dynamic invite) {
    return DarkIronFrame(
      padding: const EdgeInsets.all(6),
      borderColor: GameConfig.crimsonBright,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              '${invite.fromName} mời tỷ thí Lôi Đài!',
              style: const TextStyle(color: GameConfig.textBone, fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
          DarkIronButton(
            label: 'Nhận',
            compact: true,
            fill: GameConfig.oliveMp,
            onTap: () {
              _socketService.sendPvpAccept(invite.fromKey as String);
              _game.hud.pendingPvpInvite = null;
              _game.hud.triggerNotify();
            },
          ),
          const SizedBox(width: 4),
          DarkIronButton(
            label: 'Từ Chối',
            compact: true,
            onTap: () {
              _socketService.sendPvpDecline(invite.fromKey as String);
              _game.hud.pendingPvpInvite = null;
              _game.hud.triggerNotify();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTopRightCluster(HudViewModel hud) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4,
          children: [
            _menuBtn('Cổ/Chiêu', () => _openOnly('gu')),
            _menuBtn('Tu Luyện', () => _openOnly('cult')),
            _menuBtn('Nhiệm Vụ', () => _openOnly('quest')),
            if (_game.currentZone.hasHerbGarden)
              _menuBtn('Dược Viên', () => _openOnly('garden')),
            _menuBtn(
              'Online (${hud.remotePlayers.length})',
              () => _openOnly('online'),
              accent: GameConfig.jadeSpirit,
            ),
            _menuBtn('Sảnh', widget.onBackToGate, accent: GameConfig.crimsonBright),
          ],
        ),
        const SizedBox(width: 6),
        // Crisp Pixel Minimap
        Container(
          width: 78,
          height: 54,
          decoration: BoxDecoration(
            color: const Color(0xCC0D1116),
            border: Border.all(color: GameConfig.bronzeGold, width: 1.5),
          ),
          child: CustomPaint(
            painter: _MinimapPainter(game: _game),
          ),
        ),
      ],
    );
  }

  Widget _menuBtn(String label, VoidCallback onTap, {Color accent = GameConfig.bronzeGold}) {
    return DarkIronButton(
      label: label,
      compact: true,
      accent: accent,
      onTap: onTap,
    );
  }

  Widget _buildTouchCombatCluster(HudViewModel hud) {
    final c = _game.character;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Contextual Interact Prompt Pill
        if (hud.interactPrompt != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DarkIronButton(
              label: 'Chạm: ${hud.interactPrompt!.label}',
              fill: GameConfig.crimsonHp,
              accent: GameConfig.bronzeGold,
              onTap: _game.triggerContextualInteract,
            ),
          ),
        // 4 Equipped Gu Skills + Killer Move Row
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...List.generate(4, (i) {
              final gu = guCatalog[c.equippedGuIds[i]];
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: _touchSkillCircle(
                  label: gu?.shortLabel ?? 'Trống',
                  cd: hud.skillCds[i],
                  accent: gu?.color ?? GameConfig.ironBorder,
                  size: 46,
                  iconAssetPath: gu != null ? 'assets/baked/gu_icons/${gu.id}.png' : null,
                  onTap: gu != null ? () => _game.castGuSlot(i) : null,
                ),
              );
            }),
            _touchSkillCircle(
              label: 'Sát Chiêu',
              cd: hud.killerMoveCd,
              accent: GameConfig.bronzeGold,
              fill: const Color(0xFF42171A),
              size: 52,
              onTap: _game.castKillerMove,
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Primary Dash & Attack Row
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _touchSkillCircle(
              label: 'Lướt',
              cd: hud.dashCd,
              accent: GameConfig.jadeSpirit,
              size: 50,
              onTap: _game.performDash,
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _game.performBasicAttack,
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [GameConfig.crimsonBright, GameConfig.crimsonHp],
                  ),
                  border: Border.all(color: GameConfig.bronzeGold, width: 2.5),
                  boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 6)],
                ),
                child: const Center(
                  child: Text(
                    'ĐÁNH',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _touchSkillCircle({
    required String label,
    required double cd,
    required Color accent,
    required double size,
    Color fill = GameConfig.ironMid,
    String? iconAssetPath,
    VoidCallback? onTap,
  }) {
    final ready = cd <= 0 && onTap != null;
    return GestureDetector(
      onTap: ready ? onTap : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ready ? fill : const Color(0xCC121519),
          border: Border.all(
            color: ready ? accent : GameConfig.ironBorder,
            width: 2,
          ),
        ),
        child: Center(
          child: cd > 0
              ? Text(
                  cd.toStringAsFixed(1),
                  style: const TextStyle(
                    color: GameConfig.bronzeGold,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : (iconAssetPath != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          iconAssetPath,
                          width: 22,
                          height: 22,
                          filterQuality: FilterQuality.none,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: GameConfig.textBone,
                            fontSize: 7.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GameConfig.textBone,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    )),
        ),
      ),
    );
  }
}

class _MinimapPainter extends CustomPainter {
  _MinimapPainter({required this.game});

  final CoTienLoGame game;

  @override
  void paint(Canvas canvas, Size size) {
    final zone = game.currentZone;
    final sx = size.width / zone.width;
    final sy = size.height / zone.height;
    final p = Paint()..isAntiAlias = false;

    if (zone.waterRegions.isNotEmpty) {
      p.color = const Color(0xFF1D4F6B);
      for (final w in zone.waterRegions) {
        canvas.drawRect(
          Rect.fromLTWH(
            (w.x - w.rx) * sx,
            (w.y - w.ry) * sy,
            w.rx * 2 * sx,
            w.ry * 2 * sy,
          ),
          p,
        );
      }
    }

    p.color = const Color(0xFF4EE8D8);
    for (final pt in zone.portals) {
      canvas.drawRect(Rect.fromLTWH(pt.x * sx - 2, pt.y * sy - 2, 4, 4), p);
    }

    for (final m in game.monsters) {
      if (m.isDead) continue;
      p.color = m.archetype.isBoss ? const Color(0xFFFFD86B) : const Color(0xFFFF4D4D);
      final dot = m.archetype.isBoss ? 4.0 : 2.5;
      canvas.drawRect(
        Rect.fromLTWH(m.position.x * sx - dot / 2, m.position.y * sy - dot / 2, dot, dot),
        p,
      );
    }

    p.color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(game.playerX * sx - 2, game.playerY * sy - 2, 4, 4),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _MinimapPainter oldDelegate) => true;
}
