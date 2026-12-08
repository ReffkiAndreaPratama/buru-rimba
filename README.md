# BURU: Pemburu Rimba

![Godot](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Desktop-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

A **top-down 2D pixel-art action-adventure** in the spirit of *Monster Hunter*, made with **Godot 4.7.2**.
Hunt monsters, gather materials, craft weapons, and face stronger monsters.
Designed **mobile-first** (Android/iOS, landscape) while staying comfortable on desktop.

![Title](shots/title.png)
![Hunt](shots/hunt.png)

> The full development plan is in [`PLAN.md`](PLAN.md).

---

## Current status (vertical slice)

- [x] Player: 8-direction movement, attack combo, i-frame dodge, stamina, hurt, camera + screen shake
- [x] Weapons: Great Sword, Sword & Shield, Hammer, Bow (ranged projectile)
- [x] Monsters: AI state machine (roam, chase, telegraph, charge, stagger, enrage, death)
- [x] Roster: Giant Boar, Ancient Lizard, Ember Lizard, and the Root Dragon boss (projectile attacks)
- [x] 4 area themes: Green Rimba, Mist Swamp, Ember Cave, Root Nest
- [x] Hunt arena: tilemap, props, walls, harvest points, HUD, hunt results flow
- [x] Village hub: quest board, blacksmith (craft & equip weapons, armor upgrades), forge (save)
- [x] Progression & JSON save (`user://save.json`)
- [x] Touch controls: virtual joystick + multi-touch action buttons
- [x] Procedural audio (SFX synthesized at runtime, no audio files)
- [x] Custom pixel art assets via a GDScript generator
- [x] Hit particles, damage numbers, hitstop, screen shake
- [x] Traps (monster snared for 3 s) & area bombs, minimap, potion bag upgrade
- [x] Animated main menu + short cinematic intro (skippable)
- [x] Full menu: How to Play, Settings (volume, fullscreen), Credits
- [x] Gold-framed UI (Kenney Fantasy UI Borders) + procedural background music
- [x] Kenney SFX (UI clicks, footsteps, pickup, slashes) + procedural combat sounds
- [ ] Armor skills, elements, trap/bomb
- [x] Android APK export (debug, arm64) + release-signed APK (v1.0) — see RELEASE.md for Play Store steps

## Controls

| Action | Keyboard | Gamepad | Mobile |
|---|---|---|---|
| Move | WASD / Arrow | D-Pad | Left joystick |
| Attack | J | A | Sword button |
| Dodge | K / Space | B | Dodge button |
| Interact | E / F | X | Hand button |
| Potion | Q | Y | Potion button |
| Trap | T | LB | Trap button |
| Bomb | B | RB | Bomb button |
| Pause | Esc | Start | II button |

## Running

```powershell
# open the editor
godot --path .

# play directly
godot --path . --main-pack .
```

Replace `godot` with the full path to your Godot binary if it is not on `PATH`
(on Windows, for example, `D:\Godot\Godot_v4.7.2-stable_win64.exe`).
Or open this folder in the Godot editor (Import -> select `project.godot`) and press F5.

## Development tools

```powershell
# regenerate all sprites from ASCII maps
godot --headless --path . --script res://tools/generate_sprites.gd

# end-to-end smoke test (arena -> kill monster -> results)
godot --headless --path . res://tools/smoke_test.tscn

# test the village UI panels & crafting
godot --headless --path . res://tools/ui_test.tscn
```

Both test scenes print `PASS` and exit with code 0 when they succeed.

## Structure

```
buru-rimba/
  PLAN.md                  # full game plan
  project.godot
  assets/sprites/          # PNG output of the generator (made in-house)
  scenes/                  # title, village, hunt_world, results, actors, ui
  scripts/
    autoload/              # game_state.gd (progress/save), audio_manager.gd (procedural SFX)
    actors/                # player.gd, monster_base.gd
    world/                 # hunt_world.gd, village.gd, interactable.gd
    ui/                    # hud.gd, touch_controls.gd, title.gd, results.gd
    fx/                    # shake_camera.gd
  tools/                   # generate_sprites.gd, smoke_test, ui_test
```

## Android export (APK)

The toolchain is installed locally in `.toolchain/` (JDK 17 + Android SDK, ~1.4 GB, not committed and safe to delete):

```powershell
godot --headless --path . --export-debug "Android" "build/buru-rimba.apk"
```

Result: `build/buru-rimba.apk` (arm64-v8a, debug-signed, ready to sideload on a phone).
The export preset lives in `export_presets.cfg` (package `com.bururimba.game`).

Release build (signed with the project's own release keystore in `.toolchain/release.keystore`, alias `buru`; credentials in `.toolchain/release-signing.txt` — back it up somewhere private!):

```powershell
godot --headless --path . --export-release "Android" "build/buru-rimba-release.apk"
```

Result: `build/buru-rimba-release.apk` (v1.0, release-signed, verified with `apksigner`). Before uploading to Google Play you still need an AAB export and the Play Console listing steps — see [`RELEASE.md`](RELEASE.md).

Full details are in section 12 of [`PLAN.md`](PLAN.md).

## Credits

Third-party assets and their licenses are listed in [`CREDITS.md`](CREDITS.md) (Kenney CC0 assets, procedural audio, in-house generated sprites).

## License

MIT - see [LICENSE](LICENSE). Third-party assets keep their own licenses (see Credits).
