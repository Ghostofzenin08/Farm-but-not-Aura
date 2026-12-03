# Farm but not aura

An indie pixel-art farming and nocturnal base-defense game built in **Godot 4.7**.

Grow crops, ship harvests for gold, construct automated farm & defense machines, and survive escalating nighttime Blob waves across two distinct playable modes.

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
