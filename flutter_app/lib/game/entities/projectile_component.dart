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
  bool _hasBakedSprite = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (atlasLoader != null) {
      final candidateKey = vfxSpriteKey ?? 'vfx/$style.png';
      final normalized = candidateKey.endsWith('.png')
          ? candidateKey
          : 'vfx/$style.png';
      try {
        final sheet = await atlasLoader!.loadBakedStrip(normalized);
        _spriteComp = SpriteAnimationComponent(
          animation: sheet.animation,
          size: sheet.frameSize,
          anchor: Anchor.center,
          angle: moveAngle,
          paint: Paint()
            ..filterQuality = FilterQuality.none
            ..isAntiAlias = false,
        );
        add(_spriteComp!);
        _hasBakedSprite = true;
      } catch (_) {
        // Fallback crisp pixel rect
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
    if (!_hasBakedSprite) {
      final p = Paint()..isAntiAlias = false;
      canvas.save();
      canvas.rotate(moveAngle);
      p.color = color;
      canvas.drawRect(const Rect.fromLTWH(-12, -5, 24, 10), p);
      p.color = Colors.white;
      canvas.drawRect(const Rect.fromLTWH(2, -3, 10, 6), p);
      canvas.restore();
    }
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

    p.style = PaintingStyle.stroke;
    p.strokeWidth = 3;
    canvas.drawRect(Rect.fromLTWH(-r, -r, r * 2, r * 2), p);
    p.style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      final a = i * (math.pi / 4);
      final sx = (math.cos(a) * r).roundToDouble();
      final sy = (math.sin(a) * r).roundToDouble();
      canvas.drawRect(Rect.fromLTWH(sx - 2, sy - 2, 4, 4), p);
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
          fontSize: 12.5,
          fontWeight: FontWeight.w900,
          shadows: const [Shadow(color: Colors.black, offset: Offset(1, 1))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }
}
