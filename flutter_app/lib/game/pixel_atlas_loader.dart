import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/services.dart' show rootBundle;

class LoadedSpriteSheet {
  LoadedSpriteSheet({
    required this.image,
    required this.animation,
    required this.frameSize,
    this.anchorX = 32,
    this.anchorY = 32,
  });

  final ui.Image image;
  final SpriteAnimation animation;
  final Vector2 frameSize;
  final double anchorX;
  final double anchorY;
}

class BakedSheetMeta {
  const BakedSheetMeta({
    required this.width,
    required this.height,
    required this.frames,
    required this.frameWidth,
    required this.frameHeight,
    required this.fps,
    required this.anchorX,
    required this.anchorY,
  });

  final int width;
  final int height;
  final int frames;
  final int frameWidth;
  final int frameHeight;
  final double fps;
  final double anchorX;
  final double anchorY;

  factory BakedSheetMeta.fromJson(Map<String, dynamic> json) => BakedSheetMeta(
        width: (json['width'] as num?)?.toInt() ?? 64,
        height: (json['height'] as num?)?.toInt() ?? 64,
        frames: (json['frames'] as num?)?.toInt() ?? 1,
        frameWidth: (json['frameWidth'] as num?)?.toInt() ?? 64,
        frameHeight: (json['frameHeight'] as num?)?.toInt() ?? 64,
        fps: (json['fps'] as num?)?.toDouble() ?? 8.0,
        anchorX: (json['anchorX'] as num?)?.toDouble() ?? 32,
        anchorY: (json['anchorY'] as num?)?.toDouble() ?? 59,
      );
}

class PixelAtlasLoader {
  final Map<String, LoadedSpriteSheet> _cache = {};
  final Map<String, ui.Image> _imageCache = {};
  Map<String, dynamic>? _bakedManifest;

  Future<Map<String, dynamic>> loadBakedManifest() async {
    if (_bakedManifest != null) return _bakedManifest!;
    final raw = await rootBundle.loadString('assets/baked/manifest.json');
    _bakedManifest = jsonDecode(raw) as Map<String, dynamic>;
    return _bakedManifest!;
  }

  Future<ui.Image> loadRawAssetImage(String fullAssetPath) async {
    final existing = _imageCache[fullAssetPath];
    if (existing != null) return existing;
    final data = await rootBundle.load(fullAssetPath);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frameInfo = await codec.getNextFrame();
    _imageCache[fullAssetPath] = frameInfo.image;
    return frameInfo.image;
  }

  Future<ui.Image> loadBakedImage(String relPath) {
    return loadRawAssetImage('assets/baked/$relPath');
  }

  Future<LoadedSpriteSheet> loadBakedStrip(
    String relPath, {
    bool loop = true,
  }) async {
    final cacheKey = 'baked:$relPath:$loop';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final manifest = await loadBakedManifest();
    final sheetsMap = (manifest['sheets'] as Map<String, dynamic>?) ?? {};
    final rawMeta = sheetsMap[relPath];
    final image = await loadBakedImage(relPath);

    final meta = rawMeta is Map
        ? BakedSheetMeta.fromJson(Map<String, dynamic>.from(rawMeta))
        : BakedSheetMeta(
            width: image.width,
            height: image.height,
            frames: 1,
            frameWidth: image.width,
            frameHeight: image.height,
            fps: 8,
            anchorX: image.width / 2,
            anchorY: image.height / 2,
          );

    final count = meta.frames.clamp(1, 64);
    final fw = meta.frameWidth.toDouble();
    final fh = meta.frameHeight.toDouble();
    final stepTime = (1.0 / (meta.fps <= 0 ? 8.0 : meta.fps)).clamp(0.05, 0.35);

    final sprites = <Sprite>[];
    for (int i = 0; i < count; i++) {
      sprites.add(
        Sprite(
          image,
          srcPosition: Vector2(i * fw, 0),
          srcSize: Vector2(fw, fh),
        ),
      );
    }

    final anim = SpriteAnimation.spriteList(
      sprites,
      stepTime: stepTime,
      loop: loop,
    );

    final loaded = LoadedSpriteSheet(
      image: image,
      animation: anim,
      frameSize: Vector2(fw, fh),
      anchorX: meta.anchorX,
      anchorY: meta.anchorY,
    );
    _cache[cacheKey] = loaded;
    return loaded;
  }

  Future<LoadedSpriteSheet> loadSheet(
    String relativeKey, {
    bool loop = true,
  }) async {
    final cacheKey = '$relativeKey:$loop';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final image = await loadRawAssetImage('assets/sprites/$relativeKey.png');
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
    await loadBakedManifest();
    const bakedKeys = [
      'characters/player_idle.png',
      'characters/player_run.png',
      'characters/player_attack.png',
      'characters/player_dash.png',
      'characters/player_hurt.png',
      'garden/plot_empty.png',
      'garden/plot_seedling.png',
      'garden/plot_sapling.png',
      'garden/plot_ready.png',
      'vfx/crescent_moon.png',
      'vfx/boar_cleave.png',
      'vfx/blood_fang.png',
      'vfx/poison_dart.png',
      'vfx/bone_spear.png',
      'vfx/fire_burst.png',
      'vfx/lightning_arc.png',
      'vfx/wind_wheel.png',
      'vfx/combo_moon_wind.png',
      'vfx/combo_blood_moon.png',
      'vfx/combo_tri_gu.png',
      'vfx/boss_tidal_wave.png',
      'vfx/boss_claw_wave.png',
      'vfx/boss_scale_lance.png',
    ];
    await Future.wait(
      bakedKeys.map(
        (k) => loadBakedStrip(k).catchError((_) async {
          return LoadedSpriteSheet(
            image: await _fallbackImage(),
            animation: SpriteAnimation.spriteList([], stepTime: 0.1),
            frameSize: Vector2(32, 32),
          );
        }),
      ),
    );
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
