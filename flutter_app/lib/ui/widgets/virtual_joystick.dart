import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/game_config.dart';

class VirtualJoystick extends StatefulWidget {
  const VirtualJoystick({
    super.key,
    required this.onChanged,
    this.size = 114,
  });

  final void Function(Offset vector) onChanged;
  final double size;

  @override
  State<VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<VirtualJoystick> {
  Offset _knobOffset = Offset.zero;
  bool _active = false;

  void _updateFromLocal(Offset localPos) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final maxRadius = widget.size * 0.36;
    var delta = localPos - center;
    final dist = delta.distance;
    if (dist > maxRadius) {
      delta = (delta / dist) * maxRadius;
    }
    setState(() {
      _knobOffset = delta;
    });
    widget.onChanged(Offset(delta.dx / maxRadius, delta.dy / maxRadius));
  }

  void _reset() {
    setState(() {
      _knobOffset = Offset.zero;
      _active = false;
    });
    widget.onChanged(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.size / 2;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (details) {
        HapticFeedback.selectionClick();
        setState(() => _active = true);
        _updateFromLocal(details.localPosition);
      },
      onPanUpdate: (details) => _updateFromLocal(details.localPosition),
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x8814181E),
                border: Border.all(
                  color: _active ? GameConfig.bronzeGold : GameConfig.ironBorder,
                  width: 2,
                ),
              ),
              child: Center(
                child: Container(
                  width: widget.size * 0.54,
                  height: widget.size * 0.54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0x446E7887),
                      width: 1,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: center - 22 + _knobOffset.dx,
              top: center - 22 + _knobOffset.dy,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _active
                      ? GameConfig.bronzeGold.withValues(alpha: 0.9)
                      : const Color(0xCC2C333E),
                  border: Border.all(
                    color: _active ? GameConfig.textBone : GameConfig.ironHighlight,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.control_camera,
                  size: 18,
                  color: GameConfig.textBone,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
