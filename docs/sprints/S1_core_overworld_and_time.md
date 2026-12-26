# Sprint 1 — Core Overworld, Touch Controls, Time Loop & Dialogue

**Baca Sebelum Mulai:** `docs/prd/03_world_and_story.md`, `docs/prd/05_art_audio_and_ui.md`, `docs/prd/06_tech_architecture.md`

## Tujuan
Membangun loop eksplorasi overworld yang nyaman dimainkan di layar sentuh Android, lengkap dengan sistem **Fase Waktu**, **Dialog Box + Portrait**, **Fast-Travel World Map**, dan **Save/Load**.

## Tasks
1. **Overworld Player & TileMapLayer:**
   - Implementasi `player_controller.gd` (`CharacterBody2D`, gerak 4/8 arah halus, animasi idle/jalan, kamera follow dengan batas level).
   - Buat map hub pertama: **Joko Kanthil Residence** (`kontrakan.tscn` — ruang tengah, kamar garasi Majid, kamar Aan, teras luar) dengan collision `TileMapLayer`.
2. **Android Touch Controls (`touch_controls.tscn`):**
   - Virtual Joystick/D-Pad di kiri bawah + tombol `A` (Interaksi) di kanan bawah + tombol `Menu` & `Map` di kanan atas (aman dari notch).
   - Tetap mendukung keyboard WASD/Enter untuk testing cepat di Linux.
3. **Sistem Dialog (`dialogue_box.tscn`):**
   - Mendukung nama pembicara, portrait `64x64` (kiri/kanan), efek ketik (*typewriter*), pilihan dialog (*branching choices*), dan trigger flag `GameState`.
   - Format data dialog berbasis JSON/Resource yang mudah diedit per scene.
4. **TimeManager & Rutinitas Waktu:**
   - Implementasi 4 fase (`SUBUH_PAGI`, `SIANG`, `SORE_MAGRIB`, `MALAM`) + tint pencahayaan (`CanvasModulate`) otomatis per fase.
   - Interaksi kasur Kontrakan untuk istirahat (Full Heal + maju fase waktu).
   - World Map UI (`world_map.tscn`) untuk fast-travel antar lokasi yang sudah terbuka.
5. **SaveManager (Atomic JSON):**
   - Simpan & muat 3 slot manual + 1 auto-save (`user://saves/`), lengkap dengan unit test headless untuk serialisasi & migrasi schema.

## Definition of Done
- [ ] Pemain bisa keliling Kontrakan memakai Virtual D-Pad di Android, berbicara dengan NPC (Bu Emma, Aan, Agung, Khoirul), dan mengganti fase waktu.
- [ ] Tint pencahayaan berubah halus antara Pagi, Siang, Magrib, dan Malam.
- [ ] Save & Load mengembalikan posisi pemain, fase waktu, dan story flags secara akurat (terverifikasi unit test headless).
