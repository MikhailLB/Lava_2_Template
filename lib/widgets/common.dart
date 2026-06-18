import 'dart:math';
import 'package:flutter/material.dart';

import '../theme.dart';

/// Full-screen lava background: cover image + vignette + drifting embers.
class LavaBackground extends StatelessWidget {
  const LavaBackground({super.key, required this.child, this.embers = true});
  final Widget child;
  final bool embers;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/bg_lava.png', fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.1,
              colors: [
                Colors.black.withValues(alpha: 0.10),
                Colors.black.withValues(alpha: 0.55),
              ],
            ),
          ),
        ),
        if (embers) const EmberField(),
        child,
      ],
    );
  }
}

/// A chunky stone-and-ember button used across the menus.
class LavaButton extends StatefulWidget {
  const LavaButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.width,
    this.primary = true,
    this.height = 64,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double? width;
  final bool primary;
  final double height;

  @override
  State<LavaButton> createState() => _LavaButtonState();
}

class _LavaButtonState extends State<LavaButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final gradient = widget.primary ? kEmberGradient : kStoneGradient;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: Container(
          width: widget.width,
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.primary
                  ? LavaColors.lavaHot.withValues(alpha: 0.7)
                  : LavaColors.stoneLight,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (widget.primary ? LavaColors.rim : Colors.black)
                    .withValues(alpha: 0.5),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: LavaColors.cream, size: 24),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: LavaText.heading(20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small round icon button (used in the HUD).
class IconBubble extends StatelessWidget {
  const IconBubble({super.key, required this.icon, required this.onTap, this.size = 48});
  final IconData icon;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: kStoneGradient,
          shape: BoxShape.circle,
          border: Border.all(color: LavaColors.stoneLight, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Icon(icon, color: LavaColors.cream, size: size * 0.5),
      ),
    );
  }
}

class StarsRow extends StatelessWidget {
  const StarsRow({super.key, required this.count, this.size = 34, this.animateT = 1});
  final int count;
  final double size;
  final double animateT;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final filled = i < count;
        final delay = i * 0.18;
        final a = ((animateT - delay) / 0.4).clamp(0.0, 1.0);
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.12),
          child: Transform.scale(
            scale: filled ? (0.6 + 0.4 * a) : 1.0,
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: filled
                  ? LavaColors.lavaHot
                  : LavaColors.cream.withValues(alpha: 0.3),
              shadows: filled
                  ? const [Shadow(color: LavaColors.rim, blurRadius: 12)]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

/// Animated drifting embers used behind menus and the board for atmosphere.
class EmberField extends StatefulWidget {
  const EmberField({super.key, this.count = 28});
  final int count;

  @override
  State<EmberField> createState() => _EmberFieldState();
}

class _EmberFieldState extends State<EmberField> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final List<_Ember> _embers;

  @override
  void initState() {
    super.initState();
    final rng = Random(7);
    _embers = List.generate(widget.count, (_) => _Ember(rng));
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 30))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) =>
            CustomPaint(painter: _EmberPainter(_embers, _c.value), size: Size.infinite),
      ),
    );
  }
}

class _Ember {
  final double x, speed, size, phase, drift;
  _Ember(Random r)
      : x = r.nextDouble(),
        speed = 0.3 + r.nextDouble() * 0.7,
        size = 1.2 + r.nextDouble() * 2.8,
        phase = r.nextDouble(),
        drift = (r.nextDouble() - 0.5) * 0.06;
}

class _EmberPainter extends CustomPainter {
  final List<_Ember> embers;
  final double t;
  _EmberPainter(this.embers, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
    for (final e in embers) {
      final prog = (t * e.speed + e.phase) % 1.0;
      final y = size.height * (1.0 - prog);
      final x = size.width * (e.x + sin(prog * pi * 4) * e.drift);
      final alpha = (sin(prog * pi)).clamp(0.0, 1.0) * 0.8;
      paint.color = Color.lerp(LavaColors.lavaHot, LavaColors.rim, e.phase)!
          .withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), e.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmberPainter old) => old.t != t;
}
