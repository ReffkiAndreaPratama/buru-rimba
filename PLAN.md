# BURU: Pemburu Rimba
## Game Plan Lengkap v1.0

Game aksi-petualangan top-down 2D bergaya pixel art, terinspirasi loop inti *Monster Hunter*:
terima quest → berburu monster → kumpulkan material → craft senjata/armor → lawan monster lebih kuat.
Dibuat dengan **Godot 4.7.2**, target utama **Android/iOS (mobile)**, juga desktop.

---

## 1. Identitas Game

| Item | Keputusan |
|---|---|
| Judul | **BURU: Pemburu Rimba** |
| Genre | Action RPG top-down / hunting game |
| Perspektif | Top-down 2D (bukan TPS/FPS agar ringan di mobile) |
| Gaya visual | Pixel art 16×16-ish, palet hangat ala Game Boy Advance |
| Platform | Android (utama), iOS, Windows/Linux desktop |
| Orientasi | Landscape |
| Engine | Godot 4.7.2, renderer **GL Compatibility** (paling aman untuk mobile) |
| Rating target | 10+ (fantasi berburu, tanpa gore) |
| Durasi sesi | 5–15 menit per hunt |

### Nama-nama dunia
- Desa pemain: **Kampung Cakrawala**
- Pandai besi: **Pak Mantri**
- Papan quest: **Papan Buruan**
- Mata uang: **Koin Cakrawala**

---

## 2. Pilar Desain & Referensi

1. **Loop berburu yang memuaskan** → Monster Hunter (loop), Tunic (eksplorasi), Hyper Light Drifter (feel combat), Moonlighter (craft + dungeon).
2. **Ringan di mobile** → 2D top-down, tanpa 3D, tanpa shader berat, target 60 FPS di HP kelas menengah.
3. **Satu tangan pun bisa, dua tangan optimal** → joystick kiri + tombol aksi kanan.
4. **Konten kecil tapi niat** → 3 monster + 1 boss, 4 senjata, 3 area, 1 desa yang hidup.
5. **Tidak ada aset berlisensi abu-abu** → hanya CC0 / buatan sendiri.

---

## 3. Core Loop

```
        ┌──────────────────────────── DESA ────────────────────────────┐
        │  Papan Buruan → ambil quest                                   │
        │  Pandai Besi → craft/upgrade senjata & armor                  │
        │  Tungku → heal, simpan                                              │
        └───────────────────────────────┬──────────────────────────────┘
                                        │
                                   HUNT (map)
                                        │
        kumpulkan bahan → lacak monster → tempur (dodge, combo, trap)
                                        │
                               monster kalah / kabur
                                        │
                     hasil buruan → layar hasil → kembali ke desa
                                        │
                              naik rank → monster baru
```

---

## 4. Sistem Rinci

### 4.1 Player
- Movement 8 arah (top-down), `CharacterBody2D` + `move_and_slide`.
- **HP** (default 100), **Stamina** (default 100, regen 18/detik, delay 1 detik setelah aksi).
- **Dodge roll**: 25 stamina, 0,25 s, i-frame penuh, afterimage trail.
- **Attack combo**: rantai 2–3 hit per senjata, hitbox aktif di frame windup tertentu.
- **Hurt**: knockback + flash + i-frame 0,8 s.
- **Revive**: 1x per hunt di area camp (opsional, phase 2).
- **Interaksi**: tombol kontekstual (panen, buka pintu, carve).

### 4.2 Combat Feel (wajib niat)
- Hitstop 40–70 ms saat hit masuk.
- Screen shake singkat + flash putih di target.
- Damage number melayang, warna kritis beda.
- Knockback ke arah serangan, hit spark partikel.
- Audio prosedural (swing, hit, dodge, roar) dibuat lewat `AudioStreamWAV` di runtime.
- Telegraph musuh jelas: merah + getar sebelum serangan.

### 4.3 Monster
State machine: `IDLE → ROAM → NOTICE → CHASE → WINDUP → ATTACK/CHARGE → RECOVER → (STAGGER) → CHASE`.
- **Part break**: kepala/ekor bisa rusak → material bonus + animasi.
- **Enrage**: HP < 40% → kecepatan +20%, warna mata merah, roar.
- **Flee**: HP < 15% → lari ke sarang, tidur, regen sedikit (pemain harus cepat).
- **Death**: material drop + carve interaction.
- **Weakness element**: Bara / Air / Daun (roster awal, phase 2).

### 4.4 Map / Area
Area hub-and-spoke, 3 zona per map:

| Area | Deskripsi | Monster |
|---|---|---|
| Rimba Hijau | Hutan tutorial, trek lebar | Babi Raksasa |
| Rawa Kabut | Air melambat, kabut tipis | Kadal Purba |
| Gua Bara | Gelap, butuh obor | Kadal Bara |
| Sarang Akar | Arena boss | Naga Akar |

Fitur map: titik panen (tanaman, batu, sarang), jalur monster, area sarang, camp dengan tenda (heal/save).

### 4.5 Item & Inventory
- **Ramuan** (heal 40), **Ramuan Besar** (heal 100), **Stamina Jeli**.
- **Trap Jaring** (monster diam 3 s), **Bom Barel**, **Pelempar Cat** (tandai monster di minimap).
- Material: taring, kulit, sisik, sirip, daging, tumbuhan.
- Inventory sederhana (stack by id), batas 20 slot per hunt.

### 4.6 Crafting & Progression
Pohon senjata per tipe (3 level). Armor 3 set (Rank 1–3) menambah HP/defense.
```
Pedang Besar I → II (butuh taring babi x3) → III (butuh sisik naga x2)
```
Rank pemburu naik setelah total quest selesai; monster rank lebih tinggi terbuka.

### 4.7 Quest
Data-driven dictionary/Resource: id, nama, target monster, jumlah, hadiah material+koin, rank min.
Board menampilkan 3 quest acak per rank. Timer 20 menit (soft).

### 4.8 Save
JSON di `user://save.json`: stats, material, senjata ter-unlock, quest selesai, rank, koin.
Auto-save saat kembali ke desa. Slot tunggal (v1).

### 4.9 Audio
- SFX **dibuat prosedural** (`AudioStreamWAV`): swing, hit, dodge, roar, pickup, UI, fanfare.
- BGM: loop chiptune lembut opsional (phase 2) / file CC0 dari Kenney.
- Bus: Master, SFX, BGM. Slider volume di menu.

---

## 5. Konten v1

### Monster roster
| ID | Nama | Tingkat | Elemen | Material kunci |
|---|---|---|---|---|
| `boar` | Babi Raksasa | Rookie | – | Taring Babi, Kulit Tebal |
| `lizard` | Kadal Purba | Menengah | Air | Sisik Kadal, Ekor Segar |
| `fire_lizard` | Kadal Bara | Menengah | Bara | Sisik Bara, Kantung Api |
| `root_dragon` | Naga Akar (boss) | Apex | Daun | Sirip Akar, Tanduk Naga |

### Senjata v1
| Senjata | Gaya | Damage | Kecepatan | Unlock |
|---|---|---|---|---|
| Pedang Besar | Combo lambat, damage besar | 26 | Lambat | Awal |
| Pedang & Perisai | Cepat, bisa block | 13 | Cepat | Craft |
| Palu | Stagger tinggi | 32 | Sangat lambat | Craft |
| Panah | Jarak jauh | 11 | Sedang | Craft |

### NPC Desa
- **Papan Buruan** – pilih quest.
- **Pak Mantri** (pandai besi) – craft senjata/armor.
- **Tungku** – heal penuh + save.
- **Warga** (dekoratif) – dialog acak tips.

---

## 6. UI/UX & Kontrol Mobile

### HUD Hunt
- Kiri atas: HP bar + Stamina bar.
- Kanan atas: tombol pause + tombol item.
- Bawah kiri: **virtual joystick** (muncul di mana pun disentuh di kuadran kiri, deadzone 12%).
- Bawah kanan: **Serang** (besar), **Hindar**, **Interaksi**, **Item**.
- Tengah atas: HP monster + nama (muncul saat combat).
- Minimap kecil (phase 2).

### Layar
1. **Title** – Mulai/Lanjut, Pengaturan, Keluar.
2. **Desa** – hub walk-around.
3. **Hunt** – gameplay.
4. **Hasil** – sukses/gagal, daftar material.
5. **Pause** – lanjut, pengaturan, kembali ke desa.
6. **Crafting** – panel di desa.

Prinsip: tombol minimal 56×56 dp, kontras tinggi, tidak menutupi area pandang, aman dari notch (safe area).

---

## 7. Arsitektur Teknis Godot

```
buru-rimba/
  project.godot
  icon.png
  assets/
    sprites/            # PNG hasil generator pixel art (buatan sendiri)
    audio/              # (kosong; SFX prosedural dulu)
    external/           # aset CC0 pihak ketiga (Kenney dll, opsional)
  data/                 # (phase 2) .tres data-driven
  scenes/
    title.tscn
    village.tscn
    hunt_world.tscn
    results.tscn
    actors/player.tscn, boar.tscn, lizard.tscn
    ui/hud.tscn, touch_controls.tscn, pause_menu.tscn
  scripts/
    autoload/game_state.gd      # progres, save/load, inventory
    autoload/audio_manager.gd   # SFX prosedural
    actors/player.gd           # state machine player
    actors/monster_base.gd     # state machine monster + AI
    actors/boar.gd, lizard.gd  # pattern khusus
    world/hunt_world.gd        # spawn quest, selesai kalah, hasil
    world/village.gd
    ui/*.gd
  tools/
    generate_sprites.gd        # generator PNG dari peta ASCII (dijalankan headless)
```

### Keputusan teknis kunci
- **Autoload**: `GameState` (progres + save), `Audio` (SFX prosedural).
- **Layer collision 2D**:
  - 1 World, 2 Player, 3 Enemy, 4 PlayerAttack, 5 EnemyAttack, 6 Interact.
- **Data-driven ringan**: dictionary konstanta di `GameState` untuk v1; pindah ke `Resource` custom di phase 2.
- **Scene transition**: `get_tree().change_scene_to_file()` + state via autoload.
- **Renderer**: `gl_compatibility` (mobile), texture filter nearest, pixel snap on.
- **Touch**: `emulate_touch_from_mouse=true` agar bisa dites di desktop.
- **ExportAndroid**: ARM64, keystore debug dulu, lalu release.

---

## 8. Pipeline Aset

### Aset buatan sendiri (utama, langsung dipakai)
Generator GDScript `tools/generate_sprites.gd` menggambar sprite dari peta karakter ASCII + palet:
- Player (idle/walk/attack/hurt), Babi, Kadal, tile rumput/tanah/air, pohon/batu/semak, ikon UI.
- Keuntungan: konsisten, bebas lisensi, mudah diubah, tanpa download.

### Aset publik CC0 (opsional / phase 2)
- **Kenney** – Tiny Dungeon, Tiny Battle, UI Pack, Input Prompts (CC0).
- **OpenGameArt CC0** – tile rumput hutan, sfx alam.
- **Kenney Audio** – UI click, footstep.
Semua masuk `assets/external/` + dicatat pemasok & lisensinya di `CREDITS.md`.

> Catatan: v1 tidak bergantung pada internet; aset publik bisa ditambahkan kapan saja.

---

## 9. Roadmap Milestone

| # | Milestone | Isi | Status |
|---|---|---|---|
| M0 | Fondasi | project.godot, resolusi, input map, layer, autoload | ✅ sesi ini |
| M1 | Player & feel | gerak, dodge, combo, stamina, hurt, kamera | ✅ sesi ini |
| M2 | Monster & AI | state machine, telegraph, charge, stagger, death | ✅ sesi ini |
| M3 | Hunt loop | arena, spawn, HUD, hasil, kembali desa | ✅ sesi ini |
| M4 | Hub & progression | desa, papan quest, craft sederhana, save | ✅ sesi ini |
| M5 | Mobile controls | joystick virtual, tombol aksi, safe area | ✅ sesi ini |
| M6 | Konten roster | Kadal Purba, Kadal Bara, Naga Akar + senjata lain | ✅ sebagian (4 monster inti, panah) |
| M7 | Polish | audio chiptune, partikel, transisi, tuning | ✅ sebagian (musik loop, UI emas, SFX Kenney, intro sinematik) |
| M8 | Mobile export | APK Android, tes di HP, optimasi | ✅ sebagian (APK debug arm64 berhasil diekspor) |
| M9 | Playtest & balance | kurva difficulty, ekonomI, QA | Berikutnya |

---

## 10. Scope v1 vs Post-Launch

**v1 (target):** 4 monster, 4 senjata, 8 quest, 3 area, craft, save, mobile controls, 1 boss.
**Post-launch:** multiplayer co-op (fase jauh), armor skill, elemen, palico/pet, event quest, leaderboard waktu buruan.

---

## 11. Risiko & Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Scope terlalu besar | Tidak selesai | Vertical slice dulu (1 monster end-to-end), baru konten |
| Performa di HP murah | FPS jatuh | Renderer Compatibility, tanpa shader berat, batasi partikel, culling |
| Kontrol sentuh terasa kaku | Game tidak nyaman | Deadzone besar, buffer input, tes emulasi touch di desktop |
| Aset tidak konsisten | Kurang "niat" | Satu generator palet & style untuk semua sprite |
| Lisensi aset | Tidak bisa rilis | Hanya CC0 / buatan sendiri, catat kredit |
| File `.tscn` ditulis manual rawan error | Crash | Validasi headless `--import --quit` tiap batch |

---

## 12. Build & Ekspor Mobile

- Godot 4.7.2 → Project Settings → Export → Android.
- Prasyarat: Android SDK + JDK 17, keystore.
- Setting: ARM64 + ARM32 (opsional), orientasi landscape, immersive mode, fix aspect.
- Target: APK debug untuk tes; AAB untuk Play Store.
- Optimasi: `ETC2/ASTC` texture compression, audio 22 kHz mono, batasi draw call.

---

## 13. Checklist Layak Publish (v0.2)

- [x] Menu utama beranimasi + intro sinematik singkat
- [x] Menu: Cara Main, Pengaturan (volume, layar penuh), Kredit, Hapus Data, Keluar
- [x] UI berbingkai emas konsisten (judul, desa, jeda, hasil)
- [x] Musik latar loop + SFX Kenney + SFX combat prosedural
- [x] Panel ketahanan: pause tidak merusak alur hasil, save tidak korup
- [x] Smoke test 3 varian quest + uji UI otomatis
- [x] Ganti tile lingkungan dengan aset publik Kenney (rumput, pohon, rumah, sumur, pagar, batu, dekorasi gua)
- [ ] Roster konten: 4 monster (Naga Akar boss) - sudah ada
- [ ] Tambah 1-2 area layout kampung dan variasi arena
- [x] Ekspor APK Android debug (arm64) - tes di perangkat & rilis AAB menyusul

## 14. Playtest Checklist

- [ ] Joystick nyaman di layar 6" dan tablet.
- [ ] Tombol Serang tidak menutupi monster saat combat.
- [ ] Dodge punya i-frame yang terasa adil.
- [ ] Telegraph musuh terbaca di layar kecil.
- [ ] 60 FPS di HP kelas menengah (ukur dengan monitor FPS).
- [ ] Save/load tak kehilangan material.
- [ ] Hunt selesai < 10 menit untuk monster rookie.

---

*Dokumen ini hidup: diperbarui setiap milestone.*
