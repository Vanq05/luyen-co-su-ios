import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../domain/models/world_map.dart';
import '../pixel_atlas_loader.dart';

class MonsterComponent extends PositionComponent {
  MonsterComponent({
    required this.enemyKey,
    required this.archetype,
    required this.atlasLoader,
    required Vector2 spawnPosition,
    required this.onAttackPlayer,
    required this.onBossTelegraphSkill,
  })  : spawnOrigin = spawnPosition.clone(),
        hp = archetype.maxHp,
        super(position: spawnPosition, anchor: Anchor.center, priority: 15);

  final String enemyKey;
  final MonsterArchetype archetype;
  final PixelAtlasLoader atlasLoader;
  final Vector2 spawnOrigin;
  final void Function(double damage) onAttackPlayer;
  final void Function(MonsterComponent boss, double angle) onBossTelegraphSkill;

  double hp;
  bool isDead = false;
  double respawnTimer = 0;
  double attackCooldown = 0;
  double telegraphTimer = 0;
  double attackFlashTimer = 0;
  double pendingSkillAngle = 0;
  double hitFlashTimer = 0;

  SpriteAnimationComponent? _spriteComp;
  LoadedSpriteSheet? _idleSheet;
  LoadedSpriteSheet? _moveSheet;
  LoadedSpriteSheet? _attackSheet;
  LoadedSpriteSheet? _telegraphSheet;
  String _animState = 'idle';
  double _frameHeight = 64;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _idleSheet = await _tryLoad('monsters/${archetype.id}_idle.png') ??
        await atlasLoader.loadBakedStrip('monsters/mong_canh_ma_anh_idle.png');
    _moveSheet = await _tryLoad('monsters/${archetype.id}_move.png') ?? _idleSheet;
    _attackSheet = await _tryLoad('monsters/${archetype.id}_attack.png') ?? _idleSheet;
    _telegraphSheet = await _tryLoad('monsters/${archetype.id}_telegraph.png') ?? _attackSheet;

    final sheet = _idleSheet!;
    _frameHeight = sheet.frameSize.y;
    final anchor = Anchor(
      (sheet.anchorX / sheet.frameSize.x).clamp(0.1, 0.9),
      (sheet.anchorY / sheet.frameSize.y).clamp(0.1, 0.95),
    );
    _spriteComp = SpriteAnimationComponent(
      animation: sheet.animation,
      size: sheet.frameSize,
      anchor: anchor,
      paint: Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
    );
    add(_spriteComp!);
  }

  Future<LoadedSpriteSheet?> _tryLoad(String relPath) async {
    try {
      return await atlasLoader.loadBakedStrip(relPath);
    } catch (_) {
      return null;
    }
  }

  void _setAnim(String next) {
    if (_spriteComp == null || _animState == next) return;
    _animState = next;
    switch (next) {
      case 'telegraph':
        if (_telegraphSheet != null) _spriteComp!.animation = _telegraphSheet!.animation;
      case 'attack':
        if (_attackSheet != null) _spriteComp!.animation = _attackSheet!.animation;
      case 'move':
        if (_moveSheet != null) _spriteComp!.animation = _moveSheet!.animation;
      default:
        if (_idleSheet != null) _spriteComp!.animation = _idleSheet!.animation;
    }
  }

  void updateAi(double dt, Vector2 playerPos, bool playerAlive) {
    if (isDead) {
      respawnTimer -= dt;
      if (respawnTimer <= 0) {
        isDead = false;
        hp = archetype.maxHp;
        position.setFrom(spawnOrigin);
        _spriteComp?.opacity = 1.0;
      }
      return;
    }

    if (hitFlashTimer > 0) hitFlashTimer = (hitFlashTimer - dt).clamp(0, 1);
    if (attackCooldown > 0) attackCooldown = (attackCooldown - dt).clamp(0, 10);
    if (attackFlashTimer > 0) attackFlashTimer = (attackFlashTimer - dt).clamp(0, 2);

    if (archetype.speed <= 0 && archetype.damage <= 0) {
      _setAnim('idle');
      return;
    }

    if (telegraphTimer > 0) {
      _setAnim('telegraph');
      telegraphTimer -= dt;
      if (telegraphTimer <= 0) {
        attackFlashTimer = 0.42;
        _setAnim('attack');
        onBossTelegraphSkill(this, pendingSkillAngle);
        attackCooldown = archetype.isBoss ? 2.4 : 1.5;
      }
      return;
    }

    if (!playerAlive) {
      _setAnim('idle');
      return;
    }

    final toPlayer = playerPos - position;
    final dist = toPlayer.length;
    final aggroRange = archetype.isBoss ? 340.0 : 230.0;

    if (dist < aggroRange) {
      if (_spriteComp != null && archetype.id != 'van_thu_ban_long') {
        _spriteComp!.scale.x = toPlayer.x < 0 ? -1 : 1;
      }
      if (dist <= archetype.attackRange) {
        if (attackCooldown <= 0) {
          if (archetype.isBoss) {
            telegraphTimer = 0.72;
            pendingSkillAngle = math.atan2(toPlayer.y, toPlayer.x);
          } else {
            attackCooldown = 1.45;
            attackFlashTimer = 0.35;
            _setAnim('attack');
            onAttackPlayer(archetype.damage);
          }
        } else {
          _setAnim(attackFlashTimer > 0 ? 'attack' : 'idle');
        }
      } else {
        _setAnim('move');
        final step = toPlayer.normalized() * archetype.speed * dt;
        position.add(step);
        position.setValues(
          position.x.roundToDouble(),
          position.y.roundToDouble(),
        );
      }
    } else {
      final homeVec = spawnOrigin - position;
      if (homeVec.length > 24) {
        _setAnim('move');
        position.add(homeVec.normalized() * (archetype.speed * 0.6) * dt);
      } else {
        _setAnim('idle');
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;
    final p = Paint()..isAntiAlias = false;

    if (telegraphTimer > 0) {
      canvas.save();
      canvas.rotate(pendingSkillAngle);
      final pulse = ((telegraphTimer * 10).floor() % 2) == 0;
      p.color = pulse ? const Color(0x66FF4444) : const Color(0x44FFA044);
      canvas.drawRect(
        Rect.fromLTWH(0, -24, archetype.attackRange + 50, 48),
        p,
      );
      p.color = const Color(0xFFFF5555);
      p.style = PaintingStyle.stroke;
      p.strokeWidth = 2;
      canvas.drawRect(
        Rect.fromLTWH(0, -24, archetype.attackRange + 50, 48),
        p,
      );
      canvas.restore();
      p.style = PaintingStyle.fill;
    }

    super.render(canvas);

    // For Vạn Thủ Bàn Long, nameplate is baked at bottom; keep crisp top HP bar above sprite
    final barW = archetype.isBoss ? 76.0 : 44.0;
    final barY = -_frameHeight * 0.85 - 10;
    p.color = const Color(0xDD0B0E11);
    canvas.drawRect(Rect.fromLTWH(-barW / 2 - 1, barY - 1, barW + 2, 7), p);
    final pct = (hp / archetype.maxHp).clamp(0.0, 1.0);
    p.color = archetype.isBoss
        ? const Color(0xFFD93838)
        : const Color(0xFFC04838);
    canvas.drawRect(Rect.fromLTWH(-barW / 2, barY, barW * pct, 5), p);

    final tp = TextPainter(
      text: TextSpan(
        text: archetype.name,
        style: TextStyle(
          color: archetype.isBoss ? const Color(0xFFF2C14E) : const Color(0xFFE7DFCF),
          fontSize: archetype.isBoss ? 10.5 : 9,
          fontWeight: FontWeight.w800,
          shadows: const [Shadow(color: Colors.black, offset: Offset(1, 1))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, barY - 14));
  }
}
