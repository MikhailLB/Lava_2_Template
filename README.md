# Magma Trails

A connect / one-line puzzle for Android (Flutter). Drag a single bridge route
from the **flag** through **every stone island** to the **totem** — never
crossing a lava rift or a broken bridge.

- **App name:** Magma Trails
- **Bundle ID:** `com.auroraforge.magmatrails`
- **Privacy Policy:** https://maggmatraiils.com/privacy-policy.html
- **Support:** https://maggmatraiils.com/support.html

## How it plays
- Each level is a grid of stone islands floating over lava.
- Drag from the flag; the bridge follows your finger to adjacent islands.
- Drag back to undo, or grab an earlier island to re-route.
- Lava rifts (glowing cracks) and broken bridges block some connections.
- Cover **all** islands and finish on the totem to clear the level.

The puzzle is the classic "Hamiltonian path" (LinkedIn *Zip* style), which is
instantly understandable but scales to genuinely tricky boards.

## Project layout
- `lib/main.dart` — app entry; locks orientation to portrait.
- `lib/screens/boot_screen.dart` — splash / loading screen with progress bar
  and animated "Loading..." caption (auto-picks vertical or horizontal asset).
- `lib/screens/home_screen.dart` — main menu, with Privacy Policy / Support
  links opening `webview_screen.dart`.
- `lib/screens/webview_screen.dart` — in-app browser for legal pages.
- `lib/models/level.dart` — `Level`, plus `LevelGenerator` and a validator.
- `lib/game/` — `PuzzleController`, `BoardLayout`, `BoardPainter`, `BoardView`,
  `SpriteBank`.
- `lib/screens/level_select_screen.dart`, `lib/screens/game_screen.dart` —
  level grid, game HUD and win panel.
- `lib/data/progress_store.dart` — level unlocks + stars.
- `lib/widgets/common.dart` — buttons, stars, ember field, lava background.

## Assets
- `assets/Icon.png` (and `Icon.webp`) — the app icon source. Regenerate the
  Android launcher icons with `dart run flutter_launcher_icons`.
- `assets/Vertical_Loading_Screen.webp`, `assets/Horizontal_Loading_Screen.webp`
  — splash artwork (the boot screen picks the right one for the device).
- `assets/bg_lava.png` — generated cavern background.

## Run / build
```bash
flutter pub get
dart run flutter_launcher_icons    # regenerate Android launcher icons
flutter run                        # device or emulator
flutter build apk                  # release APK
flutter build appbundle            # Play Store bundle
flutter test                       # logic + render-preview tests
```

### Debug deep links (for screenshots)
```bash
flutter run --dart-define=START_LEVEL=9
flutter run --dart-define=START_LEVEL=9 --dart-define=AUTO_SOLVE=true
```
