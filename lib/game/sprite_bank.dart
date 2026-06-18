import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Loads and holds decoded sprite images for fast painting.
class SpriteBank {
  SpriteBank._();

  static final SpriteBank instance = SpriteBank._();

  final Map<String, ui.Image> _images = {};
  bool _loaded = false;
  bool get loaded => _loaded;

  static const List<String> islandShapes = [
    'island_round',
    'island_hex',
    'island_small',
  ];

  static const List<String> _names = [
    'bg_lava',
    'island_round',
    'island_hex',
    'island_small',
    'island_long',
    'island_L',
    'island_hub',
    'bridge_straight',
    'bridge_corner',
    'bridge_broken',
    'lava_rift',
    'flag_start',
    'totem_finish',
  ];

  ui.Image img(String name) => _images[name]!;
  ui.Image islandShape(int variant) =>
      _images[islandShapes[variant % islandShapes.length]]!;

  Future<void> load() async {
    if (_loaded) return;
    for (final name in _names) {
      final data = await rootBundle.load('assets/$name.png');
      _images[name] = await _decode(data.buffer.asUint8List());
    }
    _loaded = true;
  }

  Future<ui.Image> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
