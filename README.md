# Tenka Ran Enhancement Patch

Enhancement patch for **Tenka Ran RPG** (*Tenkaran* / 天下乱RPG, RPG Maker VX Ace) adding a persistent **Options** menu (`Options.ini`), GPU-accelerated window scaling (`tr_scaler.dll`), live audio sliders, rebindable controls, speaker/quote delineation, gameplay quality-of-life options, and English battle/credits text fixes.

Contains **no game assets**—only standalone source code, a zero-CRT GPU scaler DLL, and a reversible patcher.

**Graphics → OLED Mode** turns near-black map tiles, panoramas and battle backgrounds true black. It preserves transparency, window colors and opacity.

## Features

- **Graphics & Display**
  - **Display Mode:** Windowed, Borderless, Windowed Fullscreen (`F11` hotkey), and Fullscreen (uses Wine/Proton-safe topmost borderless monitor-fill under Wine/Proton to avoid RGSS3's `Alt+Enter` deadlock; native `Alt+Enter` on Windows).
  - **Resolution:** Native `544×416 (1x)` through `2560×1440 (16:9)` plus `Fit Screen`.
  - **GPU-Accelerated Scaling (`tr_scaler.dll`):** Zero-CRT native Direct3D 9 (DXVK Vulkan on Proton/SteamOS) primary backend, OpenGL 1.2+ secondary backend, and automatic GDI fallback. Supports **Keep Native** (`544×416` aspect) / **Stretch** and **Smooth** (bilinear) / **Sharp** (pixel-art) filtering at locked 60 FPS up to 1440p/4K.
  - **Window & Dialogue Polish:** Resizable Window, Always on Top, Screen Brightness (`-40%` to `+40%`), Window Opacity (`50%` to `100%`), Window Theme, Font Style, **Speaker Style** (`Name Box` floating speaker plate, `Header + Rule` with face-portrait-aware divider, or `Default`), **Dialogue Quotes** (`English ("...")`, `Japanese (「...」)`, or `Off`), Screen Shake toggle, Screen Flash toggle, and FPS Counter.
- **Audio**
  - Live **Master**, **Music (BGM)**, **Ambience (BGS)**, **Fanfares (ME)**, and **Sound Effects (SE)** sliders (`0%–100%`), **Mute All Audio**, and **Mute When Unfocused**.
  - Imports existing `Game.ini` `[AudioVol]` settings on first run and bypasses `HZM_VXA::AudioVol`'s extra multiplier to prevent double-scaling.
- **Controls**
  - **Keyboard:** **Classic** and **WASD** presets plus individual key rebinding (movement, Confirm, Cancel/Menu, Dash, Page Up, Page Down / Hide Window, Message Skip).
  - **Controller (XInput):** **Xbox (A=OK)** and **Nintendo (B=OK)** presets plus live per-action button rebinding (Confirm, Cancel/Menu, Dash, Page Up, Page Down / Hide Window, Message Skip, Options Menu, Fullscreen Toggle) with conflict swapping and `[Gamepad]` persistence in `Options.ini` (plus automatic fallback for non-XInput controllers).
- **Gameplay**
  - **Always Dash**, **Text Speed** (Normal / Fast / Instant), **Message Skip Mode** (Hold / Toggle), **Battle Speed** (`0.75x`–`2.0x`, integrated with XP Style Battle), **Remember Battle Command**, and **Reset All Options**.
- **English Text & Credits Fixes**
  - Fixes inverted/garbled `Vocab` battle message argument order (`ActorLoss`, `ActorDrain`, `EnemyDrain`, `BuffAdd`, `DebuffAdd`, `BuffRemove`, `EnemyNoHit`, `ExpTotal`, `ActorDamage`, `ActorRecovery`, `EnemyRecovery`) and game-over EXP penalty phrasing.
  - Romanizes the remaining Japanese resource/plugin/artist credits in the Staff Roll (`Map016`) and fixes `"patiens"` → `"patients"`.

## Installation (Drag & Drop)

1. Download `TenkaRan-Enhancement-Patch-v0.2.5-DragAndDrop.zip` from the [latest release](https://github.com/domainus/tenka-ran-enhancement-patch/releases/latest).
2. Extract all files directly into your Tenka Ran folder (beside `Game.exe`), overwriting `Game.ini` when prompted.
3. Launch `Game.exe` normally — no Python or Proton launch options required (`tr_scaler.dll` proxies `System\RGSS301.dll` and loads `tr_options.rb` at startup without modifying `Data/Scripts.rvdata2`).
   - Open **Options** from the Title Screen, the in-game menu, or anytime via **F10**.
   - Press **F11** anytime to toggle Windowed Fullscreen.

## Uninstall

Edit `Game.ini` and change `library =tr_scaler.dll` back to `library =System\RGSS301.dll` (and optionally delete `tr_scaler.dll`, `tr_options.rb`, and `Options.ini`). Save files (`Save*.rvdata2`) and `Data/Scripts.rvdata2` are never modified.

> **Alternative (CLI installer):** If you prefer to inject into `Data/Scripts.rvdata2` or `Game.rgss3a` without touching `Game.ini`, run `python3 apply_patch.py "/path/to/Tenka Ran EN"` (reversible via `--restore`).

## Verification

```bash
python3 -m unittest test_patch.py -v
```
