# Sprint 2 — Streamlined Persona-Style Combat Engine

**Baca Sebelum Mulai:** `docs/prd/02_characters_and_roster.md`, `docs/prd/04_combat_and_systems.md`

## Tujuan
Membangun mesin tempur turn-based **4 vs N** yang taktis, responsif di layar sentuh, dan menerapkan seluruh mekanik khas 4 MC (*Weakness → One More*, *Keroyokan Kontrakan*, *Mood Swing*, *Stamina Puasa*, *Guard Prinsip*, *Keranjang Relik*).

## Tasks
1. **Data Schema (`scripts/resources/`):**
   - Buat `CharacterData.gd`, `SkillData.gd`, `EnemyData.gd`, `ItemData.gd`, `AssistData.gd`.
   - Isi data awal `.tres` untuk 4 MC (Majid, Khoirul, Aan, Agung) dan 3 musuh tes (termasuk *The Dawn Bell Peddler*).
2. **Combat State Machine (`combat_state_machine.gd`):**
   - State: `INTRO → TURN_START → PLAYER_INPUT / ENEMY_AI → ACTION_EXEC → CHECK_ONE_MORE → CHECK_KEROYOKAN → TURN_END → VICTORY / DEFEAT`.
   - Turn Order Bar berbasis `AGI` yang terlihat jelas di bagian atas layar.
3. **Weakness, DOWN, "ONE MORE!" & "KEROYOKAN KONTRAKAN":**
   - Implementasi 6 elemen (*Strike, Stride, Resolve, Jester, Code, Lantern*) + afinitas (`WEAK`, `NEUTRAL`, `RESIST`, `IMMUNE`).
   - Hit `WEAK` atau `CRIT` → status `DOWN` + ekstra giliran `ONE MORE!` (1x per musuh belum DOWN).
   - Semua musuh `DOWN` → muncul tombol **KEROYOKAN KONTRAKAN** (damage masif + animasi/cut-in bersama).
4. **Mekanik Khas 4 MC:**
   - **Majid:** Pasif *Keranjang Relik* (bonus item) + *Asdos Lecture* (reveal weakness).
   - **Khoirul:** Pasif *Stamina Puasa* (HP < 50% → +EVA/+AGI) + *Aku Krunguuuu!* (taunt + dodge counter).
   - **Aan:** Pasif *Pokoke Ora* (kebal Charm/Confuse) + *Guard Prinsip* (cover ally + counter noise/debuff).
   - **Agung:** *Mood Swing Stance* (*Mode Melucu* ↔ *Mode Diem Marah*) dengan indikator visual jelas.
5. **Battle Scene UI Touch-First (`battle_scene.tscn`):**
   - Layout Side-View 4 MC di kanan, musuh di kiri, HUD HP/SP/Stance ringkas, tombol aksi besar ramah jempol, pop-up damage & status floating text, plus hit-stop & screen shake ringan.
6. **Headless Combat Unit Tests:**
   - Uji rumus damage, trigger *One More*, *Keroyokan*, *Mood Swing*, dan *Victory/XP distribution* via `run_tests.gd`.

## Definition of Done
- [ ] Pertarungan penuh 4 MC vs 3 musuh bisa diselesaikan dari awal sampai Victory screen (XP + RpG) tanpa bug/softlock.
- [ ] Seluruh unit test combat lolos lewat Godot CLI headless.
- [ ] Semua tombol battle nyaman disentuh di layar Android Landscape `480x270`.
