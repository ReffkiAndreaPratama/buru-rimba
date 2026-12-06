# Kredit & Lisensi Aset

## Aset visual buatan sendiri
Sprite karakter, monster, tile, dan ikon di `assets/sprites/` **dibuat sendiri** untuk project ini
melalui `tools/generate_sprites.gd` (peta ASCII + palet warna yang didefinisikan di skrip tersebut).

## Aset publik CC0 (Kenney - https://kenney.nl)
Disimpan di `assets/external/` dan `assets/audio/`:

| Paket | Dipakai untuk |
|---|---|
| Tiny Town | tile lingkungan desa/town |
| Tiny Dungeon | tile lingkungan dungeon |
| Fantasy UI Borders | bingkai panel UI (menu, panel desa, jeda, hasil) |
| RPG Audio | SFX klik UI, langkah kaki, pickup, tebasan |
| Roguelike/RPG Pack | spritesheet tambahan |

Lisensi: **Creative Commons Zero (CC0)** - bebas dipakai untuk proyek pribadi maupun komersial.
Kredit untuk Kenney (kenney.nl) disertakan dengan senang hati.

## Audio
- SFX combat: disintesis prosedural (`scripts/autoload/audio_manager.gd`).
- Musik latar: disintesis prosedural (loop ambient pad + arpeggio).

## Ikon aplikasi
`icon.png` dihasilkan oleh generator yang sama.

## Engine
Godot Engine 4.7.2 - MIT License - https://godotengine.org
