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
  late final LoadedSpriteSheet _attackSheet;
  late final LoadedSpriteSheet _dashSheet;
  late final LoadedSpriteSheet _hurtSheet;

  String _currentState = 'idle';
  bool _loaded = false;
  bool facingLeft = false;
  double invulnTimer = 0;
  double shieldHp = 0;
  double hurtFlashTimer = 0;
  double attackAnimTimer = 0;
  double wineBuffTimer = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _idleSheet = await atlasLoader.loadBakedStrip('characters/player_idle.png');
    _runSheet = await atlasLoader.loadBakedStrip('characters/player_run.png');
    _attackSheet = await atlasLoader.loadBakedStrip('characters/player_attack.png');
    _dashSheet = await atlasLoader.loadBakedStrip('characters/player_dash.png');
    _hurtSheet = await atlasLoader.loadBakedStrip('characters/player_hurt.png');

    _spriteComp = SpriteAnimationComponent(
      animation: _idleSheet.animation,
      size: _idleSheet.frameSize,
      anchor: const Anchor(0.5, 59 / 64),
      paint: Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
    );
    add(_spriteComp!);
    _loaded = true;
  }

  void playAttackAnim() {
    attackAnimTimer = 0.28;
  }

  void setAnimState(String nextState, {required double facingAngle}) {
    if (!_loaded || _spriteComp == null) return;
    facingLeft = facingAngle.abs() > 1.57;
    _spriteComp!.scale.x = facingLeft ? -1 : 1;

    final resolvedState = attackAnimTimer > 0 && nextState != 'dash'
        ? 'attack'
        : nextState;
    if (resolvedState == _currentState) return;
    _currentState = resolvedState;
    switch (resolvedState) {
      case 'attack':
        _spriteComp!.animation = _attackSheet.animation;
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
    if (attackAnimTimer > 0) attackAnimTimer = (attackAnimTimer - dt).clamp(0, 2);
    if (wineBuffTimer > 0) wineBuffTimer = (wineBuffTimer - dt).clamp(0, 20);
  }

  @override
  void render(Canvas canvas) {
    final p = Paint()..isAntiAlias = false;

    if (shieldHp > 0) {
      p.color = const Color(0x44D49548);
      canvas.drawRect(const Rect.fromLTWH(-20, -48, 40, 48), p);
      p.color = const Color(0xFFD49548);
      p.style = PaintingStyle.stroke;
      p.strokeWidth = 2;
      canvas.drawRect(const Rect.fromLTWH(-20, -48, 40, 48), p);
      p.style = PaintingStyle.fill;
    }

    if (wineBuffTimer > 0) {
      p.color = const Color(0xFFF2C14E);
      canvas.drawRect(const Rect.fromLTWH(-18, -42, 3, 3), p);
      canvas.drawRect(const Rect.fromLTWH(15, -36, 3, 3), p);
    }

    super.render(canvas);
  }
}
