-- ====================================================================
-- KinoVibe V2 — Initial Multi-Lens Database Schema & RLS Migration
-- ====================================================================
-- Architecture:
--   1. public.profiles            : User profiles & admin roles
--   2. public.categories          : 5 official MVP presets (+ future custom categories)
--   3. public.movies              : Canonical movie metadata (shared by TMDB ID)
--   4. public.reviews             : Multi-lens category reviews (1 movie -> N categories per user)
--   5. trg_calculate_review_scores: Dynamic JSONB N-metric + bias score trigger
--   6. public.user_movie_overalls : Security-invoker view for Overall Score aggregation
-- ====================================================================

-- 1. PROFILES TABLE
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text NOT NULL,
  username text UNIQUE,
  display_name text,
  avatar_url text DEFAULT '',
  bio text DEFAULT '',
  socials jsonb DEFAULT '{}'::jsonb,
  favorite_category text DEFAULT 'blockbuster',
  is_admin boolean NOT NULL DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Helper: check if caller is admin (SECURITY DEFINER avoids recursive RLS)
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND is_admin = true
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON public.profiles;
CREATE POLICY "Public profiles are viewable by everyone"
  ON public.profiles FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Users can insert their own profile" ON public.profiles;
CREATE POLICY "Users can insert their own profile"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
CREATE POLICY "Users can update their own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id OR public.is_admin())
  WITH CHECK (auth.uid() = id OR public.is_admin());

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, email, display_name)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'display_name', split_part(NEW.email, '@', 1))
  )
  ON CONFLICT (id) DO UPDATE
  SET email = EXCLUDED.email,
      updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


-- 2. CATEGORIES TABLE (5 Official Presets + Future Custom Category Ready)
CREATE TABLE IF NOT EXISTS public.categories (
  slug text PRIMARY KEY,
  code text NOT NULL DEFAULT '00',
  name text NOT NULL,
  short_name text NOT NULL,
  subtitle text DEFAULT '',
  accent text NOT NULL DEFAULT '#7C3AED',
  accent_ink text NOT NULL DEFAULT '#FFFFFF',
  default_x text NOT NULL,
  default_y text NOT NULL,
  metrics jsonb NOT NULL,
  is_system boolean NOT NULL DEFAULT false,
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  sort_order integer NOT NULL DEFAULT 100,
  created_at timestamptz DEFAULT now(),
  CONSTRAINT check_metrics_is_array CHECK (jsonb_typeof(metrics) = 'array' AND jsonb_array_length(metrics) >= 2)
);

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "System and public categories are viewable by everyone" ON public.categories;
CREATE POLICY "System and public categories are viewable by everyone"
  ON public.categories FOR SELECT
  USING (is_system = true OR created_by = auth.uid() OR public.is_admin());

DROP POLICY IF EXISTS "Admins can manage system categories" ON public.categories;
CREATE POLICY "Admins can manage system categories"
  ON public.categories FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- Seed 5 Official MVP Preset Categories
INSERT INTO public.categories (slug, code, name, short_name, subtitle, accent, accent_ink, default_x, default_y, metrics, is_system, sort_order)
VALUES
  (
    'blockbuster', '01', 'Action / Blockbuster', 'Blockbuster',
    'Includes Sci-Fi & Fantasy Spectacles', '#E8631F', '#FFFFFF',
    'story', 'action',
    '[
      {"key":"story","label":"Story","description":"Plot structure, pacing, stakes & screenplay"},
      {"key":"action","label":"Action","description":"Choreography, set pieces, tension & spectacle"},
      {"key":"visual","label":"Visual","description":"Cinematography, VFX, production design & style"},
      {"key":"fun","label":"Fun","description":"Pure entertainment value, hype & rewatchability"}
    ]'::jsonb,
    true, 1
  ),
  (
    'horror', '02', 'Horror / Thriller', 'Horror',
    'Dread, Suspense & Psychological Terror', '#D91E2B', '#FFFFFF',
    'story', 'scary',
    '[
      {"key":"story","label":"Story","description":"Mystery, lore, twist payoff & narrative grip"},
      {"key":"visual","label":"Visual","description":"Lighting, creature design, framing & sound"},
      {"key":"scary","label":"Scary","description":"Effective scares, dread & lasting chills"},
      {"key":"atmosphere","label":"Atmosphere","description":"Mood, tension build-up & immersive unease"}
    ]'::jsonb,
    true, 2
  ),
  (
    'comedy', '03', 'Comedy', 'Comedy',
    'Satire, Buddy Comedy & Chaos', '#D4A318', '#0A090D',
    'story', 'humor',
    '[
      {"key":"story","label":"Story","description":"Premise, comedic setup & payoff structure"},
      {"key":"visual","label":"Visual","description":"Visual gags, editing timing & presentation"},
      {"key":"humor","label":"Humor","description":"Laugh-out-loud hit rate & witty writing"},
      {"key":"fun","label":"Fun","description":"Good vibes, chemistry & comfort rewatch factor"}
    ]'::jsonb,
    true, 3
  ),
  (
    'animation', '04', 'Animation', 'Animation',
    'Anime, 2D Craft & Stylized Features', '#1B8F9E', '#FFFFFF',
    'story', 'animation',
    '[
      {"key":"story","label":"Story","description":"Narrative depth, themes & emotional arc"},
      {"key":"animation","label":"Animation","description":"Sakuga, art direction, fluidity & craft"},
      {"key":"character","label":"Character","description":"Memorable cast, voice acting & chemistry"},
      {"key":"vibe","label":"Vibe","description":"Soundtrack, world feel & artistic soul"}
    ]'::jsonb,
    true, 4
  ),
  (
    'drama', '05', 'Drama', 'Drama',
    'Character Studies, Romance & Prestige', '#7C3AED', '#FFFFFF',
    'story', 'emotion',
    '[
      {"key":"story","label":"Story","description":"Screenplay, dialogue depth & thematic weight"},
      {"key":"acting","label":"Acting","description":"Lead/supporting performances & authenticity"},
      {"key":"emotion","label":"Emotion","description":"Heartbreak, resonance & lingering impact"},
      {"key":"visual","label":"Visual","description":"Direction, cinematography & visual storytelling"}
    ]'::jsonb,
    true, 5
  )
ON CONFLICT (slug) DO UPDATE SET
  code = EXCLUDED.code,
  name = EXCLUDED.name,
  short_name = EXCLUDED.short_name,
  subtitle = EXCLUDED.subtitle,
  accent = EXCLUDED.accent,
  accent_ink = EXCLUDED.accent_ink,
  default_x = EXCLUDED.default_x,
  default_y = EXCLUDED.default_y,
  metrics = EXCLUDED.metrics,
  is_system = EXCLUDED.is_system,
  sort_order = EXCLUDED.sort_order;


-- 3. MOVIES TABLE (Canonical Film Metadata)
CREATE TABLE IF NOT EXISTS public.movies (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  tmdb_id integer UNIQUE,
  title text NOT NULL,
  year integer,
  poster_url text DEFAULT '',
  backdrop_url text DEFAULT '',
  overview text DEFAULT '',
  tmdb_genres jsonb DEFAULT '[]'::jsonb,
  runtime integer,
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL DEFAULT auth.uid(),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  CONSTRAINT check_movie_title_non_empty CHECK (length(trim(title)) > 0),
  CONSTRAINT check_movie_valid_year CHECK (year IS NULL OR (year >= 1888 AND year <= 2100))
);

ALTER TABLE public.movies ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Movies metadata are viewable by everyone" ON public.movies;
CREATE POLICY "Movies metadata are viewable by everyone"
  ON public.movies FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Authenticated users can insert movies" ON public.movies;
CREATE POLICY "Authenticated users can insert movies"
  ON public.movies FOR INSERT
  WITH CHECK (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS "Creator or admin can update movie metadata" ON public.movies;
CREATE POLICY "Creator or admin can update movie metadata"
  ON public.movies FOR UPDATE
  USING (auth.uid() = created_by OR public.is_admin())
  WITH CHECK (auth.uid() = created_by OR public.is_admin());


-- 4. REVIEWS TABLE (Multi-Lens Category Reviews)
CREATE TABLE IF NOT EXISTS public.reviews (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE DEFAULT auth.uid(),
  movie_id uuid NOT NULL REFERENCES public.movies(id) ON DELETE CASCADE,
  category_slug text NOT NULL REFERENCES public.categories(slug) ON UPDATE CASCADE,
  metric_scores jsonb NOT NULL DEFAULT '{}'::jsonb,
  biases jsonb NOT NULL DEFAULT '[]'::jsonb,
  base_score numeric(3,1) NOT NULL DEFAULT 5.0,
  final_score numeric(3,1) NOT NULL DEFAULT 5.0,
  review_text text DEFAULT '',
  tags text[] DEFAULT '{}'::text[],
  is_public boolean NOT NULL DEFAULT true,
  status text NOT NULL DEFAULT 'completed',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  CONSTRAINT uq_user_movie_category UNIQUE (user_id, movie_id, category_slug),
  CONSTRAINT check_metric_scores_object CHECK (jsonb_typeof(metric_scores) = 'object'),
  CONSTRAINT check_biases_array CHECK (jsonb_typeof(biases) = 'array'),
  CONSTRAINT check_review_status CHECK (status IN ('completed', 'watchlist', 'dropped'))
);

ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can read own or public reviews" ON public.reviews;
CREATE POLICY "Users can read own or public reviews"
  ON public.reviews FOR SELECT
  USING (auth.uid() = user_id OR is_public = true OR public.is_admin());

DROP POLICY IF EXISTS "Users can insert their own reviews" ON public.reviews;
CREATE POLICY "Users can insert their own reviews"
  ON public.reviews FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users or admins can update reviews" ON public.reviews;
CREATE POLICY "Users or admins can update reviews"
  ON public.reviews FOR UPDATE
  USING (auth.uid() = user_id OR public.is_admin())
  WITH CHECK (
    (auth.uid() = user_id AND user_id = (SELECT r.user_id FROM public.reviews r WHERE r.id = id))
    OR public.is_admin()
  );

DROP POLICY IF EXISTS "Users or admins can delete reviews" ON public.reviews;
CREATE POLICY "Users or admins can delete reviews"
  ON public.reviews FOR DELETE
  USING (auth.uid() = user_id OR public.is_admin());


-- 5. AUTOMATIC DYNAMIC N-METRIC + BIAS SCORE CALCULATION TRIGGER
CREATE OR REPLACE FUNCTION public.calculate_review_scores()
RETURNS trigger AS $$
DECLARE
  v_cat_metrics jsonb;
  v_metric_elem jsonb;
  v_key text;
  v_val numeric;
  v_metric_sum numeric := 0;
  v_metric_count integer := 0;
  v_bias_elem jsonb;
  v_bias_amt numeric;
  v_bias_total numeric := 0;
  v_base numeric;
  v_final numeric;
BEGIN
  -- Fetch expected metrics definition for this review's category
  SELECT metrics INTO v_cat_metrics
  FROM public.categories
  WHERE slug = NEW.category_slug;

  -- Sum all metric scores defined by the category (clamped 0..10, default 5 if missing)
  IF v_cat_metrics IS NOT NULL AND jsonb_typeof(v_cat_metrics) = 'array' THEN
    FOR v_metric_elem IN SELECT * FROM jsonb_array_elements(v_cat_metrics)
    LOOP
      v_key := v_metric_elem->>'key';
      IF v_key IS NOT NULL THEN
        BEGIN
          v_val := COALESCE((NEW.metric_scores->>v_key)::numeric, 5.0);
        EXCEPTION WHEN OTHERS THEN
          v_val := 5.0;
        END;
        v_val := GREATEST(0.0, LEAST(10.0, v_val));
        v_metric_sum := v_metric_sum + v_val;
        v_metric_count := v_metric_count + 1;
      END IF;
    END LOOP;
  END IF;

  -- Fallback if category had no metrics (defensive)
  IF v_metric_count = 0 THEN
    v_metric_count := 1;
    v_metric_sum := 5.0;
  END IF;

  -- Sum all biases in jsonb array
  IF NEW.biases IS NOT NULL AND jsonb_typeof(NEW.biases) = 'array' THEN
    FOR v_bias_elem IN SELECT * FROM jsonb_array_elements(NEW.biases)
    LOOP
      IF jsonb_typeof(v_bias_elem) = 'object' AND v_bias_elem ? 'amount' THEN
        BEGIN
          v_bias_amt := (v_bias_elem->>'amount')::numeric;
          v_bias_total := v_bias_total + COALESCE(v_bias_amt, 0);
        EXCEPTION WHEN OTHERS THEN
          -- Ignore malformed bias
        END;
      END IF;
    END LOOP;
  END IF;

  -- Equal-weight average + personal bias (clamped 0.0 to 10.0)
  v_base := ROUND(v_metric_sum / v_metric_count, 1);
  v_final := ROUND((v_metric_sum + v_bias_total) / v_metric_count, 1);
  v_final := GREATEST(0.0, LEAST(10.0, v_final));

  NEW.base_score := v_base;
  NEW.final_score := v_final;
  NEW.updated_at := now();

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_calculate_review_scores ON public.reviews;
CREATE TRIGGER trg_calculate_review_scores
  BEFORE INSERT OR UPDATE ON public.reviews
  FOR EACH ROW EXECUTE FUNCTION public.calculate_review_scores();


-- 6. OVERALL SCORE AGGREGATION VIEW (Multi-Lens -> 1 Overall Score per User+Movie)
CREATE OR REPLACE VIEW public.user_movie_overalls
WITH (security_invoker = true) AS
SELECT
  r.user_id,
  r.movie_id,
  m.tmdb_id,
  m.title,
  m.year,
  m.poster_url,
  m.backdrop_url,
  m.overview,
  m.tmdb_genres,
  m.runtime,
  COUNT(r.id)::integer AS review_count,
  ROUND(AVG(r.final_score), 1) AS overall_score,
  ARRAY_AGG(r.category_slug ORDER BY r.created_at ASC) AS categories,
  MAX(r.updated_at) AS latest_reviewed_at
FROM public.reviews r
JOIN public.movies m ON m.id = r.movie_id
WHERE r.status = 'completed'
GROUP BY
  r.user_id, r.movie_id,
  m.tmdb_id, m.title, m.year, m.poster_url, m.backdrop_url, m.overview, m.tmdb_genres, m.runtime;


-- 7. PERFORMANCE INDEXES
CREATE INDEX IF NOT EXISTS idx_movies_tmdb_id ON public.movies(tmdb_id);
CREATE INDEX IF NOT EXISTS idx_reviews_user_id ON public.reviews(user_id);
CREATE INDEX IF NOT EXISTS idx_reviews_user_category ON public.reviews(user_id, category_slug, final_score DESC);
CREATE INDEX IF NOT EXISTS idx_reviews_movie_id ON public.reviews(movie_id);
CREATE INDEX IF NOT EXISTS idx_reviews_public_category ON public.reviews(category_slug, created_at DESC) WHERE is_public = true;
CREATE INDEX IF NOT EXISTS idx_reviews_tags_gin ON public.reviews USING GIN (tags);

-- ====================================================================
-- End of KinoVibe V2 Initial Migration
-- ====================================================================
