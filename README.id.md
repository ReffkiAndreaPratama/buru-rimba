# BURU: Pemburu Rimba

![Godot](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Desktop-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

Game aksi-petualangan **top-down 2D pixel art** bergaya *Monster Hunter*, dibuat dengan **Godot 4.7.2**.
Berburu monster, kumpulkan material, craft senjata, hadapi monster yang lebih kuat.
Dirancang **mobile-first** (Android/iOS, landscape) dan tetap nyaman di desktop.

![Judul](shots/title.png)
![Berburu](shots/hunt.png)

> Plan lengkap pengembangan ada di [`PLAN.md`](PLAN.md).

---

## Status saat ini (vertical slice)

- [x] Player: gerak 8 arah, combo serangan, dodge ber-i-frame, stamina, hurt, kamera + screen shake
- [x] Senjata: Pedang Besar, Pedang & Perisai, Palu, Panah (proyektil jarak jauh)
- [x] Monster: AI state machine (roam, chase, telegraph, charge, stagger, enrage, mati)
- [x] Roster: Babi Raksasa, Kadal Purba, Kadal Bara, dan boss Naga Akar (serangan proyektil)
- [x] 4 tema area: Rimba Hijau, Rawa Kabut, Gua Bara, Sarang Akar
- [x] Arena berburu: tilemap, properti, dinding, titik panen, HUD, alur hasil buruan
- [x] Desa hub: papan quest, pandai besi (craft & equip senjata, upgrade armor), tungku (simpan)
- [x] Progres & save JSON (`user://save.json`)
- [x] Kontrol sentuh: joystick virtual + tombol aksi multi-touch
- [x] Audio prosedural (SFX disintesis saat runtime, tanpa file audio)
- [x] Aset pixel art buatan sendiri via generator GDScript
- [x] Partikel hit, damage number, hitstop, screen shake
- [x] Jebakan (monster terjerat 3 dtk) & bom area, minimap, upgrade tas ramuan
- [x] Menu utama beranimasi + intro sinematik singkat (bisa dilewati)
- [x] Menu lengkap: Cara Main, Pengaturan (volume, layar penuh), Kredit
- [x] UI berbingkai emas (Kenney Fantasy UI Borders) + musik latar prosedural
- [x] SFX Kenney (klik UI, langkah kaki, pickup, tebasan) + combat prosedural
- [ ] Armor skills, elemen, trap/bom
- [x] Ekspor APK Android (debug, arm64) - optimasi perangkat & rilis menyusul

## Kontrol

| Aksi | Keyboard | Gamepad | Mobile |
|---|---|---|---|
| Gerak | WASD / Arrow | D-Pad | Joystick kiri |
| Serang | J | A | Tombol pedang |
| Hindar | K / Space | B | Tombol hindar |
| Interaksi | E / F | X | Tombol tangan |
| Ramuan | Q | Y | Tombol ramuan |
| Jebakan | T | LB | Tombol jebakan |
| Bom | B | RB | Tombol bom |
| Jeda | Esc | Start | Tombol II |

## Menjalankan

```powershell
# buka editor
godot --path .

# langsung main
godot --path . --main-pack .
```

Ganti `godot` dengan path lengkap binary Godot jika tidak ada di `PATH`
(di Windows misalnya `D:\Godot\Godot_v4.7.2-stable_win64.exe`).
Atau buka folder ini di Godot Editor (Import -> pilih `project.godot`) lalu tekan F5.

## Alat pengembangan

```powershell
# regenerasi semua sprite dari peta ASCII
godot --headless --path . --script res://tools/generate_sprites.gd

# smoke test end-to-end (arena -> bunuh monster -> hasil)
godot --headless --path . res://tools/smoke_test.tscn

# uji panel UI desa & crafting
godot --headless --path . res://tools/ui_test.tscn
```

Kedua scene uji mencetak `PASS` dan keluar dengan kode 0 jika berhasil.

## Struktur

```
buru-rimba/
  PLAN.md                  # game plan lengkap
  project.godot
  assets/sprites/          # PNG hasil generator (buatan sendiri)
  scenes/                  # title, village, hunt_world, results, actors, ui
  scripts/
    autoload/              # game_state.gd (progres/save), audio_manager.gd (SFX prosedural)
    actors/                # player.gd, monster_base.gd
    world/                 # hunt_world.gd, village.gd, interactable.gd
    ui/                    # hud.gd, touch_controls.gd, title.gd, results.gd
    fx/                    # shake_camera.gd
  tools/                   # generate_sprites.gd, smoke_test, ui_test
```

## Ekspor Android (APK)

Toolchain sudah terpasang lokal di `.toolchain/` (JDK 17 + Android SDK, ~1,4 GB, tidak ikut di-commit dan boleh dihapus kapan saja):

```powershell
godot --headless --path . --export-debug "Android" "build/buru-rimba.apk"
```

Hasil: `build/buru-rimba.apk` (arm64-v8a, ditandatangani debug, siap dipasang di HP lewat sideloading).
Preset ekspor ada di `export_presets.cfg` (package `com.bururimba.game`).

Untuk Google Play: buat release keystore sendiri, isi opsi `keystore/release*` di `export_presets.cfg`, lalu ekspor dengan `--export-release`.

Detail lengkap ada di [`PLAN.md`](PLAN.md) bagian 12.

## Kredit

Aset pihak ketiga dan lisensinya ada di [`CREDITS.md`](CREDITS.md) (aset CC0 Kenney, audio prosedural, sprite hasil generator sendiri).

## Lisensi

MIT - lihat [LICENSE](LICENSE). Aset pihak ketiga tetap memakai lisensinya masing-masing (lihat Kredit).
