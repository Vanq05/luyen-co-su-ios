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
  double pendingSkillAngle = 0;
  double hitFlashTimer = 0;

  SpriteAnimationComponent? _spriteComp;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final sheet = await atlasLoader.loadSheet(archetype.spriteKey);
    final sz = archetype.spriteSize;
    _spriteComp = SpriteAnimationComponent(
      animation: sheet.animation,
      size: Vector2(sz, sz),
      anchor: Anchor.center,
      paint: Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
    );
    add(_spriteComp!);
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

    // Handle Boss telegraph wind-up before unleashed attack
    if (telegraphTimer > 0) {
      telegraphTimer -= dt;
      if (telegraphTimer <= 0) {
        onBossTelegraphSkill(this, pendingSkillAngle);
        attackCooldown = archetype.isBoss ? 2.4 : 1.5;
      }
      return;
    }

    if (!playerAlive) return;

    final toPlayer = playerPos - position;
    final dist = toPlayer.length;
    final aggroRange = archetype.isBoss ? 360.0 : 250.0;

    if (dist < aggroRange) {
      if (_spriteComp != null) {
        _spriteComp!.scale.x = toPlayer.x < 0 ? -1 : 1;
      }
      if (dist <= archetype.attackRange) {
        if (attackCooldown <= 0) {
          if (archetype.isBoss) {
            telegraphTimer = 0.68; // Clear crisp wind-up warning so player can dash away
            pendingSkillAngle = math.atan2(toPlayer.y, toPlayer.x);
          } else {
            attackCooldown = 1.45;
            onAttackPlayer(archetype.damage);
          }
        }
      } else {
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
        position.add(homeVec.normalized() * (archetype.speed * 0.6) * dt);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;
    final p = Paint()..isAntiAlias = false;

    // Boss telegraph wind-up indicator (crisp pixel beam / danger zone box)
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

    // Crisp Pixel HP Bar & Name above monster
    final barW = archetype.isBoss ? 72.0 : 44.0;
    final barY = -archetype.spriteSize / 2 - 12;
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
          fontSize: archetype.isBoss ? 11 : 9.5,
          fontWeight: FontWeight.w700,
          shadows: const [Shadow(color: Colors.black, offset: Offset(1, 1))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, barY - 14));
  }
}
