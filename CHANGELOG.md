# Changelog

All notable changes to BURU: Pemburu Rimba are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project uses [Semantic Versioning](https://semver.org/).

## [1.2.0] - 2026-12-06

### Added

- Arena layout variants driven by the quest `layout` field:
  - `rawa` (swamp): bigger pond, fewer trees, more bushes.
  - `sesak` (cramped): rock clusters, denser props, fewer trees.
- Rawa Kabut quests use the swamp layout; Gua Bara and Sarang Akar quests use
  the cramped layout.

## [1.1.0] - 2026-12-06

### Added

- Weapon upgrade system: each weapon can reach Lv.3 (+25% damage per level),
  with material costs shown in the blacksmith panel.
- Upgrade button in the craft panel; the equipped weapon damage now uses the
  upgraded value (arrows included).
- Weapon levels are saved and loaded with the game.

### Changed

- UI test now also checks the upgrade flow.

## [1.0.0] - 2026-12-06

### Added

- First public release of the vertical slice.
- Player combat: 8-direction movement, attack combos, i-frame dodge, stamina and hurt states.
- Four weapons: Great Sword, Sword & Shield, Hammer and Bow.
- Four monsters including the Naga Akar boss, driven by a full AI state machine.
- Four area themes, hunt arenas, a village hub, quest board, blacksmith crafting and JSON saves.
- Touch controls, procedural SFX and music, hit particles, minimap, traps and bombs.
- Android debug APK export (arm64).
- English and Indonesian READMEs, MIT license, changelog, credits and Godot lint CI.
