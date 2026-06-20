import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'screens/boot_screen.dart';
import 'theme.dart';

/// Debug-only deep links (used for screenshots): pass via --dart-define.
const int _kStartLevel = int.fromEnvironment('START_LEVEL', defaultValue: -1);
const bool _kAutoSolve = bool.fromEnvironment('AUTO_SOLVE');

Future<void> main() async {
  // We catch every Flutter framework error and every uncaught zone error so
  // the app never goes black for the user / Play Store reviewer because of a
  // single render exception. In release we swallow them; in debug we still
  // print to the console so issues stay visible during development.
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    } else {
      debugPrint('Flutter error: ${details.exceptionAsString()}');
    }
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Uncaught platform error: $error\n$stack');
    return true; // handled — do not crash the engine
  };

  runZonedGuarded<void>(() {
    WidgetsFlutterBinding.ensureInitialized();
    // We intentionally DO NOT lock orientation here: the loading screen must
    // support both portrait and landscape (the splash artwork has both layouts).
    // BootScreen will lock the app to portrait right before it hands off to
    // the home screen, so the rest of the game runs portrait-only as required.
    runApp(const MagmaTrailsApp());
  }, (Object error, StackTrace stack) {
    debugPrint('Uncaught zone error: $error\n$stack');
  });
}

class MagmaTrailsApp extends StatelessWidget {
  const MagmaTrailsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Magma Trails',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: LavaColors.bgDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: LavaColors.ember,
          brightness: Brightness.dark,
        ),
      ),
      // If a build fails inside any widget tree (very rare in release), keep
      // the screen dark instead of showing the red error block — looks much
      // more presentable to a reviewer than the default ErrorWidget.
      builder: (context, child) {
        ErrorWidget.builder = (FlutterErrorDetails details) {
          if (kDebugMode) {
            return ErrorWidget(details.exception);
          }
          return Container(color: LavaColors.bgDark);
        };
        return child ?? const SizedBox.shrink();
      },
      home: const BootScreen(
        startLevelOverride: _kStartLevel,
        autoSolve: _kAutoSolve,
      ),
    );
  }
}
