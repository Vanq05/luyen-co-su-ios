import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../domain/models/online_models.dart';
import '../pixel_atlas_loader.dart';

class RemotePlayerComponent extends PositionComponent {
  RemotePlayerComponent({
    required this.data,
    required this.atlasLoader,
  }) : super(
          position: Vector2(data.x, data.y),
          anchor: Anchor.center,
          priority: 18,
        );

  final RemotePlayer data;
  final PixelAtlasLoader atlasLoader;

  late final LoadedSpriteSheet _idleSheet;
  late final LoadedSpriteSheet _runSheet;
  SpriteAnimationComponent? _spriteComp;
  bool _loaded = false;
  String _state = 'idle';

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _idleSheet = await atlasLoader.loadBakedStrip('characters/player_idle.png');
    _runSheet = await atlasLoader.loadBakedStrip('characters/player_run.png');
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

  void syncFromRemote(RemotePlayer next) {
    data.name = next.name;
    data.x = next.x;
    data.y = next.y;
    data.facing = next.facing;
    data.moving = next.moving;
    data.animState = next.animState;
    data.hp = next.hp;
    data.maxHp = next.maxHp;
    data.realmLevel = next.realmLevel;
    data.pathName = next.pathName;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final target = Vector2(data.x, data.y);
    final diff = target - position;
    if (diff.length > 2) {
      position.add(diff * (dt * 10).clamp(0, 1));
    }
    if (_loaded && _spriteComp != null) {
      _spriteComp!.scale.x = data.facing.abs() > 1.57 ? -1 : 1;
      final nextState = data.moving ? 'run' : 'idle';
      if (nextState != _state) {
        _state = nextState;
        _spriteComp!.animation =
            nextState == 'run' ? _runSheet.animation : _idleSheet.animation;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final p = Paint()..isAntiAlias = false;

    p.color = const Color(0xDD0B0E11);
    canvas.drawRect(const Rect.fromLTWH(-22, -64, 44, 6), p);
    final pct = (data.hp / data.maxHp).clamp(0.0, 1.0);
    p.color = const Color(0xFF4CD6B8);
    canvas.drawRect(Rect.fromLTWH(-21, -63, 42 * pct, 4), p);

    final tp = TextPainter(
      text: TextSpan(
        text: '${data.name} · C${data.realmLevel}',
        style: const TextStyle(
          color: Color(0xFF8CFFF0),
          fontSize: 10,
          fontWeight: FontWeight.w700,
          shadows: [Shadow(color: Colors.black, offset: Offset(1, 1))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -77));
  }
}
