# Sprint 4 — Citadel of Amikom, Social Links/Assist, Chapter 2 & Chapter 3

**Baca Sebelum Mulai:** `docs/prd/02_characters_and_roster.md`, `docs/prd/03_world_and_story.md`, `docs/prd/04_combat_and_systems.md`

## Tujuan
Memperluas dunia ke **Kampus Amikom & Warung/Masjid**, mengaktifkan sistem **Social Link + Assist Battle**, serta menyelesaikan alur **Chapter 2 (Lampu Lebaran)** dan **Chapter 3 (Kutukan Hilang dari Tongkrongan — Arc Agung & Rizki)**.

## Tasks
1. **Sistem Social Link & Assist Battle:**
   - Implementasi `Bond Rank (1–3)` di `GameState`, UI pilihan **2 Assist Character** di Pause Menu, dan **Assist Gauge** di Battle Scene.
   - Implementasi Assist Skill untuk: **Alfi** (*Humble Brag Aura*), **Rizki** (*Root Access Override*), **Bryant** (*Nostalgia Visit*), dan **Ilham** (*SMK Backup*).
2. **Lokasi Baru:**
   - **Citadel of Amikom** (Himpunan Informatika, ruang Asdos, spot NPC Wahid, Bahar, Yusuf, Daka, Alex, Mufti, Rehan).
   - **Hall of Golden Crunch (Reno Kremes)** & **Gilang's Endless Buffet (Warung Gilang)** (toko makanan + custom buff lauk).
   - **Sanctuary of Muhajirin** (event rutin Subuh/Magrib Majid & Aan).
3. **Chapter 2 — Misteri Lampu Lebaran:**
   - Event kembali dari Lebaran: lampu kontrakan diganti sepihak oleh Pak Joko.
   - Investigasi di Amikom (Wahid, Bahar, side encounter **Yusuf** si Pencitraan).
   - Dungeon Ch.2: **The Flickering Lab (Server Room Terkutuk)** + Boss anomali sinyal lampu.
4. **Chapter 3 — Kutukan Hilang dari Tongkrongan:**
   - Konflik Rizki & Agung yang jarang main semenjak punya pacar; event malam *"Aku Krunguuuu!"* Khoirul untuk memecah kabut ilusi.
   - Kunjungan **Bryant & Ilham** memperkuat kontrakan (upgrade equipment aktif).
   - Dungeon Ch.3: **Labyrinth of Unread Chats** + Boss **The Binding Curse (Aura Minta Ketemu)** → Agung membuka potensi penuh *Mode Diem Marah*.
5. **Side Quests Circle:**
   - Quest Alfi (ngeluh jomblo & humble brag), Quest Mufti (ironi suku timur), Quest Daka (sponsorship), Battle Simulator Alex, dan Bestiary Rehan.

## Definition of Done
- [ ] Social Link & pemanggilan Assist di battle berfungsi penuh tanpa bug giliran.
- [ ] Chapter 2 & Chapter 3 dapat dimainkan tuntas berurutan dari save Chapter 1.
- [ ] Seluruh NPC utama circle (Alfi, Rizki, Bryant, Ilham, Yusuf, Bahar, Wahid, Alex, Mufti, Daka, Rehan) hadir dengan dialog & peran khasnya.
