import 'package:flutter/material.dart';
import '../../config/game_config.dart';

class DarkIronFrame extends StatelessWidget {
  const DarkIronFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(10),
    this.borderColor = GameConfig.ironBorder,
    this.backgroundColor = GameConfig.ironDark,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color borderColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0xCC000000), offset: Offset(0, 3), blurRadius: 0),
        ],
      ),
      child: child,
    );
  }
}

class DarkIronButton extends StatelessWidget {
  const DarkIronButton({
    super.key,
    required this.label,
    required this.onTap,
    this.accent = GameConfig.bronzeGold,
    this.fill = GameConfig.ironMid,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color accent;
  final Color fill;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? const Color(0xFF171A1F) : fill,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: compact ? 6 : 9,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: onTap == null ? const Color(0xFF343A44) : accent,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: onTap == null ? GameConfig.textMuted : GameConfig.textBone,
              fontSize: compact ? 11 : 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}

class BeveledStatBar extends StatelessWidget {
  const BeveledStatBar({
    super.key,
    required this.current,
    required this.max,
    required this.fillColor,
    required this.highlightColor,
    required this.label,
    this.height = 14,
  });

  final double current;
  final double max;
  final Color fillColor;
  final Color highlightColor;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? (current / max).clamp(0.0, 1.0) : 0.0;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF0E1115),
        border: Border.all(color: GameConfig.ironBorder, width: 1.5),
      ),
      child: Stack(
        children: [
          FractionallySizedBox(
            widthFactor: pct,
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [highlightColor, fillColor],
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                shadows: [Shadow(color: Colors.black, offset: Offset(1, 1))],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
