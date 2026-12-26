# 04 — Combat & Gameplay Systems

## 1. Streamlined Persona-Style Turn-Based Combat
Pertarungan berlangsung dalam **Side-View 4 vs N** (4 MC di sisi kanan, 1–4 musuh/boss di sisi kiri).

### Alur Giliran (Turn Order)
- Urutan aksi dihitung berdasarkan stat **AGI (Agility)** dengan sedikit variasi acak (±5%), ditampilkan pada **Turn Order Bar** di bagian atas layar.
- Setiap giliran, karakter memilih: **Serang (Basic)**, **Skill (SP)**, **Manifest (Signature)**, **Item**, **Assist (Social Link)**, atau **Guard**.

### Sistem Affinity & "One More!"
Setiap musuh dan karakter memiliki afinitas terhadap **6 Elemen Parodi-Fantasi**:
1. **Fisik (Strike):** Serangan fisik, tabrakan sepeda *Handoko*, tendangan cepat.
2. **Kecepatan / Angin (Stride):** Skill lari Khoirul, *dash* & multi-hit.
3. **Prinsip / Tekad (Resolve):** Skill keras kepala Aan, counter, penghancur buff.
4. **Chaos / Lawak (Jester):** Skill absurd Agung, status *Bingung / Ketawa*.
5. **Tech / Akademik (Code):** Skill *Asdos Lecture* Majid, *Assist* Rizki/Wahid.
6. **Cahaya / Mistis (Lantern):** Skill *Barokah* Majid, dan serangan horor lampu Pak Joko.

- **Weakness Hit / Critical Hit:** Musuh langsung terkena status **DOWN** dan penyerang mendapat giliran ekstra (**"ONE MORE!"**) — maksimal 1x per musuh yang belum DOWN di ronde tersebut.
- **KEROYOKAN KONTRAKAN (All-Out Attack):** Jika **semua musuh aktif dalam kondisi DOWN**, tombol besar muncul di layar. Mengaktifkannya memicu animasi serangan bersama 4 MC untuk damage masif + *cut-in* pixel art kocak!

---

## 2. Mekanik Unik 4 MC & Evolusi Manifestation
- **Majid (*Jeremy* → *Handoko*):**
  - Ch.1 memakai *Jeremy* (fokus speed/charge). Setelah dicuri & diganti *Handoko* di akhir Ch.1, Majid membuka pasif **Keranjang Relik** (item pemulih yang dipakai Majid berefek +30% atau bisa mengenai 2 target).
- **Khoirul (*Phantom Stride*):**
  - Pasif **Stamina Puasa**: Saat HP < 50%, Evasion +20% dan AGI +15%.
  - Skill **Aku Krunguuuu!**: Memaksa musuh menarget Khoirul selama 1 giliran; jika serangan meleset, Khoirul otomatis melakukan *counter* 2x hit.
- **Aan (*Iron Decree*):**
  - Pasif **Pokoke Ora**: Kebal status *Charm/Bucin* & *Confuse*.
  - Skill **Guard Prinsip**: Melindungi 1 teman dari semua serangan selama 1 giliran & membalas musuh tipe *Noise/Debuff* dengan damage ganda.
- **Agung (*Council Mask*):**
  - **Stance Toggle — Mood Swing:** Mulai battle di *Mode Melucu* (Skill *Chaos/Debuff* biaya SP hemat). Jika Agung terkena Critical, HP turun < 60%, atau pemain mengaktifkan *Toggle Diem*, Agung masuk **Mode Diem Marah** (ATK/MAG +40%, Crit +25%, tidak bisa pakai skill heal/buff sampai keluar mode).

---

## 3. Sistem Social Link & Assist Skill
- Bertemu teman (Alfi, Rizki, Bryant, Ilham, Wahid, Daka, dkk.) di lokasi & fase waktu tertentu meningkatkan **Bond Rank (1 → 3)**.
- Pemain dapat memasang **2 Assist Character** aktif sebelum masuk dungeon.
- Di dalam battle, **Assist Gauge** terisi saat menyerang weakness atau bertahan; saat penuh (100%), Assist dapat dipanggil tanpa menghabiskan giliran MC!

---

## 4. Progression, Economy & Save System
- **Leveling:** XP bersama untuk 4 MC (maksimal Lv. 25–30 untuk game 3–5 jam). Tiap naik level membuka stat & skill baru secara otomatis (tanpa skill tree rumit yang bikin menu Android sesak).
- **Equipment (3 Slot):** Weapon, Outfit/Armor, Accessory (contoh: *Jaket Varsity Majid*, *Topi Putih Khoirul*, *Kacamata Anti-Lampu Pak Joko*, *RAM Amulet Wahid*).
- **Mata Uang:** **Rupiah Emas (RpG)** — didapat dari battle, side quest, & *sponsorship* Daka; dibelanjakan di *Soto Simbok*, *Reno Kremes*, *Warung Gilang*, & bengkel *Ilham/Wahid*.
- **Save System:**
  - **Auto-Save** setiap berpindah lokasi/selesai battle penting.
  - **Manual Save (3 Slot)** melalui interaksi dengan **Rehan** atau kasur di Kontrakan Joko Kanthil.
  - Format JSON/Resource atomic write (`user://saves/slot_X.json`) dengan `schema_version` agar aman dari korupsi file di Android.
