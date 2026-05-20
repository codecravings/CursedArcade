# Cursed Arcade 💀🎮✨

> 🌀 make absurd customizable meme games in seconds. share the chaos. 🔥

Cursed Arcade is a **Flutter + Flame** mini-game maker. Pick a template, slap
your own face / voice notes / a friend's selfie / an air-horn onto it, smash
**PLAY**, and out pops a playable cursed mini-game ready for the group chat. 📲💥

This repo is the **MVP foundation** — fully wired UI, 4 working game templates,
runtime asset injection, a viral chaos engine, share sheet, and local presets.

---

## 🚀 1. Run it

```bash
# from the project root
flutter create .                 # scaffold ios/, android/, etc. (one time)
flutter pub get
open -a Simulator                # launch iOS simulator
flutter run                      # 🪄
```

You need **Flutter `>=3.22`**, **Dart `>=3.3`**, **Xcode 15+** for iOS.

> ⚠️ `flutter create .` is needed once because this repo ships only the
> Dart/Flutter source. It will not overwrite `lib/`, `pubspec.yaml`, or
> `assets/`.

### 📱 iOS Info.plist additions

After `flutter create .`, open `ios/Runner/Info.plist` and add the keys
below — they're required so users can pick photos, take selfies, and pick
audio files:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Cursed Arcade uses your photos to turn them into playable mini-games.</string>
<key>NSCameraUsageDescription</key>
<string>Snap a face to use as a character.</string>
<key>NSMicrophoneUsageDescription</key>
<string>Record voice memos to use as in-game sounds.</string>
```

`share_plus` needs nothing extra on iOS. `audioplayers` works out-of-the-box. 🎧

---

## 🧱 2. Architecture

```
lib/
├── main.dart                # entry; SystemChrome, storage init
├── app.dart                 # MaterialApp + theme + onboarding gate
│
├── core/                    # 🧰 zero-deps utilities
│   ├── theme/               # palette + ThemeData
│   ├── constants/           # strings + game tuning knobs
│   ├── router/              # Cupertino-style named routes
│   └── utils/               # haptics + image decode helpers
│
├── data/                    # 💾 state, persistence, IO
│   ├── models/              # GameTemplate, GamePreset, AssetSlot
│   ├── services/            # StorageService, AssetService, ShareService
│   ├── repositories/        # PresetRepository (JSON over SharedPrefs)
│   └── providers/           # Riverpod controllers
│
├── features/                # 🎨 Flutter UI screens (1 dir per feature)
│   ├── onboarding/
│   ├── home/                # template picker + recent creations
│   ├── customize/           # asset slot pickers + vibe meter
│   ├── presets/             # saved creations list
│   └── settings/
│
├── games/                   # 🕹️ Flame layer
│   ├── base/                # CursedGame base + screen host
│   ├── managers/            # SpriteManager, AudioManager, ChaosManager, ScoreManager
│   ├── components/          # shared Flame components (bg, meme text)
│   ├── effects/             # death/win bursts
│   ├── overlays/            # HUD, pause, gameover (Flutter on top of Flame)
│   ├── flappy/              # 🐤
│   ├── platformer/          # 🏃
│   ├── runner/              # 🏎️
│   └── match3/              # 💎
│
└── widgets/                 # 🧩 shared UI bits (CursedButton, GradientScaffold)

assets/
├── images/defaults/         # bundled fallbacks (you can ship a few here)
└── sounds/defaults/         # bundled fallbacks
```

### 🤔 Why these choices

| Decision | Reason |
| --- | --- |
| 🦋 **Flutter + Flame** | Single iOS+Android codebase, Flame gives us a tiny game loop without a full engine. |
| 🌊 **Riverpod 2** | Reactive settings/presets without Bloc boilerplate; game runtime stays in plain Dart for perf. |
| 🗃️ **JSON over SharedPreferences** | Preset count is tiny (<1k). No ORM, no migrations, no schema files. |
| 🔊 **`audioplayers` (not `flame_audio`)** | Works the same way for bundled assets *and* device file paths — user-picked sounds Just Work. |
| 🏗️ **One `CursedGame` base** | Asset injection, chaos events, scoring, and overlays are written once. Adding a 5th template is ~150 LoC. |
| 📴 **Local-first** | Zero backend until we need leaderboards. Faster iteration, cheaper, no signup friction. |
| 🎯 **Components added directly to `game`** | Bypasses the default camera transform so screen coordinates "just work" for fixed-screen vertical games. |
| 📐 **Flutter overlays for HUD / pause / pad** | Native scroll views, native fonts, native gestures — better than reimplementing in Flame. |

### 🌀 The Chaos Engine

`ChaosManager` is the secret sauce. Every few seconds it picks a random
absurd event — meme-text pop, border flash, white flash, air-horn — with
frequency scaling to:

1. 🎚️ **User's chaos slider** in settings (sleepy → unhinged)
2. 🏆 **Score milestones** (boost on every breakpoint)

This is what makes screenshots different every time, which is what makes them
shareable. The whole engine is ~100 LoC in `chaos_manager.dart`.

### 🪄 Asset injection pipeline

```
User picks image → image_picker → AssetService copies file →
stable path stored on GamePreset → SpriteManager.load() decodes
File → ui.Image → Sprite → SpriteComponent renders.
```

Audio takes the same path but lands in `AudioManager`, which pools 4
`AudioPlayer` instances so overlapping flap + meme + tap sounds don't
fight for a single channel.

---

## ✅ 3. Feature checklist

### 🟢 MVP (this repo)
- 🎮 4 game templates: Flappy, Platformer, Runner, Match-3
- 🖼️ Runtime sprite / audio / background injection
- 💬 Custom meme text overlays + death catchphrases
- 👋 Onboarding (3 slides)
- 🃏 Template picker with gradient cards
- 📚 Preset library + recent-plays rail on home
- ⚙️ Settings (sfx, haptics, chaos level, cache clear)
- 🌀 Chaos engine (meme pops, flashes, honks)
- 🔥 Vibe meter ("MAXIMUM AURA 🔥")
- 🏅 Fake achievement system on game over
- 📤 Native share sheet w/ screenshot of game-over screen
- 🏆 High score tracking per preset

### 🟡 v1.1 — short list
- 📦 Bundled "starter" image + sound packs (so empty users get instant fun)
- 🎞️ Video clip export (replace screenshot with 5-sec MP4)
- 💧 Watermark on shared screenshots (with app store deeplink)
- 📆 "Cursed of the day" daily challenge preset
- 💀 More death/win effect variants

### 🔵 v1.5 — monetization
- 💎 **Premium meme packs**: pre-built sprite/audio bundles (one-tap apply)
  - e.g. "Sigma Pack", "Brainrot Vol 1"
- 🛠️ **Creator Mode**: lets users publish a preset; small revenue share
- 🪙 Single optional subscription: unlocks all packs + watermark removal
- 🍎 StoreKit 2 integration (no third-party SDK)

### 🟣 v2 — social
- ☁️ Cloud preset sharing (Firebase or Supabase)
- 🤝 Friends list + send-a-preset deeplink
- 📊 Daily leaderboard
- 🎵 TikTok intent on Android, native share on iOS

---

## 🏪 4. App Store strategy

- 🎨 **All bundled assets are original** — no Mario, no Pikachu, no Candy
  Crush tiles. Defaults are abstract emoji + colors. User-uploaded content
  is governed by your TOS.
- 🔐 iOS permissions are minimal and friendly (photo / camera / mic). Each
  has plain-English Info.plist copy.
- 📱 App launches in **portrait only**, full-screen edge-to-edge — gives the
  TikTok-y vertical-stage feel reviewers expect for a viral app.
- ⚡ Tested for smooth 60 FPS on iPhone 13+. Game-loop allocations kept
  minimal (sprite cache, audio pool, no per-frame `new`).
- 🛡️ **Content moderation**: presets are local-only at MVP, so there's no
  UGC pipeline to moderate yet. When cloud sharing ships in v2, add a
  report button + auto-mute audio review queue.

---

## 🧠 5. Performance & memory notes

- 🖼️ `SpriteManager` caches `ui.Image` per slot per game. On `onRemove()`,
  the cache is cleared so a finished run releases its image references.
- 🔊 `AudioManager` pools 4 `AudioPlayer` instances. They're disposed when
  the game tears down.
- 📷 User-picked photos are downscaled to **1080×1080 @ 88% quality** by
  `image_picker` — keeps memory + decode cost predictable.
- 🍏 All Flutter overlays use `Cupertino` widgets where possible to match
  iOS native gesture timing (zero-latency button feedback).

---

## 🧪 6. Adding a new game template (recipe)

1. ➕ Add a new `GameTemplateType` value (`game_template.dart`).
2. 📇 Append a `GameTemplate` entry to `GameTemplateCatalog.all` with its
   slot definitions.
3. 🆕 Create `lib/games/<name>/<name>_game.dart` extending `CursedGame`.
4. 🔌 Wire it into the switch in `CursedGameScreen._build`.
5. 🎉 Done — it shows up on the home grid, customize screen renders its
   slot list automatically, scoring/chaos/share all work for free.

Total: ~200 LoC for a new game.

---

## 🗺️ 7. Milestone roadmap

| Sprint | Goal |
| --- | --- |
| 🏁 **W1** | Bundle 10 starter sprites + 5 sound packs. Polish onboarding animations. |
| 🎬 **W2** | Implement video-clip export (replay buffer). Add watermark. |
| 🧱 **W3** | Add 2 more templates (Whack-a-mole, Falling tower). |
| 🧪 **W4** | TestFlight beta. Hand to 20 Gen-Z testers. Measure share rate. |
| 📈 **W5** | Iterate based on share rate. Build premium pack purchase flow. |
| 🚀 **W6** | App Store submission. |

---

made with chaos. ship it cursed. 💀🪩🛹
