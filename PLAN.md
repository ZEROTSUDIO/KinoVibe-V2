# 🎬 KinoVibe V2 — Architecture & Development Checklist (Collections-First Multi-Lens)

> **Workspace:** `d:\Wengdev\KinoVibeV2` *(separate from `d:\Wengdev\KinoVibe`)*  
> **Branding:** **KinoVibe** (v2.0 — Multi-Lens Collections Edition)  
> **UI Language Standard:** **English** *(all pages, labels, buttons, toasts, and error messages)*  
> **Tech Stack:** Vite + Vanilla ES Modules + Tailwind CSS + Supabase (PostgreSQL, Auth, RLS, Publishable Key) + Vercel Serverless (`/api/tmdb/*`)  
> **Design System:** **Hybrid `zerotsudios-ui` + `zerotsudio-manga-ui`** *(Zerotsudios UI structure & paper/obsidian surfaces + Manga UI multi-color category accents & tactile details)*

---

## 1. Core Architecture: Category-as-Collection & Multi-Lens Review

- Each **Category** acts as a dedicated **Collection Workspace** (`collection.html?cat=<slug>`) with its own **Films**, **Tier List (S–F)**, **2D Matrix**, and **`+ Add to [Collection]`** flow.
- The review form (`add.html`) is **category-locked** (no category dropdown inside the form). Clicking **`+ Add Film`** in the navbar opens a **Destination Collection Picker Modal** first.
- One canonical film (`public.movies`) can belong to **multiple collections** as separate category reviews (`UNIQUE (user_id, movie_id, category_slug)`).
- **Movie Dossier (`view.html`)** aggregates all active lenses into one **Overall Score** (average across completed collections) and provides multi-lens tab switching + a quick collection picker for unreviewed collections.

### 5 Official Preset Collections (MVP)

| Code | Slug | Collection Name | Metrics (0–10) | Default Matrix (X vs Y) | Accent Color |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `01` | `blockbuster` | **Action / Blockbuster** *(incl. Sci-Fi & Fantasy)* | `Story`, `Action`, `Visual`, `Fun` | `Story` vs `Action` | Burst Orange `#E8631F` |
| `02` | `horror` | **Horror / Thriller** | `Story`, `Visual`, `Scary`, `Atmosphere` | `Story` vs `Scary` | Crimson Attack `#D91E2B` |
| `03` | `comedy` | **Comedy** | `Story`, `Visual`, `Humor`, `Fun` | `Story` vs `Humor` | Rank Gold `#D4A318` *(ink `#0A090D`)* |
| `04` | `animation` | **Animation** | `Story`, `Animation`, `Character`, `Vibe` | `Story` vs `Animation` | Mecha Teal `#1B8F9E` |
| `05` | `drama` | **Drama** | `Story`, `Acting`, `Emotion`, `Visual` | `Story` vs `Emotion` | Electric Violet `#7C3AED` |

---

## 2. Master Progress Checklist

### 🟢 Phase 1 — Foundation, Auth & Collections-First MVP *(Completed)*
- [x] **Sub-Phase 1A — Workspace Scaffold & Hybrid Design System**
  - [x] Create `d:\Wengdev\KinoVibeV2` (Vite, Tailwind, Vercel TMDB proxy, `.gitignore`, `.env`)
  - [x] Build Hybrid `zerotsudios-ui` × `zerotsudio-manga-ui` CSS & 5-category color tokens
  - [x] Build `index.html` landing page with **Absolute Kino** (`public/hero.jpeg`) diagonal split hero & interactive Multi-Lens demo
- [x] **Sub-Phase 1B — Database Schema, RLS & Scoring Engine**
  - [x] Author `supabase/migrations/001_v2_initial_schema.sql` (`profiles`, `categories` + 5 presets, `movies`, `reviews`, JSONB trigger, `user_movie_overalls` view, RLS)
  - [x] Build & unit-test `src/utils/scoring.js` (generalized N-metric, Personal Bias, Overall average, S–F tiers)
  - [x] Adopt Supabase new **Publishable Key** (`sb_publishable_...`) standard
- [x] **Sub-Phase 1C — Auth & Service Layer**
  - [x] Build `config.js`, `api.service.js`, `auth.service.js`, `category.service.js`, `tmdb.service.js`, `movie.service.js`
  - [x] Build `src/utils/ui.js` (global navbar, neobrutalist toasts) & `login.html` auth portal
- [x] **Sub-Phase 1D — Dynamic Review Form (`add.html`)**
  - [x] TMDB autocomplete search & metadata auto-fill (with Vite proxy error forwarding)
  - [x] Dynamic metric sliders, Personal Bias builder, sticky Live Score Dossier preview
- [x] **Sub-Phase 1E — Multi-Lens Library & Movie Dossier (`view.html`)**
  - [x] Initial multi-lens library view & `view.html` dossier with multi-lens tabs and Overall Score
- [x] **Sub-Phase 1F — Collections-First Refactor & English UI Standardization**
  - [x] Upgrade `library.html` into **Collections Hub** (5 Collection Cards + All Films Overall)
  - [x] Create dedicated **Collection Workspace** (`collection.html?cat=<slug>`) with `Films | Tier List | 2D Matrix` sub-tabs
  - [x] Lock `add.html` to destination collection (no category dropdown in form) + add navbar **`+ Add Film` Collection Picker Modal**
  - [x] Add inline Quick Collection Picker in `view.html`
  - [x] Standardize 100% of UI copy & service messages to **English**

---

### 🔵 Phase 2 — Tier List, Dynamic 2D Matrix & PNG Export *(Completed)*
- [x] **Sub-Phase 2A — Auto Tier List (S–F)**
  - [x] Build reusable Neobrutalist Tier List renderer (`src/utils/tierlist.js`) with compact 68×102px full-bleed poster tiles, 68px tier plates, score badges, and click-to-dossier links
  - [x] Activate **02 · Tier List (S–F)** sub-tab inside `collection.html?cat=<slug>&tab=tiers` (ranked by collection `final_score`)
  - [x] Add **Overall Tier List** switcher inside `library.html` (All Films Grid ↔ Overall Tier List ranked by `overall_score`)
- [x] **Sub-Phase 2B — Dynamic 2D Matrix Console**
  - [x] Build compact interactive 2D Scatter Matrix renderer (`src/utils/matrix.js`) inside an Obsidian Plate console with quadrant labels, `0–10` vs `3–10 Zoom` toggle, highlight filter, hover telemetry, and click-to-dossier nodes
  - [x] Activate **03 · 2D Matrix** sub-tab inside `collection.html?cat=<slug>&tab=matrix`
  - [x] Auto-load each collection's default X vs Y axes + dropdowns to swap X & Y freely across all 4 collection metrics (plus `Final Score` & `Base Score`)
  - [x] Add Neobrutalist pagination (`12 / 24 / 48 / Show All`) to film grids in `collection.html` & `library.html`
- [x] **Sub-Phase 2C — Shareable Neobrutalist PNG Poster Export**
  - [x] Build HTML5 Canvas exporter (`src/utils/export-image.js`) supporting **1:1 Square**, **9:16 Story**, and **16:9 Wide** formats with live preview modal
  - [x] Wire **Export PNG** (Download + Copy Image) buttons into both **Tier List** (collection & overall) and **2D Matrix** views

---

### 🟣 Phase 3 — Community Feed & Cinephile Profile *(Completed)*
- [x] **Sub-Phase 3A — Community Feed (`community.html`)**
  - [x] Public reviews feed filterable by Collection (`Blockbuster`, `Horror`, `Comedy`, `Animation`, `Drama`), `Recent / S-Tier / Top Rated` modes, top tags, search, pagination, and reviewer attribution in `view.html`
- [x] **Sub-Phase 3B — Cinephile Profile (`profile.html`)**
  - [x] Public profile (`?u=@username` & `?id=uuid`), headline cinephile stats, 5-collection breakdown, public reviews & Tier List showcase, avatar emoji/URL presets, favorite collection highlight, owner edit modal, and verified social links (Letterboxd, X, Instagram, YouTube, Website)

---

### 🟡 Phase 4 — Future Expansion *(Deferred)*
- [ ] **Sub-Phase 4A — Custom Category Collection Builder & Clone Template** (`is_system = false`)
- [ ] **Sub-Phase 4B — Letterboxd CSV Import/Export & Admin Moderation Portal**
