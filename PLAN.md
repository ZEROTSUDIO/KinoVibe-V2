# 🎬 KinoVibe V2 — Rencana Arsitektur & Pengembangan (Multi-Lens Category Review)

> **Workspace Baru:** `d:\Wengdev\KinoVibeV2` *(tidak menimpa `d:\Wengdev\KinoVibe`)*  
> **Branding:** **KinoVibe** (v2.0 — Multi-Lens Edition)  
> **Tech Stack:** Vite + Vanilla ES Modules + Tailwind CSS + Supabase (PostgreSQL, Auth, RLS) + Vercel Serverless (`/api/tmdb/*`)  
> **Design System:** **Hybrid `zerotsudios-ui` + `zerotsudio-manga-ui`** *(struktur utama `zerotsudios-ui` dengan palet warna variatif & aksen taktil dari `zerotsudio-manga-ui`)*

---

## 1. Konsep Inti: Multi-Lens Category Review

Berbeda dengan KinoVibe v1 yang memaksa semua film dinilai menggunakan 4 metrik tetap (`Story`, `Visual`, `Action`, `Fun`), **KinoVibe V2** memisahkan **Entitas Film (`movies`)** dari **Lensa Review Kategori (`reviews`)**.

```mermaid
erDiagram
    PROFILES ||--o{ REVIEWS : writes
    PROFILES ||--o{ CATEGORIES : creates_future
    MOVIES ||--o{ REVIEWS : has_many_lenses
    CATEGORIES ||--o{ REVIEWS : defines_metrics

    MOVIES {
        uuid id PK
        int tmdb_id UK
        text title
        int year
        text poster_url
        text backdrop_url
        text overview
        jsonb tmdb_genres
        int runtime
    }

    CATEGORIES {
        text slug PK
        text name
        text accent_color
        jsonb metrics
        text default_x_metric
        text default_y_metric
        boolean is_system
        uuid created_by FK
    }

    REVIEWS {
        uuid id PK
        uuid user_id FK
        uuid movie_id FK
        text category_slug FK
        jsonb metric_scores
        jsonb biases
        numeric base_score
        numeric final_score
        text review_text
        text[] tags
        boolean is_public
        text status
        timestamptz created_at
        timestamptz updated_at
    }
```

### Bagaimana Multi-Lens Bekerja?
1. **Satu Film, Banyak Lensa Review:** Seorang user dapat membuat review *Deadpool* di kategori **Action / Blockbuster** sekaligus review terpisah di kategori **Comedy** (constraint unik: `(user_id, movie_id, category_slug)`).
2. **Explore Berbasis Kategori:**
   - Saat user membuka tab/filter **Action / Blockbuster**, *Deadpool* tampil dengan skor & ulasan **Action / Blockbuster**-nya.
   - Saat user membuka tab/filter **Comedy**, *Deadpool* tampil dengan skor & ulasan **Comedy**-nya.
3. **Overall View & Overall Score:**
   - Saat user membuka tampilan **All Movies / Overall**, setiap film tampil sebagai 1 kartu film tunggal dengan **Overall Score** = rata-rata `final_score` dari semua review kategori yang dimiliki user pada film tersebut.
   - Di halaman **Detail Film (`view.html`)**, user dapat berpindah tab antar lensa kategori (*Action*, *Comedy*, dst.) serta melihat ringkasan **Overall Score** + tombol `+ Tambah Review Kategori Lain`.

---

## 2. Preset Kategori MVP & Mapping Warna (5 Kategori Resmi)

Pada fase MVP, kategori menggunakan **5 preset resmi** (di-seed ke tabel `categories` dengan `is_system = true`). Skema tetap dibuat dinamis berbasis JSONB agar fitur **Custom Category & Clone** di masa depan bisa langsung diaktifkan tanpa perubahan struktur database.

| Slug | Nama Kategori | Metrik Penilaian (Skala 0–10) | Default Matrix (X vs Y) | Aksen Warna *(Manga UI Palette)* |
| :--- | :--- | :--- | :--- | :--- |
| `blockbuster` | **Action / Blockbuster** *(incl. Sci-Fi & Fantasy)* | `Story`, `Action`, `Visual`, `Fun` | `Story` vs `Action` | **Burst Orange** `#E8631F` |
| `horror` | **Horror / Thriller** | `Story`, `Visual`, `Scary`, `Atmosphere` | `Story` vs `Scary` | **Crimson Attack** `#D91E2B` |
| `comedy` | **Comedy** | `Story`, `Visual`, `Humor`, `Fun` | `Story` vs `Humor` | **Rank Gold** `#D4A318` *(teks `#0A090D` bold)* |
| `animation` | **Animation** | `Story`, `Animation`, `Character`, `Vibe` | `Story` vs `Animation` | **Mecha Teal / Cyan** `#1B8F9E` / `#5BB8D4` |
| `drama` | **Drama** | `Story`, `Acting`, `Emotion`, `Visual` | `Story` vs `Emotion` | **Electric Violet / Lilac** `#7C3AED` / `#C06BF0` |

> [!TIP]
> Setiap objek metrik di `categories.metrics` menyimpan `{ key, label, description }` sehingga form input, tooltip, dan sumbu 2D Matrix ter-render 100% otomatis.

---

## 3. Scoring & Math Engine

### A. Skor Per-Kategori (Equal-Weight Average + Personal Bias)
Dihitung konsisten baik di client (`src/utils/scoring.js`) maupun di server via PostgreSQL Trigger (`trg_calculate_review_scores`):

$$
\text{Base Score} = \text{round}\!\left(\frac{\sum_{i=1}^{N} m_i}{N},\; 1\right)
$$

$$
\text{Final Score} = \text{clamp}\!\left(0.0,\; 10.0,\; \text{round}\!\left(\frac{\left(\sum_{i=1}^{N} m_i\right) + \sum b_j}{N},\; 1\right)\right)
$$

- $m_i \in [0, 10]$ adalah nilai tiap metrik kategori ($N$ = jumlah metrik kategori, default 4).
- $b_j$ adalah daftar **Personal Bias** (`+` / `-` beserta alasan).

### B. Overall Score (Antar-Kategori)
Untuk film yang direview di $K$ kategori oleh user yang sama:

$$
\text{Overall Score} = \text{round}\!\left(\frac{\sum_{k=1}^{K} \text{Final Score}_k}{K},\; 1\right)
$$

- Jika $K = 1$, maka $\text{Overall Score} = \text{Final Score}_1$.
- Disajikan melalui SQL View `user_movie_overalls` agar query *All Movies* dan *Overall Tier List* tetap cepat dan bersih.

### C. Sistem Tier (S–F)
`S: 9.0–10.0`, `A: 8.0–8.9`, `B: 7.0–7.9`, `C: 6.0–6.9`, `D: 5.0–5.9`, `E: 4.0–4.9`, `F: 0.0–3.9` — tersedia dalam mode **Overall Tier List** maupun **Category Tier List**.

---

## 4. Arah Visual & Design System (Hybrid `zerotsudios-ui` + `zerotsudio-manga-ui`)

Menggabungkan fondasi bersih dari `d:\Wengdev\zerotsudios-ui` dengan kekayaan warna & sentuhan editorial taktil dari `d:\Wengdev\zerotsudio-manga-ui`:

- **Struktur & Permukaan Utama (dari `zerotsudios-ui`):**
  - Canvas Paper `#FFFFFF`, Dim Paper `#F4F1FA`, Midnight Ink `#0A090D`, Obsidian Plate `#0A0812`.
  - Sharp `1.5px`–`2px` solid `#0A090D` ink borders & `0-blur` mechanical offset shadows (`4px 4px 0 #0A090D`, `6px 6px 0 #0A090D`).
  - Tipografi utama: `Anton` (display/skor), `Space Mono` (telemetry, metrik, badge), `Archivo` (body/review).
  - Komponen utama: `.card-tilty`, `.framed-poster`, `.badge-tape`, `.title-bar-stacked`, `.chip`, `.panel-dark`.
- **Palet Multi-Warna & Aksen Taktil (dari `zerotsudio-manga-ui`):**
  - Tidak monoton ungu — memakai warna aksen spesifik per kategori (`#E8631F` Burst Orange, `#D91E2B` Crimson, `#D4A318` Rank Gold, `#1B8F9E` Mecha Teal, `#5BB8D4` Drafting Cyan, `#7C3AED` Electric Violet).
  - Sentuhan editorial: pola *halftone* halus di header poster, *crosshatch diagonal* untuk tab/pilihan kategori aktif, *Rank Gold* untuk S-Tier, serta badge/stamp aksen.
  - **Aturan Kontras Ketat:** Warna terang (Lilac `#C06BF0`, Rank Gold `#D4A318`, Drafting Cyan `#5BB8D4`) **wajib** memakai teks Midnight Ink `#0A090D` extra-bold.

---

## 5. Roadmap Bertahap dengan Sub-Fase Kecil *(Review di Setiap Checkpoint)*

Setiap sub-fase dikerjakan secara terisolasi dan **berhenti di checkpoint** agar kamu bisa mereview kode & tampilannya secara teliti sebelum lanjut ke sub-fase berikutnya.

### 🟢 Fase 1 — Fondasi & MVP Inti

#### 🔹 Sub-Fase 1A — Scaffold Proyek & Hybrid Design System
- Buat folder workspace baru `d:\Wengdev\KinoVibeV2` (Vite + Tailwind CSS + konfigurasi multi-page + Vercel serverless proxy `/api/tmdb/*` dari pola KinoVibe v1).
- Integrasikan base CSS `zerotsudios-ui` + token warna variatif & utilitas taktil `zerotsudio-manga-ui` di `src/styles/`.
- Bangun **`index.html`** (Landing page + preview gaya kartu multi-warna untuk 5 kategori) agar arah visualnya bisa langsung kamu review & koreksi sejak awal.
- ⏸️ **Checkpoint 1A:** Review struktur folder, warna tiap kategori, dan tampilan landing/komponen UI.

#### 🔹 Sub-Fase 1B — Database Schema, RLS & Scoring Engine
- Buat `supabase/migrations/001_v2_initial_schema.sql`: tabel `profiles`, `categories` (+ seed 5 preset resmi), `movies`, `reviews`, trigger `trg_calculate_review_scores` (kalkulasi JSONB dinamis), view `user_movie_overalls`, index, dan RLS policies.
- Buat `src/categories.js` (definisi 5 preset kategori, metrik, warna, dan default matrix axis) serta `src/utils/scoring.js` (kalkulator N-metrik, Bias, Overall, Tier).
- Jalankan verifikasi unit untuk `scoring.js` (edge cases 3–5 metrik, bias positif/negatif, clamping, rata-rata overall).
- ⏸️ **Checkpoint 1B:** Review skema SQL, rumus skor, dan daftar metrik tiap kategori.

#### 🔹 Sub-Fase 1C — Auth & Service Layer
- Buat layer service bersih: `src/config.js`, `api.service.js`, `auth.service.js`, `tmdb.service.js`, `category.service.js`, `movie.service.js`, dan `src/utils/ui.js` (navbar global, toast, modal, skeleton).
- Bangun **`login.html`** (Login / Register Supabase dengan gaya Hybrid Zerotsudios UI).
- ⏸️ **Checkpoint 1C:** Review alur autentikasi, navigasi global, dan kontrak API service layer.

#### 🔹 Sub-Fase 1D — Form Review Dinamis (`add.html`)
- Autocomplete pencarian film via `/api/tmdb/search` & auto-fill metadata via `/api/tmdb/details`.
- Pemilih **Kategori Lensa** (5 tab/kartu berwarna) -> slider metrik berubah dinamis mengikuti kategori terpilih.
- Input **Personal Bias** (`+`/`-` dengan alasan), review teks, tags, dan live preview **Base Score**, **Final Score**, & **Tier Badge**.
- Dukungan mode edit (`?edit=<reviewId>`) dan tambah lensa baru untuk film yang sudah ada (`?movieId=<movieId>`).
- ⏸️ **Checkpoint 1D:** Review UX pengisian review, perubahan metrik dinamis, dan kalkulasi live score.

#### 🔹 Sub-Fase 1E — Library Multi-Lens (`library.html`) & Movie Dossier (`view.html`)
- **`library.html`**: Switcher tab **Overall** + **5 Kategori** (dengan indikator warna kategori), pencarian, sorting, dan kartu film `.card-tilty` yang menampilkan skor sesuai lensa aktif.
- **`view.html`**: Dossier detail film dengan ringkasan **Overall Score**, tab switcher **Multi-Lens** (pindah antar ulasan kategori pada film yang sama), breakdown metrik chip, bias, dan tombol `+ Tambah Review Kategori Lain`.
- ⏸️ **Checkpoint 1E:** End-to-end review alur Multi-Lens (contoh: *Deadpool* di Action/Blockbuster + Comedy -> cek di tab Action, Comedy, dan Overall).

---

### 🔵 Fase 2 — Tier List, 2D Matrix Dinamis & Export PNG
- **🔹 Sub-Fase 2A — Auto Tier List S–F (`tiers.html`):** Switcher Overall vs per Kategori dengan styling warna kategori.
- **🔹 Sub-Fase 2B — Dynamic 2D Matrix (`matrix.html`):** Pilih kategori -> default X/Y axis otomatis -> bebas ganti sumbu X & Y di dalam Obsidian Plate console.
- **🔹 Sub-Fase 2C — Shareable PNG Poster Export (`src/utils/export-image.js`):** Export Tier List & Matrix (1:1, 9:16, 16:9) bergaya Neobrutalist Poster.

---

### 🟣 Fase 3 — Community Feed & Cinephile Profile
- **🔹 Sub-Fase 3A — Community Feed (`community.html`):** Feed publik dengan filter per kategori, S-Tier showcase, dan pencarian.
- **🔹 Sub-Fase 3B — Cinephile Profile (`profile.html`):** Profil publik (`?u=@username`), statistik per kategori favorit, avatar, dan social links.

---

### 🟡 Fase 4 — Future Expansion *(Ditahan sesuai arahan)*
- **🔹 Sub-Fase 4A — Custom Category Builder & Clone Template** (`is_system = false`).
- **🔹 Sub-Fase 4B — Letterboxd CSV Import/Export & Admin Dashboard**.
