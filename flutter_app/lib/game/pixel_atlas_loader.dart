import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/services.dart' show rootBundle;

class LoadedSpriteSheet {
  LoadedSpriteSheet({
    required this.image,
    required this.animation,
    required this.frameSize,
  });

  final ui.Image image;
  final SpriteAnimation animation;
  final Vector2 frameSize;
}

class PixelAtlasLoader {
  final Map<String, LoadedSpriteSheet> _cache = {};

  Future<LoadedSpriteSheet> loadSheet(
    String relativeKey, {
    bool loop = true,
  }) async {
    final cacheKey = '$relativeKey:$loop';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final imgData = await rootBundle.load('assets/sprites/$relativeKey.png');
    final codec = await ui.instantiateImageCodec(imgData.buffer.asUint8List());
    final frameInfo = await codec.getNextFrame();
    final image = frameInfo.image;

    final jsonStr = await rootBundle.loadString('assets/sprites/$relativeKey.json');
    final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
    final rawFrames = (decoded['frames'] as List<dynamic>?) ?? [];

    final sprites = <Sprite>[];
    double stepTime = 0.1;
    Vector2 frameSize = Vector2(image.width.toDouble(), image.height.toDouble());

    for (final entry in rawFrames) {
      final fMap = Map<String, dynamic>.from(entry as Map);
      final rectMap = Map<String, dynamic>.from(fMap['frame'] as Map);
      final x = (rectMap['x'] as num).toDouble();
      final y = (rectMap['y'] as num).toDouble();
      final w = (rectMap['w'] as num).toDouble();
      final h = (rectMap['h'] as num).toDouble();
      frameSize = Vector2(w, h);
      final durMs = (fMap['duration'] as num?)?.toDouble() ?? 100;
      stepTime = (durMs / 1000.0).clamp(0.05, 0.4);
      sprites.add(
        Sprite(
          image,
          srcPosition: Vector2(x, y),
          srcSize: Vector2(w, h),
        ),
      );
    }

    if (sprites.isEmpty) {
      sprites.add(Sprite(image));
    }

    final anim = SpriteAnimation.spriteList(
      sprites,
      stepTime: stepTime,
      loop: loop,
    );

    final loaded = LoadedSpriteSheet(
      image: image,
      animation: anim,
      frameSize: frameSize,
    );
    _cache[cacheKey] = loaded;
    return loaded;
  }

  Future<void> preloadCoreAssets() async {
    const keys = [
      'characters/co-su-idle',
      'characters/co-su-run',
      'characters/co-su-dash',
      'characters/co-su-hurt',
      'characters/co-su-death',
      'vfx/nguyet-quang',
      'vfx/huyet-nha',
      'vfx/thanh-doc',
      'vfx/hoa-than',
      'vfx/hit-spark',
      'vfx/anh-bo',
    ];
    await Future.wait(keys.map((k) => loadSheet(k).catchError((_) async {
          return LoadedSpriteSheet(
            image: await _fallbackImage(),
            animation: SpriteAnimation.spriteList([], stepTime: 0.1),
            frameSize: Vector2(32, 32),
          );
        })));
  }

  Future<ui.Image> _fallbackImage() async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      const ui.Rect.fromLTWH(0, 0, 16, 16),
      ui.Paint()..color = const ui.Color(0xFF5EF2D6),
    );
    final pic = recorder.endRecording();
    return pic.toImage(16, 16);
  }
}
