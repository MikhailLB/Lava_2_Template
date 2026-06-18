import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/progress_store.dart';
import 'game/sprite_bank.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';

/// Debug-only deep links (used for screenshots): pass via --dart-define.
const int _kStartLevel = int.fromEnvironment('START_LEVEL', defaultValue: -1);
const bool _kAutoSolve = bool.fromEnvironment('AUTO_SOLVE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const LavaApp());
}

class LavaApp extends StatelessWidget {
  const LavaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lava Safe Islands',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: LavaColors.bgDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: LavaColors.ember,
          brightness: Brightness.dark,
        ),
      ),
      home: const _Boot(),
    );
  }
}

class _Boot extends StatefulWidget {
  const _Boot();

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    _ready = _init();
  }

  Future<void> _init() async {
    await ProgressStore.instance.init();
    await SpriteBank.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: LavaColors.bgDark,
            body: LavaBackground(
              embers: true,
              child: Center(
                child: CircularProgressIndicator(color: LavaColors.ember),
              ),
            ),
          );
        }
        if (_kStartLevel >= 0) {
          return GameScreen(levelIndex: _kStartLevel, debugAutoSolve: _kAutoSolve);
        }
        return const HomeScreen();
      },
    );
  }
}
