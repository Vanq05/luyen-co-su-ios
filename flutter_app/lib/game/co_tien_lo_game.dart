import 'dart:async';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/repositories/account_repository.dart';
import '../data/services/world_socket_service.dart';
import '../domain/models/gu_worm.dart';
import '../domain/models/online_models.dart';
import '../domain/models/player_profile.dart';
import '../domain/models/quest_def.dart';
import '../domain/models/realm_stage.dart';
import '../domain/models/world_map.dart';
import 'entities/monster_component.dart';
import 'entities/player_component.dart';
import 'entities/projectile_component.dart';
import 'entities/remote_player_component.dart';
import 'pixel_atlas_loader.dart';
import 'world_renderer.dart';

class InteractPrompt {
  const InteractPrompt({
    required this.kind, // 'portal', 'npc', 'wild_gu', 'garden', 'awaken'
    required this.label,
    this.portal,
    this.npc,
    this.wildGu,
  });

  final String kind;
  final String label;
  final PortalDef? portal;
  final NpcDef? npc;
  final WildGuSpot? wildGu;
}

class HudViewModel extends ChangeNotifier {
  double hp = 240;
  double maxHp = 240;
  double mp = 130;
  double maxMp = 130;
  double shieldHp = 0;

  double dashCd = 0;
  double killerMoveCd = 0;
  final List<double> skillCds = [0, 0, 0, 0];

  String mapId = 'hang_ngam_khai_khieu';
  String mapName = 'Hang Ngầm Khai Khiếu';
  String bannerMessage = '';
  double bannerTimer = 0;

  InteractPrompt? interactPrompt;
  MonsterArchetype? activeBoss;
  double activeBossHp = 0;

  bool socketConnected = false;
  List<RemotePlayer> remotePlayers = [];
  List<ChatMessage> recentChat = [];
  PvpInvite? pendingPvpInvite;
  PvpMatchState? activePvpMatch;

  NpcDef? activeDialogueNpc;
  bool openCultivationModal = false;
  bool openQuestModal = false;
  bool openGardenModal = false;
  bool openOnlineModal = false;

  void triggerNotify() => notifyListeners();
}

class CoTienLoGame extends FlameGame {
  CoTienLoGame({
    required this.repository,
    required this.socketService,
  });

  final AccountRepository repository;
  final WorldSocketService socketService;
  final PixelAtlasLoader atlasLoader = PixelAtlasLoader();
  final HudViewModel hud = HudViewModel();

  late MapZoneDef currentZone;
  WorldRendererComponent? _worldRenderer;
  PlayerComponent? _player;
  final List<MonsterComponent> _monsters = [];
  final Map<String, RemotePlayerComponent> _remoteComponents = {};
  final Map<String, int> _killCounts = {};

  final Vector2 _moveInput = Vector2.zero();
  double _facingAngle = 0;
  double _dashTimer = 0;
  Vector2 _dashDir = Vector2(1, 0);
  double _basicAttackCd = 0;
  double _presenceTimer = 0;
  double _autosaveTimer = 0;
  double _shakeTimer = 0;
  double _shakeIntensity = 0;
  double _hudSyncTimer = 0;

  CharacterSlot get character => repository.activeCharacter!;
  double get playerX => _player?.position.x ?? character.posX;
  double get playerY => _player?.position.y ?? character.posY;
  List<MonsterComponent> get monsters => _monsters;

  void syncGardenPlots() {
    _worldRenderer?.herbPlots = character.herbPlots;
    _worldRenderer?.unlockedGuIds = character.unlockedGuIds;
    repository.saveCurrentProfile();
    hud.triggerNotify();
  }

  @override
  Color backgroundColor() => const Color(0xFF0B0E11);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final manifest = await atlasLoader.loadBakedManifest();
    hydrateWorldMapsFromManifest(manifest);
    await atlasLoader.preloadCoreAssets();
    camera.viewfinder.anchor = Anchor.center;
    camera.viewfinder.zoom = 1.25;

    _wireSocketCallbacks();
    await _loadZone(
      character.currentMapId,
      spawnX: character.posX,
      spawnY: character.posY,
    );
  }

  void _wireSocketCallbacks() {
    socketService.onConnectionChanged = (ok) {
      hud.socketConnected = ok;
      hud.triggerNotify();
    };

    socketService.onSnapshot = (players, enemies, chat) {
      for (final rc in _remoteComponents.values) {
        rc.removeFromParent();
      }
      _remoteComponents.clear();
      for (final rp in players) {
        final comp = RemotePlayerComponent(data: rp, atlasLoader: atlasLoader);
        _remoteComponents[rp.charKey] = comp;
        world.add(comp);
      }
      for (final st in enemies) {
        final key = st['enemyKey'] as String? ?? '';
        final hp = (st['hp'] as num?)?.toDouble();
        for (final m in _monsters) {
          if (m.enemyKey == key && hp != null) {
            m.hp = hp.clamp(0, m.archetype.maxHp);
            if (m.hp <= 0) {
              m.isDead = true;
              m.respawnTimer = 10;
            }
          }
        }
      }
      hud.remotePlayers = players;
      if (chat.isNotEmpty) {
        hud.recentChat = chat;
      }
      hud.triggerNotify();
    };

    socketService.onPlayerUpdate = (rp) {
      final existing = _remoteComponents[rp.charKey];
      if (existing != null) {
        existing.syncFromRemote(rp);
      } else {
        final comp = RemotePlayerComponent(data: rp, atlasLoader: atlasLoader);
        _remoteComponents[rp.charKey] = comp;
        world.add(comp);
      }
      hud.remotePlayers = _remoteComponents.values.map((c) => c.data).toList();
      hud.triggerNotify();
    };

    socketService.onPlayerLeave = (key) {
      _remoteComponents.remove(key)?.removeFromParent();
      hud.remotePlayers = _remoteComponents.values.map((c) => c.data).toList();
      hud.triggerNotify();
    };

    socketService.onRemoteSkill = (evt) {
      final col = _parseHexColor(evt.colorHex);
      world.add(
        ProjectileComponent(
          startPos: Vector2(evt.x, evt.y),
          angle: evt.angle,
          speed: 380,
          maxRange: 260,
          damage: 0,
          style: evt.projStyle,
          color: col,
          fromPlayer: false,
        ),
      );
    };

    socketService.onBossSync = (data) {
      final key = data['enemyKey'] as String? ?? '';
      final hp = (data['hp'] as num?)?.toDouble();
      for (final m in _monsters) {
        if (m.enemyKey == key && hp != null && !m.isDead) {
          m.hp = hp.clamp(0, m.archetype.maxHp);
        }
      }
    };

    socketService.onBossKilled = (data) {
      final key = data['enemyKey'] as String? ?? '';
      final killerName = data['killerName'] as String? ?? 'Đạo Hữu';
      final isBoss = data['isBoss'] == true;
      for (final m in _monsters) {
        if (m.enemyKey == key && !m.isDead) {
          _handleMonsterDefeated(m, fromNetwork: true);
        }
      }
      if (isBoss) {
        showBanner('$killerName đã kết liễu Boss ${data['enemyName'] ?? ''}!');
      }
    };

    socketService.onChatMessage = (entry) {
      hud.recentChat = [...hud.recentChat, entry];
      if (hud.recentChat.length > 35) {
        hud.recentChat.removeAt(0);
      }
      hud.triggerNotify();
    };

    socketService.onPvpInvite = (invite) {
      HapticFeedback.mediumImpact();
      hud.pendingPvpInvite = invite;
      hud.triggerNotify();
    };

    socketService.onPvpStart = (match) {
      HapticFeedback.heavyImpact();
      hud.pendingPvpInvite = null;
      hud.activePvpMatch = match;
      hud.openOnlineModal = false;
      showBanner('Khai chiến Lôi Đài với ${match.opponentName}!');
    };

    socketService.onPvpHit = (hit) {
      final match = hud.activePvpMatch;
      if (match == null) return;
      final targetKey = hit['targetKey'] as String? ?? '';
      final dmg = (hit['damage'] as num?)?.toDouble() ?? 0;
      if (targetKey == _selfCharKey) {
        match.myHp = (match.myHp - dmg).clamp(0, match.myMaxHp);
        if (_player != null) {
          world.add(
            FloatingDamageText(
              position: _player!.position + Vector2(0, -28),
              text: '-${dmg.round()}',
              color: const Color(0xFFFF4D4D),
            ),
          );
        }
      } else {
        match.opponentHp = (match.opponentHp - dmg).clamp(0, match.opponentMaxHp);
      }
      hud.triggerNotify();
    };

    socketService.onPvpResult = (res) {
      final won = res['winnerKey'] == _selfCharKey;
      if (won) {
        character.honorPoints += 25;
        character.primevalStones += 40;
        repository.saveCurrentProfile();
      }
      hud.activePvpMatch = null;
      showBanner(
        won
            ? 'Toàn thắng Lôi Đài! (+25 Chiến Tích, +40 Nguyên Thạch)'
            : '${res['winnerName'] ?? 'Đối thủ'} đã thắng trận Lôi Đài!',
      );
      hud.triggerNotify();
    };

    socketService.onSystemStatus = (text) {
      showBanner(text);
    };
  }

  String get _selfCharKey =>
      '${repository.profile?.userId ?? 'guest'}_slot${character.slotIndex}';

  Future<void> _loadZone(
    String mapId, {
    double? spawnX,
    double? spawnY,
  }) async {
    final zone = worldMaps[mapId] ?? worldMaps['ta_gia_trai']!;
    currentZone = zone;
    character.currentMapId = zone.id;
    character.posX = spawnX ?? zone.spawnX;
    character.posY = spawnY ?? zone.spawnY;

    // Clear existing world children
    for (final child in [...world.children]) {
      child.removeFromParent();
    }
    _monsters.clear();
    _remoteComponents.clear();

    _worldRenderer = WorldRendererComponent(
      zone: zone,
      herbPlots: character.herbPlots,
      atlasLoader: atlasLoader,
      unlockedGuIds: character.unlockedGuIds,
    );
    world.add(_worldRenderer!);

    final p = PlayerComponent(atlasLoader: atlasLoader);
    p.position.setValues(character.posX, character.posY);
    _player = p;
    world.add(p);

    camera.follow(p);

    // Spawn map monsters
    for (int i = 0; i < zone.monsterSpawns.length; i++) {
      final sp = zone.monsterSpawns[i];
      final arch = monsterCatalog[sp.typeId];
      if (arch == null) continue;
      final key = '${zone.id}_${sp.typeId}_$i';
      final mc = MonsterComponent(
        enemyKey: key,
        archetype: arch,
        atlasLoader: atlasLoader,
        spawnPosition: Vector2(sp.x, sp.y),
        onAttackPlayer: _damagePlayer,
        onBossTelegraphSkill: _executeBossSkill,
      );
      _monsters.add(mc);
      world.add(mc);
    }

    recomputeMaxStats(restoreFull: hud.hp <= 0);
    hud.mapId = zone.id;
    hud.mapName = zone.name;
    hud.activeBoss = null;
    showBanner('${zone.name} — ${zone.subtitle}');

    // Connect WebSocket room for this map
    socketService.connect(
      mapId: zone.id,
      charKey: _selfCharKey,
      playerName: character.name,
    );

    // Quest check for entering Sơn Trại
    if (zone.id == 'ta_gia_trai' &&
        !character.completedQuests.contains('mq_02_son_trai')) {
      _completeQuest('mq_02_son_trai');
    }

    await repository.saveCurrentProfile();
    hud.triggerNotify();
  }

  void recomputeMaxStats({bool restoreFull = false}) {
    final stage = getRealmStageInfo(character.realmLevel);
    final apt = aptitudesCatalog[character.aptitudeId] ?? aptitudesCatalog['Binh']!;
    hud.maxHp = stage.baseHp;
    hud.maxMp = stage.baseMp * apt.mpMult;
    if (restoreFull || hud.hp > hud.maxHp || hud.hp <= 0) {
      hud.hp = hud.maxHp;
      hud.mp = hud.maxMp;
    } else {
      hud.hp = hud.hp.clamp(1, hud.maxHp);
      hud.mp = hud.mp.clamp(0, hud.maxMp);
    }
    hud.triggerNotify();
  }

  void setMoveVector(Offset input) {
    _moveInput.setValues(input.dx, input.dy);
    if (_moveInput.length > 0.12) {
      _facingAngle = math.atan2(_moveInput.y, _moveInput.x);
    }
  }

  void performDash() {
    if (hud.dashCd > 0 || _player == null) return;
    HapticFeedback.lightImpact();
    hud.dashCd = 1.6;
    _dashTimer = 0.22;
    _player!.invulnTimer = 0.28;
    _dashDir = _moveInput.length > 0.15
        ? _moveInput.normalized()
        : Vector2(math.cos(_facingAngle), math.sin(_facingAngle));
    world.add(
      PixelBurstComponent(
        position: _player!.position,
        color: const Color(0xFF6EF5C0),
        maxRadius: 28,
        duration: 0.24,
      ),
    );
  }

  void performBasicAttack() {
    if (_basicAttackCd > 0 || _player == null) return;
    HapticFeedback.selectionClick();
    _basicAttackCd = 0.34;
    final aimAngle = _autoAimAngle();
    _facingAngle = aimAngle;

    final stage = getRealmStageInfo(character.realmLevel);
    final buffMult = (_player!.wineBuffTimer > 0) ? 1.25 : 1.0;
    final baseDmg = (24 + character.realmLevel * 7) * buffMult;
    _player!.playAttackAnim();

    world.add(
      ProjectileComponent(
        startPos: _player!.position + Vector2(math.cos(aimAngle) * 18, math.sin(aimAngle) * 18),
        angle: aimAngle,
        speed: 420,
        maxRange: 215,
        damage: baseDmg,
        style: 'crescent_moon',
        color: stage.essenceColor,
        fromPlayer: true,
        pierceLeft: 1,
        atlasLoader: atlasLoader,
        vfxSpriteKey: 'vfx/crescent_moon.png',
      ),
    );
    socketService.sendSkillCast(
      x: _player!.position.x,
      y: _player!.position.y,
      angle: aimAngle,
      projStyle: 'crescent_moon',
      colorHex: '#5ef2d6',
      label: 'Nguyệt Nhẫn',
    );
  }

  void castGuSlot(int slotIndex) {
    if (_player == null || slotIndex < 0 || slotIndex >= 4) return;
    if (hud.skillCds[slotIndex] > 0) return;
    final guId = character.equippedGuIds[slotIndex];
    final gu = guCatalog[guId];
    if (gu == null) return;

    if (hud.mp < gu.mpCost) {
      showBanner('Chân nguyên không đủ (${gu.mpCost.round()} MP)!');
      return;
    }

    HapticFeedback.mediumImpact();
    hud.mp -= gu.mpCost;
    final cdMult = _player!.wineBuffTimer > 0 ? 0.82 : 1.0;
    hud.skillCds[slotIndex] = gu.cooldown * cdMult;

    final aimAngle = _autoAimAngle();
    _facingAngle = aimAngle;
    final stage = getRealmStageInfo(character.realmLevel);
    final scale = 1.0 + (stage.rank - 1) * 0.45 + (_player!.wineBuffTimer > 0 ? 0.2 : 0.0);

    if (gu.mpRestore > 0) {
      hud.mp = (hud.mp + gu.mpRestore).clamp(0, hud.maxMp);
      _player!.wineBuffTimer = gu.buffDuration;
      world.add(
        FloatingDamageText(
          position: _player!.position + Vector2(0, -34),
          text: '+${gu.mpRestore.round()} MP',
          color: const Color(0xFFF2C14E),
        ),
      );
    }

    if (gu.healAmount > 0 && gu.role == GuRole.heal) {
      final heal = gu.healAmount * scale;
      hud.hp = (hud.hp + heal).clamp(0, hud.maxHp);
      world.add(
        FloatingDamageText(
          position: _player!.position + Vector2(0, -36),
          text: '+${heal.round()} HP',
          color: const Color(0xFF68EB94),
        ),
      );
      world.add(
        PixelBurstComponent(
          position: _player!.position,
          color: gu.color,
          maxRadius: gu.range,
        ),
      );
    }

    if (gu.shieldAmount > 0) {
      _player!.shieldHp = math.max(_player!.shieldHp, gu.shieldAmount * scale);
      hud.shieldHp = _player!.shieldHp;
      world.add(
        PixelBurstComponent(
          position: _player!.position,
          color: gu.color,
          maxRadius: 56,
        ),
      );
    }

    if (gu.aimType == GuAimType.dash) {
      _dashTimer = 0.24;
      _player!.invulnTimer = 0.3;
      _dashDir = _moveInput.length > 0.15
          ? _moveInput.normalized()
          : Vector2(math.cos(aimAngle), math.sin(aimAngle));
    }

    if (gu.damage > 0) {
      _player!.playAttackAnim();
      final dmg = gu.damage * scale;
      if (gu.aimType == GuAimType.line || gu.aimType == GuAimType.dash) {
        world.add(
          ProjectileComponent(
            startPos: _player!.position,
            angle: aimAngle,
            speed: 450,
            maxRange: gu.range,
            damage: dmg,
            style: gu.projStyle,
            color: gu.color,
            fromPlayer: true,
            pierceLeft: gu.pierce,
            healOnHit: gu.role == GuRole.attack ? gu.healAmount : 0,
            atlasLoader: atlasLoader,
            vfxSpriteKey: 'vfx/${gu.projStyle}.png',
          ),
        );
      } else {
        _applyAoeDamage(_player!.position, gu.range, dmg, gu.color);
      }
      socketService.sendSkillCast(
        x: _player!.position.x,
        y: _player!.position.y,
        angle: aimAngle,
        projStyle: gu.projStyle,
        colorHex: '#5ef2d6',
        label: gu.shortLabel,
      );
    }
    hud.triggerNotify();
  }

  void castKillerMove() {
    if (_player == null || hud.killerMoveCd > 0) return;
    final km = killerMoveCatalog.firstWhere(
      (k) => k.id == character.activeKillerMoveId,
      orElse: () => killerMoveCatalog.first,
    );

    // Check required Gu unlocked -> recoil ("phản phệ") if incomplete or low MP
    final hasAllGu = km.requiredGuIds.every((id) => character.unlockedGuIds.contains(id));
    if (!hasAllGu) {
      showBanner('Chưa đủ Cổ Trùng để thi triển ${km.name}!');
      return;
    }

    if (hud.mp < km.mpCost) {
      // Phản phệ nhẹ đúng chất Cổ Chân Nhân khi cố thúc sát chiêu thiếu Chân Nguyên
      HapticFeedback.heavyImpact();
      hud.mp = 0;
      hud.hp = math.max(10, hud.hp - 18);
      hud.killerMoveCd = 3.0;
      world.add(
        PixelBurstComponent(
          position: _player!.position,
          color: const Color(0xFFFF3855),
          maxRadius: 48,
        ),
      );
      showBanner('Chân nguyên cạn kiệt! Sát Chiêu phản phệ (-18 HP)!');
      hud.triggerNotify();
      return;
    }

    HapticFeedback.heavyImpact();
    hud.mp -= km.mpCost;
    hud.killerMoveCd = km.cooldown;
    _triggerShake(0.24, 6);

    final aimAngle = _autoAimAngle();
    _facingAngle = aimAngle;
    final stage = getRealmStageInfo(character.realmLevel);
    final basePower = (48 + stage.rank * 26) * km.damageMult;

    if (km.healBonus > 0) {
      hud.hp = (hud.hp + km.healBonus).clamp(0, hud.maxHp);
    }
    if (km.shieldBonus > 0) {
      _player!.shieldHp = math.max(_player!.shieldHp, km.shieldBonus);
      hud.shieldHp = _player!.shieldHp;
    }

    if (km.projStyle == 'combo_moon_wind' || km.projStyle == 'combo_blood_moon' || km.projStyle == 'combo_tri_gu') {
      for (final offset in [-0.24, 0.0, 0.24]) {
        world.add(
          ProjectileComponent(
            startPos: _player!.position,
            angle: aimAngle + offset,
            speed: 480,
            maxRange: 300,
            damage: basePower * 0.52,
            style: km.projStyle,
            color: km.color,
            fromPlayer: true,
            pierceLeft: 4,
            healOnHit: km.healBonus > 0 ? 18 : 0,
            atlasLoader: atlasLoader,
            vfxSpriteKey: 'vfx/${km.projStyle}.png',
          ),
        );
      }
    } else {
      _applyAoeDamage(_player!.position, 155, basePower, km.color);
    }

    socketService.sendSkillCast(
      x: _player!.position.x,
      y: _player!.position.y,
      angle: aimAngle,
      projStyle: km.projStyle,
      colorHex: '#ffd86b',
      label: km.name,
    );
    showBanner('Thi triển ${km.name}!');
    hud.triggerNotify();
  }

  void _applyAoeDamage(Vector2 origin, double radius, double damage, Color color) {
    world.add(
      PixelBurstComponent(
        position: origin,
        color: color,
        maxRadius: radius,
        duration: 0.4,
      ),
    );
    for (final m in _monsters) {
      if (m.isDead) continue;
      if (m.position.distanceTo(origin) <= radius + m.archetype.radius) {
        _hitMonster(m, damage);
      }
    }
    _checkPvpAoeHit(origin, radius, damage);
  }

  void _checkPvpAoeHit(Vector2 origin, double radius, double damage) {
    final match = hud.activePvpMatch;
    if (match == null) return;
    final oppComp = _remoteComponents[match.opponentKey];
    if (oppComp != null && oppComp.position.distanceTo(origin) <= radius + 24) {
      socketService.sendPvpHit(match.matchId, damage * 0.75);
    }
  }

  void triggerContextualInteract() {
    final prompt = hud.interactPrompt;
    if (prompt == null) return;
    HapticFeedback.mediumImpact();

    switch (prompt.kind) {
      case 'portal':
        final portal = prompt.portal!;
        final stage = getRealmStageInfo(character.realmLevel);
        if (stage.rank < portal.minRank) {
          showBanner('Cảnh giới chưa đủ (yêu cầu Chuyển ${portal.minRank})!');
          return;
        }
        _loadZone(
          portal.targetMapId,
          spawnX: portal.targetX,
          spawnY: portal.targetY,
        );
      case 'npc':
        final npc = prompt.npc!;
        if (npc.actionType == 'cultivate' || npc.actionType == 'open_cultivate' || npc.actionType == 'open_char') {
          hud.openCultivationModal = true;
        } else if (npc.actionType == 'quest' || npc.actionType == 'open_quests') {
          hud.openQuestModal = true;
        } else if (npc.actionType == 'garden') {
          hud.openGardenModal = true;
        } else if (npc.actionType == 'online' || npc.actionType == 'open_clan_arena' || npc.actionType == 'open_arena') {
          hud.openOnlineModal = true;
        } else {
          hud.activeDialogueNpc = npc;
        }
        hud.triggerNotify();
      case 'wild_gu':
        final wg = prompt.wildGu!;
        if (!character.unlockedGuIds.contains(wg.guId)) {
          character.unlockedGuIds = [...character.unlockedGuIds, wg.guId];
          final emptyIdx = character.equippedGuIds.indexWhere((e) => e.isEmpty);
          if (emptyIdx >= 0) {
            character.equippedGuIds[emptyIdx] = wg.guId;
          }
          _worldRenderer?.unlockedGuIds = character.unlockedGuIds;
          final gu = guCatalog[wg.guId];
          showBanner('Thu phục thành công ${gu?.name ?? wg.guId}!');
          repository.saveCurrentProfile();
          hud.triggerNotify();
        } else {
          showBanner('Đã sở hữu Cổ Trùng này trong Không Khiếu.');
        }
      case 'garden':
        hud.openGardenModal = true;
        hud.triggerNotify();
      case 'awaken':
        awakenAperture();
    }
  }

  void awakenAperture() {
    if (character.apertureAwakened) {
      showBanner('Không Khiếu đã được khai mở!');
      return;
    }
    character.apertureAwakened = true;
    character.cultivationExp += 120;
    character.primevalStones += 100;
    _completeQuest('mq_01_khai_khieu');
    _checkAutoAdvance();
    repository.saveCurrentProfile();
    showBanner('Biển đom đóm Hy Vọng Cổ hội tụ — Khai Khiếu Thành Công!');
    hud.triggerNotify();
  }

  bool cultivateWithStones(int stonesToSpend) {
    if (character.primevalStones < stonesToSpend || stonesToSpend <= 0) {
      showBanner('Không đủ Nguyên Thạch!');
      return false;
    }
    final apt = aptitudesCatalog[character.aptitudeId] ?? aptitudesCatalog['Binh']!;
    character.primevalStones -= stonesToSpend;
    final gain = (stonesToSpend * 5 * apt.expMult).round();
    character.cultivationExp += gain;
    _checkAutoAdvance();
    repository.saveCurrentProfile();
    showBanner('Luyện hóa $stonesToSpend Nguyên Thạch (+$gain Tu Vi)!');
    hud.triggerNotify();
    return true;
  }

  bool attemptBreakthrough() {
    final stage = getRealmStageInfo(character.realmLevel);
    if (character.realmLevel >= realmStages.length) {
      showBanner('Đã đạt Ngũ Chuyển Đỉnh Phong!');
      return false;
    }
    if (!stage.isPeak) {
      showBanner('Cần tu luyện đạt Đỉnh Phong tiểu cảnh giới trước khi Đột Phá!');
      return false;
    }
    if (character.cultivationExp < stage.nextStageGain) {
      showBanner('Tu Vi chưa đủ (${character.cultivationExp}/${stage.nextStageGain})!');
      return false;
    }
    final cost = getBreakthroughStoneCost(stage.rank);
    if (character.primevalStones < cost) {
      showBanner('Cần $cost Nguyên Thạch để phá giải vách ngăn Không Khiếu!');
      return false;
    }

    HapticFeedback.heavyImpact();
    character.primevalStones -= cost;
    character.cultivationExp -= stage.nextStageGain;
    character.realmLevel += 1;
    recomputeMaxStats(restoreFull: true);
    if (_player != null) {
      world.add(
        PixelBurstComponent(
          position: _player!.position,
          color: getRealmStageInfo(character.realmLevel).essenceColor,
          maxRadius: 96,
          duration: 0.65,
        ),
      );
    }
    repository.saveCurrentProfile();
    showBanner(
      'ĐỘT PHÁ THÀNH CÔNG: ${getRealmStageInfo(character.realmLevel).title}!',
    );
    hud.triggerNotify();
    return true;
  }

  void _checkAutoAdvance() {
    while (character.realmLevel < realmStages.length) {
      final st = getRealmStageInfo(character.realmLevel);
      if (st.isPeak) break;
      if (character.cultivationExp >= st.nextStageGain) {
        character.cultivationExp -= st.nextStageGain;
        character.realmLevel += 1;
        recomputeMaxStats(restoreFull: true);
        showBanner('Tấn cấp: ${getRealmStageInfo(character.realmLevel).title}!');
      } else {
        break;
      }
    }
  }

  void _completeQuest(String questId) {
    if (character.completedQuests.contains(questId)) return;
    final matches = gameQuests.where((e) => e.id == questId).toList();
    if (matches.isEmpty) return;
    final q = matches.first;
    character.completedQuests = [...character.completedQuests, questId];
    character.cultivationExp += q.rewardExp;
    character.primevalStones += q.rewardStones;
    if (q.rewardGuId != null && !character.unlockedGuIds.contains(q.rewardGuId)) {
      character.unlockedGuIds = [...character.unlockedGuIds, q.rewardGuId!];
      final emptyIdx = character.equippedGuIds.indexWhere((e) => e.isEmpty);
      if (emptyIdx >= 0) {
        character.equippedGuIds[emptyIdx] = q.rewardGuId!;
      }
    }
    _checkAutoAdvance();
    showBanner('Hoàn thành nhiệm vụ: ${q.title} (+${q.rewardStones} Nguyên Thạch)');
  }

  void _executeBossSkill(MonsterComponent boss, double angle) {
    if (_player == null) return;
    _triggerShake(0.18, 4.5);
    if (boss.archetype.skillStyle == 'boss_tidal_wave') {
      for (final off in [-0.22, 0.0, 0.22]) {
        world.add(
          ProjectileComponent(
            startPos: boss.position,
            angle: angle + off,
            speed: 265,
            maxRange: 300,
            damage: boss.archetype.damage,
            style: boss.archetype.skillStyle,
            color: boss.archetype.accentColor,
            fromPlayer: false,
            atlasLoader: atlasLoader,
            vfxSpriteKey: 'vfx/${boss.archetype.skillStyle}.png',
          ),
        );
      }
    } else {
      world.add(
        PixelBurstComponent(
          position: boss.position,
          color: boss.archetype.accentColor,
          maxRadius: boss.archetype.attackRange + 36,
          duration: 0.42,
        ),
      );
      if (_player!.position.distanceTo(boss.position) <= boss.archetype.attackRange + 36) {
        _damagePlayer(boss.archetype.damage);
      }
    }
  }

  void _damagePlayer(double rawDmg) {
    if (_player == null || _player!.invulnTimer > 0) return;
    HapticFeedback.lightImpact();
    double remaining = rawDmg;
    if (_player!.shieldHp > 0) {
      final absorbed = math.min(_player!.shieldHp, remaining);
      _player!.shieldHp -= absorbed;
      remaining -= absorbed;
      hud.shieldHp = _player!.shieldHp;
    }
    if (remaining > 0) {
      hud.hp = math.max(0, hud.hp - remaining);
      _player!.hurtFlashTimer = 0.28;
      world.add(
        FloatingDamageText(
          position: _player!.position + Vector2(0, -30),
          text: '-${remaining.round()}',
          color: const Color(0xFFFF4D4D),
        ),
      );
    }
    if (hud.hp <= 0) {
      showBanner('Trọng thương! Hồi sinh tại Cổ Nguyệt Sơn Trại...');
      _loadZone('ta_gia_trai', spawnX: 680, spawnY: 500);
    }
  }

  void _hitMonster(MonsterComponent m, double damage, {double healOnHit = 0}) {
    if (m.isDead) return;
    m.hp = (m.hp - damage).clamp(0, m.archetype.maxHp);
    m.hitFlashTimer = 0.14;
    if (healOnHit > 0) {
      hud.hp = (hud.hp + healOnHit).clamp(0, hud.maxHp);
    }
    world.add(
      FloatingDamageText(
        position: m.position + Vector2(0, -m.archetype.spriteSize * 0.45),
        text: '-${damage.round()}',
        color: m.archetype.isBoss ? const Color(0xFFFFD86B) : Colors.white,
      ),
    );
    world.add(
      PixelBurstComponent(
        position: m.position,
        color: m.archetype.accentColor,
        maxRadius: 24,
        duration: 0.22,
      ),
    );

    socketService.sendEnemyHit(
      enemyKey: m.enemyKey,
      typeId: m.archetype.id,
      enemyName: m.archetype.name,
      damage: damage,
      maxHp: m.archetype.maxHp,
      x: m.position.x,
      y: m.position.y,
      isBoss: m.archetype.isBoss,
    );

    if (m.hp <= 0) {
      _handleMonsterDefeated(m, fromNetwork: false);
    }
  }

  void _handleMonsterDefeated(MonsterComponent m, {required bool fromNetwork}) {
    if (m.isDead) return;
    m.isDead = true;
    m.respawnTimer = m.archetype.isBoss ? 24 : 9;
    world.add(
      PixelBurstComponent(
        position: m.position,
        color: const Color(0xFFFFD86B),
        maxRadius: m.archetype.isBoss ? 86 : 42,
        duration: 0.5,
      ),
    );

    if (!fromNetwork || m.archetype.isBoss) {
      character.cultivationExp += m.archetype.expReward;
      character.primevalStones += m.archetype.stoneReward;
      character.monstersSlain += 1;
      if (m.archetype.isBoss) {
        character.bossesSlain += 1;
      }
      _killCounts[m.archetype.id] = (_killCounts[m.archetype.id] ?? 0) + 1;
      for (final q in gameQuests) {
        if (q.goalType == 'kill_type' &&
            q.goalTargetId == m.archetype.id &&
            (_killCounts[m.archetype.id] ?? 0) >= q.goalCount) {
          _completeQuest(q.id);
        }
      }
      _checkAutoAdvance();
      repository.saveCurrentProfile();
    }
  }

  double _autoAimAngle() {
    if (_player == null) return _facingAngle;
    MonsterComponent? nearest;
    double bestDist = 360;
    for (final m in _monsters) {
      if (m.isDead) continue;
      final d = m.position.distanceTo(_player!.position);
      if (d < bestDist) {
        bestDist = d;
        nearest = m;
      }
    }
    if (nearest != null) {
      return math.atan2(
        nearest.position.y - _player!.position.y,
        nearest.position.x - _player!.position.x,
      );
    }
    final match = hud.activePvpMatch;
    if (match != null) {
      final opp = _remoteComponents[match.opponentKey];
      if (opp != null) {
        return math.atan2(
          opp.position.y - _player!.position.y,
          opp.position.x - _player!.position.x,
        );
      }
    }
    return _facingAngle;
  }

  void showBanner(String msg) {
    hud.bannerMessage = msg;
    hud.bannerTimer = 3.2;
    hud.triggerNotify();
  }

  void _triggerShake(double duration, double intensity) {
    _shakeTimer = duration;
    _shakeIntensity = intensity;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final cappedDt = dt.clamp(0.0, 0.05);
    final player = _player;
    if (player == null) return;

    // Cooldowns & natural Chân Nguyên regeneration
    final apt = aptitudesCatalog[character.aptitudeId] ?? aptitudesCatalog['Binh']!;
    hud.mp = (hud.mp + 4.8 * apt.mpRegenMult * cappedDt).clamp(0, hud.maxMp);
    if (currentZone.isSafeZone) {
      hud.hp = (hud.hp + 12 * cappedDt).clamp(0, hud.maxHp);
    }
    if (_basicAttackCd > 0) _basicAttackCd = math.max(0, _basicAttackCd - cappedDt);
    if (hud.dashCd > 0) hud.dashCd = math.max(0, hud.dashCd - cappedDt);
    if (hud.killerMoveCd > 0) hud.killerMoveCd = math.max(0, hud.killerMoveCd - cappedDt);
    for (int i = 0; i < 4; i++) {
      if (hud.skillCds[i] > 0) {
        hud.skillCds[i] = math.max(0, hud.skillCds[i] - cappedDt);
      }
    }

    if (hud.bannerTimer > 0) {
      hud.bannerTimer -= cappedDt;
      if (hud.bannerTimer <= 0) {
        hud.bannerMessage = '';
        hud.triggerNotify();
      }
    }

    // Player Movement / Dash
    bool moving = false;
    if (_dashTimer > 0) {
      _dashTimer -= cappedDt;
      player.position.add(_dashDir * 440 * cappedDt);
      moving = true;
      player.setAnimState('dash', facingAngle: _facingAngle);
    } else if (_moveInput.length > 0.1) {
      const moveSpeed = 185.0;
      player.position.add(_moveInput * moveSpeed * cappedDt);
      moving = true;
      player.setAnimState(
        player.hurtFlashTimer > 0 ? 'hurt' : 'run',
        facingAngle: _facingAngle,
      );
    } else {
      player.setAnimState(
        player.hurtFlashTimer > 0 ? 'hurt' : 'idle',
        facingAngle: _facingAngle,
      );
    }

    // Clamp to map bounds
    player.position.x = player.position.x.clamp(56, currentZone.width - 56);
    player.position.y = player.position.y.clamp(56, currentZone.height - 56);
    player.position.setValues(
      player.position.x.roundToDouble(),
      player.position.y.roundToDouble(),
    );
    character.posX = player.position.x;
    character.posY = player.position.y;

    // Camera Shake
    if (_shakeTimer > 0) {
      _shakeTimer -= cappedDt;
      final rng = math.Random();
      camera.viewfinder.position = player.position +
          Vector2(
            (rng.nextDouble() - 0.5) * 2 * _shakeIntensity,
            (rng.nextDouble() - 0.5) * 2 * _shakeIntensity,
          );
    }

    // Update Monsters & Boss HUD
    MonsterArchetype? shownBoss;
    double shownBossHp = 0;
    for (final m in _monsters) {
      m.updateAi(cappedDt, player.position, hud.hp > 0);
      if (!m.isDead &&
          m.archetype.isBoss &&
          m.position.distanceTo(player.position) < 420) {
        shownBoss = m.archetype;
        shownBossHp = m.hp;
      }
    }
    hud.activeBoss = shownBoss;
    hud.activeBossHp = shownBossHp;

    // Projectile collisions
    for (final comp in [...world.children]) {
      if (comp is! ProjectileComponent) continue;
      if (comp.fromPlayer) {
        for (final m in _monsters) {
          if (m.isDead || comp.hitKeys.contains(m.enemyKey)) continue;
          if (comp.position.distanceTo(m.position) <= m.archetype.radius + 18) {
            comp.hitKeys.add(m.enemyKey);
            comp.pierceLeft -= 1;
            _hitMonster(m, comp.damage, healOnHit: comp.healOnHit);
            if (comp.pierceLeft <= 0) break;
          }
        }
        final match = hud.activePvpMatch;
        if (match != null && !comp.hitKeys.contains(match.opponentKey)) {
          final opp = _remoteComponents[match.opponentKey];
          if (opp != null && comp.position.distanceTo(opp.position) <= 28) {
            comp.hitKeys.add(match.opponentKey);
            comp.pierceLeft -= 1;
            socketService.sendPvpHit(match.matchId, comp.damage);
          }
        }
      } else if (comp.damage > 0) {
        if (comp.position.distanceTo(player.position) <= 24) {
          comp.pierceLeft = 0;
          _damagePlayer(comp.damage);
        }
      }
    }

    // Proximity contextual Touch Prompt
    InteractPrompt? nextPrompt;
    for (final portal in currentZone.portals) {
      if (player.position.distanceTo(Vector2(portal.x, portal.y)) < 68) {
        nextPrompt = InteractPrompt(
          kind: 'portal',
          label: portal.label,
          portal: portal,
        );
        break;
      }
    }
    if (nextPrompt == null) {
      for (final wg in currentZone.wildGuSpots) {
        if (!character.unlockedGuIds.contains(wg.guId) &&
            player.position.distanceTo(Vector2(wg.x, wg.y)) < 62) {
          nextPrompt = InteractPrompt(
            kind: 'wild_gu',
            label: wg.label,
            wildGu: wg,
          );
          break;
        }
      }
    }
    if (nextPrompt == null) {
      for (final npc in currentZone.npcs) {
        if (player.position.distanceTo(Vector2(npc.x, npc.y)) < 64) {
          nextPrompt = InteractPrompt(
            kind: 'npc',
            label: 'Nói chuyện · ${npc.name}',
            npc: npc,
          );
          break;
        }
      }
    }
    if (nextPrompt == null &&
        currentZone.hasHerbGarden &&
        currentZone.herbPlots.any(
          (hp) => player.position.distanceTo(Vector2(hp.x, hp.y)) < 68,
        )) {
      nextPrompt = const InteractPrompt(
        kind: 'garden',
        label: 'Chăm sóc Dược Viên',
      );
    }
    if (nextPrompt == null &&
        currentZone.id == 'hang_ngam_khai_khieu' &&
        !character.apertureAwakened &&
        player.position.distanceTo(Vector2(640, 240)) < 120) {
      nextPrompt = const InteractPrompt(
        kind: 'awaken',
        label: 'Khai Khiếu Hy Vọng Cổ',
      );
    }
    hud.interactPrompt = nextPrompt;

    // Network presence broadcast (~8 Hz)
    _presenceTimer += cappedDt;
    if (_presenceTimer >= 0.12) {
      _presenceTimer = 0;
      socketService.sendPresence(
        name: character.name,
        scene: currentZone.id,
        x: player.position.x,
        y: player.position.y,
        facing: _facingAngle,
        moving: moving,
        animState: moving ? 'run' : 'idle',
        hp: hud.hp,
        maxHp: hud.maxHp,
        realmLevel: character.realmLevel,
        pathName: character.pathName,
        pathColorHex: character.pathColorHex,
      );
    }

    // Periodic HUD refresh (~12 Hz)
    _hudSyncTimer += cappedDt;
    if (_hudSyncTimer >= 0.08) {
      _hudSyncTimer = 0;
      hud.triggerNotify();
    }

    // Autosave every 10s
    _autosaveTimer += cappedDt;
    if (_autosaveTimer >= 10) {
      _autosaveTimer = 0;
      repository.saveCurrentProfile();
    }
  }

  Color _parseHexColor(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      final v = int.tryParse(clean, radix: 16);
      if (v != null) return Color(0xFF000000 | v);
    }
    return const Color(0xFF5EF2D6);
  }
}
