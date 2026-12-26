# THE LEGENDS OF JOKO KANTHIL — Docs Index

> **Token-Friendly Rule:** Jangan baca seluruh folder `docs/` sekaligus. Mulai dari file ini, lalu buka **hanya 1–2 dokumen** yang relevan dengan sprint/tugas yang sedang dikerjakan.

## Ringkasan Cepat
- **Judul:** The Legends of Joko Kanthil *(Working Title)*
- **Genre:** Turn-Based JRPG / Medieval Fantasy Parody / Comedy + Psychological Horror
- **Target Platform:** Android (Landscape 16:9, native `480x270` pixel-perfect)
- **Engine:** Godot `4.8.stable` (GDScript, CLI-friendly)
- **Skala:** Full Game Indie Kecil — 5 Chapter (~3–5 jam gameplay)
- **Bahasa & Tone:** Bahasa Indonesia santai + celetukan Jogja/Jawa; humor tongkrongan internal (raw/blak-blakan) dibungkus istilah medieval fantasy yang lebay.
- **Foto Referensi Circle:** `docs/assets/reference_circle_photo.png`

## Peta Dokumen PRD (`docs/prd/`)

| File | Fokus | Kapan Harus Dibaca |
| :--- | :--- | :--- |
| [01_overview_and_pillars.md](prd/01_overview_and_pillars.md) | Visi, pilar desain, scope, target platform, tone | Saat onboarding / cek keputusan makro |
| [02_characters_and_roster.md](prd/02_characters_and_roster.md) | 4 MC aktif, Manifestation, mapping foto asli, Supporting Cast (Social Link/Assist), Antagonis | Saat bikin data karakter, dialog, sprite, portrait |
| [03_world_and_story.md](prd/03_world_and_story.md) | Peta lokasi fantasi↔Jogja, sistem fase waktu, alur 5 Chapter & twist horor Pak Joko | Saat bikin map, quest, event harian, skenario |
| [04_combat_and_systems.md](prd/04_combat_and_systems.md) | Streamlined Persona Combat (Weakness, One More, Keroyokan), Stance, Progression, Economy, Save | Saat coding sistem battle, status effect, balancing |
| [05_art_audio_and_ui.md](prd/05_art_audio_and_ui.md) | Spesifikasi pixel art 480x270, Hybrid Pixel Art Pipeline (anti-mixel), UI Android, Audio | Saat setup pipeline aset, shader, UI, BGM/SFX |
| [06_tech_architecture.md](prd/06_tech_architecture.md) | Arsitektur Godot 4.8, struktur folder, Resource schema, CLI test & Android export | Saat setup repo, coding core system, build APK |

## Peta Sprint Planning (`docs/sprints/`)

| File | Fase & Fokus |
| :--- | :--- |
| [ROADMAP.md](sprints/ROADMAP.md) | Ikhtisar 8 Sprint (S0–S7), dependensi, & Definition of Done |
| [S0_foundation_and_tooling.md](sprints/S0_foundation_and_tooling.md) | Setup Godot 4.8, Android export CLI, & Python Pixel Art Quantizer |
| [S1_core_overworld_and_time.md](sprints/S1_core_overworld_and_time.md) | Overworld tilemap, kontrol sentuh Android, sistem Waktu & Dialog |
| [S2_combat_engine.md](sprints/S2_combat_engine.md) | Combat engine Persona-style, Weakness/One More, Manifestation, Keroyokan |
| [S3_chapter1_vertical_slice.md](sprints/S3_chapter1_vertical_slice.md) | Chapter 1 playable penuh (Sepeda Jeremy & Bel Tukang Sayur) + APK test |
| [S4_world_social_and_ch2_ch3.md](sprints/S4_world_social_and_ch2_ch3.md) | Kampus Amikom, Warung/Masjid, Social Link/Assist, Chapter 2 & 3 |
| [S5_ch4_ch5_and_pak_joko.md](sprints/S5_ch4_ch5_and_pak_joko.md) | Maguwoharjo, Masjid Terbaik, Chapter 4 & 5, Boss Pak Joko & Ending |
| [S6_art_audio_polish.md](sprints/S6_art_audio_polish.md) | Final pixel portraits (dari foto), sprite animasi, VFX/shader, BGM/SFX |
| [S7_android_qa_and_release.md](sprints/S7_android_qa_and_release.md) | Balancing, QA menyeluruh di perangkat Android, optimasi & rilis APK |
