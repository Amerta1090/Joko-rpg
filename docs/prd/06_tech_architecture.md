# 06 — Technical Architecture (Godot 4.8 + Android CLI)

## 1. Environment & Toolchain Terverifikasi
Berdasarkan pemeriksaan mesin lokal:
- **Engine:** `godot` `4.8.stable` (`/usr/bin/godot`) — mendukung headless CLI (`--headless`), ekspor Android, dan unit/smoke test script.
- **Android Toolchain:** `adb`, `java`, `~/Android/platform-tools`, `~/Android/cmdline-tools/latest/bin`.
- **Asset Pipeline Tools:** `python3`, `convert`/`magick` (ImageMagick), `ffmpeg`.

## 2. Struktur Folder Proyek
```text
jokoKanthil/
├── docs/                   # PRD modular & Sprint Plans (repo ini)
├── tools/
│   └── pixel_pipeline/     # Script Python quantize, palette lock, sprite assembler, QA validator
├── game/                   # Root project Godot (project.godot di sini)
│   ├── project.godot
│   ├── export_presets.cfg  # Preset Android Debug & Release
│   ├── autoloads/          # GameState, TimeManager, AudioManager, SceneRouter, SaveManager
│   ├── data/               # Custom Resource (.tres) — data-driven!
│   │   ├── characters/     # majid.tres, khoirul.tres, aan.tres, agung.tres
│   │   ├── skills/         # skill_asdos_lecture.tres, skill_aku_krunguuu.tres, ...
│   │   ├── enemies/        # tukang_sayur.tres, bike_thief.tres, pak_joko_p1.tres, ...
│   │   ├── items/          # soto_simbok.tres, nasi_kotak_suci.tres, ...
│   │   └── dialogues/      # JSON/Resource skrip dialog per chapter & waktu
│   ├── scenes/
│   │   ├── overworld/      # kontrakan.tscn, amikom.tscn, soto_simbok.tscn, maguwo.tscn, ...
│   │   ├── dungeons/       # ch1_alley.tscn, ch2_lab.tscn, ch3_labyrinth.tscn, ...
│   │   ├── battle/         # battle_scene.tscn, battler_node.tscn, keroyokan_cutin.tscn
│   │   └── ui/             # hud.tscn, touch_controls.tscn, dialogue_box.tscn, world_map.tscn
│   ├── scripts/
│   │   ├── combat/         # combat_state_machine.gd, damage_calc.gd, ai_controller.gd
│   │   ├── resources/      # CharacterData.gd, SkillData.gd, EnemyData.gd, ItemData.gd
│   │   └── overworld/      # player_controller.gd, npc_interactable.gd
│   ├── assets/
│   │   ├── sprites/        # Hasil bersih dari tools/pixel_pipeline/
│   │   ├── portraits/      # 64x64 pixel portraits
│   │   ├── tilesets/       # 16x16 tilesets
│   │   ├── shaders/        # hit_flash.gdshader, lantern_flicker.gdshader, outline.gdshader
│   │   └── audio/          # bgm/ & sfx/
│   └── tests/              # Headless GDScript smoke/unit tests (damage, One More, Save/Load)
```

## 3. Arsitektur Data-Driven (Custom `Resource`)
Semua karakter, skill, musuh, item, dan Social Link didefinisikan sebagai subclass `Resource` ber-tipe statis (`class_name CharacterData extends Resource`), disimpan sebagai `.tres`.
- **Keuntungan:** Menambah chapter/musuh/skill baru tidak perlu mengubah kode inti combat; mudah diuji lewat CLI headless.

## 4. Autoload Singletons (Minimal & Terpisah Tanggung Jawabnya)
1. `GameState`: Menyimpan kondisi party aktif (HP/SP/XP/Equipment/Stance), inventory, RpG, flags cerita (`chapter`, `jeremy_stolen`, `lamp_replaced`, `social_ranks`).
2. `TimeManager`: Mengelola fase waktu (`SUBUH_PAGI`, `SIANG`, `SORE_MAGRIB`, `MALAM`) & hari siklus (termasuk flag `is_jumat` untuk Masjid Terbaik) dan memancarkan signal `time_changed`.
3. `SceneRouter`: Transisi fade/cut antar Overworld, Dungeon, dan Battle Scene (menyimpan posisi terakhir pemain di overworld sebelum masuk battle).
4. `AudioManager`: Crossfade BGM + pool SFX di bus `BGM`/`SFX`/`UI`.
5. `SaveManager`: Serialisasi `GameState` + `TimeManager` secara atomic ke `user://saves/slot_N.json`.

## 5. Workflow CLI & Android Testing
- **Validasi sintaks & Headless Test:**
  ```bash
  godot --headless --path game --script res://tests/run_tests.gd
  ```
- **Export Debug APK (CLI):**
  ```bash
  godot --headless --path game --export-debug "Android" ../build/joko_kanthil_debug.apk
  ```
- **Install & Launch ke HP via ADB:**
  ```bash
  adb install -r build/joko_kanthil_debug.apk
  ```
- **Renderer Android:** Gunakan **Compatibility (`gl_compatibility`)** di Godot 4.8 — paling stabil, hemat baterai, dan 100% optimal untuk game 2D pixel art di semua HP Android mid-to-low range.
