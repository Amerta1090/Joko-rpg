# Sprint 0 — Foundation, Android CLI & Pixel Art Pipeline

**Baca Sebelum Mulai:** `docs/prd/05_art_audio_and_ui.md`, `docs/prd/06_tech_architecture.md`

## Tujuan
Menyiapkan pondasi proyek Godot 4.8 yang bisa langsung diekspor ke Android APK lewat CLI, serta membangun **Python Pixel Art Pipeline** agar semua aset sejak awal bebas *mixel* dan terkunci pada satu palet.

## Tasks
1. **Inisialisasi Godot 4.8 Project (`game/project.godot`):**
   - Set viewport native `480x270`, stretch mode `viewport`, aspect `keep`, orientasi `landscape`.
   - Set default texture filter `Nearest` & renderer `gl_compatibility`.
   - Buat struktur folder standar (`autoloads/`, `data/`, `scenes/`, `scripts/`, `assets/`, `tests/`).
2. **Setup Autoload Kerangka + Headless Test Runner:**
   - Buat stub `GameState`, `TimeManager`, `SceneRouter`, `AudioManager`, `SaveManager`.
   - Buat `game/tests/run_tests.gd` yang bisa dieksekusi via `godot --headless --path game --script res://tests/run_tests.gd`.
3. **Verifikasi Android Export Pipeline (CLI):**
   - Cek Godot 4.8 export templates & konfigurasi Android SDK/keystore debug.
   - Buat `game/export_presets.cfg` untuk preset `Android`.
   - Uji ekspor `hello_world` scene menjadi `build/joko_kanthil_debug.apk`.
4. **Bangun Hybrid Pixel Art Toolchain (`tools/pixel_pipeline/`):**
   - Definisikan Master Palette (`palette.json` / `.hex`, 32–48 warna).
   - Buat `quantize_sprite.py`: downscale nearest-neighbor/center-sample, hapus background bersih, palette lock, 1px outline opsional.
   - Buat `validate_pixel_art.py`: cek dimensi grid, pastikan alpha hanya `0`/`255`, cek jumlah warna unik.
   - Buat `assemble_chibi.py`: generator cepat sprite modular `16x24` untuk 4 MC (placeholder rapi tapi sudah sesuai warna baju/topi/rambut foto asli).

## Definition of Done
- [ ] `godot --headless --path game --script res://tests/run_tests.gd` keluar dengan exit code `0`.
- [ ] `build/joko_kanthil_debug.apk` berhasil dibangun dari CLI dan terbuka dalam mode Landscape `480x270` di Android/emulator.
- [ ] Pipeline `quantize_sprite.py` + `validate_pixel_art.py` berhasil memproses minimal 1 sampel portrait & 4 sprite dasar MC tanpa mixel.
