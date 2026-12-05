import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../pixel_atlas_loader.dart';

class PlayerComponent extends PositionComponent {
  PlayerComponent({
    required this.atlasLoader,
  }) : super(anchor: Anchor.center, priority: 20);

  final PixelAtlasLoader atlasLoader;
  SpriteAnimationComponent? _spriteComp;

  late final LoadedSpriteSheet _idleSheet;
  late final LoadedSpriteSheet _runSheet;
  late final LoadedSpriteSheet _dashSheet;
  late final LoadedSpriteSheet _hurtSheet;

  String _currentState = 'idle';
  bool _loaded = false;
  bool facingLeft = false;
  double invulnTimer = 0;
  double shieldHp = 0;
  double hurtFlashTimer = 0;
  double wineBuffTimer = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _idleSheet = await atlasLoader.loadSheet('characters/co-su-idle');
    _runSheet = await atlasLoader.loadSheet('characters/co-su-run');
    _dashSheet = await atlasLoader.loadSheet('characters/co-su-dash');
    _hurtSheet = await atlasLoader.loadSheet('characters/co-su-hurt');

    _spriteComp = SpriteAnimationComponent(
      animation: _idleSheet.animation,
      size: Vector2(64, 68),
      anchor: Anchor.center,
      paint: Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
    );
    add(_spriteComp!);
    _loaded = true;
  }

  void setAnimState(String nextState, {required double facingAngle}) {
    if (!_loaded || _spriteComp == null) return;
    facingLeft = facingAngle.abs() > 1.57;
    _spriteComp!.scale.x = facingLeft ? -1 : 1;

    if (nextState == _currentState) return;
    _currentState = nextState;
    switch (nextState) {
      case 'run':
        _spriteComp!.animation = _runSheet.animation;
      case 'dash':
        _spriteComp!.animation = _dashSheet.animation;
      case 'hurt':
        _spriteComp!.animation = _hurtSheet.animation;
      default:
        _spriteComp!.animation = _idleSheet.animation;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (invulnTimer > 0) invulnTimer = (invulnTimer - dt).clamp(0, 10);
    if (hurtFlashTimer > 0) hurtFlashTimer = (hurtFlashTimer - dt).clamp(0, 5);
    if (wineBuffTimer > 0) wineBuffTimer = (wineBuffTimer - dt).clamp(0, 20);
  }

  @override
  void render(Canvas canvas) {
    final p = Paint()..isAntiAlias = false;

    // Subtle pixel aura for active Bronze/Jade Shield
    if (shieldHp > 0) {
      p.color = const Color(0x44D49548);
      canvas.drawRect(const Rect.fromLTWH(-24, -30, 48, 60), p);
      p.color = const Color(0xFFD49548);
      p.style = PaintingStyle.stroke;
      p.strokeWidth = 2;
      canvas.drawRect(const Rect.fromLTWH(-24, -30, 48, 60), p);
      p.style = PaintingStyle.fill;
    }

    // Wine buff ember sparks
    if (wineBuffTimer > 0) {
      p.color = const Color(0xFFF2C14E);
      canvas.drawRect(const Rect.fromLTWH(-20, -24, 4, 4), p);
      canvas.drawRect(const Rect.fromLTWH(16, -18, 4, 4), p);
    }

    super.render(canvas);
  }
}
