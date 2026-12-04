# Farm but not aura

An indie pixel-art farming and nocturnal base-defense game built in **Godot 4.7**.

Grow crops, ship harvests for gold, construct automated farm & defense machines, and survive escalating nighttime Blob waves across two distinct playable modes.

---

## Download & Play

### Play Instantly in Browser (No Download!)
- **[Play Farm but not aura Online](https://ghostofzenin08.github.io/Farm-but-not-Aura/)** *(Hosted via GitHub Pages from `builds/web/` — works directly in Chrome, Edge, or Firefox!)*

### Windows (PC)
1. Download **[Farm-but-not-Aura-Windows.zip](https://github.com/Ghostofzenin08/Farm-but-not-Aura/raw/main/builds/windows/Farm-but-not-Aura-Windows.zip)** (~41 MB).
2. Extract the `.zip` folder anywhere on your PC.
3. Double-click **`Farm-but-not-Aura.exe`** to play! *(You can switch between **WASD** and **Arrow Keys** right on the Main Menu.)*

### Android (Mobile)
1. Download **[Farm-but-not-Aura.apk](https://github.com/Ghostofzenin08/Farm-but-not-Aura/raw/main/builds/android/Farm-but-not-Aura.apk)** (~60 MB) on your Android phone.
2. Tap the downloaded `.apk` file and allow **"Install from unknown sources"** if prompted.
3. Launch the game and play using the built-in **on-screen Touch Controls** (Left D-Pad + `ACT`, `TOOL`, `SEED`, `BUILD`, `EAT`, `GEAR`, and `II` Pause).

---

## Game Modes

Select your preferred playstyle from the Main Menu when starting a new farm:

- **Automation Defense Mode**: Strategic base-building focus. Nighttime defense is handled by automated Scarecrow turrets, Fences, and Spiked Barricades while Blobs ignore the player and target crops.
- **Active Combat Mode**: Action-brawler hybrid. Blobs actively stalk and attack the player; wield your sword directly alongside your machines to earn gold bounties and resource drops.

---

## Controls & Keybindings

| Key | Action |
| :--- | :--- |
| `W A S D` / Arrow Keys | Move farmer |
| `Space` | Use equipped tool / Interact with villagers, shipping bin, & bed |
| `Q` / `E` | Cycle equipped tools (Hoe, Water Can, Seeds, Axe, Sword, Fish) |
| `C` | Cycle seed type when Seeds are equipped |
| `F` | Eat an Apple (`+25 Energy`) |
| `M` | Toggle / cycle machine blueprints |
| `U` | Open **Machine & Gear Workshop** (inspect/repair/upgrade nearby machine or upgrade tools) |
| `H` | Toggle the in-game **Farmer's Handbook** |
| `Esc` | Pause menu / close active modal |

---

## Upgrades, Waves & Progression

- **Wooden Fence → Spiked Barricade**: Place fences for `2 Wood`; repair (`+4 HP` for `1 Wood`) or upgrade (`4 Wood`) to reflect contact recoil damage onto attacking Blobs.
- **Scarecrow → Dual-Cannon Turret**: Upgrade for `25 Gold` to fire twin brass volleys at higher fire rates.
- **Sprinkler → Fertilizer Sprinkler**: Upgrade for `25 Gold` to water a `5×5` area and infuse crops with a growth boost.
- **Farmer Gear Upgrades**:
  - **Tempered Sword T2** (`30 Gold`, `3 Wood`): `+1` melee damage and wider slash reach (`46px`).
  - **Steel Hoe & Can T2** (`25 Gold`, `2 Wood`): 2-tile tilling/watering reach and `+1` bonus crop yield on harvest.
- **Night Waves & Bosses**: Survive **Dusk Warning**, **Midnight Surge**, and **Dawn Repel**. Starting Day 2+, **Speed Crawlers** appear; Day 4+ introduces **Armored Brutes**; every 5th night spawns a **Gargantuan Boss**.
- **Night Defense Streak**: Ending a night with zero crops lost grants an escalating Gold bonus in the Morning Report.

---

## Running Automated Tests

Run the full headless test suite with Godot 4.7.2:

```powershell
& "D:\EREN\Godot_v4.7.2-stable_win64_console.exe" --headless --path "." "res://tests/test_scene.tscn"
```

---

## Exporting Release Builds

Export presets are configured in `export_presets.cfg` for **Windows Desktop**, **Web**, and **Android**.

```powershell
& "D:\EREN\Godot_v4.7.2-stable_win64_console.exe" --headless --path "." --export-release "Windows Desktop" "builds/windows/Farm-but-not-Aura.exe"
```
