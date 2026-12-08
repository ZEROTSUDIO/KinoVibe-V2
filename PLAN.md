# 🎬 KinoVibe V2 — Rencana Arsitektur & Pengembangan (Collections-First Multi-Lens)

> **Workspace Baru:** `d:\Wengdev\KinoVibeV2` *(tidak menimpa `d:\Wengdev\KinoVibe`)*  
> **Branding:** **KinoVibe** (v2.0 — Multi-Lens Collections Edition)  
> **Tech Stack:** Vite + Vanilla ES Modules + Tailwind CSS + Supabase (PostgreSQL, Auth, RLS, Publishable Key) + Vercel Serverless (`/api/tmdb/*`)  
> **Design System:** **Hybrid `zerotsudios-ui` + `zerotsudio-manga-ui`** *(struktur utama `zerotsudios-ui` dengan palet multi-warna & aksen taktil `zerotsudio-manga-ui`)*

---

## 1. Konsep Inti: Category-as-Collection & Multi-Lens Review

Di **KinoVibe V2**, setiap **Kategori** berfungsi sebagai **Koleksi / Ruang Kerja** tersendiri (*Koleksi Blockbuster*, *Koleksi Horror*, *Koleksi Comedy*, *Koleksi Animation*, *Koleksi Drama*).

```mermaid
flowchart LR
    Hub["Collections Hub\n(library.html)\n5 Kartu Koleksi + All/Overall"]
    Room["Ruang Koleksi Kategori\n(collection.html?cat=horror)"]
    Films["Sub-Tab: Films\n(+ Tambah Film ke Horror)"]
    Tiers["Sub-Tab: Tier List\n(S–F Khusus Horror)"]
    Matrix["Sub-Tab: 2D Matrix\n(Story vs Scary / Custom Axis)"]
    Add["Form Review Terkunci\n(add.html?category=horror)\nTanpa Field Pilih Kategori"]
    Dossier["Movie Dossier\n(view.html?id=...)\nOverall + Multi-Lens Tabs"]

    Hub --> Room
    Room --> Films
    Room --> Tiers
    Room --> Matrix
    Films -->|"+ Tambah Film"| Add
    Add --> Dossier
    Films --> Dossier
    Hub -->|"All Movies"| Dossier
    Dossier -->|"+ Tambah ke Kategori Lain\n(Quick Picker)"| Add
```

### Aturan Alur Utama
1. **Pilih Koleksi → Tambah Film → Review:** User masuk ke koleksi kategori terlebih dahulu (misal `Horror / Thriller`), lalu klik **`+ Tambah Film ke Horror`**. Form `add.html` **tidak memiliki field pilih kategori** — langsung terkunci ke koleksi yang dipilih dengan 4 slider metrik kategori tersebut.
2. **Satu Film, Banyak Koleksi:** Satu film (misal *Deadpool*) tetap bisa masuk ke lebih dari satu koleksi (*Action / Blockbuster* dan *Comedy*) sebagai review terpisah (`UNIQUE (user_id, movie_id, category_slug)`).
3. **Movie Dossier (`view.html`):** Tetap menampilkan **Overall Score** (rata-rata lintas kategori) dan **Multi-Lens Tabs** untuk melihat review film tersebut di kategori lain, serta picker cepat **`+ Tambah ke Kategori Lain`** (hanya menampilkan koleksi yang belum direview).
4. **Tier List & 2D Matrix Hidup di Dalam Tiap Koleksi:** Setiap ruang koleksi kategori (`collection.html?cat=...`) langsung memiliki sub-tab **Films**, **Tier List**, dan **2D Matrix** miliknya sendiri (plus **Overall Tier List** di Collections Hub).

---

## 2. Preset Koleksi MVP & Mapping Warna (5 Koleksi Resmi)

| Slug | Nama Koleksi | Metrik Penilaian (Skala 0–10) | Default Matrix (X vs Y) | Aksen Warna *(Manga UI Palette)* |
| :--- | :--- | :--- | :--- | :--- |
| `blockbuster` | **Action / Blockbuster** *(incl. Sci-Fi & Fantasy)* | `Story`, `Action`, `Visual`, `Fun` | `Story` vs `Action` | **Burst Orange** `#E8631F` |
| `horror` | **Horror / Thriller** | `Story`, `Visual`, `Scary`, `Atmosphere` | `Story` vs `Scary` | **Crimson Attack** `#D91E2B` |
| `comedy` | **Comedy** | `Story`, `Visual`, `Humor`, `Fun` | `Story` vs `Humor` | **Rank Gold** `#D4A318` *(teks `#0A090D` bold)* |
| `animation` | **Animation** | `Story`, `Animation`, `Character`, `Vibe` | `Story` vs `Animation` | **Mecha Teal** `#1B8F9E` |
| `drama` | **Drama** | `Story`, `Acting`, `Emotion`, `Visual` | `Story` vs `Emotion` | **Electric Violet** `#7C3AED` |

---

## 3. Scoring & Math Engine *(Tidak Berubah — 100% Kompatibel dengan DB 1B)*

- **Base Score:** $\text{round}(\sum m_i / N,\; 1)$
- **Final Score:** $\text{clamp}(0.0,\; 10.0,\; \text{round}((\sum m_i + \sum b_j) / N,\; 1))$
- **Overall Score:** $\text{round}(\text{avg}(\text{Final Score}_k),\; 1)$ across all completed category lenses for the same movie.
- **Tier S–F:** `S ≥ 9.0`, `A ≥ 8.0`, `B ≥ 7.0`, `C ≥ 6.0`, `D ≥ 5.0`, `E ≥ 4.0`, `F < 4.0`.

---

## 4. Roadmap Sub-Fase *(Diperbarui untuk Model Collections-First)*

### 🟢 Fase 1 — Fondasi, Auth & Collections-First MVP
- ✅ **Sub-Fase 1A:** Scaffold workspace `d:\Wengdev\KinoVibeV2`, Hybrid Zerotsudios × Manga CSS, `hero.jpeg` (*Absolute Kino*), `.gitignore`, `.env`.
- ✅ **Sub-Fase 1B:** Skema SQL `001_v2_initial_schema.sql` (`profiles`, `categories`, `movies`, `reviews`, trigger JSONB, view `user_movie_overalls`, RLS) + `src/utils/scoring.js`.
- ✅ **Sub-Fase 1C:** Supabase Config (`Publishable Key`), Service Layer (`api`, `auth`, `category`, `tmdb`, `movie`), Navbar & `login.html`.
- ✅ **Sub-Fase 1D:** Form `add.html` + TMDB auto-fill + dynamic metric sliders + Personal Bias.
- ✅ **Sub-Fase 1E:** Implementasi awal `library.html` & `view.html`.
- 🔄 **Sub-Fase 1F — Refactor ke Alur Collections-First *(Target Berikutnya)*:**
  1. **Navbar (`src/utils/ui.js`):** Sederhanakan menjadi `Home` | `Collections` (tanpa tombol `+ Review` global).
  2. **Collections Hub (`library.html` & `src/pages/library.js`):** Tampilkan **5 Kartu Koleksi Kategori** (jumlah film, rata-rata skor koleksi, preview poster) + bagian **All Movies (Overall)** di bawahnya.
  3. **Ruang Koleksi Kategori (`collection.html` & `src/pages/collection.js`):** Halaman khusus per koleksi (`?cat=horror`) dengan tema warna penuh, tombol **`+ Tambah Film ke [Kategori]`**, dan 3 sub-tab: **Films** *(aktif)* | **Tier List** *(siap 2A)* | **2D Matrix** *(siap 2B)*.
  4. **Category-Locked Form (`add.html` & `src/pages/add.js`):** Hapus field pilih kategori dari form; form langsung terkunci ke `?category=<slug>` (jika tanpa parameter, tampilkan layar pilih koleksi tujuan dulu).
  5. **Quick Lens Picker (`view.html` & `src/pages/view.js`):** Tombol **`+ Tambah ke Kategori Lain`** menampilkan picker cepat koleksi yang belum direview -> langsung ke `/add.html?category=<slug>&movieId=<id>`.
  - ⏸️ **Checkpoint 1F:** Review alur penuh *Collections Hub → Ruang Koleksi → Tambah Film (terkunci) → Dossier Film*.

### 🔵 Fase 2 — Tier List, 2D Matrix Dinamis & Export PNG *(Di Dalam Ruang Koleksi)*
- **🔹 Sub-Fase 2A — Auto Tier List S–F:** Aktifkan sub-tab **Tier List** di dalam `collection.html?cat=<slug>&tab=tiers` (Tier List khusus koleksi) + mode **Overall Tier List** di Collections Hub.
- **🔹 Sub-Fase 2B — Dynamic 2D Matrix:** Aktifkan sub-tab **2D Matrix** di dalam `collection.html?cat=<slug>&tab=matrix` (Obsidian Plate console, default X/Y axis kategori + dropdown ganti sumbu X & Y bebas).
- **🔹 Sub-Fase 2C — Shareable PNG Poster Export:** Export Tier List & 2D Matrix per koleksi ke PNG (1:1, 9:16, 16:9) bergaya Neobrutalist Poster.

### 🟣 Fase 3 — Community Feed & Cinephile Profile
- **🔹 Sub-Fase 3A — Community Feed (`community.html`):** Explore review publik per koleksi kategori, S-Tier showcase, dan pencarian.
- **🔹 Sub-Fase 3B — Cinephile Profile (`profile.html`):** Profil publik (`?u=@username`), statistik per koleksi favorit, avatar, dan social links.

### 🟡 Fase 4 — Future Expansion *(Ditahan)*
- **🔹 Sub-Fase 4A — Custom Category Collection Builder & Clone Template** (`is_system = false`).
- **🔹 Sub-Fase 4B — Letterboxd CSV Import/Export & Admin Dashboard**.
