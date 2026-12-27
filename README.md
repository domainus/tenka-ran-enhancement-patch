# Tenka Ran Enhancement Patch

Enhancement patch for **Tenka Ran RPG** (*Tenkaran* / 天下乱RPG, RPG Maker VX Ace) adding a persistent **Options** menu (`Options.ini`), GPU-accelerated window scaling (`tr_scaler.dll`), live audio sliders, rebindable controls, speaker/quote delineation, gameplay quality-of-life options, and English battle/credits text fixes.

Contains **no game assets**—only standalone source code, a zero-CRT GPU scaler DLL, and a reversible patcher.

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
  - **Classic** and **WASD** presets plus individual keyboard rebinding (movement, Confirm, Cancel/Menu, Dash, Page Up, Page Down / Hide Window, Message Skip) with native gamepad passthrough.
- **Gameplay**
  - **Always Dash**, **Text Speed** (Normal / Fast / Instant), **Message Skip Mode** (Hold / Toggle), **Battle Speed** (`0.75x`–`2.0x`, integrated with XP Style Battle), **Remember Battle Command**, and **Reset All Options**.
- **English Text & Credits Fixes**
  - Fixes inverted/garbled `Vocab` battle message argument order (`ActorLoss`, `ActorDrain`, `EnemyDrain`, `BuffAdd`, `DebuffAdd`, `BuffRemove`, `EnemyNoHit`, `ExpTotal`, `ActorDamage`, `ActorRecovery`, `EnemyRecovery`) and game-over EXP penalty phrasing.
  - Romanizes the remaining Japanese resource/plugin/artist credits in the Staff Roll (`Map016`) and fixes `"patiens"` → `"patients"`.

## Installation

1. Download the latest release ZIP (or clone this repo and run `make` to build `tr_scaler.dll`).
2. Run the patcher against your Tenka Ran game folder (works with both loose `Data/Scripts.rvdata2` and encrypted `Game.rgss3a`):
   ```bash
   python3 apply_patch.py "/path/to/Tenka Ran EN"
   ```
3. Launch `Game.exe` normally.
   - Open **Options** from the Title Screen, the in-game menu, or anytime via **F10**.
   - Press **F11** anytime to toggle Windowed Fullscreen.

## Uninstall / Restore

To restore the exact original `Data/Scripts.rvdata2` (or `Game.rgss3a`) byte for byte and remove `tr_scaler.dll`:

```bash
python3 apply_patch.py --restore "/path/to/Tenka Ran EN"
```

Save files (`Save*.rvdata2`) and `Game.ini` are never modified by the installer.

## Verification

```bash
python3 -m unittest test_patch.py -v
```
