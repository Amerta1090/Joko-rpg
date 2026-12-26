# Sprint Roadmap — The Legends of Joko Kanthil

Proyek dibagi menjadi **8 Sprint terukur (S0–S7)**. Setiap sprint menghasilkan build yang bisa diuji via **Godot CLI headless** dan/atau **Android APK**, sehingga progres selalu terverifikasi tanpa menunggu akhir proyek.

## Peta Sprint & Dependensi

```text
S0 (Foundation & Pixel Pipeline)
 ├──▶ S1 (Overworld, Touch UI, Time & Dialogue)
 └──▶ S2 (Persona-Style Combat Engine)
       └──▶ S3 (Chapter 1 Vertical Slice + APK Test #1)  ◀── Milestone Validasi Feel!
             └──▶ S4 (Amikom, Social Links/Assist, Ch.2 & Ch.3)
                   └──▶ S5 (Maguwo, Masjid, Ch.4 & Ch.5 + Boss Pak Joko)
                         └──▶ S6 (Final Pixel Portraits, Sprites, Shaders & Audio)
                               └──▶ S7 (Android QA, Balancing & Release APK)
```

## Ringkasan Deliverable Per Sprint

| Sprint | Fokus Utama | Milestone Output |
| :--- | :--- | :--- |
| **[S0](S0_foundation_and_tooling.md)** | Foundation & Tooling | Project Godot 4.8 (`480x270`), Android export template & Debug APK test, Python Pixel Art Quantizer + Palette Lock |
| **[S1](S1_core_overworld_and_time.md)** | Overworld & Time Loop | Map Kontrakan + movement + Virtual D-Pad Android, `TimeManager` (4 fase), Dialogue Box + Portrait, Save/Load |
| **[S2](S2_combat_engine.md)** | Combat Engine | Side-view 4 vs N, Turn Order, Weakness → One More, Keroyokan Kontrakan, Stance Agung & Manifestation + Unit Tests |
| **[S3](S3_chapter1_vertical_slice.md)** | Chapter 1 Vertical Slice | Ch.1 playable penuh (Kontrakan, Soto Simbok, Tukang Sayur Mini-Boss, Jeremy Heist, Handoko) + Playtest APK #1 |
| **[S4](S4_world_social_and_ch2_ch3.md)** | Social Links, Ch.2 & Ch.3 | Citadel of Amikom, Warung/Masjid, Social Link & Assist Battle, Ch.2 (Lampu Lebaran) & Ch.3 (Arc Agung & Rizki) |
| **[S5](S5_ch4_ch5_and_pak_joko.md)** | Ch.4, Ch.5 & Final Boss | Colosseum Maguwo, Masjid Terbaik, Ch.4 & Ch.5, Pak Joko 2-Fase Boss, Ending & Epilog Soto Simbok |
| **[S6](S6_art_audio_polish.md)** | Art & Audio Polish | Portrait 64x64 final (berbasis foto asli), animasi battle lengkap, shader horor lampu & hit-flash, BGM & SFX 16-bit |
| **[S7](S7_android_qa_and_release.md)** | Android QA & Release | Full playthrough Ch.1–5 di HP Android, balancing angka combat, optimasi FPS/baterai, Release APK final |

## Aturan Global Definition of Done (DoD)
1. Tidak ada error/warning fatal saat `godot --headless --path game --check-only` atau menjalankan `res://tests/run_tests.gd`.
2. Semua aset gambar baru lolos validasi `tools/pixel_pipeline/validate_pixel_art.py` (no mixel, alpha 0/255, palette lock).
3. Fitur baru dapat dioperasikan penuh lewat input sentuh (Android) tanpa bergantung keyboard.
