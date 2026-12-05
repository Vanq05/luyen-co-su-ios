import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../pixel_atlas_loader.dart';

class ProjectileComponent extends PositionComponent {
  ProjectileComponent({
    required Vector2 startPos,
    required double angle,
    required this.speed,
    required this.maxRange,
    required this.damage,
    required this.style,
    required this.color,
    required this.fromPlayer,
    this.pierceLeft = 1,
    this.healOnHit = 0,
    this.atlasLoader,
    this.vfxSpriteKey,
  })  : moveAngle = angle,
        super(position: startPos.clone(), anchor: Anchor.center, priority: 25);

  final double moveAngle;
  final double speed;
  final double maxRange;
  final double damage;
  final String style;
  final Color color;
  final bool fromPlayer;
  int pierceLeft;
  final double healOnHit;
  final PixelAtlasLoader? atlasLoader;
  final String? vfxSpriteKey;

  final Set<String> hitKeys = {};
  double traveled = 0;
  SpriteAnimationComponent? _spriteComp;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (atlasLoader != null && vfxSpriteKey != null) {
      try {
        final sheet = await atlasLoader!.loadSheet(vfxSpriteKey!);
        _spriteComp = SpriteAnimationComponent(
          animation: sheet.animation,
          size: Vector2(36, 36),
          anchor: Anchor.center,
          angle: moveAngle,
          paint: Paint()
            ..filterQuality = FilterQuality.none
            ..isAntiAlias = false,
        );
        add(_spriteComp!);
      } catch (_) {
        // Procedural crisp pixel fallback handles visuals seamlessly
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    final step = speed * dt;
    position.x += math.cos(moveAngle) * step;
    position.y += math.sin(moveAngle) * step;
    traveled += step;
    if (traveled >= maxRange || pierceLeft <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final p = Paint()..isAntiAlias = false;
    canvas.save();
    canvas.rotate(moveAngle);

    if (style == 'crescent_moon' || style == 'combo_moon_wind' || style == 'combo_blood_moon') {
      // Crisp multi-layer Pixel Crescent Blade + afterimages
      final isBlood = style == 'combo_blood_moon';
      final core = isBlood ? const Color(0xFFFFD0DA) : Colors.white;
      final rim = isBlood ? const Color(0xFFFF365B) : color;
      // Afterimage pixels
      p.color = rim.withValues(alpha: 0.45);
      canvas.drawRect(const Rect.fromLTWH(-18, -10, 8, 20), p);
      // Outer crescent pixel arc
      p.color = rim;
      canvas.drawRect(const Rect.fromLTWH(0, -14, 10, 28), p);
      canvas.drawRect(const Rect.fromLTWH(-6, -18, 8, 8), p);
      canvas.drawRect(const Rect.fromLTWH(-6, 10, 8, 8), p);
      // Inner sharp edge
      p.color = core;
      canvas.drawRect(const Rect.fromLTWH(4, -10, 6, 20), p);
      if (style == 'combo_moon_wind') {
        p.color = const Color(0xFF99FFE8);
        canvas.drawRect(const Rect.fromLTWH(-24, -4, 18, 4), p);
        canvas.drawRect(const Rect.fromLTWH(-20, 4, 16, 4), p);
      }
    } else if (style == 'boss_tidal_wave') {
      p.color = const Color(0xFF288BA8);
      canvas.drawRect(const Rect.fromLTWH(-16, -24, 32, 48), p);
      p.color = const Color(0xFF7AEBFF);
      canvas.drawRect(const Rect.fromLTWH(4, -20, 12, 40), p);
      p.color = Colors.white;
      canvas.drawRect(const Rect.fromLTWH(10, -14, 6, 28), p);
    } else if (style == 'blood_fang' || style == 'poison_dart' || style == 'bone_spear') {
      p.color = color;
      canvas.drawRect(const Rect.fromLTWH(-12, -4, 24, 8), p);
      p.color = Colors.white;
      canvas.drawRect(const Rect.fromLTWH(4, -2, 10, 4), p);
    } else {
      // Lightning / Combo tri-gu sword beam
      p.color = color;
      canvas.drawRect(const Rect.fromLTWH(-14, -8, 28, 16), p);
      p.color = Colors.white;
      canvas.drawRect(const Rect.fromLTWH(-6, -4, 18, 8), p);
    }
    canvas.restore();
    super.render(canvas);
  }
}

class PixelBurstComponent extends PositionComponent {
  PixelBurstComponent({
    required Vector2 position,
    required this.color,
    required this.maxRadius,
    this.duration = 0.36,
  }) : super(position: position.clone(), anchor: Anchor.center, priority: 30);

  final Color color;
  final double maxRadius;
  final double duration;
  double _elapsed = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / duration).clamp(0.0, 1.0);
    final r = (maxRadius * t).roundToDouble();
    final p = Paint()
      ..isAntiAlias = false
      ..color = color.withValues(alpha: (1 - t).clamp(0.15, 0.95));

    // Crisp pixelated square ring + cardinal spark blocks
    p.style = PaintingStyle.stroke;
    p.strokeWidth = 4;
    canvas.drawRect(Rect.fromLTWH(-r, -r, r * 2, r * 2), p);
    p.style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      final a = i * (math.pi / 4);
      final sx = (math.cos(a) * r).roundToDouble();
      final sy = (math.sin(a) * r).roundToDouble();
      canvas.drawRect(Rect.fromLTWH(sx - 3, sy - 3, 6, 6), p);
    }
  }
}

class FloatingDamageText extends PositionComponent {
  FloatingDamageText({
    required Vector2 position,
    required this.text,
    required this.color,
  }) : super(position: position.clone(), anchor: Anchor.center, priority: 40);

  final String text;
  final Color color;
  double _elapsed = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position.y -= 36 * dt;
    if (_elapsed >= 0.72) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final alpha = (1 - (_elapsed / 0.72)).clamp(0.0, 1.0);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withValues(alpha: alpha),
          fontSize: 13,
          fontWeight: FontWeight.w900,
          shadows: const [Shadow(color: Colors.black, offset: Offset(1, 1))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }
}
