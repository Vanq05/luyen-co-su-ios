import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../domain/models/player_profile.dart';
import '../domain/models/world_map.dart';
import 'pixel_atlas_loader.dart';

class WorldRendererComponent extends PositionComponent {
  WorldRendererComponent({
    required this.zone,
    required this.herbPlots,
    required this.atlasLoader,
    required this.unlockedGuIds,
  }) : super(priority: -10);

  final MapZoneDef zone;
  List<HerbPlotState> herbPlots;
  final PixelAtlasLoader atlasLoader;
  List<String> unlockedGuIds;

  ui.Image? _mapImage;
  final Map<String, ui.Image> _plotImages = {};
  final Map<String, ui.Image> _guIcons = {};
  double _time = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _mapImage = await atlasLoader.loadBakedImage('maps/${zone.id}.png');

    for (final stage in ['empty', 'seedling', 'sapling', 'ready']) {
      _plotImages[stage] = await atlasLoader.loadBakedImage('garden/plot_$stage.png');
    }

    for (final wg in zone.wildGuSpots) {
      try {
        _guIcons[wg.guId] = await atlasLoader.loadBakedImage('gu_icons/${wg.guId}.png');
      } catch (_) {
        // Fallback if specific wild gu icon wasn't baked
      }
    }

    for (final npc in zone.npcs) {
      try {
        final sheet = await atlasLoader.loadBakedStrip('characters/npc_${npc.id}_idle.png');
        final comp = SpriteAnimationComponent(
          animation: sheet.animation,
          size: Vector2(64, 64),
          position: Vector2(npc.x, npc.y),
          anchor: const Anchor(0.5, 59 / 64),
          priority: 12,
          paint: Paint()
            ..filterQuality = FilterQuality.none
            ..isAntiAlias = false,
        );
        add(comp);
      } catch (_) {
        // Fallback handled in render
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    if (_mapImage != null) {
      canvas.drawImage(_mapImage!, Offset.zero, p);
    } else {
      p.color = const Color(0xFF141B18);
      canvas.drawRect(Rect.fromLTWH(0, 0, zone.width, zone.height), p);
    }

    // Dynamic baked Herb Garden Plots (56x42 anchor 28,28)
    for (final spot in zone.herbPlots) {
      final stateObj = spot.plotIndex < herbPlots.length ? herbPlots[spot.plotIndex] : null;
      final stageNum = stateObj?.stage ?? 0;
      final stageKey = stageNum >= 3
          ? 'ready'
          : stageNum == 2
              ? 'sapling'
              : stageNum == 1
                  ? 'seedling'
                  : 'empty';
      final img = _plotImages[stageKey];
      if (img != null) {
        canvas.drawImage(
          img,
          Offset((spot.x - 28).roundToDouble(), (spot.y - 28).roundToDouble()),
          p,
        );
      }
      if (stageNum >= 3) {
        _drawLabel(canvas, 'Thu hoạch', spot.x, spot.y - 34, const Color(0xFF7EFFB0));
      }
    }

    // Dynamic Wild Gu Worm glowing spots using exact baked 28x28 Gu creature icons
    for (final wg in zone.wildGuSpots) {
      if (unlockedGuIds.contains(wg.guId)) continue;
      final bobX = (math.sin(_time * 2.8 + wg.x) * 3).roundToDouble();
      final bobY = (math.cos(_time * 3.4 + wg.y) * 2).roundToDouble();
      for (int m = 0; m < 4; m++) {
        final ang = _time * 2.6 + m * (math.pi / 2);
        final mx = (wg.x + math.cos(ang) * 12).roundToDouble();
        final my = (wg.y + 1 + math.sin(ang) * 5).roundToDouble();
        p.color = const Color(0xFFFFE15C);
        canvas.drawRect(Rect.fromLTWH(mx - 1, my - 1, 2, 2), p);
      }
      final iconImg = _guIcons[wg.guId];
      if (iconImg != null) {
        canvas.drawImageRect(
          iconImg,
          Rect.fromLTWH(0, 0, iconImg.width.toDouble(), iconImg.height.toDouble()),
          Rect.fromLTWH(wg.x + bobX - 12, wg.y + bobY - 14, 24, 24),
          p,
        );
      }
      _drawLabel(canvas, wg.label, wg.x, wg.y - 28, const Color(0xFF80FFCF));
    }

    super.render(canvas);

    // Crisp NPC nameplates above animated 64x64 sprites
    for (final npc in zone.npcs) {
      _drawLabel(canvas, npc.name, npc.x, npc.y - 68, const Color(0xFF5FBF8A));
      _drawLabel(canvas, '!', npc.x, npc.y - 80, const Color(0xFFFFD15C));
    }

    // Dynamic fireflies in Hang Ngầm Khai Khiếu
    if (zone.id == 'hang_ngam_khai_khieu') {
      for (int i = 0; i < 28; i++) {
        final fx = (180 + ((i * 53 + (_time * 18).floor()) % 720)).toDouble();
        final fy = (170 + ((i * 79 + (_time * 12).floor()) % 200)).toDouble();
        p.color = i % 3 == 0 ? const Color(0xFF85FFE0) : const Color(0xFFFFE875);
        canvas.drawRect(Rect.fromLTWH(fx, fy, 2, 2), p);
      }
      for (final ptl in zone.portals) {
        _drawLabel(canvas, ptl.label, ptl.x, ptl.y - 28, const Color(0xFF7AF7E8));
      }
    }
  }

  void _drawLabel(Canvas canvas, String text, double cx, double y, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          shadows: const [
            Shadow(color: Color(0xFF06080D), offset: Offset(1, 1)),
            Shadow(color: Color(0xFF06080D), offset: Offset(-1, 0)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((cx - tp.width / 2).roundToDouble(), y.roundToDouble()));
  }
}
