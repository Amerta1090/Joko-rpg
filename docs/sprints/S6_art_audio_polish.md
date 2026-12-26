# Sprint 6 — Final Pixel Art Portraits, Sprites, Shaders & Audio Polish

**Baca Sebelum Mulai:** `docs/prd/02_characters_and_roster.md`, `docs/prd/05_art_audio_and_ui.md`

## Tujuan
Mengganti seluruh aset placeholder/semi-final dengan **Pixel Art final anti-mixel** yang setia pada foto asli circle, menambahkan efek shader & *game feel* (juice), serta melengkapi BGM & SFX 16-bit.

## Tasks
1. **Pixel Portraits 64x64 Final (Berbasis `docs/assets/reference_circle_photo.png`):**
   - Generate & proses lewat `tools/pixel_pipeline/quantize_sprite.py`:
     - **4 MC (Majid, Khoirul, Aan, Agung):** Masing-masing 4 ekspresi (*Netral, Ketawa, Marah/Diem, Kaget*).
     - **Supporting Cast & Antagonis:** Alfi, Rizki, Bryant, Ilham, Yusuf, Bahar, Wahid, Alex, Mufti, Daka, Rehan, Bu Emma, Pak Joko (Normal & Shadow), Tukang Sayur.
2. **Sprite Battle & Manifestation Final:**
   - Animasi side-view lengkap (`32x32` / `48x48`) untuk 4 MC (Idle, Attack, Skill, Hurt, Down, Victory).
   - Sprite Manifestation & Boss (`64x64`–`96x96`): *Jeremy*, *Handoko*, *Phantom Stride*, *Iron Decree*, *Council Mask*, *Tukang Sayur*, *Bike Thief*, *Binding Curse*, dan *Pak Joko Fase 1 & 2*.
   - *Cut-in* pixel art dramatis saat **ONE MORE!** dan **KEROYOKAN KONTRAKAN**.
3. **Shaders & Game Feel (Juice):**
   - `hit_flash.gdshader` (kedipan putih saat kena hit), `outline.gdshader` (highlight target aktif), `lantern_flicker.gdshader` (efek horor lampu Pak Joko di Ch.2 & Ch.5).
   - Hit-stop (`0.05–0.08s`) pada Critical/Weakness, screen shake terkalibrasi, dan partikel pixel.
4. **Audio 16-bit Lengkap:**
   - BGM: Title, Kontrakan (Siang & Malam), Amikom, Battle Normal, Mini-Boss, Horor/Anomali Pak Joko, Final Boss, Victory, Epilog.
   - SFX: *Text blip* unik per karakter, bel tukang sayur, bel sepeda *Handoko*, suara *One More* & *Keroyokan*, UI click/cancel.

## Definition of Done
- [ ] 100% aset sprite & portrait lolos `tools/pixel_pipeline/validate_pixel_art.py` (nol mixel, palet konsisten, nol semi-transparent halo).
- [ ] Visual karakter langsung dikenali oleh teman-teman circle sebagai versi medieval fantasy dari wajah & gaya mereka di foto asli.
- [ ] Audio BGM & SFX terpasang rapi di bus `BGM`/`SFX`/`UI` dengan kontrol volume di Pause Menu.
