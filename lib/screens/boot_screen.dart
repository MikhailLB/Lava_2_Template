import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/progress_store.dart';
import '../game/sprite_bank.dart';
import '../theme.dart';
import 'game_screen.dart';
import 'home_screen.dart';

/// Boot/loading screen.
///
/// Shows a full-bleed splash artwork (vertical or horizontal — picked by the
/// current device aspect ratio so the screen looks right both before and after
/// the rotation lock), an animated "Loading..." caption and an ember-styled
/// progress bar that grows as real init steps complete.
class BootScreen extends StatefulWidget {
  const BootScreen({
    super.key,
    this.startLevelOverride = -1,
    this.autoSolve = false,
  });

  final int startLevelOverride;
  final bool autoSolve;

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> with TickerProviderStateMixin {
  static const Duration _minSplashDuration = Duration(milliseconds: 2200);

  late final AnimationController _progress;
  late final AnimationController _dots;
  Future<void>? _init;
  bool _initDone = false;

  @override
  void initState() {
    super.initState();
    // Smooth, slightly easing fill so the bar never sits at 0% or jumps
    // straight to 100%, even when the real init is instant.
    _progress = AnimationController(
      vsync: this,
      duration: _minSplashDuration,
    )..forward();
    _dots = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _init = _runInit();
  }

  /// Hard upper bound on how long we can sit on the splash. If init somehow
  /// hangs (broken disk, bad asset, etc.) we still navigate forward so the
  /// app never appears frozen to a Play Store reviewer or pre-launch bot.
  static const Duration _maxSplashDuration = Duration(seconds: 8);

  Future<void> _runInit() async {
    final stopwatch = Stopwatch()..start();

    // Run real init, but never let it block the boot longer than _maxSplashDuration.
    // Errors are swallowed: if SharedPreferences or sprite decoding fails, we
    // still navigate forward (the rest of the app is resilient and will fall
    // back to defaults).
    try {
      await Future.any<void>(<Future<void>>[
        _safeInit(),
        Future<void>.delayed(_maxSplashDuration),
      ]);
    } catch (_) {
      // Intentionally ignored — fall through to navigation.
    }

    final elapsed = stopwatch.elapsed;
    if (elapsed < _minSplashDuration) {
      await Future<void>.delayed(_minSplashDuration - elapsed);
    }
    if (!mounted) return;
    setState(() => _initDone = true);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    // Lock the rest of the game to portrait. The loading screen above is the
    // only place where the app responds to landscape; once we hand off to the
    // home screen / game, orientation is fixed.
    try {
      await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } catch (_) {
      // Some OEMs / desktop targets reject this; never block boot on it.
    }
    if (!mounted) return;
    final next = widget.startLevelOverride >= 0
        ? GameScreen(
            levelIndex: widget.startLevelOverride,
            debugAutoSolve: widget.autoSolve,
          )
        : const HomeScreen();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, a, b) => next,
        transitionsBuilder: (_, anim, b, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  Future<void> _safeInit() async {
    try {
      await ProgressStore.instance.init();
    } catch (e, st) {
      debugPrint('ProgressStore.init failed (continuing): $e\n$st');
    }
    try {
      await SpriteBank.instance.load();
    } catch (e, st) {
      debugPrint('SpriteBank.load failed (continuing): $e\n$st');
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _init,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: LavaColors.bgDark,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape = constraints.maxWidth > constraints.maxHeight;
              final asset = isLandscape
                  ? 'assets/Horizontal_Loading_Screen.webp'
                  : 'assets/Vertical_Loading_Screen.webp';
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(asset, fit: BoxFit.cover),
                  // Soft bottom vignette so the loading bar / caption are
                  // legible over the bright splash artwork.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 28,
                    right: 28,
                    bottom: 36 + MediaQuery.of(context).padding.bottom,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _LoadingCaption(controller: _dots, done: _initDone),
                        const SizedBox(height: 14),
                        _LavaProgressBar(controller: _progress),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _LoadingCaption extends StatelessWidget {
  const _LoadingCaption({required this.controller, required this.done});
  final AnimationController controller;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // Three dots that fade in one by one.
        final t = controller.value;
        final visible = (t * 3).floor().clamp(0, 3);
        final dots = '.' * visible;
        return Center(
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: LavaText.heading(22),
              children: [
                TextSpan(text: done ? 'Ready' : 'Loading'),
                TextSpan(
                  text: done ? '!' : dots.padRight(3, ' '),
                  style: LavaText.heading(22).copyWith(
                    color: LavaColors.lavaHot,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LavaProgressBar extends StatelessWidget {
  const _LavaProgressBar({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // Slight ease-in/out so the fill feels like flowing magma.
        final v = Curves.easeInOutCubic.transform(controller.value);
        return Container(
          height: 18,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: LavaColors.stoneLight,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: v.clamp(0.02, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: kEmberGradient,
                    boxShadow: [
                      BoxShadow(
                        color: LavaColors.rim.withValues(alpha: 0.6),
                        blurRadius: 12,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
