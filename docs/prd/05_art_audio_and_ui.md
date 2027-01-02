# 05 — Art, Hybrid Pixel Art Pipeline, UI & Audio

## 1. Spesifikasi Visual 2.5D HD-2D Pixel-Perfect (Android Landscape)
- **Arah Visual:** **True 2.5D HD-2D** (*Octopath Traveler × Persona 5 UI Energy*): Diorama 3D low-poly bertekstur pixel art + Normal Maps (`StandardMaterial3D` + `TEXTURE_FILTER_NEAREST`), pencahayaan 3D dinamis (`DirectionalLight3D` + `OmniLight3D` + `WorldEnvironment` fog/glow), partikel debu/kunang-kunang 3D, dan karakter `Sprite3D` (`24x32` shaded) yang melempar bayangan 3D nyata.
- **Orientasi:** Landscape `16:9`.
- **Native Viewport Resolution:** `480 x 270` px.
  - Skala integer mulus ke layar modern (`1920x1080` = 4x, `1440x810` = 3x, `2400x1080` dengan safe-area pillarboxing/letterboxing hitam atau UI anchor responsif).
- **Godot Stretch Settings:** `viewport` mode + `keep` aspect + `canvas_items` texture filter **`Nearest`** (tidak boleh ada blur/linear filtering!).
- **Ukuran Aset Standar:**
  - **Tileset Overworld/Dungeon:** `16 x 16` px.
  - **Sprite Overworld Karakter:** `16 x 24` px (4 arah jalan × 3 frame).
  - **Sprite Battle Side-View (MC & Musuh Kecil):** `32 x 32` px atau `48 x 48` px (Idle 2–4 frame, Attack 3–4 frame, Hit 1 frame, Down 1 frame).
  - **Sprite Boss & Manifestation:** `64 x 64` px hingga `96 x 96` px.
  - **Portrait Dialog:** `64 x 64` px (ekspresi: *Netral, Ketawa, Marah/Diem, Kaget*), digambar merujuk langsung ke `docs/assets/reference_circle_photo.png`.

---

## 2. Hybrid Pixel Art Pipeline (Solusi Anti-Mixel)
Masalah klasik AI agent saat membuat pixel art adalah **mixel** (ukuran pixel tidak seragam), tepi buram (anti-aliasing), dan warna palet yang tidak konsisten. Solusi wajib di proyek ini:

1. **Master Palette Lock (32–48 Warna):**
   - Seluruh game menggunakan 1 palet warna utama (basis *Endesga 32* + aksen warna hangat Jogja & neon horor untuk Pak Joko) yang disimpan di `tools/pixel_pipeline/palette.gpl` / `.hex`.
2. **Portrait & Boss/Manifestation (AI → Python Quantizer):**
   - Generate ilustrasi kontras tinggi berlatar polos memakai `image-generator` (merujuk foto asli di `docs/assets/reference_circle_photo.png`).
   - Jalankan script otomatis `tools/pixel_pipeline/quantize_sprite.py` (Python + `Pillow` + `ImageMagick`):
     - Hapus background (alpha cutout bersih tanpa halo).
     - Downscale presisi ke grid target (`64x64` / `96x96`) dengan *center-pixel sampling* / *nearest-neighbor* (bukan bilinear!).
     - Kuantisasi warna paksa ke Master Palette (tanpa dithering berlebihan pada wajah).
     - Tambahkan *1px dark outline* konsisten & validasi otomatis bahwa **tidak ada pixel semi-transparan** (`alpha` hanya `0` atau `255`).
3. **Overworld & Battle Sprites + Tilesets (Template Base + Procedural Assembler):**
   - Gunakan *base sprite anatomy* yang seragam (`16x24` & `32x32` modular: badan, rambut, kacamata, topi, baju) yang dirakit & diwarnai lewat script Python per karakter agar proporsi & animasi jalan/serang 100% konsisten antar karakter!
   - Efek spesial (kilat *One More*, aura *Mood Swing*, kedipan lampu horor Pak Joko) dibuat dengan **Godot 2D Shaders** (`canvas_item`) agar tajam dan ringan di GPU HP.

---

## 3. Android Touch UI & UX
- **Overworld Controls:**
  - Kiri bawah: **Floating Virtual Joystick / D-Pad** transparan (nyaman untuk jempol kiri).
  - Kanan bawah: Tombol **A (Interaksi/Konfirmasi)** besar + tombol **Menu / Fast-Travel Map** di pojok kanan atas.
  - Dukungan opsional **Tap-to-Interact** pada NPC/objek dekat.
- **Battle UI (Persona-Inspired, Touch-First):**
  - Tidak pakai nested sub-menu terlalu dalam!
  - Tombol aksi besar di sisi bawah/kanan dengan ikon + label jelas (`Serang`, `Skill`, `Manifest`, `Item`, `Guard`, `Assist`) berukuran minimal `44x44` dp efektif di layar HP agar anti salah pencet.
  - Indikator **WEAK / RESIST / DOWN** tampil jelas saat menarget musuh.
  - Safe-area margin (menghindari notch/kamera depan Android).

---

## 4. Audio Direction
- **BGM:** Gaya 16-bit SNES / GBA RPG (chiptune + synth instrumen hangat):
  - *Kontrakan Theme:* Santai, akustik-chiptune, sedikit nyeleneh.
  - *Battle Theme:* Enerjik ala JRPG/Persona.
  - *Pak Joko / Anomali Malam:* Minor key, *ambient drone* + efek suara lampu neon berdengung (*hum*) & bel tukang sayur yang diperlambat.
- **SFX:** Retro 16-bit (dibuat via Python/chiptune generator atau CC0 pack): bunyi bel tukang sayur (*"ting-tong/tetot"*), *text blip* per karakter, suara bel sepeda *Handoko*, *hitstop* + *impact crunch* saat Weakness / Keroyokan.
- **Audio Buses Godot:** `Master` → `BGM`, `SFX`, `UI` (dengan pengaturan volume di Pause Menu).
