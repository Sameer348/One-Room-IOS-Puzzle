<p align="center">
  <img src="store/logo.png" width="160" alt="One Room app icon">
</p>

<h1 align="center">One Room</h1>
<p align="center"><em>Some doors are locked for a reason.</em></p>

<p align="center">
A hand-crafted, offline escape-room puzzle for iPhone, built natively with Swift and SpriteKit.<br>
No ads · No accounts · No tracking · No third-party SDKs
</p>

---

## Screenshots

| | | |
|:-:|:-:|:-:|
| <img src="store/screenshots/iphone-6.5/01_menu.png" width="230"> | <img src="store/screenshots/iphone-6.5/02_room.png" width="230"> | <img src="store/screenshots/iphone-6.5/03_lamp.png" width="230"> |
| Title | The room | Inspect the lamp |
| <img src="store/screenshots/iphone-6.5/04_painting.png" width="230"> | <img src="store/screenshots/iphone-6.5/05_bookshelf.png" width="230"> | <img src="store/screenshots/iphone-6.5/07_box.png" width="230"> |
| Hidden marks | Symbol books | The ornate box |
| <img src="store/screenshots/iphone-6.5/06_drawer.png" width="230"> | <img src="store/screenshots/iphone-6.5/08_door.png" width="230"> | <img src="store/screenshots/iphone-6.5/09_complete.png" width="230"> |
| Combination lock | The door opens | Level complete |

### iPad

| | | |
|:-:|:-:|:-:|
| <img src="store/screenshots/ipad-13/02_room.png" width="230"> | <img src="store/screenshots/ipad-13/04_painting.png" width="230"> | <img src="store/screenshots/ipad-13/08_door.png" width="230"> |
| The room | Hidden marks | The door opens |

## The game

You wake in a dim, lamplit study and the door is locked. There is no character to move — you tap objects directly:

**Inspect → Discover → Solve → Collect → Unlock → Escape**

Every clue has a purpose and every answer can be deduced; nothing requires guessing. A gentle, tiered hint system is always available for free.

<details>
<summary><strong>Full solution (spoilers)</strong></summary>

1. **Lamp** — tap the loose brass plate on the base. Underneath: a carved sun and a down arrow, plus a note that reads "As the light falls." The lamp burns brighter.
2. **Painting** — in the brighter light, three gold marks appear along a single sunbeam: **sun → peak → water**, from top to bottom.
3. **Bookshelf** — six spines carry symbols, each with a number inside the cover: Sun 4, Peak 7, Water 2, Moon 9, Star 1, Gem 6.
4. **Drawer** — following the sunbeam gives **4‑7‑2**. The drawer opens.
5. **Key** — take the ornate key from the velvet.
6. **Box** — use the key on the decorative box. Inside is a card: **Moon · Star · Peak · Sun**.
7. **Door** — those books' numbers give **9‑1‑7‑4**. The door opens.

All answers come from one table in [`OneRoom/Models/Models.swift`](OneRoom/Models/Models.swift) (`PuzzleData`), so the clues drawn in the art and the codes the game accepts can never disagree.
</details>

## Features

- One complete, polished room with a logical 7-step puzzle chain
- Illustrated room, close-up inspections, inventory, keypad and level-complete screen in a navy-and-gold art style
- Warm layered lamp lighting, flicker, dust motes and a cinematic door-opening sequence
- Original synthesized ambience and sound effects; native haptics
- Sound / Music / Haptics toggles and Reset Progress (with confirmation)
- Automatic local save (`UserDefaults`, tolerant of corrupted data)
- Responsive layout for every iPhone and iPad, safe-area aware, portrait only
- VoiceOver labels and hints on interactive elements; large touch targets
- Works fully offline

## Privacy

One Room collects **no data at all**. See the [Privacy Policy](PRIVACY.md).

- No network code, analytics, ads, accounts or third-party SDKs
- Zero runtime permission prompts
- `PrivacyInfo.xcprivacy` declares only the required-reason use of `UserDefaults` (`CA92.1`)
- App Store "App Privacy" answer: **Data Not Collected**

## Tech

| | |
|---|---|
| Language | Swift 5 |
| Frameworks | SpriteKit, UIKit, AVFoundation (Apple only) |
| Minimum iOS | 16.0 |
| Devices | iPhone and iPad, portrait |
| Dependencies | None |

All artwork is original and drawn procedurally with Core Graphics at launch (crisp at every screen scale). The App Icon is rendered from the same drawing code. All audio is synthesized by a script — no samples or third-party assets.

## Project structure

```
one_room/
├── OneRoom.xcodeproj
├── Config/Info.plist            # scene manifest, launch screen, export compliance
├── OneRoom/
│   ├── App/                     # AppDelegate, SceneDelegate, GameViewController
│   ├── Scenes/                  # MainMenuScene, GameScene, SceneRouter
│   ├── Game/                    # GameState/Save, PuzzleManager, Hints, Audio, Haptics
│   ├── Models/                  # Glyph, ItemID, GameProgress, PuzzleData
│   ├── Objects/                 # RoomNode, InteractiveObject, item art
│   ├── Inspection/              # Lamp, Painting, Bookshelf, Drawer, Box, Keypad close-ups
│   ├── UI/                      # GameButton, panels, HUD, inventory, dialogs, particles
│   ├── Art/                     # Procedural art: room, objects, UI, emblem
│   ├── Support/                 # Core helpers (colors, drawing, textures, labels)
│   ├── Resources/               # Audio + PrivacyInfo.xcprivacy
│   └── Assets.xcassets          # AppIcon, AccentColor, LaunchBackground
├── Tools/
│   ├── gen_audio.py             # regenerates every sound
│   └── IconTool/main.swift      # renders the 1024 px App Icon
├── store/                       # App Store listing, logo, screenshots
└── PRIVACY.md
```

## Build & run

1. Open `OneRoom.xcodeproj` in Xcode 16 or later.
2. Select the **OneRoom** scheme and an iPhone simulator, then press **Run**.

Command line:

```bash
xcodebuild -project OneRoom.xcodeproj -scheme OneRoom -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

Regenerate assets (optional):

```bash
python3 Tools/gen_audio.py OneRoom/Resources/Audio
```

```bash
swiftc -o /tmp/icontool OneRoom/Art/EmblemArt.swift Tools/IconTool/main.swift && /tmp/icontool OneRoom/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
```

## Uploading to the App Store

1. **Signing** — in the OneRoom target → *Signing & Capabilities*, choose your Team. The bundle ID is `com.oneroom.puzzle.gam`.
2. **App Store Connect** — create a new iOS app with the same bundle ID.
3. **Archive** — in Xcode choose *Any iOS Device (arm64)*, then *Product → Archive*, then *Distribute App → App Store Connect → Upload*.
4. **Listing** — copy the name, subtitle, description, keywords, URLs and review notes from [`store/APP_STORE_LISTING.md`](store/APP_STORE_LISTING.md).
5. **Screenshots** — upload `store/screenshots/iphone-6.9/` (1320×2868), `iphone-6.5/` (1284×2778) and `ipad-13/` (2064×2752).
6. **App Privacy** — answer "Data Not Collected".
7. **Privacy Policy URL** — `https://github.com/Sameer348/One-Room-IOS-Puzzle/blob/main/PRIVACY.md`
8. Choose the build, set the age rating (4+) and price (Free), then submit for review.

Version 1.0, build 1. Increase `CURRENT_PROJECT_VERSION` for each new upload.

## Testing checklist

Tested in the iOS Simulator, Release build. On iPhone 17 Pro: fresh install, new game, every object interaction, the full puzzle chain, wrong drawer and door codes, inventory select / use / inspect, save and resume across relaunch, Reset Progress, the Sound / Music / Haptics toggles, hints, Replay and Continue. On iPad Pro 13-inch: the full puzzle chain, every close-up panel, How To Play, the door sequence and Level Complete.

Not yet verified: small iPhones (SE / mini) on a simulator, and performance on a physical device.

## License

All code, artwork and audio in this repository were created for this project. © 2026 One Room. All rights reserved.
