# Sprint 7 — Balancing, Android Device QA & Release APK

**Baca Sebelum Mulai:** `docs/prd/04_combat_and_systems.md`, `docs/prd/06_tech_architecture.md`

## Tujuan
Memastikan kualitas akhir di perangkat Android nyata — stabil di 60 FPS, nyaman dimainkan di berbagai rasio layar HP, angka combat seimbang (seru tapi tidak terlalu *grindy*), dan siap dibagikan ke circle Kontrakan Joko Kanthil dalam bentuk **Signed Release APK**.

## Tasks
1. **Combat & Economy Balancing:**
   - Audit kurva XP, HP/SP, harga makanan (Soto Simbok, Reno Kremes, Warung Gilang), dan damage Boss Ch.1–Ch.5 agar durasi main nyaman di 3–5 jam tanpa *grinding* membosankan.
   - Pastikan seluruh 4 MC dan mekanik khasnya (*Handoko*, *Stamina Puasa*, *Guard Prinsip*, *Mood Swing*) berguna sampai Final Boss.
2. **Android Device QA & Compatibility:**
   - Uji di minimal 2 rasio layar (16:9 standar & 20:9 layar panjang dengan notch/punch-hole).
   - Cek safe area UI, akurasi sentuhan Virtual D-Pad & tombol Battle, orientasi lock Landscape, dan perilaku saat app di-minimize/resume (audio & state tidak rusak).
   - Profiling performa (`gl_compatibility`): target stabil 60 FPS, konsumsi RAM rendah, dan ukuran APK ramping (< 100 MB).
3. **Full End-to-End Playthrough & Bug Bash:**
   - Mainkan dari Title Screen Ch.1 sampai Credit Roll Ch.5 + cek Save/Load antar sesi + cek seluruh Social Link & Side Quest.
   - Pastikan tidak ada typo fatal atau broken dialogue trigger.
4. **Release Packaging:**
   - Siapkan ikon aplikasi pixel art (`mipmap`), splash screen *The Legends of Joko Kanthil*, dan signing keystore.
   - Build Release APK via CLI:
     `godot --headless --path game --export-release "Android" ../build/joko_kanthil_v1.0.apk`

## Definition of Done
- [ ] Zero crash, zero softlock, dan 60 FPS stabil pada uji main di perangkat Android.
- [ ] Seluruh unit/smoke test headless lolos (`exit code 0`).
- [ ] File `build/joko_kanthil_v1.0.apk` ter-sign, teruji instalasi bersihnya via `adb`, dan siap dibagikan ke anak-anak Kontrakan Joko Kanthil.
