# Sprint 3 — Chapter 1 Vertical Slice & Android APK Test #1

**Baca Sebelum Mulai:** `docs/prd/02_characters_and_roster.md`, `docs/prd/03_world_and_story.md`

## Tujuan
Menyatukan Overworld (S1) dan Combat (S2) menjadi **Chapter 1 yang playable utuh dari awal sampai akhir** (*Tragedi Jeremy & Murka Bel Pagi*), lalu melakukan uji main nyata pertama di perangkat Android untuk memvalidasi *game feel*, humor, dan alur.

## Tasks
1. **Lokasi Chapter 1:**
   - Selesaikan interior & halaman **Joko Kanthil Residence** (termasuk garasi Majid tempat sepeda *Jeremy* diparkir).
   - Buat map **The Warden's Alley** (gang sekitar rumah Pak Joko).
   - Buat map **Simbok's Broth Tavern (Soto Simbok)** lengkap dengan NPC penjual & menu buff sarapan.
   - Buat Dungeon Ch.1: **Gang Gelap Pemburu Jeremy** (linear pendek dengan 2–3 encounter & 1 puzzle kecil).
2. **Skenario & Cutscene Chapter 1:**
   - Opening komedi pengenalan 4 MC + Bu Emma + Pak Joko.
   - Event Pagi: **The Dawn Bell Peddler (Tukang Sayur)** membunyikan bel → Aan murka → Tutorial Mini-Boss Battle!
   - Insiden *Jeremy* hilang dari garasi saat hendak ke Soto Simbok → dialog dingin & tidak membantu dari Pak Joko.
   - Pengejaran & Boss Battle Ch.1: **The Phantom Bike Thief** (menghilang ke arah rumah Pak Joko).
   - Penutup Ch.1: Majid membeli sepeda keranjang Jepang **Handoko** (evolusi Manifestation aktif untuk Ch.2!).
3. **Progression & Shop Loop Dasar:**
   - Implementasi toko makanan (Soto Simbok) + menu Inventory & Equipment di Pause Menu.
   - Transisi mulus Overworld ↔ Battle (kembali ke posisi semula & enemy defeated flag tersimpan).
4. **Playtest Build APK #1:**
   - Export Debug APK via CLI & install ke perangkat Android via `adb`.
   - Catat temuan UX (ukuran font, sensitivitas virtual pad, tempo battle, kejelasan dialog) dan perbaiki blocker utama.

## Definition of Done
- [ ] Chapter 1 dapat dimainkan utuh (~30–45 menit) dari Title Screen → New Game → Boss Ch.1 → Transisi ke Chapter 2.
- [ ] Tidak ada crash/softlock saat dimainkan di perangkat Android nyata.
- [ ] Loop eksplorasi, makan buff, battle, leveling, dan save/load terasa solid dan lucu.
