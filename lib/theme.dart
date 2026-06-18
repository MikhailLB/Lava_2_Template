import 'package:flutter/material.dart';

/// Central palette + reusable text styles for the volcano theme.
class LavaColors {
  static const Color bgDark = Color(0xFF140803);
  static const Color bgDeep = Color(0xFF0B0402);
  static const Color stone = Color(0xFF332B27);
  static const Color stoneLight = Color(0xFF4A3F39);
  static const Color ember = Color(0xFFFF6A1A);
  static const Color emberBright = Color(0xFFFF8C2B);
  static const Color lava = Color(0xFFFFB347);
  static const Color lavaHot = Color(0xFFFFD24A);
  static const Color cream = Color(0xFFFFE9C7);
  static const Color rim = Color(0xFFFF5A1E);
  static const Color danger = Color(0xFFFF3B30);
}

class LavaText {
  static TextStyle title(double size) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w900,
        color: LavaColors.cream,
        letterSpacing: 2.0,
        height: 1.0,
        shadows: const [
          Shadow(color: LavaColors.rim, blurRadius: 18, offset: Offset(0, 0)),
          Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 3)),
        ],
      );

  static TextStyle heading(double size) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: LavaColors.cream,
        letterSpacing: 1.0,
        shadows: const [
          Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 2)),
        ],
      );

  static TextStyle body(double size, {Color? color}) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color ?? LavaColors.cream.withValues(alpha: 0.92),
        letterSpacing: 0.4,
        shadows: const [
          Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 1)),
        ],
      );
}

/// A warm gradient used behind panels and buttons.
const LinearGradient kEmberGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [LavaColors.emberBright, LavaColors.ember, Color(0xFFD2410B)],
);

const LinearGradient kStoneGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF3E342F), Color(0xFF241B17)],
);
