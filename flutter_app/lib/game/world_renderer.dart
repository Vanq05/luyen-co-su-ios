import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../domain/models/player_profile.dart';
import '../domain/models/world_map.dart';

class WorldRendererComponent extends PositionComponent {
  WorldRendererComponent({
    required this.zone,
    required this.herbPlots,
  }) : super(priority: -10);

  final MapZoneDef zone;
  List<HerbPlotState> herbPlots;
  double _time = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final p = Paint()..isAntiAlias = false;

    // Static Moody Dark Fantasy terrain tiles (40x40 crisp pixel grid)
    p.color = zone.groundBase;
    canvas.drawRect(Rect.fromLTWH(0, 0, zone.width, zone.height), p);

    const tileSize = 40;
    for (int gx = 0; gx < zone.width; gx += tileSize) {
      for (int gy = 0; gy < zone.height; gy += tileSize) {
        final h = ((gx * 73856093) ^ (gy * 19349663)) & 7;
        if (h < 2) {
          p.color = zone.groundAccent;
          canvas.drawRect(
            Rect.fromLTWH(gx.toDouble(), gy.toDouble(), 36, 36),
            p,
          );
        } else if (h == 3) {
          p.color = zone.groundAccent.withValues(alpha: 0.45);
          canvas.drawRect(
            Rect.fromLTWH(gx + 8.0, gy + 12.0, 12, 6),
            p,
          );
        }
      }
    }

    // Main stone path crossways
    p.color = const Color(0xFF2E323A);
    canvas.drawRect(
      Rect.fromLTWH(100, zone.spawnY - 28, zone.width - 200, 56),
      p,
    );
    p.color = const Color(0xFF3A3F49);
    for (double rx = 120; rx < zone.width - 140; rx += 32) {
      canvas.drawRect(Rect.fromLTWH(rx, zone.spawnY - 20, 22, 16), p);
      canvas.drawRect(Rect.fromLTWH(rx + 6, zone.spawnY + 4, 22, 16), p);
    }

    // Water and crisp pixel wooden bridge
    if (zone.waterRect != null) {
      final w = zone.waterRect!;
      p.color = const Color(0xFF102A3A);
      canvas.drawRect(w, p);
      p.color = const Color(0xFF1A465E);
      canvas.drawRect(w.deflate(6), p);

      final shimmerShift = ((_time * 3).floor() % 2) * 8.0;
      p.color = const Color(0xFF39829E);
      for (double wy = w.top + 18; wy < w.bottom - 18; wy += 44) {
        canvas.drawRect(Rect.fromLTWH(w.left + 20 + shimmerShift, wy, 26, 4), p);
        canvas.drawRect(Rect.fromLTWH(w.right - 56 - shimmerShift, wy + 18, 22, 4), p);
      }

      if (zone.bridgeRect != null) {
        final b = zone.bridgeRect!;
        p.color = const Color(0xFF4A311D);
        canvas.drawRect(b, p);
        p.color = const Color(0xFF6B482B);
        for (double bx = b.left + 6; bx < b.right - 8; bx += 16) {
          canvas.drawRect(Rect.fromLTWH(bx, b.top + 4, 12, b.height - 8), p);
        }
        p.color = const Color(0xFF2B1C10);
        canvas.drawRect(Rect.fromLTWH(b.left, b.top, b.width, 6), p);
        canvas.drawRect(Rect.fromLTWH(b.left, b.bottom - 6, b.width, 6), p);
      }
    }

    // Ancient Dược Viên Linh Điền (Herb Garden) in Cổ Nguyệt Sơn Trại
    if (zone.hasHerbGarden) {
      _renderHerbGarden(canvas, p);
    }

    // Stone outer boundary wall
    p.color = const Color(0xFF0E1114);
    canvas.drawRect(Rect.fromLTWH(0, 0, zone.width, 48), p);
    canvas.drawRect(Rect.fromLTWH(0, zone.height - 48, zone.width, 48), p);
    canvas.drawRect(Rect.fromLTWH(0, 0, 48, zone.height), p);
    canvas.drawRect(Rect.fromLTWH(zone.width - 48, 0, 48, zone.height), p);

    // Ancient trees & lanterns around perimeter
    final rng = math.Random(zone.id.hashCode);
    for (int i = 0; i < 18; i++) {
      final tx = (90 + rng.nextInt((zone.width - 180).toInt())).toDouble();
      final ty = (90 + rng.nextInt((zone.height - 180).toInt())).toDouble();
      if ((tx - zone.spawnX).abs() < 150 && (ty - zone.spawnY).abs() < 150) {
        continue;
      }
      if (zone.waterRect != null && zone.waterRect!.contains(Offset(tx, ty))) {
        continue;
      }
      if (zone.hasHerbGarden &&
          tx > 940 &&
          tx < 1340 &&
          ty > 600 &&
          ty < 940) {
        continue;
      }
      _drawPixelTree(canvas, p, tx, ty);
    }

    // Stone Arch Portals (NO flat rings on ground!)
    for (final portal in zone.portals) {
      _drawStoneArchPortal(canvas, p, portal);
    }

    // Wild Gu glowing spirit spots
    for (final guSpot in zone.wildGuSpots) {
      _drawWildGuSpot(canvas, p, guSpot);
    }

    // NPCs
    for (final npc in zone.npcs) {
      _drawNpc(canvas, p, npc);
    }

    // Fireflies in Hang Ngầm Khai Khiếu
    if (zone.id == 'hang_ngam_khai_khieu') {
      for (int i = 0; i < 24; i++) {
        final fx = 520 + ((i * 53 + (_time * 18).floor()) % 360);
        final fy = 210 + ((i * 79 + (_time * 12).floor()) % 460);
        p.color = const Color(0xFFFFE577);
        canvas.drawRect(Rect.fromLTWH(fx.toDouble(), fy.toDouble(), 4, 4), p);
      }
    }
  }

  void _renderHerbGarden(Canvas canvas, Paint p) {
    const startX = 980.0;
    const startY = 640.0;

    // Courtyard stone border & bamboo fence
    p.color = const Color(0xFF282E26);
    canvas.drawRect(const Rect.fromLTWH(startX - 24, startY - 24, 340, 260), p);
    p.color = const Color(0xFF4F6138);
    for (double fx = startX - 20; fx <= startX + 310; fx += 24) {
      canvas.drawRect(Rect.fromLTWH(fx, startY - 28, 6, 16), p);
      canvas.drawRect(Rect.fromLTWH(fx, startY + 228, 6, 16), p);
    }

    // 6 rich soil plots with mossy stone curb & multi-stage plants
    for (int i = 0; i < 6; i++) {
      final col = i % 3;
      final row = i ~/ 3;
      final px = startX + col * 102;
      final py = startY + row * 96;

      // Mossy stone frame
      p.color = const Color(0xFF475046);
      canvas.drawRect(Rect.fromLTWH(px, py, 84, 72), p);
      p.color = const Color(0xFF3E291A);
      canvas.drawRect(Rect.fromLTWH(px + 6, py + 6, 72, 60), p);

      // Soil furrows
      p.color = const Color(0xFF2A1A10);
      for (double sy = py + 14; sy < py + 60; sy += 12) {
        canvas.drawRect(Rect.fromLTWH(px + 10, sy, 64, 4), p);
      }

      final plot = i < herbPlots.length ? herbPlots[i] : null;
      final stage = plot?.stage ?? 0;
      if (stage == 1) {
        // Sprout
        p.color = const Color(0xFF5DC46D);
        canvas.drawRect(Rect.fromLTWH(px + 38, py + 32, 8, 14), p);
        canvas.drawRect(Rect.fromLTWH(px + 32, py + 28, 8, 6), p);
      } else if (stage == 2) {
        // Growing foliage
        p.color = const Color(0xFF3E9E58);
        canvas.drawRect(Rect.fromLTWH(px + 28, py + 22, 28, 28), p);
        p.color = const Color(0xFF7BE887);
        canvas.drawRect(Rect.fromLTWH(px + 34, py + 18, 16, 12), p);
      } else if (stage >= 3) {
        // Ripe glowing ancient herb
        p.color = const Color(0xFF2D854C);
        canvas.drawRect(Rect.fromLTWH(px + 22, py + 20, 40, 32), p);
        p.color = const Color(0xFF68EB94);
        canvas.drawRect(Rect.fromLTWH(px + 28, py + 14, 28, 20), p);
        p.color = const Color(0xFFF6E076);
        canvas.drawRect(Rect.fromLTWH(px + 38, py + 10, 8, 8), p);
        canvas.drawRect(Rect.fromLTWH(px + 24, py + 24, 6, 6), p);
        canvas.drawRect(Rect.fromLTWH(px + 54, py + 24, 6, 6), p);
      }
    }

    _drawLabel(
      canvas,
      'Dược Viên Linh Điền',
      startX + 145,
      startY - 40,
      const Color(0xFF8BE8A0),
    );
  }

  void _drawPixelTree(Canvas canvas, Paint p, double x, double y) {
    p.color = const Color(0xFF3C2718);
    canvas.drawRect(Rect.fromLTWH(x - 6, y - 6, 12, 22), p);
    p.color = const Color(0xFF1B3324);
    canvas.drawRect(Rect.fromLTWH(x - 24, y - 42, 48, 38), p);
    p.color = const Color(0xFF294D35);
    canvas.drawRect(Rect.fromLTWH(x - 18, y - 50, 36, 26), p);
  }

  void _drawStoneArchPortal(Canvas canvas, Paint p, PortalDef portal) {
    final x = portal.x.roundToDouble();
    final y = portal.y.roundToDouble();
    // Carved stone pillars + beam + spirit core
    p.color = const Color(0xFF3D444E);
    canvas.drawRect(Rect.fromLTWH(x - 30, y - 56, 14, 64), p);
    canvas.drawRect(Rect.fromLTWH(x + 16, y - 56, 14, 64), p);
    canvas.drawRect(Rect.fromLTWH(x - 36, y - 66, 72, 14), p);

    final pulse = ((_time * 4).floor() % 2) == 0;
    p.color = pulse ? const Color(0xFF4EE8D8) : const Color(0xFF30A8A0);
    canvas.drawRect(Rect.fromLTWH(x - 14, y - 48, 28, 48), p);
    p.color = const Color(0xFFC8FFF8);
    canvas.drawRect(Rect.fromLTWH(x - 6, y - 38, 12, 28), p);

    _drawLabel(canvas, portal.label, x, y - 80, const Color(0xFF7AF7E8));
  }

  void _drawWildGuSpot(Canvas canvas, Paint p, WildGuSpot spot) {
    final x = spot.x.roundToDouble();
    final y = spot.y.roundToDouble();
    final bob = ((_time * 3).floor() % 2) * 3.0;
    p.color = const Color(0xFF243B3A);
    canvas.drawRect(Rect.fromLTWH(x - 14, y - 4, 28, 10), p);
    p.color = const Color(0xFFFFD86B);
    canvas.drawRect(Rect.fromLTWH(x - 8, y - 22 - bob, 16, 16), p);
    p.color = const Color(0xFFFFFFFF);
    canvas.drawRect(Rect.fromLTWH(x - 4, y - 18 - bob, 8, 8), p);
    _drawLabel(canvas, spot.label, x, y - 40, const Color(0xFFFFD86B));
  }

  void _drawNpc(Canvas canvas, Paint p, NpcDef npc) {
    final x = npc.x.roundToDouble();
    final y = npc.y.roundToDouble();
    // Crisp pixel robe & elder silhouette
    p.color = const Color(0xFF1A1D24);
    canvas.drawRect(Rect.fromLTWH(x - 12, y - 28, 24, 34), p);
    p.color = npc.color;
    canvas.drawRect(Rect.fromLTWH(x - 10, y - 24, 20, 26), p);
    p.color = const Color(0xFFEBD2B4);
    canvas.drawRect(Rect.fromLTWH(x - 7, y - 38, 14, 14), p);
    p.color = const Color(0xFFF5F5F5);
    canvas.drawRect(Rect.fromLTWH(x - 8, y - 42, 16, 6), p);

    _drawLabel(canvas, npc.name, x, y - 56, npc.color);
  }

  void _drawLabel(Canvas canvas, String text, double cx, double y, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          shadows: const [Shadow(color: Colors.black, blurRadius: 2, offset: Offset(1, 1))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, y));
  }
}
