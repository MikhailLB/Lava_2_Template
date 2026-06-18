# Lava Safe Islands

A connect / one-line puzzle for iOS (Flutter). Drag a single bridge route from
the **flag** through **every stone island** to the **totem** — never crossing a
lava rift or a broken bridge.

## How it plays
- Each level is a grid of stone islands floating over lava.
- Drag from the flag; the bridge follows your finger to adjacent islands.
- Drag back to undo, or grab an earlier island to re-route.
- Lava rifts (glowing cracks) and broken bridges block some connections.
- Cover **all** islands and finish on the totem to clear the level.

The puzzle is the classic "Hamiltonian path" (LinkedIn *Zip* style), which is
instantly understandable but scales to genuinely tricky boards.

## Project layout
- `lib/models/level.dart` — `Level`, plus `LevelGenerator` (a seeded
  self-avoiding walk guarantees every level is solvable) and a validator.
- `lib/game/` — `PuzzleController` (path state + rules), `BoardLayout`,
  `BoardPainter` (sprite rendering), `BoardView` (gestures + animation),
  `SpriteBank` (image loading).
- `lib/screens/` — home, level select, game screen (HUD, progress, win panel).
- `lib/data/progress_store.dart` — level unlocks + stars (shared_preferences).
- `lib/widgets/common.dart` — buttons, stars, ember field, lava background.

## Assets
Source sprites live in `assets/` (tight-cropped & resized from the originals in
`_assets_raw/`). `bg_lava.png` is the generated cavern background. Re-running the
crop/resize or icon scripts is only needed if the raw art changes.

## Run / build
```bash
flutter pub get
flutter run                       # device or simulator
flutter build ios --no-codesign   # iOS build
flutter test                      # logic + render-preview tests
```

### Debug deep links (for screenshots)
```bash
flutter run --dart-define=START_LEVEL=9                       # jump to a level
flutter run --dart-define=START_LEVEL=9 --dart-define=AUTO_SOLVE=true  # show win
```
