-- ====================================================================
-- KinoVibe V2 — One-Time Import from KinoVibe v1 (movies_rows.csv)
-- Total source rows: 98 | Target collection: blockbuster
-- Safe & idempotent: upserts movies + reviews, normalizes bias reason -> label
-- Server trigger automatically calculates base_score & final_score
-- ====================================================================

DO $$
DECLARE
  v_user_id uuid;
  v_movie_id uuid;
BEGIN
  -- Automatically picks your first user account in KinoVibe V2.
  -- If you have multiple accounts, add: WHERE email = 'your@email.com'
  SELECT id INTO v_user_id
  FROM auth.users
  ORDER BY created_at ASC
  LIMIT 1;

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'No user found in auth.users. Please sign up in KinoVibe V2 first before running this import.';
  END IF;

  -- [1] Dune
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (438631, 'Dune', 2021, 'https://image.tmdb.org/t/p/w500/v1tRXZ4JtD2Iv6fjkPvT4GiwslV.jpg', 'https://image.tmdb.org/t/p/w1280/xS0g3s4blsiPmtpjjb7chFjI1ip.jpg', 'Paul Atreides, a brilliant and gifted young man born into a great destiny beyond his understanding, must travel to the most dangerous planet in the universe to ensure the future of his family and his people. As malevolent forces explode into conflict over the planet''s exclusive supply of the most precious resource in existence - a commodity capable of unlocking humanity''s greatest potential - only those who can conquer their fear will survive.', '["Science Fiction","Adventure"]'::jsonb, 155, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":9,"action":5,"visual":10,"fun":5}'::jsonb, '[]'::jsonb, '', '{}'::text[], true, 'completed', '2026-12-08 10:56:44.989984+00'::timestamptz, '2026-12-08 10:56:44.989984+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [2] Thunderbolts*
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (986056, 'Thunderbolts*', 2025, 'https://image.tmdb.org/t/p/w500/hqcexYHbiTBfDIdDWxrxPtVndBX.jpg', 'https://image.tmdb.org/t/p/w1280/rthMuZfFv4fqEU4JVbgSW9wQ8rs.jpg', 'After finding themselves ensnared in a death trap, seven disillusioned castoffs must embark on a dangerous mission that will force them to confront the darkest corners of their pasts.', '["Action","Science Fiction","Adventure"]'::jsonb, 127, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":9.5,"action":6,"visual":7,"fun":6}'::jsonb, '[{"amount":1,"label":"Crying"}]'::jsonb, 'I''m genuinely surprised this movie was good because I expected MCU''s Suicide Squad and it wasn''t, the character-first approach feels like early MCU with Ghost actually being interesting and Yelena and Bob being the best part, the story is dark and mature following depression and loneliness with humor that doesn''t get annoying, and the grey color grading actually serves the narrative with the ending being brighter to symbolize new beginnings.still It''s less action-heavy than most MCU movies and most of the Thunderbolts members have the same powers with gun, punch, kick, super soldier stuff, with Ghost being the only unique one and Sentry being great but underused. Still, it''s a great movie. A character-driven superhero film that actually cares about its characters. It''s the kind of movie I thought Marvel forgot how to make', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 06:44:33.364486+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [3] The Fantastic 4: First Steps
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (617126, 'The Fantastic 4: First Steps', 2025, 'https://image.tmdb.org/t/p/w500/nf5qaSEvyYSNeFH0YhSs5EsBLX9.jpg', 'https://image.tmdb.org/t/p/w1280/s94NjfKkcSczZ1FembwmQZwsuwY.jpg', 'Against the vibrant backdrop of a 1960s-inspired, retro-futuristic world, Marvel''s First Family is forced to balance their roles as heroes with the strength of their family bond, while defending Earth from a ravenous space god called Galactus and his enigmatic Herald, Silver Surfer.', '["Science Fiction","Adventure","Action"]'::jsonb, 115, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8,"action":6,"visual":9,"fun":7}'::jsonb, '[{"amount":1,"label":"cool space scenes"}]'::jsonb, 'they made a Fantastic Four movie that doesn''t suck by sitting perfectly between campy and serious with a family space adventure vibe, the space stuff is actually good with no built-in gravity and a black hole scene that feels like Interstellar, the retro-futuristic 60s aesthetic works the score is great, and Galactus is finally a real giant man with a terrifyingly deep voice instead of a space cloud. but also They just redid the plot of Rise of the Silver Surfer with the same story beats minus Doctor Doom, Pedro Pascal is miscast because he doesn''t give off the  Reed Richards vibe and he''s in every franchise now, and there''s less action with Reed barely using his stretchy powers, the Thing doing nothing, and Silver Surfer just chasing people. Still, it''s a good movie. A solid start for the Fantastic Four in the MCU. it''s the best Fantastic Four movie we''ve ever gotten. And it gives me hope for Phase Six', ARRAY['mcu', 'marvel', 'fantastic-four']::text[], true, 'completed', '2026-09-06 06:46:16.562906+00'::timestamptz, '2026-09-12 05:02:40.690923+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [4] Fantastic Four
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (9738, 'Fantastic Four', 2005, 'https://image.tmdb.org/t/p/w500/4YMcYEFS8sFuW3soP1HVmgR3cSm.jpg', 'https://image.tmdb.org/t/p/w1280/2cDXXLirYsoP6rk9B8yrvNHbbFy.jpg', 'During a space voyage, four scientists are altered by cosmic rays: Reed Richards gains the ability to stretch his body; Sue Storm can become invisible; Johnny Storm controls fire; and Ben Grimm is turned into a super-strong … thing. Together, these "Fantastic Four" must now thwart the evil plans of Dr. Doom and save the world from certain destruction.', '["Action","Fantasy","Science Fiction"]'::jsonb, 106, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":6.5,"visual":6,"fun":7.5}'::jsonb, '[{"amount":-1,"label":"dr doom butchered"}]'::jsonb, 'the casting is almost perfect with Reed looking straight from the comic and the Thing''s practical costume being iconic and Chris Evans being better as Human Torch than Captain America, the movie feels like a Fantastic Four movie with fun family sitcom drama and emotional moments like Ben Grimm''s wedding ring struggle and the Brooklyn Bridge sequence, and the teamwork with creative power use is fun. What I didn''t like? Jessica Alba is not great as Sue Storm because the writing is flat and she''s mostly there for a naked invisible joke, and Doctor Doom is wasted with a copy-paste Green Goblin origin and vague powers and no Latverian king energy. It''s a fun movie. A product of its time. It''s not the best Fantastic Four movie. But it''s not the worst either. That would be Fant4stic. And we''ll get to that later. For now, this is a solid, campy, fun superhero movie', ARRAY['marvel', 'fantastic-four']::text[], true, 'completed', '2026-09-06 10:42:35.582202+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [5] Shazam! Fury of the Gods
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (594767, 'Shazam! Fury of the Gods', 2023, 'https://image.tmdb.org/t/p/w500/3GrRgt6CiLIUXUtoktcv1g2iwT5.jpg', 'https://image.tmdb.org/t/p/w1280/kQV9sV0IbastbU5FYxuYwxfMawz.jpg', 'Billy Batson and his foster siblings, who transform into superheroes by saying "Shazam!", are forced to get back into action and fight the Daughters of Atlas, who they must stop from using a weapon that could destroy the world.', '["Comedy","Action","Fantasy"]'::jsonb, 130, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4,"action":7,"visual":5,"fun":6}'::jsonb, '[{"amount":1,"label":"Dragon"},{"amount":-0.5,"label":"gal gadot"}]'::jsonb, 'the visuals are better and the dragon is actually cool. What I didn''t like? Everything else. It''s basically the same movie as the first one but less interesting with a weaker story, the humor is more annoying with forced jokes everywhere, the villains are generic evil goddesses when Black Adam should''ve been the villain but The Rock''s ego got in the way, and it''s a sequel that exists because the first movie made money not because there was a story to tell. It''s a movie. It exists. And that''s the nicest thing I can say about it. It''s not terrible. It''s not great. It''s just... there. Like a screensaver. Or a beige wall. Or this review. Which is also just kind of there. Because the movie gave me nothing to work with. And that''s the most damning thing I can say.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:16:29.268102+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [6] Guardians of the Galaxy Vol. 2
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (283995, 'Guardians of the Galaxy Vol. 2', 2017, 'https://image.tmdb.org/t/p/w500/y4MBh0EjBlMuOzv9axM4qJlmhzz.jpg', 'https://image.tmdb.org/t/p/w1280/aJn9XeesqsrSLKcHfHP4u5985hn.jpg', 'The Guardians must fight to keep their newfound family together as they unravel the mysteries of Peter Quill''s true parentage.', '["Science Fiction","Adventure","Action"]'::jsonb, 137, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6.5,"action":7,"visual":8.5,"fun":8.5}'::jsonb, '[{"amount":1,"label":"Crying"}]'::jsonb, 'the movie is still fun with great character dynamics and the new addition of Mantis works well, the visuals are amazing and colorful with it being the most vibrant Marvel movie, and the emotional moments genuinely hit hard with the Ego twist being dark and Yondu''s sacrifice making me cry. but The Marvel humor downfall starts here with emotional scenes getting interrupted by jokes that don''t land, Ego is mostly an exposition character and the gold people are boring filler threats, I still don''t care about the old music needle drops, and the space battle scenes remind me why I hate Star Wars. It''s a good movie. Not as good as the first one. But still a fun time with a lot of heart. Yondu alone makes it worth watching.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 03:43:56.830013+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [7] X-Men Origins: Wolverine
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (2080, 'X-Men Origins: Wolverine', 2009, 'https://image.tmdb.org/t/p/w500/yj8LbTju1p7CUJg7US2unSBk33s.jpg', 'https://image.tmdb.org/t/p/w1280/p4GzAzjlL7lXIVGvayg7zvzGTSi.jpg', 'After seeking to live a normal life after 200 years, Logan sets out to avenge a death by undergoing the mutant Weapon X program and becoming Wolverine.', '["Adventure","Action","Science Fiction"]'::jsonb, 107, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3,"action":8,"visual":4,"fun":7}'::jsonb, '[{"amount":-2,"label":"deadpool butchered"}]'::jsonb, 'Hugh Jackman is great as Wolverine as always, Liev Schreiber as Sabretooth is menacing and cool, Ryan Reynolds is fun before they ruined him, Agent Zero is badass, Gambit is here, and the movie is a fun dumb action movie if you turn your brain off.  The X-Men timeline continuity is completely broken with Sabretooth and Cyclops and Professor X not making sense, they crammed too many plot lines into one movie, they ruined Deadpool by taking away his mouth and his costume and his personality, and the CGI is terrible with awful claws and a creepy de-aged Professor X. It''s not the worst X-Men movie. But it''s close. It''s a mess. A dumb, fun, timeline-breaking mess. And the video game was better.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 11:29:00.603933+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [8] Doctor Strange in the Multiverse of Madness
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (453395, 'Doctor Strange in the Multiverse of Madness', 2022, 'https://image.tmdb.org/t/p/w500/ddJcSKbcp4rKZTmuyWaMhuwcfMz.jpg', 'https://image.tmdb.org/t/p/w1280/lv3TXqhpaIxkclIHbhN2MRMOemQ.jpg', 'Doctor Strange, with the help of mystical allies both old and new, traverses the mind-bending and dangerous alternate realities of the Multiverse to confront a mysterious new adversary.', '["Fantasy","Action","Adventure"]'::jsonb, 126, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4.5,"action":8,"visual":7,"fun":8}'::jsonb, '[{"amount":-2,"label":"Hijacked story"}]'::jsonb, 'Sam Raimi''s directing style is all over it with the orange New York and insane shots, Doctor Strange''s personal drama about not being able to move on from Christine is relatable, Scarlet Witch is genuinely terrifying as a terminator in the second act, and the movie has some of the coolest moments like the Illuminati massacre and the zombie Doctor Strange with the souls of the dead cape. The movie is hijacked by America Chavez who has no connection to Doctor Strange and the "believe in yourself" theme is corny, the title is false advertising because the multiverse shown has boring differences, and the multiverse cameos are underwhelming with Professor X being comic accurate but not as good as James McAvoy and Captain Carter being forced everywhere. Still, it''s a fun movie. A Sam Raimi movie trapped in the MCU. It''s weird and creepy and sometimes brilliant. But it''s not the movie it could have been.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:11:24.506981+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [9] The Chronicles of Narnia: Prince Caspian
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (2454, 'The Chronicles of Narnia: Prince Caspian', 2008, 'https://image.tmdb.org/t/p/w500/qxz3WIyjZiSKUhaTIEJ3c1GcC9z.jpg', 'https://image.tmdb.org/t/p/w1280/9pBv1BOSloAUgAkF0meJWdnbV4Q.jpg', 'One year after their incredible adventures in the Lion, the Witch and the Wardrobe, Peter, Edmund, Lucy and Susan Pevensie return to Narnia to aid a young prince whose life has been threatened by the evil King Miraz. Now, with the help of a colorful cast of new characters, including Trufflehunter the badger and Nikabrik the dwarf, the Pevensie clan embarks on an incredible quest to ensure that Narnia is returned to its rightful heir.', '["Adventure","Family","Fantasy"]'::jsonb, 150, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":8.5,"visual":8.5,"fun":10}'::jsonb, '[{"amount":1,"label":"my childhood"}]'::jsonb, '', ARRAY['fantasy']::text[], true, 'completed', '2026-09-12 05:05:44.375943+00'::timestamptz, '2026-09-12 05:05:44.375943+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [10] Wonder Woman 1984
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (464052, 'Wonder Woman 1984', 2020, 'https://image.tmdb.org/t/p/w500/8UlWHLMpgZm9bx6QYh0NFoq67TZ.jpg', 'https://image.tmdb.org/t/p/w1280/egg7KFi18TSQc1s24RMmR9i2zO6.jpg', 'A botched store robbery places Wonder Woman in a global battle against a powerful and mysterious ancient force that puts her powers in jeopardy.', '["Action","Adventure","Fantasy"]'::jsonb, 151, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":2.5,"action":4,"visual":6,"fun":5.5}'::jsonb, '[{"amount":-1,"label":"Gal Gadot"}]'::jsonb, 'the movie is fun and bright and colorful after all the dark Snyder stuff, Pedro Pascal as Max Lord is entertaining and unhinged even though he looks weird without facial hair, and Barbara is fine at the start before she becomes a CGI cat lady. What I didn''t like? The 80s setting is pointless and I don''t care about it, Gal Gadot''s acting got worse with flat delivery and no chemistry, the opening scene is too long and has nothing to do with the movie, the Dreamstone is inconsistent and has horrifying implications with Steve taking over a stranger''s body, the final fight is weird with the golden armor adding nothing and Cheetah being a bad villain because cheetahs aren''t even apex predators, and the resolution is just Diana giving a speech and everyone renouncing their wishes. It''s a mess. A colorful mess. But a mess. And the worst Wonder Woman movie. And one of the worst DCEU movies. And that''s saying something. Because there''s a lot of competition.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:06:48.95449+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [11] X-Men: First Class
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (49538, 'X-Men: First Class', 2011, 'https://image.tmdb.org/t/p/w500/hNEokmUke0dazoBhttFN0o3L7Xv.jpg', 'https://image.tmdb.org/t/p/w1280/yhp5Pt4GugkCs5mz63qWz5khHXe.jpg', 'Before Charles Xavier and Erik Lensherr took the names Professor X and Magneto, they were two young men discovering their powers for the first time. Before they were arch-enemies, they were closest of friends, working together with other mutants (some familiar, some new), to stop the greatest threat the world has ever known.', '["Action","Science Fiction","Adventure"]'::jsonb, 132, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8,"action":7,"visual":8,"fun":8}'::jsonb, '[{"amount":1,"label":"mystique"}]'::jsonb, 'it''s a surprisingly great origin story with James McAvoy being the better Charles Xavier with charm and optimism and Michael Fassbender giving a nuanced performance as rage-blinded Magneto, the supporting cast is good with Nicholas Hoult and Jennifer Lawrence being sexy as Mystique and Kevin Bacon being charismatic, Matthew Vaughn''s directing style with hyper-kinetic visuals and brutal violence works perfectly, and it succeeded in revitalizing a dying franchise by focusing on Charles and Erik instead of Wolverine.  The First Class members are underdeveloped with generic powers and no personality, and the villains besides Shaw are forgettable with Emma Frost just being hot and the others being fodder. It''s a great movie. A soft reboot that actually works. It''s the kind of movie that makes you believe in the X-Men again', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 10:50:12.215151+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [12] Catwoman
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (314, 'Catwoman', 2004, 'https://image.tmdb.org/t/p/w500/pvnPgukFyEKgCzyOxyLiwyZ8T1C.jpg', 'https://image.tmdb.org/t/p/w1280/wbwHIbOAAYHqhsaFFsFQV62Wr6.jpg', 'Liquidated after discovering a corporate conspiracy, mild-mannered graphic artist Patience Phillips washes up on an island, where she''s resurrected and endowed with the prowess of a cat — and she''s eager to use her new skills... as a vigilante. Before you can say "cat and mouse", handsome gumshoe Tom Lone is on her tail, fascinated by both of her personas.', '["Action","Fantasy","Crime"]'::jsonb, 104, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":1,"action":1,"visual":0.5,"fun":1}'::jsonb, '[{"amount":1,"label":"Cats"}]'::jsonb, 'Halle Berry in a sexy suit and there are cats. What I didn''t like? Everything else. This movie has nothing to do with Catwoman with a different name and a magical cat origin, the editing is god awful with 100 quick cuts per minute especially in the basketball scene, the action is horrible with quick cuts and plastic CGI, and the plot is about stopping a cosmetic company with a final fight against a lady who used too much face cream. This is one of the worst movies ever made.', ARRAY['dc']::text[], true, 'completed', '2026-09-06 14:30:01.359969+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [13] The Suicide Squad
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (436969, 'The Suicide Squad', 2021, 'https://image.tmdb.org/t/p/w500/q61qEyssk2ku3okWICKArlAdhBn.jpg', 'https://image.tmdb.org/t/p/w1280/jlGmlFOcfo8n5tURmhC7YVd4Iyy.jpg', 'Supervillains Harley Quinn, Bloodsport, Peacemaker and a collection of nutty cons at Belle Reve prison join the super-secret, super-shady Task Force X as they are dropped off at the remote, enemy-infused island of Corto Maltese.', '["Action","Comedy","Adventure"]'::jsonb, 132, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7.5,"action":8,"visual":8.5,"fun":9}'::jsonb, '[]'::jsonb, 'the CGI is actually good with vibrant colors and clear action, James Gunn made C-list characters like Polka-Dot Man and King Shark adorable and fun, Idris Elba and Rick Flag are better versions of their archetypes, and the story is way better with real stakes and emotional moments. What I didn''t like? Harley Quinn didn''t need to be here with her weird side quest, and the R-rated violence on innocent people felt edgy and didn''t work for me because Deadpool works by keeping the violence on the characters involved. It''s a good movie. A huge improvement over the first one. James Gunn knows what he''s doing. But it''s not perfect. The Harley stuff is unnecessary. And the edgy violence is off-putting.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:10:35.344117+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [14] Venom: Let There Be Carnage
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (580489, 'Venom: Let There Be Carnage', 2021, 'https://image.tmdb.org/t/p/w500/pzKsRuKLFmYrW5Q0q8E8G78Tcgo.jpg', 'https://image.tmdb.org/t/p/w1280/eENEf62tMXbhyVvdcXlnQz2wcuT.jpg', 'After finding a host body in investigative reporter Eddie Brock, the alien symbiote must face a new enemy, Carnage, the alter ego of serial killer Cletus Kasady.', '["Science Fiction","Action","Adventure"]'::jsonb, 97, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5,"action":6.5,"visual":7,"fun":7}'::jsonb, '[{"amount":1,"label":"Carnage"}]'::jsonb, 'the movie turned into a rom-com with Eddie and Venom as a divorced couple which is funny, Carnage is scary with Woody Harrelson being perfect casting, and at least the red color makes the final fight watchable.  There''s not enough Carnage in a movie titled Carnage, it''s still not R-rated which is a missed opportunity, the villain motivation is weird with Kletus wanting to marry a screaming mutant we know nothing about, and the movie is way too short with no middle action because Eddie and Venom get separated. It''s a movie. It exists. It''s one of the movies of all time', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 11:40:49.790127+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [15] X-Men: Apocalypse
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (246655, 'X-Men: Apocalypse', 2016, 'https://image.tmdb.org/t/p/w500/ikA8UhYdTGpqbatFa93nIf6noSr.jpg', 'https://image.tmdb.org/t/p/w1280/sTQNRqLbfCXolrb5CizAW1dj528.jpg', 'After the re-emergence of the world''s first mutant, world-destroyer Apocalypse, the X-Men must unite to defeat his extinction level plan.', '["Science Fiction","Fantasy","Action"]'::jsonb, 144, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4.5,"action":8.5,"visual":6,"fun":8}'::jsonb, '[{"amount":1,"label":"Mystique"},{"amount":-1,"label":"butchered Apocalypse"}]'::jsonb, 'we finally got the classic X-Men team with Cyclops, Jean, Storm, Nightcrawler, and Quicksilver finally doing their thing with an underrated cast, the action is fun with Quicksilver stealing the show again and the Wolverine cameo being brutal, and the final fight is cool with everyone using their powers creatively. What I didn''t like? This should have been two movies because Apocalypse is too big a villain for the first outing of a new team, Apocalypse himself is underwhelming with Oscar Isaac not being tall enough and the practical makeup not working when a CGI monster was needed, Magneto is unnecessary but gives a great performance, Apocalypse''s goons are disappointing with Psylocke being done dirty, and the third act CGI looks like a TV show budget. It''s not that bad. Still very fun. But I just wish it was two movies. One for the team. One for the villain. Instead, we got both crammed into one. And it''s a mess. But a fun mess.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 10:54:26.520765+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [16] Spider-Man: Far From Home
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (429617, 'Spider-Man: Far From Home', 2019, 'https://image.tmdb.org/t/p/w500/4q2NNj4S5dG2RLF9CpXsej7yXl.jpg', 'https://image.tmdb.org/t/p/w1280/vamhMTvh9m9zFHDoR0v1nRtf6T4.jpg', 'Peter Parker and his friends go on a summer trip to Europe. However, they will hardly be able to rest - Peter will have to agree to help Nick Fury uncover the mystery of creatures that cause natural disasters and destruction throughout the continent.', '["Action","Adventure","Science Fiction"]'::jsonb, 129, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4,"action":8,"visual":6.5,"fun":8}'::jsonb, '[{"amount":-1,"label":"CGI Overload"}]'::jsonb, 'it''s Spider-Man and I still love the charming school romcom drama, Jake Gyllenhaal is great as Mysterio with insane acting and the illusion visuals are awesome, the action is pretty cool, and the movie feels like a fresh mint candy after the big meal of Endgame.  Spider-Man is still Iron Man Jr. and can''t be independent which makes him less relatable, the plot makes no sense because Tony gave a teenager a weapon of mass destruction and Mysterio''s motivations are all about Iron Man not Peter, they overuse CGI making it look like a video game and there are too many suits because Disney wants toy money, and the final act in London is grey and boring as always. Still, it''s a fun time. A solid Spider-Man movie. But it''s time for Peter to step out of Tony''s shadow. Let Spider-Man be Spider-Man.', ARRAY['mcu', 'marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 03:57:13.82564+00'::timestamptz, '2026-09-11 06:18:42.774872+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [17] Joker: Folie à Deux
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (889737, 'Joker: Folie à Deux', 2024, 'https://image.tmdb.org/t/p/w500/if8QiqCI7WAGImKcJCfzp6VTyKA.jpg', 'https://image.tmdb.org/t/p/w1280/AVWlQpVhpudyFsSh3OQIieHHYf.jpg', 'While struggling with his dual identity, Arthur Fleck not only stumbles upon true love, but also finds the music that''s always been inside him.', '["Drama","Crime","Thriller"]'::jsonb, 138, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":2,"action":1,"visual":8,"fun":1}'::jsonb, '[]'::jsonb, '', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:39:30.103508+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [18] Spider-Man 2
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (558, 'Spider-Man 2', 2004, 'https://image.tmdb.org/t/p/w500/aGuvNAaaZuWXYQQ6N2v7DeuP6mB.jpg', 'https://image.tmdb.org/t/p/w1280/6al048Lat3eLVQOuKtc9h6Tu94d.jpg', 'Peter Parker is going through a major identity crisis. Burned out from being Spider-Man, he decides to shelve his superhero alter ego, which leaves the city suffering in the wake of carnage left by the evil Doc Ock. In the meantime, Parker still can''t act on his feelings for Mary Jane Watson, a girl he''s loved since childhood. A certain anger begins to brew in his best friend Harry Osborn as well...', '["Action","Adventure","Science Fiction"]'::jsonb, 127, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":10,"action":8,"visual":7.5,"fun":9}'::jsonb, '[{"amount":-0.5,"label":"MJ cheating"}]'::jsonb, 'it''s the best superhero movie story ever made with the most relatable Peter Parker story about the weight of responsibility, Doctor Octopus is an iconic and tragic villain with the hospital scene being pure Raimi horror, the theme of doing something right even if it costs your dream parallels Peter perfectly, and the train scene is the most iconic superhero moment of all time. What I didn''t like? Nothing except the aged CGI which actually improved from the first movie. And MJ. MJ is still the she still cheating. But aside from that, it''s perfect. A masterpiece. The best Spider-Man movie ever made. The best superhero movie ever made. And I will fight anyone who says not', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 10:33:26.13064+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [19] Fantastic Four: Rise of the Silver Surfer
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1979, 'Fantastic Four: Rise of the Silver Surfer', 2007, 'https://image.tmdb.org/t/p/w500/9wRfzTcMyyzkQxVDqBHv8RwuZOv.jpg', 'https://image.tmdb.org/t/p/w1280/o2wYH40zW0JIYiYUTu6L4gsNy7E.jpg', 'The Fantastic Four return to the big screen as a new and all powerful enemy threatens the Earth. The seemingly unstoppable ''Silver Surfer'', but all is not what it seems and there are old and new enemies that pose a greater threat than the intrepid superheroes realize.', '["Science Fiction","Adventure","Action"]'::jsonb, 92, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4.5,"action":7.5,"visual":5.5,"fun":8}'::jsonb, '[{"amount":-1,"label":"Galactus Cloud"}]'::jsonb, 'the family dynamic is still the best with Johnny getting more to do, the pacing and action are better with more creative power use, and Silver Surfer is great as a menacing unstoppable force with a cool design.  Sue Storm is still just fan service with the naked gag and no character beyond complaining about her wedding while the world is ending, Doctor Doom is wasted again with no real motivation beyond wanting a space surfboard for fun, Galactus is a freaking cloud which is the most disappointing thing ever, and the resolution is dumb because the Silver Surfer could have stopped Galactus all along but just needed someone to remind him of his wife. It''s a better movie than the first one. But it''s still not good. It''s a fun time. But it''s a dumb time.', ARRAY['marvel', 'fantastic-four']::text[], true, 'completed', '2026-09-06 10:43:49.718635+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [20] Avengers: Age of Ultron
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (99861, 'Avengers: Age of Ultron', 2015, 'https://image.tmdb.org/t/p/w500/4ssDuvEDkSArWEdyBl2X5EHvYKU.jpg', 'https://image.tmdb.org/t/p/w1280/kIBK5SKwgqIIuRKhhWrJn3XkbPq.jpg', 'When Tony Stark tries to jumpstart a dormant peacekeeping program, things go awry and Earth’s Mightiest Heroes are put to the ultimate test as the fate of the planet hangs in the balance. As the villainous Ultron emerges, it is up to The Avengers to stop him from enacting his terrible plans, and soon uneasy alliances and unexpected action pave the way for an epic and unique global adventure.', '["Action","Adventure","Science Fiction"]'::jsonb, 141, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":8,"visual":7.5,"fun":8}'::jsonb, '[{"amount":2,"label":"Hulk"}]'::jsonb, 'the cinematography is a big upgrade from the first Avengers and Cap''s suit is finally good again, the Hulkbuster fight is the best Hulk action in the modern MCU, we get some great character moments like Hawkeye''s family and the Avengers arguing, Vision is a great new addition, and Ultron''s introduction scene is genuinely terrifying. but The movie feels like a Transformers plot with robot armies and Michael Bay destruction, Ultron is wasted by making him a quippy robot with a human face instead of a cold emotionless machine, some subplots are out of place like the Hulk and Black Widow romance, the movie is overloaded with future movie setup, and Quicksilver is a weak version compared to the Fox X-Men one from the year before. It''s not a bad movie. But it''s not great either. It''s the awkward middle child of the Avengers movies. It exists. It''s fine. But it could have been so much more.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 10:16:37.512759+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [21] Supergirl
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1081003, 'Supergirl', 2026, 'https://image.tmdb.org/t/p/w500/uhzRnTW4DM13UQBvZP3eVNzQTuz.jpg', 'https://image.tmdb.org/t/p/w1280/54KIfdTEzOliHDKx0OkzYGqAICx.jpg', 'When an unexpected and ruthless adversary strikes too close to home, Kara Zor-El, aka Supergirl, reluctantly joins forces with an unlikely companion on an epic, interstellar journey of vengeance and justice.', '["Action","Adventure","Science Fiction"]'::jsonb, 108, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3.5,"action":6.5,"visual":6.5,"fun":3}'::jsonb, '[]'::jsonb, '', ARRAY['dc']::text[], true, 'completed', '2026-09-06 14:36:09.735339+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [22] Spider-Man: No Way Home
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (634649, 'Spider-Man: No Way Home', 2021, 'https://image.tmdb.org/t/p/w500/1g0dhYtq4irTY1GPXvft6k4YLjm.jpg', 'https://image.tmdb.org/t/p/w1280/uyrOU4BDm2kbVxFsMiDFIHDhc4d.jpg', 'Peter Parker is unmasked and no longer able to separate his normal life from the high-stakes of being a super-hero. When he asks for help from Doctor Strange the stakes become even more dangerous, forcing him to discover what it truly means to be Spider-Man.', '["Action","Adventure","Science Fiction"]'::jsonb, 148, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":8,"visual":5,"fun":10}'::jsonb, '[{"amount":-2,"label":"CGI OVERLOAD"},{"amount":4,"label":"TOBEY and ANDREW"}]'::jsonb, 'the multiverse nostalgia bait worked with Tobey and Andrew coming back and releasing massive dopamine, Willem Dafoe is still amazing as a scary menacing Green Goblin who hurts Peter physically and emotionally, the action is some of the best and most brutal Spider-Man fights ever when Peter stops joking, the emotional moments are genuinely sad with Aunt May''s death and Peter losing everything, and finally Spider-Man stops being Iron Boy Jr.  The COVID restrictions are obvious with jump cuts and green screen and reused footage, Disney and Sony''s feud resulted in six different suits for Tom Holland just to sell toys with the nanotech suits still looking plasticky, there''s lazy writing like , and it''s not Sinister Six it''s Sinister Four . Still, it''s the best Phase Four movie. The fun factor is through the roof. The dopamine hit is real. It''s not a perfect movie. But it''s a perfect theater experience. And sometimes that''s what matters.', ARRAY['mcu', 'marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 05:08:00.064835+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [23] Iron Man
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1726, 'Iron Man', 2008, 'https://image.tmdb.org/t/p/w500/78lPtwv72eTNqFW9COBYI0dWDJa.jpg', 'https://image.tmdb.org/t/p/w1280/cKvDv2LpwVEqbdXWoQl4XgGN6le.jpg', 'After being held captive in an Afghan cave, billionaire engineer Tony Stark creates a unique weaponized suit of armor to fight evil.', '["Action","Science Fiction","Adventure"]'::jsonb, 126, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":9,"action":7.5,"visual":8,"fun":8}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, '''RDJ absolutely nails it, the suit looks incredible even by today''s standards, the character actually grows, and the humor feels natural instead of forced. The villain is  EVIL ROBOT JEFF BRIDGES, somehthing i call it "BAD GUY WITH SAME POWER AS HEROES BUT DIFFRENT COLOR" just a bigger, grayer copy of the hero, and this movie accidentally gave Hollywood a template that every other studio has been failing to replicate for over a decade. But as a standalone movie, it''s still a great time.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 07:48:38.041187+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [24] Zack Snyder's Justice League
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (791373, 'Zack Snyder''s Justice League', 2021, 'https://image.tmdb.org/t/p/w500/tnAuB8q5vv7Ax9UAEje5Xi4BXik.jpg', 'https://image.tmdb.org/t/p/w1280/13Nz8EchKRdCgJcKdEoJAnpiVn2.jpg', 'Determined to ensure Superman''s ultimate sacrifice was not in vain, Bruce Wayne aligns forces with Diana Prince with plans to recruit a team of metahumans to protect the world from an approaching threat of catastrophic proportions.', '["Action","Adventure","Fantasy"]'::jsonb, 242, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6.5,"action":8,"visual":7.5,"fun":5.5}'::jsonb, '[{"amount":-1,"label":"BIG CGI MONSTER"},{"amount":-1,"label":"Gal Gadot"},{"amount":-1,"label":"JARED LETO"},{"amount":1,"label":"COOL FLASH SCENE"}]'::jsonb, 'more character development with Cyborg finally getting an arc, Superman has no more CGI mouth and wears the black suit, the tone is more consistent and serious, the cinematography is improved with better shadows, the action is better with actual team combos and R-rated brutality, Darkseid is cool, and the Flash speed force scene is cinema. What I didn''t like? It''s still the same generic superhero movie structure just longer, the aspect ratio is annoying, it''s way too long with unnecessary slow motion and pointless Martian Manhunter scenes and Jared Leto''s Joker still being terrible, and the music is a downgrade with the annoying Wonder Woman theme. It''s better than the theatrical cut. But that''s not saying much. Because the theatrical cut was terrible. This is just a longer, slightly better terrible movie. And I''m not sure that''s worth four hours of my life. But at least the Flash scene was cool.', ARRAY['dc', 'dceu', 'batman']::text[], true, 'completed', '2026-09-06 13:55:30.535428+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [25] Avengers: Endgame
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (299534, 'Avengers: Endgame', 2019, 'https://image.tmdb.org/t/p/w500/ulzhLuWrPK07P1YkdWQLZnQh1JL.jpg', 'https://image.tmdb.org/t/p/w1280/7RyHsO4yDXtBv1zUU3mTpHeQ0d5.jpg', 'After the devastating events of Avengers: Infinity War, the universe is in ruins due to the efforts of the Mad Titan, Thanos. With the help of remaining allies, the Avengers must assemble once more in order to undo Thanos'' actions and restore order to the universe once and for all, no matter what consequences may be in store.', '["Adventure","Science Fiction","Action"]'::jsonb, 181, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8,"action":8.5,"visual":7,"fun":10}'::jsonb, '[{"amount":-2,"label":"Ugly nanotech Gi"},{"amount":-2,"label":"Ruins Hulk"},{"amount":3,"label":"Perfect Ending"}]'::jsonb, 'the Avengers'' arcs are mostly complete with Tony sacrificing himself, Cap getting his happy ending and lifting the hammer, and Hawkeye returning to his family, the time travel to previous movies made those movies better like the Frigga scene in The Dark World, there are countless great moments that made the theater go wild, and it''s a perfect ending for ten years and twenty movies.  The pacing is weird with a slow depressing first act, a fun but action-light middle, and all the action crammed into the third act, the final battle looks like a grey CGI mess despite the massive budget, we lost savage Hulk and got Smart Hulk who dabs with the character arc happening off screen, there are still too many quips and unnecessary jokes despite the stakes with Thor being a fat joke for two hours, and there are too many time travel plot holes that I''m too tired to point out. Still, it''s an experience. A cultural moment. A satisfying conclusion. It''s not perfect. But it''s the ending we needed', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 03:55:09.348783+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [26] Deadpool & Wolverine
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (533535, 'Deadpool & Wolverine', 2024, 'https://image.tmdb.org/t/p/w500/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg', 'https://image.tmdb.org/t/p/w1280/by8z9Fe8y7p4jo2YlW2SZDnptyT.jpg', 'A listless Wade Wilson toils away in civilian life with his days as the morally flexible mercenary, Deadpool, behind him. But when his homeworld faces an existential threat, Wade must reluctantly suit-up again with an even more reluctant Wolverine.', '["Action","Comedy","Science Fiction"]'::jsonb, 128, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":10,"visual":7,"fun":10}'::jsonb, '[{"amount":1,"label":"Gambit"}]'::jsonb, 'they got Hugh Jackman back and the nostalgia bait worked even though it ruins the emotional core of Logan, the F-bomb count skyrocketing is funny, the meta Disney-Fox corporate humor works because Deadpool is the only one who can do it, Hugh Jackman and Ryan Reynolds have the best chemistry with some genuinely powerful moments, Channing Tatum as Gambit is the best part of the movie, and the visuals are nice with great action shots. What I didn''t like? We got cameos but traded the original Deadpool supporting cast which is sad, the gore and violence is a downgrade from the last two films with only two shock moments, and the villain is another weak exposition-heavy evil lady who wants to destroy the multiverse for no reason. Still, it''s a fun time a perfect Deadpool movie.', ARRAY['mcu', 'marvel', 'x-men']::text[], true, 'completed', '2026-09-06 05:24:03.304173+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [27] Man of Steel
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (49521, 'Man of Steel', 2013, 'https://image.tmdb.org/t/p/w500/8GFtkImmK0K1VaUChR0n9O61CFU.jpg', 'https://image.tmdb.org/t/p/w1280/69EFgWWPFWbRNHmQgYdSnyJ94Ge.jpg', 'A young boy learns that he has extraordinary powers and is not of this earth. As a young man, he journeys to discover where he came from and what he was sent here to do. But the hero in him must emerge if he is to save the world from annihilation and become the symbol of hope for all mankind.', '["Action","Adventure","Science Fiction"]'::jsonb, 143, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":10,"visual":7,"fun":8.5}'::jsonb, '[{"amount":-0.5,"label":"ERJB"},{"amount":-0.5,"label":"Too much Destructions"}]'::jsonb, 'the brutal Superman action is entertaining with Zod being a good villain because of Michael Shannon, the origin story is almost solid with the Krypton stuff being great, and Hans Zimmer''s Superman theme is the best heroic and inspiring. What I didn''t like? Zod is the same power as Superman but different color which is the laziest villain formula, the movie would be better if it wasn''t a Superman movie because Superman is supposed to be hopeful but this movie is bleak as hell with Superman committing 9/11 on a whole city, the Pa Kent tornado scene is stupid and the neck snap is inconsistent because he''s crying over five people after killing thousands, Henry Cavill lacks the hopeful joy vibe of Superman with just a blank stoic face, and Snyder''s style is bland and grey with too much slow mo and zoom. It''s a frustrating movie. The action is great. The score is great. But it''s not Superman', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 13:04:49.082514+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [28] Batman v Superman: Dawn of Justice
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (209112, 'Batman v Superman: Dawn of Justice', 2016, 'https://image.tmdb.org/t/p/w500/5UsK3grJvtQrtzEgqNlDljJW96w.jpg', 'https://image.tmdb.org/t/p/w1280/5fX1oSGuYdKgwWmUTAN5MNSQGzr.jpg', 'Fearing the actions of a god-like Super Hero left unchecked, Gotham City’s own formidable, forceful vigilante takes on Metropolis’s most revered, modern-day savior, while the world wrestles with what sort of hero it really needs. And with Batman and Superman at war with one another, a new threat quickly arises, putting mankind in greater danger than it’s ever known before.', '["Action","Adventure","Fantasy"]'::jsonb, 152, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4,"action":9,"visual":7,"fun":7.5}'::jsonb, '[{"amount":-1,"label":"BIG CGI MONSTER"}]'::jsonb, 'it''s cool to see Batman and Superman finally meet in live action, Ben Affleck is perfect as Batman and Bruce Wayne with the best costume and a correct voice, the fight scenes are cool with the warehouse fight being the best Batman action ever, and I don''t hate Jesse Eisenberg as Lex Luthor even though he''s basically Mark Zuckerberg. What I didn''t like? There''s too much going on with the Justice League setup and Wonder Woman being shoehorned in, Doomsday is unnecessary with an ugly design and rough CGI, Zack Snyder doesn''t understand superheroes and treats them like gods with too much allegory, and the Martha scene could work if Batman didn''t kill but he does kill so it''s stupid. It''s a frustrating movie. The pieces are there. Ben Affleck is great. The warehouse fight is great. The concept is great. But the execution is a mess. Snyder tried to do too much. And he doesn''t understand the characters. And the Martha scene is the dumbest thing ever. But at least the warehouse fight is cool.', ARRAY['dc', 'dceu', 'batman']::text[], true, 'completed', '2026-09-06 13:07:21.66972+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [29] Spider-Man: Across the Spider-Verse
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (569094, 'Spider-Man: Across the Spider-Verse', 2023, 'https://image.tmdb.org/t/p/w500/8Vt6mWEReuy4Of61Lnj5Xj704m8.jpg', 'https://image.tmdb.org/t/p/w1280/kVd3a9YeLGkoeR50jGEXM6EqseS.jpg', 'After reuniting with Gwen Stacy, Brooklyn’s full-time, friendly neighborhood Spider-Man is catapulted across the Multiverse, where he encounters the Spider Society, a team of Spider-People charged with protecting the Multiverse''s very existence. But when the heroes clash on how to handle a new threat, Miles finds himself pitted against the other Spiders and must set out on his own to save those he loves most.', '["Animation","Action","Adventure","Science Fiction"]'::jsonb, 140, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":9,"visual":10,"fun":10}'::jsonb, '[{"amount":0.5,"label":"Peak Soundtrack"}]'::jsonb, '', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-11 05:53:26.156822+00'::timestamptz, '2026-09-11 05:53:26.156822+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [30] Green Lantern
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (44912, 'Green Lantern', 2011, 'https://image.tmdb.org/t/p/w500/fj21HwUprqjjwTdkKC1XZurRSpV.jpg', 'https://image.tmdb.org/t/p/w1280/tS3ByIQR6V61DaWhEIFbLSuLK5Q.jpg', 'For centuries, a small but powerful force of warriors called the Green Lantern Corps has sworn to keep intergalactic order. Each Green Lantern wears a ring that grants him superpowers. But when a new enemy called Parallax threatens to destroy the balance of power in the Universe, their fate and the fate of Earth lie in the hands of the first human ever recruited.', '["Adventure","Action","Science Fiction"]'::jsonb, 114, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4,"action":6,"visual":3.5,"fun":4}'::jsonb, '[{"amount":-1.5,"label":"FAUD CGI MONSTER"}]'::jsonb, '', ARRAY['dc']::text[], true, 'completed', '2026-09-06 13:58:31.311225+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [31] The Amazing Spider-Man 2
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (102382, 'The Amazing Spider-Man 2', 2014, 'https://image.tmdb.org/t/p/w500/bU7nTmvmy0h3VUP01v1T2imgH6N.jpg', 'https://image.tmdb.org/t/p/w1280/k0hlAzTryCYX1O1LyC6P8tAa8s0.jpg', 'For Peter Parker, life is busy. Between taking out the bad guys as Spider-Man and spending time with the person he loves, Gwen Stacy, high school graduation cannot come quickly enough. Peter has not forgotten about the promise he made to Gwen’s father to protect her by staying away, but that is a promise he cannot keep. Things will change for Peter when a new villain, Electro, emerges, an old friend, Harry Osborn, returns, and Peter uncovers new clues about his past.', '["Action","Adventure","Science Fiction"]'::jsonb, 141, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3.5,"action":8,"visual":8,"fun":7.5}'::jsonb, '[{"amount":1,"label":"crying"},{"amount":-0.5,"label":"hijacked"}]'::jsonb, 'Andrew Garfield is still the best Spider-Man with the best suit ever put on screen, Emma Stone as Gwen Stacy is still the best love interest with the most heartbreaking death scene in any Spider-Man movie, and the visuals are stunning with the best web-swinging and epic cinematic shots. They ditched the dark tone to chase the Avengers cinematic universe trend and forgot to make the movie work, the parent subplot is still pointless, Electro''s motivation is weak, Harry Osborn as Green Goblin is rushed and repetitive, and the movie is overstuffed with universe building that never paid off. It''s a beautiful mess. A gorgeous disaster. The kind of movie you watch for the visuals and the acting and the romance. And then you try not to think about the plot. Because the plot is bad. But Gwen''s death still hurts. And Andrew still swings with swag. And the suit is still perfect. So there''s that.', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 11:22:44.495577+00'::timestamptz, '2026-09-11 06:49:13.155232+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [32] Thor: Ragnarok
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (284053, 'Thor: Ragnarok', 2017, 'https://image.tmdb.org/t/p/w500/rzRwTcFvttcN1ZpX2xv4j3tSdJu.jpg', 'https://image.tmdb.org/t/p/w1280/vLmHH8jAy8Jq8uBsLucd3592WGh.jpg', 'Thor is imprisoned on the other side of the universe and finds himself in a race against time to get back to Asgard to stop Ragnarok, the destruction of his home-world and the end of Asgardian civilization, at the hands of a powerful new threat, the ruthless Hela.', '["Action","Science Fiction","Comedy","Adventure"]'::jsonb, 131, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":9,"visual":8,"fun":9}'::jsonb, '[{"amount":-1,"label":"Ruins Future humor"},{"amount":-0.5,"label":"Hjacked movie"}]'::jsonb, 'the Norse mythology stuff is great with Surtur, Hela, Fenrir, and Valkyrie finally being brought in, Hela is a serious and genuinely threatening villain played by Cate Blanchett, Thor finally gets some good action where he actually uses his powers, and Hulk is back for one great fight scene. but They made everyone dumb by turning Shakespearean Thor into a comedic idiot which ruined future movies, Hulk is also goofy and his final fight against Fenrir is disappointing while his story is hijacked by Planet Hulk because Disney and Universal hate each other, and the humor is funny but out of place with the serious end of Asgard story. It''s a good movie. It''s fun. But it''s also the beginning of the end for Thor as a character. The Shakespearean god is dead. Long live the quippy idiot.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 03:46:06.108255+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [33] The Wolverine
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (76170, 'The Wolverine', 2013, 'https://image.tmdb.org/t/p/w500/t2wVAcoRlKvEIVSbiYDb8d0QqqS.jpg', 'https://image.tmdb.org/t/p/w1280/bEAQfLTykGg232kJogBlxRYaRqU.jpg', 'Wolverine faces his ultimate nemesis - and tests of his physical, emotional, and mortal limits - in a life-changing voyage to modern-day Japan.', '["Action","Science Fiction","Adventure"]'::jsonb, 126, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7.5,"action":8.5,"visual":8,"fun":8}'::jsonb, '[{"amount":2,"label":"NINJAS & SAMURAI"}]'::jsonb, 'Hugh Jackman is at his peak Jacked-man form and giving his best performance, Hiroyuki Sanada is here being great as always because apparently he''s contractually obligated to be in every movie with a katana, the Japanese setting is beautiful with vibrant cyberpunk city and noir style, the action is great with the train sequence being the best and katana duels being fun, and the small character-driven story about death and letting go is good.  The third act fell off when they made Silver Samurai a big CGI robot instead of a man in armor, Viper lady is out of place and weird, and the romance between Logan and Mariko is underdeveloped with no chemistry. It''s a fun Wolverine trip to Japan. It''s not the best Wolverine movie. But it''s not the worst either. It''s a solid middle-ground. With ninjas. And samurais.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 11:31:20.927518+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [34] Thor: The Dark World
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (76338, 'Thor: The Dark World', 2013, 'https://image.tmdb.org/t/p/w500/wp6OxE4poJ4G7c0U2ZIXasTSMR7.jpg', 'https://image.tmdb.org/t/p/w1280/5QEOy0QEpad9QsXeMxuGHPXMale.jpg', 'Thor fights to restore order across the cosmos… but an ancient race led by the vengeful Malekith returns to plunge the universe back into darkness. Faced with an enemy that even Odin and Asgard cannot withstand, Thor must embark on his most perilous and personal journey yet, one that will reunite him with Jane Foster and force him to sacrifice everything to save us all.', '["Action","Adventure","Fantasy"]'::jsonb, 112, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3,"action":6.5,"visual":6.5,"fun":5.5}'::jsonb, '[{"amount":-0.5,"label":"Grey London"}]'::jsonb, 'Tom Hiddleston as Loki is still the goat, there are some improvements from the first Thor like the Asgard visuals scenes are great and theshakespearean dialogue, But oh boy the bad: Malekith is the most boring villain ever with Boring design, no clear power, no threat, and no motivation beyond being evil. They missed the opportunity to explore more Norse mythology and instead set the final battle in grey, boring London. Thor''s action hasn''t improved, the final battle is boring, and the Aether is one of the worst MacGuffins in the MCU. no character development for Thor, and a romance that''s still not convincing.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 10:12:41.01491+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [35] X-Men
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (36657, 'X-Men', 2000, 'https://image.tmdb.org/t/p/w500/bRDAc4GogyS9ci3ow7UnInOcriN.jpg', 'https://image.tmdb.org/t/p/w1280/3QUVzbcNyfGe3ocWkYAT8emK8Co.jpg', 'Two mutants, Rogue and Wolverine, come to a private academy for their kind whose resident superhero team, the X-Men, must oppose a terrorist organization with similar powers.', '["Adventure","Action","Science Fiction"]'::jsonb, 104, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":6,"visual":7,"fun":7}'::jsonb, '[{"amount":1,"label":"Mystique"}]'::jsonb, 'proved comic book movies could be taken seriously with real-world allegories about prejudice and identity, the casting is perfect with Hugh Jackman, Ian McKellen, and Patrick Stewart being iconic, and the costume changes actually work with the black leather looking tactical and naked blue Mystique being the best character design in superhero movies.  The movie is too short at 104 minutes so the pacing is rushed and characters like Cyclops and Storm get sidelined for Wolverine, and the movie is dated with visible wire stunts and cringey dialogue like the toad lightning line. Still, it''s a classic. A foundation. The movie that proved superheroes could be more than just campy nonsense. It''s not perfect. But it''s important. And it''s still watchable. Even if some of it makes you cringe.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 09:50:11.748836+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [36] Hulk
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1927, 'Hulk', 2003, 'https://image.tmdb.org/t/p/w500/UllIft2jLSBaay3zQyMV4GNdfy.jpg', 'https://image.tmdb.org/t/p/w1280/8vQBXqDbb30qNpBcNYwTesSg75.jpg', 'Bruce Banner, a genetics researcher with a tragic past, suffers massive radiation exposure in his laboratory that causes him to transform into a raging green monster when he gets angry.', '["Science Fiction","Adventure","Action","Drama"]'::jsonb, 138, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5,"action":4,"visual":5.5,"fun":4}'::jsonb, '[{"amount":1,"label":"Hulk"}]'::jsonb, 'the Hulk CGI isn''t bad for 2003 with the transformation being well done and Hulk actually getting bigger as he gets angrier, and the deep psychological approach to Bruce Banner''s childhood trauma is interesting with Eric Bana doing a great job. The pacing is way too slow with Hulk not appearing until the midpoint and too much science stuff, the comic book panel aesthetic is distracting and doesn''t work, and the villain is whatever with a giant Hulk dog and Absorbing Man making the final fight confusing CGI slop. It''s a weird movie. It''s the kind of movie you watch once and then never think about again. Except for the comic book panels.', ARRAY['marvel']::text[], true, 'completed', '2026-09-06 11:50:26.969512+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [37] Captain America: Brave New World
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (822119, 'Captain America: Brave New World', 2025, 'https://image.tmdb.org/t/p/w500/pzIddUEMWhWzfvLI3TwxUG2wGoi.jpg', 'https://image.tmdb.org/t/p/w1280/ce3prrjh9ZehEl5JinNqr4jIeaB.jpg', 'After meeting with newly elected U.S. President Thaddeus Ross, Sam finds himself in the middle of an international incident. He must discover the reason behind a nefarious global plot before the true mastermind has the entire world seeing red.', '["Action","Thriller","Science Fiction"]'::jsonb, 119, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":2.5,"action":8,"visual":6,"fun":6}'::jsonb, '[{"amount":3,"label":"RED HULK"}]'::jsonb, 'Red Hulk is great and the Hulk action is the best we''ve gotten in years, and Sam Wilson''s aerial combat is cool with the plane and battleship stuff, i just wishthe whole must is just like that aerial combat.  The movie has the wrong plot because Captain America hijacked a Hulk movie with two Hulk villains instead of focusing on Sam''s actual character arc about being accepted as a black Captain America without the serum, Harrison Ford as Red Hulk is wasted in a Captain America movie instead of a proper Hulk movie, and the plot revolves around making Eternals canon with the adamantium Celestial stuff that doesn''t even amount to anything. It''s a movie that made me rant about decisions instead of the actual movie.  It''s not the worst MCU movie. But it''s the most frustrating one. Because it could have been good. It had the pieces. But they put the wrong puzzle together. And now we have a Captain America movie that should have been a Hulk movie.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:26:05.521477+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [38] Ant-Man
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (102899, 'Ant-Man', 2015, 'https://image.tmdb.org/t/p/w500/rQRnQfUl3kfp78nCWq8Ks04vnq1.jpg', 'https://image.tmdb.org/t/p/w1280/1K3JmSNUN8OpjYsCjc0Hy0SYxAb.jpg', 'Armed with the astonishing ability to shrink in scale but increase in strength, master thief Scott Lang must embrace his inner-hero and help his mentor, Doctor Hank Pym, protect the secret behind his spectacular Ant-Man suit from a new generation of towering threats. Against seemingly insurmountable obstacles, Pym and Lang must plan and pull off a heist that will save the world.', '["Science Fiction","Adventure","Action"]'::jsonb, 117, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":7,"visual":7,"fun":7.5}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'the script has charm and the smaller stakes are incredibly refreshing after the chaos, the shrinking scenes are cool and creative with unique action, and the casting is perfect. "BAD GUY WITH SAME POWER AS HERO BUT DIFFRENT COLOR" its back. The physics makes no sense and contradicts itself constantly, so you have to shut your brain off to enjoy it. And you can tell Edgar Wright wrote this because his style is all over it, which just makes me sad knowing he left and the next two Ant-Man movies were awful. Still, it''s a solid movie. A fun, low-stakes heist film with a lot of heart. It''s not trying to be epic. And that''s exactly why it works.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 10:58:03.82819+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [39] Iron Man 3
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (68721, 'Iron Man 3', 2013, 'https://image.tmdb.org/t/p/w500/qhPtAc1TKbMPqNvcdXSOn9Bn7hZ.jpg', 'https://image.tmdb.org/t/p/w1280/iVped1djsF0tvGkvnHbzsE3ZPTF.jpg', 'When Tony Stark''s world is torn apart by a formidable terrorist called the Mandarin, he starts an odyssey of rebuilding and retribution.', '["Action","Adventure","Science Fiction"]'::jsonb, 130, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6.5,"action":9,"visual":8,"fun":8.5}'::jsonb, '[]'::jsonb, 'Its one of my favorite action films with incredible set pieces like the mansion attack, the Air Force One rescue, and the final battle with multiple armors. I love that Tony proves he''s Iron Man even without the suit by building his own weapons, and the PTSD subplot shows his human side. I also dont hate the Mandarin twist because it works in the context of the movie, and Killian is at least not just another evil Iron Man. altough  The pacing in the middle drags when it becomes a detective story, and the ending where he blows up all his armors and removes the arc reactor is meaningless because they had more movies to make. Still, it''s a great action movie. The hate is overblown. It''s not perfect, but it''s a blast.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 10:09:15.672704+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [40] The Chronicles of Narnia: The Lion, the Witch and the Wardrobe
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (411, 'The Chronicles of Narnia: The Lion, the Witch and the Wardrobe', 2005, 'https://image.tmdb.org/t/p/w500/iREd0rNCjYdf5Ar0vfaW32yrkm.jpg', 'https://image.tmdb.org/t/p/w1280/tuDhEdza074bA497bO9WFEPs6O6.jpg', 'Four kids travel through a wardrobe to the land of Narnia and learn of their destiny to free it with the guidance of a mystical lion.', '["Adventure","Family","Fantasy"]'::jsonb, 143, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7.5,"action":7,"visual":8,"fun":9}'::jsonb, '[{"amount":1,"label":"My Childhood"}]'::jsonb, '', ARRAY['fantasy']::text[], true, 'completed', '2026-09-12 05:04:48.204865+00'::timestamptz, '2026-09-12 05:04:48.204865+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [41] Guardians of the Galaxy Vol. 3
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (447365, 'Guardians of the Galaxy Vol. 3', 2023, 'https://image.tmdb.org/t/p/w500/r2J02Z2OpNTctfOSN1Ydgii51I3.jpg', 'https://image.tmdb.org/t/p/w1280/5YZbUmjbMa3ClvSW1Wj3D6XGolb.jpg', 'Peter Quill, still reeling from the loss of Gamora, must rally his team around him to defend the universe along with protecting one of their own. A mission that, if not completed successfully, could quite possibly lead to the end of the Guardians as we know them.', '["Science Fiction","Adventure","Action"]'::jsonb, 150, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":10,"action":8.5,"visual":8.5,"fun":9.5}'::jsonb, '[{"amount":1,"label":"Crying"}]'::jsonb, 'its good', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:19:23.012826+00'::timestamptz, '2026-09-11 02:38:32.14011+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [42] Thor
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (10195, 'Thor', 2011, 'https://image.tmdb.org/t/p/w500/prSfAi1xGrhLQNxVSUFh61xQ4Qy.jpg', 'https://image.tmdb.org/t/p/w1280/cDJ61O1STtbWNBwefuqVrRe3d7l.jpg', 'Against his father Odin''s will, The Mighty Thor - a powerful but arrogant warrior god - recklessly reignites an ancient war. Thor is cast down to Earth and forced to live among humans as punishment. Once here, Thor learns what it takes to be a true hero when the most dangerous villain of his world sends the darkest forces of Asgard to invade Earth.', '["Adventure","Fantasy","Action"]'::jsonb, 115, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":6,"visual":7,"fun":6.5}'::jsonb, '[{"amount":-0.5,"label":"Tilty Camera"}]'::jsonb, 'the Shakespearean dialogue actually works and makes Thor feel like a mythological figure, the acting is fantastic with Anthony Hopkins''s Odin,Tom Hiddleston''s Loki being the best villain in the MCU, some of humor are genuinely funny not annoying, and Asgard looks epic and beautiful. But The camera angles are so tilted and distracting that it looks like the tripod was broken, and there''s not enough real Thor action — he spends most of the movie powerless, and when he finally gets his powers back, the payoff feels rushed and underwhelming. Still, it''s a solid movie. A relic from a time when Thor was allowed to be more than just a punchline.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 09:07:36.252187+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [43] Avengers: Infinity War
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (299536, 'Avengers: Infinity War', 2018, 'https://image.tmdb.org/t/p/w500/7WsyChQLEftFiDOVTGkv3hFpyyt.jpg', 'https://image.tmdb.org/t/p/w1280/mDfJG3LC3Dqb67AZ52x3Z0jU0uB.jpg', 'As the Avengers and their allies have continued to protect the world from threats too large for any one hero to handle, a new danger has emerged from the cosmic shadows: Thanos. A despot of intergalactic infamy, his goal is to collect all six Infinity Stones, artifacts of unimaginable power, and use them to inflict his twisted will on all of reality. Everything the Avengers have fought for has led up to this moment - the fate of Earth and existence itself has never been more uncertain.', '["Adventure","Action","Science Fiction"]'::jsonb, 149, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":9,"visual":8,"fun":9}'::jsonb, '[{"amount":-1,"label":"Horrible CGI nanotech"}]'::jsonb, 'way too many characters somehow worked with three distinct teams each having their own goals, Thanos is a great villain and honestly the main character of the movie with all his lines becoming iconic, Doctor Strange versus Thanos is the greatest fight in the MCU and feels straight out of an anime, Thor''s entrance still gives me goosebumps, the character interactions are fun, and the ending is a bold and perfect conclusion for Thanos'' story.  The annoying humor disease from previous movies shows up because serious and humorous characters are mixed together, the CGI is inconsistent because Thanos took most of the budget leaving other things looking rough like the nanotech suits and the Wakanda monsters. Still, it''s a great movie. A monumental achievement. The kind of thing that shouldn''t work but does. And that ending. That ending is going to be remembered forever.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 03:50:31.378452+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [44] Spider-Man 3
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (559, 'Spider-Man 3', 2007, 'https://image.tmdb.org/t/p/w500/qFmwhVUoUSXjkKRmca5yGDEXBIj.jpg', 'https://image.tmdb.org/t/p/w1280/FfAU0PUs8AJkMU2VbkVNFtRXR4.jpg', 'The seemingly invincible Spider-Man goes up against an all-new crop of villains—including the shape-shifting Sandman. While Spider-Man’s superpowers are altered by an alien organism, his alter ego, Peter Parker, deals with nemesis Eddie Brock and also gets caught up in a love triangle.', '["Action","Adventure","Science Fiction"]'::jsonb, 139, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5.5,"action":7.5,"visual":8,"fun":8}'::jsonb, '[{"amount":-2,"label":"Hijacked Story"},{"amount":-0.5,"label":"MJ Cheating"}]'::jsonb, 'the Sandman CGI is awesome and still holds up, black suit Spider-Man has so much aura and Bully Maguire is iconic, and Harry''s villain arc finally pays off with a great redemption. Its a fun action flick. but  Avi Arad shoved too many plot lines into one movie with three villains and dumb reasons why they''re not in the main story like Venom hanging out in a bicycle and Harry getting amnesia, and MJ is still the worst because all she does is cheat and get kidnapped and she''s still not a real character. It''s not as bad as people say. But it''s not good either. It''s a mess. A fun mess. But a mess. The studio ruined Raimi''s vision.', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 10:37:57.465161+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [45] Justice League
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (141052, 'Justice League', 2017, 'https://image.tmdb.org/t/p/w500/eifGNCSDuxJeS1loAXil5bIGgvC.jpg', 'https://image.tmdb.org/t/p/w1280/2nyaeISu2xIxIgZYNpX4UayY8PN.jpg', 'Fuelled by his restored faith in humanity and inspired by Superman''s selfless act, Bruce Wayne and Diana Prince assemble a team of metahumans consisting of Barry Allen, Arthur Curry and Victor Stone to face the catastrophic threat of Steppenwolf and the Parademons who are on the hunt for three Mother Boxes on Earth.', '["Action","Adventure","Science Fiction"]'::jsonb, 120, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5,"action":7,"visual":5,"fun":6}'::jsonb, '[{"amount":-1,"label":"BIG CGI MONSTER"},{"amount":-1,"label":"gal gadot"}]'::jsonb, 'JK Simmons as Jim Gordon is good even though he''s barely in it, Jason Momoa as Aquaman is cool because he''s the most interesting character, action exists, and the plot is at least simple. What I didn''t like? Everything else. The whole movie is just a worse version of The Avengers with a boring MacGuffin, no team chemistry, a generic CGI villain, and a boring final battle. Gal Gadot is still a bad actress. Ezra Miller is annoying with terrible CGI running. Batman jokes now which is wrong. Superman has a weird mouth. And the visuals are awful and inconsistent. It''s a boring movie. And boring is the worst sin. It''s not even bad in an interesting way. It''s just nothing. A void. A placeholder. A movie that exists because the studio needed a Justice League movie. And they made one. But they didn''t make a good one. They didn''t even make a memorable one. They just made one', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 13:13:41.240258+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [46] Black Widow
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (497698, 'Black Widow', 2021, 'https://image.tmdb.org/t/p/w500/qAZ0pzat24kLdO3o8ejmbLxyOac.jpg', 'https://image.tmdb.org/t/p/w1280/keIxh0wPr2Ymj0Btjh4gW7JJ89e.jpg', 'Natasha Romanoff, also known as Black Widow, confronts the darker parts of her ledger when a dangerous conspiracy with ties to her past arises. Pursued by a force that will stop at nothing to bring her down, Natasha must deal with her history as a spy and the broken relationships left in her wake long before she became an Avenger.', '["Action","Adventure","Science Fiction"]'::jsonb, 134, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5,"action":8.5,"visual":6,"fun":6.5}'::jsonb, '[]'::jsonb, 'they finally remembered Black Widow exists after twelve years, the grounded spy action is cool even if it''s not Winter Soldier level, Florence Pugh is a great addition and I hope she''s the future Black Widow, and the family dynamic is good with a solid backstory.  The plot is thin with a very not so subtle subtle allegory about freeing women from male control and the secret Black Widow assassins were nowhere to be seen for the entire MCU until now, Taskmaster is wasted with the same treatment as Deadpool in X-Men Origins with no personality and a forced plot twist, and the movie feels unnecessary because we got nothing new about Black Widow. It''s fine. It''s watchable. But it should have come out years ago. A movie that exists because someone realized they forgot to give Natasha her own story. And by the time they did, it was too late.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:02:01.076696+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [47] X-Men: Days of Future Past
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (127585, 'X-Men: Days of Future Past', 2014, 'https://image.tmdb.org/t/p/w500/tYfijzolzgoMOtegh1Y7j2Enorg.jpg', 'https://image.tmdb.org/t/p/w1280/3czpqXzFy5UcNuD1AubecRLWkwD.jpg', 'The ultimate X-Men ensemble fights a war for the survival of the species across two time periods as they join forces with their younger selves in an epic battle that must change the past – to save our future.', '["Action","Adventure","Science Fiction"]'::jsonb, 132, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":9.5,"visual":8,"fun":10}'::jsonb, '[{"amount":1,"label":"Mystique"},{"amount":1,"label":"Sentinels"}]'::jsonb, 'it''s the best time travel superhero movie that''s better than Endgame because it''s dark with real stakes and no quippy jokes, the whole cast does an amazing job with the old and new X-Men coming together, the visuals are amazing especially in the dark apocalyptic future with Blink being my new favorite mutant, the Sentinels are a real threat that actually kills and can only be stopped by never existing, and the past stuff is great with the Professor X conversation and Magneto''s speech and Quicksilver''s iconic slow-motion scene. The only bad thing is that it messes up the X-Men timeline so bad that if you care about continuity you''ll have a headache. But if you just want an epic movie, it''s perfect.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 10:52:13.797428+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [48] Shang-Chi and the Legend of the Ten Rings
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (566525, 'Shang-Chi and the Legend of the Ten Rings', 2021, 'https://image.tmdb.org/t/p/w500/9f2Q0U3IOsLgrI2HkvldwSABZy5.jpg', 'https://image.tmdb.org/t/p/w1280/r7K6Xt0RX4Mw0cAbZVw5cyb1Tux.jpg', 'Shang-Chi must confront the past he thought he left behind when he is drawn into the web of the mysterious Ten Rings organization.', '["Action","Adventure","Fantasy"]'::jsonb, 132, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7.5,"action":10,"visual":9,"fun":9}'::jsonb, '[{"amount":-0.5,"label":"Grey CGI third act"},{"amount":-1,"label":"Awkwafina"}]'::jsonb, 'it''s an epic Chinese kung fu fantasy movie with superhero stuff and might be one of the best MCU movies, the choreography is amazing like a Jackie Chan movie with creative use of environment and the ten rings are used in unique visually stunning ways, the visuals are colorful and vibrant with wide shots and contrasting colors for storytelling, the Mandarin is a great tragic villain played perfectly by Tony Leung, and it has dragons which automatically makes everything better.  The third act became grey CGI shit after the beautiful first two acts, the Ten Rings are another secret organization we''ve never heard of just like the Red Room in Black Widow, and the movie is poisoned with MCU humor with Awkwafina being annoying and undercutting serious moments. Still, it''s one of the best Phase Four movies. Maybe one of the best MCU movies period. The action alone is worth it. Just maybe mute Awkwafina''s scenes.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:03:49.638822+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [49] Aquaman and the Lost Kingdom
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (572802, 'Aquaman and the Lost Kingdom', 2023, 'https://image.tmdb.org/t/p/w500/7lTnXOy0iNtBAdRP3TZvaKJ77F6.jpg', 'https://image.tmdb.org/t/p/w1280/bckxSN9ueOgm0gJpVJmPQrecWul.jpg', 'Black Manta seeks revenge on Aquaman for his father''s death. Wielding the Black Trident''s power, he becomes a formidable foe. To defend Atlantis, Arthur (Aquaman) forges an alliance with his imprisoned brother. They must protect the kingdom.', '["Action","Adventure","Fantasy"]'::jsonb, 124, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5,"action":7,"visual":7,"fun":5}'::jsonb, '[{"amount":-1.5,"label":"BIG CGI MONSTER FRAUD"}]'::jsonb, 'the buddy cop dynamic between Aquaman and Orm is fun, the action is still good with James Wan''s camera work, and the movie exists which is something. What I didn''t like? They got lazy because they know the DCEU is dying with a rushed basic script and downgraded CGI, the characters are meh with Aquaman still being invincible and Amber Heard acting worse than in the courtroom, the villain is both a fraud and a CGI monster who gets defeated immediately, and the movie ends with "I am Aquaman" which is ironic because the DCEU started with "I am Iron Man" but this feels like a shrug instead of a declaration. It''s a movie. It exists. And that''s it. The DCEU is dead', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:22:39.612364+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [50] The Dark Knight Rises
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (49026, 'The Dark Knight Rises', 2012, 'https://image.tmdb.org/t/p/w500/hr0L2aueqlP2BYUblTTjmtn0hw4.jpg', 'https://image.tmdb.org/t/p/w1280/y2DB71C4nyIdMrANijz8mzvQtk6.jpg', 'Following the death of District Attorney Harvey Dent, Batman assumes responsibility for Dent''s crimes to protect the late attorney''s reputation and is subsequently hunted by the Gotham City Police Department. Eight years later, Batman encounters the mysterious Selina Kyle and the villainous Bane, a new terrorist leader who overwhelms Gotham''s finest. The Dark Knight resurfaces to protect a city that has branded him an enemy.', '["Action","Crime","Drama","Thriller"]'::jsonb, 165, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":8,"visual":10,"fun":9.5}'::jsonb, '[{"amount":1,"label":"Perfect Ending"}]'::jsonb, '', ARRAY['dc', 'batman']::text[], true, 'completed', '2026-09-06 12:59:20.235466+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [51] Spider-Man
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (557, 'Spider-Man', 2002, 'https://image.tmdb.org/t/p/w500/or6XJBVpcEbIkma0V9zshnbEtx4.jpg', 'https://image.tmdb.org/t/p/w1280/zQ8AxTPiCiS5nnwXpwTBPBHSaa5.jpg', 'After being bitten by a genetically altered spider at Oscorp, nerdy but endearing high school student Peter Parker is endowed with amazing powers to become the superhero known as Spider-Man.', '["Action","Science Fiction"]'::jsonb, 121, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8,"action":7,"visual":7,"fun":8.5}'::jsonb, '[{"amount":-0.5,"label":"MJ cheating"}]'::jsonb, 'the casting is perfect with JK Simmons as JJJ being the best casting in superhero movie history and Willem Dafoe being terrifying as the Green Goblin, the Raimi camerawork with orange New York and horror-like shots is great, the iconic scenes like the great power speech and the skeleton bomb and the upside down kiss are legendary, and the origin story structure is the template everyone keeps failing to copy. but  MJ is the worst character and just a checklist of tropes that gets worse in future movies, the CGI is definitely aged with green screen and weird lighting, and Tobey is a good Peter Parker but not a good Spider-Man because he''s not quippy or funny. Still, it''s a classic. A landmark. The movie that proved superheroes could be taken seriously and make money. It''s dated. But it''s important. And it''s still fun to watch', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 10:30:13.372001+00'::timestamptz, '2026-09-11 06:20:32.726545+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [52] Fantastic Four
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (166424, 'Fantastic Four', 2015, 'https://image.tmdb.org/t/p/w500/cDroz5qSlP8xZ6tOpeYoPkBvKyL.jpg', 'https://image.tmdb.org/t/p/w1280/or5kDR8Ve3TtuPSdEf1X5NdQHyz.jpg', 'Four young outsiders teleport to a dangerous universe, which alters their physical form in shocking ways. Their lives irrevocably upended, the team must learn to harness their daunting new abilities and work together to save Earth from a former friend turned enemy.', '["Action","Adventure","Science Fiction"]'::jsonb, 100, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":1.5,"action":2,"visual":3.5,"fun":1}'::jsonb, '[{"amount":-1,"label":"dr doom butchered"}]'::jsonb, 'what I liked is pretty simple: nothing. Absolutely nothing. What I didn''t like? It''s a joyless Dark Knight wannabe that fails because not every superhero is Batman, the movie is boring with half the runtime spent on setup and no second act, the characters have zero chemistry and even Human Torch is boring, the costumes are generic and the Thing is naked, Doctor Doom is disrespected for the third time with a terrible design and no motivation, and the visuals are ugly grey CGI mess. This is the worst Fantastic Four movie. One of the worst superhero movies ever made. And it''s right there with Quantumania in the "I want my time back" tier. The only good thing about this movie is that it killed the franchise so hard that Marvel got the rights back. And now we have a good Fantastic Four movie. So I guess I should thank this movie. Thank you, Fant4stic. You were so bad that you forced a reboot. A real reboot. With a real Doctor Doom. Hopefully. Please. Don''t screw it up again.', ARRAY['marvel', 'fantastic-four']::text[], true, 'completed', '2026-09-06 11:17:39.669747+00'::timestamptz, '2026-09-13 05:23:20.486905+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [53] Ant-Man and the Wasp
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (363088, 'Ant-Man and the Wasp', 2018, 'https://image.tmdb.org/t/p/w500/cFQEO687n1K6umXbInzocxcnAQz.jpg', 'https://image.tmdb.org/t/p/w1280/iYdgEUE2W2aJkgqfSjf1x3gFfuV.jpg', 'Just when his time under house arrest is about to end, Scott Lang once again puts his freedom at risk to help Hope van Dyne and Dr. Hank Pym dive into the quantum realm and try to accomplish, against time and any chance of success, a very dangerous rescue mission.', '["Action","Adventure","Science Fiction"]'::jsonb, 119, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5,"action":4,"visual":7,"fun":6.5}'::jsonb, '[]'::jsonb, 'The size-changing action is fine with the car chase being kind of creative, Ghost at least doesn''t have the same powers as the hero even if she''s forgettable, and it''s still a funny lighthearted family movie. but This movie proves that when Edgar Wright left Ant-Man, the franchise lost its spark because it''s way too boring without his writing style, I don''t even remember the plot, the villain is just a generic evil businessman played by a wasted Walton Goggins, and there are no powerful or cool scenes that make the movie worth remembering. It''s not terrible. It''s just nothing. It''s the most skippable MCU movie. You could skip it and miss absolutely nothing important except the post-credits scene.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 03:51:33.169297+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [54] Blue Beetle
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (565770, 'Blue Beetle', 2023, 'https://image.tmdb.org/t/p/w500/mXLOHHc1Zeuwsl4xYKjKh2280oL.jpg', 'https://image.tmdb.org/t/p/w1280/bVyFGnX8kt0XtJXdx2F1HyOkIic.jpg', 'Recent college grad Jaime Reyes returns home full of aspirations for his future, only to find that home is not quite as he left it. As he searches to find his purpose in the world, fate intervenes when Jaime unexpectedly finds himself in possession of an ancient relic of alien biotechnology: the Scarab.', '["Action","Science Fiction","Adventure"]'::jsonb, 128, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":7,"visual":7,"fun":6.5}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'the costume is great with cool design and creative action, the Miami setting is vibrant and colorful unlike typical grey DC, and the Mexican family is funny and charming. What I didn''t like? It''s the most formulaic superhero origin story ever with no originality, it''s a copy-paste of Iron Man and Green Lantern with an evil business corp, and the villain is a generic evil businessman with the same power but different color whose name I can''t even remember. It''s a movie. It exists. And it''s fine. Just fine. The kind of movie you watch on a lazy Sunday and then forget about by Monday. But at least the family was funny. And the suit was cool. And it wasn''t grey. So there''s that.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:18:23.459082+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [55] The Marvels
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (609681, 'The Marvels', 2023, 'https://image.tmdb.org/t/p/w500/9GBhzXMFjgcZ3FdR9w3bUMMTps5.jpg', 'https://image.tmdb.org/t/p/w1280/feSiISwgEpVzR1v3zv2n2AU4ANJ.jpg', 'When her duties send her to an anomalous wormhole linked to a Kree revolutionary, Carol''s powers become entangled with that of Jersey City super-fan Kamala Khan, aka Ms. Marvel, and Carol''s estranged niece, now S.A.B.E.R. astronaut Captain Monica Rambeau. Together, this unlikely trio must team up and learn to work in concert to save the universe.', '["Science Fiction","Adventure","Action"]'::jsonb, 105, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3.5,"action":6,"visual":6,"fun":5}'::jsonb, '[{"amount":2,"label":"Cats"}]'::jsonb, 'the action is better than the first movie with fun creative power-swapping, Captain Marvel actually has personality now and Brie Larson is hot, Ms. Marvel is fun with her family being charming, and there are cats that are secretly flesh-eating alien monsters which is objectively great.but You need to watch too many other Marvel projects to understand the context, the editing is terrible with confusing scenes and jarring transitions, there''s too much space science mumbo jumbo with Monica Rambeau being just an exposition machine, the random musical planet  is weird and out of place, and the villain is a boring weak nobody who I can''t even remember. It''s not the worst MCU movie. But it''s not good either. It''s just kind of there. Like a homework assignment you forgot to do. And now you''re trying to figure out what''s happening. And there''s a cat eating someone. At least there''s that.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:21:19.32687+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [56] Shazam!
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (287947, 'Shazam!', 2019, 'https://image.tmdb.org/t/p/w500/xnopI5Xtky18MPhK40cZAGAOVeV.jpg', 'https://image.tmdb.org/t/p/w1280/o7JVhqMmrex1TPbmuxl8YXVlcfl.jpg', 'A boy is given the ability to become an adult superhero in times of need with a single magic word.', '["Action","Comedy","Fantasy"]'::jsonb, 132, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":7,"visual":6,"fun":7}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'the movie is fun and lighthearted after all the dark edgy Snyder stuff, a teenager trapped inside a god-like superhero physique is a fun concept, the family dynamic is charming, and the action is fun slapstick comedy when he''s learning his powers. What I didn''t like? Shazam and Billy feel like completely different people with the adult superhero being more childish than the teenager, Mark Strong is wasted again playing the same power as hero trope with boring CGI monsters, the visuals are sometimes flat with obvious green screen and weightless CGI, and the final fight where he shares his powers with the other kids feels like Power Rangers and is completely unearned. It''s a fine movie. A pleasant time. But it''s not great. It''s the kind of movie you watch once and then forget about. Until someone mentions it and you go "oh yeah, that exists." And then you move on with your life. Because it''s just okay.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:02:48.836763+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [57] X-Men: The Last Stand
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (36668, 'X-Men: The Last Stand', 2006, 'https://image.tmdb.org/t/p/w500/a2xicU8DpKtRizOHjQLC1JyCSRS.jpg', 'https://image.tmdb.org/t/p/w1280/nLMXULCGLnzRxz11txPzPqbOHSz.jpg', 'When a cure is found to treat mutations, lines are drawn amongst the X-Men led by Professor Charles Xavier, and Magneto''s Brotherhood of Mutants.', '["Adventure","Action","Science Fiction"]'::jsonb, 104, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4.5,"action":7.5,"visual":7,"fun":8}'::jsonb, '[{"amount":1,"label":"Mystique"},{"amount":-1,"label":"Hijacked story"}]'::jsonb, 'it''s more action-packed with creative mutant action and the final battle is massive with Magneto lifting the bridge being iconic, the visuals are mostly good with the de-aging and disintegration effects, Storm finally gets something to do after three movies, and they pushed the PG-13 with more violence and edge.  The movie combines two storylines that don''t work together with the mutant cure and Dark Phoenix both being rushed, they killed beloved characters for no reason like Cyclops and Professor X, they depowered Mystique which is a crime against humanity, and the Logan-Jean romance is still forced and weird because they barely spent any time together. It''s a fun movie. But it''s a mess. A big, loud, chaotic mess. It''s the kind of movie you watch and enjoy and then immediately forget about. Except for the bridge lift. That''s iconic. The rest? Forgettable. Like Cyclops. Apparently.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 10:05:01.024907+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [58] Wonder Woman
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (297762, 'Wonder Woman', 2017, 'https://image.tmdb.org/t/p/w500/v4ncgZjG2Zu8ZW5al1vIZTsSjqX.jpg', 'https://image.tmdb.org/t/p/w1280/AaABt75ZzfMGrscUR2seabz4PEX.jpg', 'An Amazon princess comes to the world of Man in the grips of the First World War to confront the forces of evil and bring an end to human conflict.', '["Action","Adventure","Fantasy"]'::jsonb, 141, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6.5,"action":8,"visual":7.5,"fun":7.5}'::jsonb, '[{"amount":-1,"label":"BIG CGI MONSTER"}]'::jsonb, 'it''s a female superhero movie that doesn''t completely suck with high budget and beautiful Themyscira, the No Man''s Land scene is iconic and empowering, and the fight choreography is awesome with the impact of Man of Steel but with sword. What I didn''t like? Gal Gadot''s line delivery is flat and the whole island has to adjust to her accent, the story is almost good but they ruined it by making Ares real and a giant CGI monster, the third act sucks and sacrifices Diana''s character arc for a big CGI battle, and the side characters are useless. It''s a good movie. Until it''s not. The first two acts are genuinely great. And then the third act happens. And it''s just another generic CGI fest. With a boring villain. And a theme that gets thrown away. But the No Man''s Land scene is still iconic. And the Amazon beach fight is still great. And Gal Gadot is still beautiful. Even if she can''t act.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 13:10:52.998153+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [59] The Flash
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (298618, 'The Flash', 2023, 'https://image.tmdb.org/t/p/w500/rktDFPbfHfUbArZ6OOOKsXcv0Bm.jpg', 'https://image.tmdb.org/t/p/w1280/yF1eOkaYvwiORauRCPWznV9xVvi.jpg', 'When his attempt to save his family inadvertently alters the future, Barry Allen becomes trapped in a reality in which General Zod has returned and there are no Super Heroes to turn to. In order to save the world that he is in and return to the future that he knows, Barry''s only hope is to race for his life. But will making the ultimate sacrifice be enough to reset the universe?', '["Action","Science Fiction","Adventure"]'::jsonb, 144, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5,"action":7,"visual":2,"fun":6.5}'::jsonb, '[]'::jsonb, 'the emotional scenes with Affleck''s Batman and Barry''s mom are genuinely touching, Sasha Calle as Supergirl is underrated and hot, Michael Keaton as old Batman is cool, and Zod is still menacing. What I didn''t like? The Flash action scenes are goofy with terrible CGI and a horrible costume, Ezra Miller is annoying and there are two of him now, the final battle with Zod looks like PS3 gameplay with fake-looking CGI, the CGI dead people cameos are disrespectful and creepy, and I am so done with multiverse bullshit. It''s a mess. A sad mess. Because there''s a good movie in here somewhere. About a guy who wants to save his mom. About learning to let go. About accepting loss. But it''s buried under multiverse nonsense and bad CGI and annoying performances. And it killed the DCEU.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:14:17.376619+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [60] Captain America: The Winter Soldier
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (100402, 'Captain America: The Winter Soldier', 2014, 'https://image.tmdb.org/t/p/w500/tVFRpFw3xTedgPGqxW0AOI8Qhh0.jpg', 'https://image.tmdb.org/t/p/w1280/1RWLMyC9KcFfcaoViMiJGSSZzzr.jpg', 'After the cataclysmic events in New York with The Avengers, Steve Rogers, aka Captain America is living quietly in Washington, D.C. and trying to adjust to the modern world. But when a S.H.I.E.L.D. colleague comes under attack, Steve becomes embroiled in a web of intrigue that threatens to put the world at risk. Joining forces with the Black Widow, Captain America struggles to expose the ever-widening conspiracy while fighting off professional assassins sent to silence him at every turn. When the full scope of the villainous plot is revealed, Captain America and the Black Widow enlist the help of a new ally, the Falcon. However, they soon find themselves up against an unexpected and formidable enemy—the Winter Soldier.', '["Action","Adventure","Science Fiction"]'::jsonb, 136, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":9,"action":9.5,"visual":7,"fun":9}'::jsonb, '[]'::jsonb, 'it''s a gritty spy thriller with a superhero and it works perfectly because it grounds Cap in real-world geopolitical issues, the action is incredible the best intense fight in the MCU, the Winter Soldier is terrifying like a Terminator and his story is genuinely tragic and heartbreaking, the supporting characters are great with Black Widow being charming and Falcon being cool, and they finally fixed Cap''s suit.  The movie is very grey, which I guess is intentional but still makes everything look muted and dull. And the villain''s master plan of using three surveillance helicarriers for mass genocide seems very effective. Still, it''s a fantastic movie. One of the best Marvel has ever made. It''s serious, it''s smart, and it actually made Captain America cool.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 10:13:43.818638+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [61] Daredevil
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (9480, 'Daredevil', 2003, 'https://image.tmdb.org/t/p/w500/oCDBwSkntYamuw8VJIxMRCtDBmi.jpg', 'https://image.tmdb.org/t/p/w1280/e7jIX02GiSwsgkU5lMpeKjwq2Zc.jpg', 'By day, blind attorney Matt Murdock toils for justice in Hell''s Kitchen. By night, he''s Daredevil, The Man Without Fear - a powerful, masked vigilante stalking the dark streets with an uncanny "radar sense" that allows him to "see" with superhuman capabilities. But when the love of his life, fiery Elektra Natchios, is targeted by New York City''s ruthless Kingpin of crime and his deadly assassin Bullseye, Daredevil may be about to meet his match.', '["Fantasy","Action"]'::jsonb, 103, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3,"action":3,"visual":3,"fun":3}'::jsonb, '[]'::jsonb, 'Michael Clarke Duncan as Kingpin actually works and he''s the only good thing in this movie. What I didn''t like? Everything else. The tone is whatever with no idea what the movie wants to be, Ben Affleck has no personality as Daredevil and Bullseye is a cartoon character, the CGI and action have aged like milk, the romance subplot is forced and weird, and the music is an abomination with the worst soundtrack ever made.', ARRAY['marvel']::text[], true, 'completed', '2026-09-06 11:56:30.866828+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [62] Logan
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (263115, 'Logan', 2017, 'https://image.tmdb.org/t/p/w500/fnbjcRDYn6YviCcePDnGdyAkYsB.jpg', 'https://image.tmdb.org/t/p/w1280/qTdCfGyDisY9e8BLycszlyTsPWx.jpg', 'In the near future, a weary Logan cares for an ailing Professor X in a hideout on the Mexican border. But Logan''s attempts to hide from the world and his legacy are upended when a young mutant arrives, pursued by dark forces.', '["Action","Drama","Science Fiction"]'::jsonb, 137, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":10,"action":9.5,"visual":8.5,"fun":8}'::jsonb, '[{"amount":1,"label":"Crying"},{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'Hugh Jackman gives his best performance as old sick dying Logan, Patrick Stewart is incredible as old dying Xavier with Alzheimer''s, Dafne Keen as X-23 is a great young actress who plays feral Wolverine girl perfectly, the R-rating finally gives us the brutal Wolverine action we always wanted, the grounded gritty story about family and aging and finding something worth fighting for is beautiful, and the ending is perfect and made me cry. What I didn''t like? The western desert setting is depressing for me but that''s just personal preference, and the villain is literally the same power same actor with a different haircut which is the laziest version of the "bad guy with same power" trope. Still, it''s a masterpiece. The best Wolverine movie. The best X-Men movie. One of the best superhero movies ever. And it should have been the end. But no. The MCU needed that sweet sweet nostalgia money.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 11:32:38.331535+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [63] Superman
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1061474, 'Superman', 2025, 'https://image.tmdb.org/t/p/w500/ldyfo0BKmz5rWtJJKCvwaNS4cJT.jpg', 'https://image.tmdb.org/t/p/w1280/yRBc6WY3r1Fz5Cjd6DhSvzqunED.jpg', 'Superman, a journalist in Metropolis, embarks on a journey to reconcile his Kryptonian heritage with his human upbringing as Clark Kent.', '["Science Fiction","Adventure","Action"]'::jsonb, 130, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":9,"visual":8.5,"fun":8.5}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'Superman is finally hopeful again with David Corenswet being earnest and charming, Nicholas Hoult as Lex Luthor is a great hater with an insane performance, Mr. Terrific is the best character, Krypto the dog is the best boy, and the visuals are vibrant with insane camera work. What I didn''t like? The story is too crowded with too many concepts and characters, the world-building is overwhelming for non-comic fans, and the main villain is literally a clone of Superman which is the laziest version of the same power trope. It''s the best Superman movie in decades. It''s the best DC movie since The Dark Knight. And it''s finally a Superman who smiles. Who saves squirrels. Who believes in people. It''s the Superman we needed. And it only took a complete universe reset to get here. Welcome back, Superman. We missed you.', ARRAY['dc']::text[], true, 'completed', '2026-09-06 14:27:24.753714+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [64] Superman Returns
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1452, 'Superman Returns', 2006, 'https://image.tmdb.org/t/p/w500/385XwTQZDpRX2d3kxtnpiLrjBXw.jpg', 'https://image.tmdb.org/t/p/w1280/8eRscFbRYl681zDfkjv1jjW1KAA.jpg', 'Superman returns to discover his 5-year absence has allowed Lex Luthor to walk free, and that those he was closest to felt abandoned and have moved on. Luthor plots his ultimate revenge that could see millions killed and change the face of the planet forever, as well as ridding himself of the Man of Steel.', '["Science Fiction","Action","Adventure"]'::jsonb, 154, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":3,"visual":7.5,"fun":2}'::jsonb, '[]'::jsonb, '', ARRAY['dc']::text[], true, 'completed', '2026-09-06 14:28:29.479977+00'::timestamptz, '2026-09-11 08:10:56.385169+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [65] The New Mutants
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (340102, 'The New Mutants', 2020, 'https://image.tmdb.org/t/p/w500/xiDGcXJTvu1lazFRYip6g1eLt9c.jpg', 'https://image.tmdb.org/t/p/w1280/1MoeNacOltBWojkStjhT3svBTOK.jpg', 'Five young mutants, just discovering their abilities while held in a secret facility against their will, fight to escape their past sins and save themselves.', '["Science Fiction","Horror"]'::jsonb, 94, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4,"action":6,"visual":7,"fun":5}'::jsonb, '[{"amount":3,"label":"Magik"}]'::jsonb, 'Magik is here and she''s my favorite X-Men character played perfectly by Anya Taylor-Joy even though she''s trapped in the wrong movie, and the character backstories shown through horror sequences instead of expositions are good. What I didn''t like? The movie was delayed so many times that everyone forgot it existed and lost hype, the horror doesn''t commit with CGI monsters that aren''t scary and a third act that turns into generic superhero action with a CGI bear, and the plot twist is so obvious that it''s insulting they played it as a mystery. I''m not fully hating this movie. But I''m not loving it either. I''m just kind of sad. Because it could have been good. A horror X-Men movie with Magik. That sounds amazing. But instead, we got a delayed, rewritten mess. With a CGI bear. And Anya Taylor-Joy doing her best. She deserves better. Magik deserves better. We deserve better. But at least the soul sword looked cool.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 10:58:36.424755+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [66] Spider-Man: Homecoming
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (315635, 'Spider-Man: Homecoming', 2017, 'https://image.tmdb.org/t/p/w500/c24sv2weTHPsmDa7jEMN0m2P3RT.jpg', 'https://image.tmdb.org/t/p/w1280/fn4n6uOYcB6Uh89nbNPoU2w80RV.jpg', 'Following the events of Captain America: Civil War, Peter Parker, with the help of his mentor Tony Stark, tries to balance his life as an ordinary high school student in Queens, New York City, with fighting crime as his superhero alter ego Spider-Man as a new threat, the Vulture, emerges.', '["Action","Adventure","Science Fiction"]'::jsonb, 133, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7.5,"action":7,"visual":6,"fun":7.5}'::jsonb, '[]'::jsonb, 'Tom Holland is the best Spider-Man and Peter Parker because he combines the best aspects of Tobey and Andrew, the high school parts are funny and relatable, Vulture is a great villain and Michael Keaton delivers with the dad twist being genuinely shocking, and the theme music is actually iconic and memorable.  The CGI is rough and the suit looks like plastic with not enough web-swinging action, the costume is too techy with unnecessary AI and instant kill mode which contradicts Spider-Man''s character, and they wasted Vulture''s action potential with lame aerial fights and Shocker being a jobber. Still, it''s a great Spider-Man movie. A fun, grounded take on the character that actually understands what makes Spider-Man special.', ARRAY['mcu', 'marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 03:39:53.008511+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [67] The Dark Knight
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (155, 'The Dark Knight', 2008, 'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg', 'https://image.tmdb.org/t/p/w1280/9FE5eD92WfVCiivM9Pq9GVSrlWk.jpg', 'Batman raises the stakes in his war on crime. With the help of Lt. Jim Gordon and District Attorney Harvey Dent, Batman sets out to dismantle the remaining criminal organizations that plague the streets. The partnership proves to be effective, but they soon find themselves prey to a reign of chaos unleashed by a rising criminal mastermind known to the terrified citizens of Gotham as the Joker.', '["Action","Crime","Thriller"]'::jsonb, 152, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":9.5,"action":8.5,"visual":10,"fun":9}'::jsonb, '[]'::jsonb, 'Heath Ledger''s Joker is the best version of the character ever and Aaron Eckhart as Two-Face is underrated and tragic, the cinematic shots are some of the best in cinema history with the bank heist being iconic and practical stunts being great, the movie is intense and serious with heavy themes of order and chaos, and Hans Zimmer''s score is incredible. What I didn''t like? Christian Bale''s Batman voice got worse and sounds like he''s gargling gravel, and the upgraded costume is too complicated and overdesigned. It''s a masterpiece. The best superhero movie ever made. Maybe the best movie ever made. Period. And the voice is the only thing keeping it from being perfect. But even with the voice, it''s still incredible. Because the Joker is that good. And the story is that good. And the themes are that good. This is the movie that every superhero movie since has tried to be. And none of them have succeeded. Because you can''t replicate perfection. You can only admire it. And then laugh at the voice.', ARRAY['dc', 'batman']::text[], true, 'completed', '2026-09-06 12:57:37.684221+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [68] Captain Marvel
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (299537, 'Captain Marvel', 2019, 'https://image.tmdb.org/t/p/w500/AtsgWhDnHTq68L0lLsUrCnM7TjG.jpg', 'https://image.tmdb.org/t/p/w1280/qAzYK4YPSWDc7aa4R43LcwRIAyb.jpg', 'The story follows Carol Danvers as she becomes one of the universe’s most powerful heroes when Earth is caught in the middle of a galactic war between two alien races. Set in the 1990s, Captain Marvel is an all-new adventure from a previously unseen period in the history of the Marvel Cinematic Universe.', '["Action","Adventure","Science Fiction"]'::jsonb, 124, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4,"action":5.5,"visual":4.5,"fun":4}'::jsonb, '[{"amount":2,"label":"Cats"},{"amount":-0.5,"label":"bland lighting"}]'::jsonb, 'Nick Fury is back and the de-aging looks good, there''s a cat that can eat your head, and the final battle where she goes Super Saiyan and blasts the spaceship is genuinely cool. What I didn''t like? The 90s music needle drops don''t work for me because I didn''t grow up with them, the visuals are dull and boring even in space, the whole "control your emotions" theme doesn''t work because Brie Larson shows no emotion and just smirks, the superpower origin feels forced with the tesseract connection, the action is boring with shaky cam hand-to-hand combat instead of Superman-level fights, and I can''t even remember who the villain was. It''s not a terrible movie. It''s just aggressively mediocre. It exists to set up Endgame and that''s about it. The cat is cool though.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 03:53:27.581518+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [69] Thor: Love and Thunder
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (616037, 'Thor: Love and Thunder', 2022, 'https://image.tmdb.org/t/p/w500/pIkRyD18kl4FhoCNQuWxWu5cBLM.jpg', 'https://image.tmdb.org/t/p/w1280/jsoz1HlxczSuTx0mDl2h0lxy36l.jpg', 'After his retirement is interrupted by Gorr the God Butcher, a galactic killer who seeks the extinction of the gods, Thor Odinson enlists the help of King Valkyrie, Korg, and ex-girlfriend Jane Foster, who now wields Mjolnir as the Mighty Thor. Together they embark upon a harrowing cosmic adventure to uncover the mystery of the God Butcher’s vengeance and stop him before it’s too late.', '["Fantasy","Action","Comedy"]'::jsonb, 119, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3.5,"action":6,"visual":4,"fun":6.5}'::jsonb, '[{"amount":-0.5,"label":"FRAUDS"}]'::jsonb, 'Christian Bale is good as Gorr and genuinely scary, Natalie Portman is great as Lady Thor with the cancer storyline being the most interesting part, and the black and white realm fight is cool with some decent Thor action. The CGI is horrendous and the worst in the MCU with too many bad effects to count, the humor is terrible with everyone being a dumb character and it doesn''t fit the darker themes of cancer and god butchering, Gorr is a fraud because he doesn''t butcher gods on screen and just kidnaps kids so he should be called Gorr the Kidnapper, and Thor''s costume is the worst thing ever put on screen. This is the worst Thor movie. Maybe the worst MCU movie. Taika took everything that worked in Ragnarok and turned it up to eleven until it broke. It''s not funny. It''s not emotional. It''s not exciting. It''s just a mess. A loud, colorful, annoying mess.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:12:30.055875+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [70] Deadpool 2
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (383498, 'Deadpool 2', 2018, 'https://image.tmdb.org/t/p/w500/to0spRl1CMDvyUbOnbb4fTk3VAd.jpg', 'https://image.tmdb.org/t/p/w1280/3P52oz9HPQWxcwHOwxtyrVV1LKi.jpg', 'Wisecracking mercenary Deadpool battles the evil and powerful Cable and other bad guys to save a boy''s life.', '["Action","Comedy","Adventure"]'::jsonb, 120, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":9,"visual":8.5,"fun":9}'::jsonb, '[]'::jsonb, 'the chaotic fun is improved with more self-aware humor, David Leitch''s directing makes the movie look beautiful with vibrant neon aesthetics and great action, the new characters are great with Domino being fun and the X-Force being hilarious, Josh Brolin as Cable is badass like a Terminator met Winter Soldier, and the cameos are fun. What I didn''t like? The movie is so self-aware that the emotional moments don''t land, and the Russell plot is a less cool version of Cable with almost nothing to do with Deadpool. It''s a great movie. A fun sequel.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 11:36:11.706053+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [71] The Chronicles of Narnia: The Voyage of the Dawn Treader
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (10140, 'The Chronicles of Narnia: The Voyage of the Dawn Treader', 2010, 'https://image.tmdb.org/t/p/w500/pP27zlm9yeKrCeDZLFLP2HKELot.jpg', 'https://image.tmdb.org/t/p/w1280/oc3be3waruLd0PB9h4bomN7Le3v.jpg', 'This time around Edmund and Lucy Pevensie, along with their pesky cousin Eustace Scrubb find themselves swallowed into a painting and on to a fantastic Narnian ship headed for the very edges of the world.', '["Adventure","Family","Fantasy"]'::jsonb, 113, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7.5,"action":7.5,"visual":7,"fun":7.5}'::jsonb, '[]'::jsonb, '', ARRAY['fantasy']::text[], true, 'completed', '2026-09-12 05:07:28.485434+00'::timestamptz, '2026-09-12 05:07:28.485434+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [72] Ant-Man and the Wasp: Quantumania
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (640146, 'Ant-Man and the Wasp: Quantumania', 2023, 'https://image.tmdb.org/t/p/w500/qnqGbB22YJ7dSs4o6M7exTpNxPz.jpg', 'https://image.tmdb.org/t/p/w1280/7WxVKp35lxxGUin8eLvTkDcr5Ke.jpg', 'Super-Hero partners Scott Lang and Hope van Dyne, along with with Hope''s parents Janet van Dyne and Hank Pym, and Scott''s daughter Cassie Lang, find themselves exploring the Quantum Realm, interacting with strange new creatures and embarking on an adventure that will push them beyond the limits of what they thought possible.', '["Action","Adventure","Science Fiction"]'::jsonb, 125, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3,"action":6,"visual":4,"fun":2}'::jsonb, '[{"amount":-2.5,"label":"CGI NANOTECH OVERLOAD"}]'::jsonb, 'what I liked is pretty simple: Kathryn Newton is fine, I guess. What I didn''t like? Everything else. The movie doesn''t know what it''s trying to be and it''s not funny to the point of being boring with everyone talking in flat exposition. The characters are all boring with MODOK looking like a floating baby head, the Wasp doing nothing, Bill Murray being there for no reason, and the quantum civilization being generic. Kang is a fraud because he''s supposed to be a multiversal threat but he got defeated by ants. And the whole movie was a setup for Avengers: Kang Dynasty which got canceled anyway. This is the worst MCU movie. Not just Phase Four or Five. The worst ever. It''s below F tier. It''s in its own tier. The "I want my time back" tier. And I''m not getting that time back. So now I''m going to go watch The Incredible Hulk and remember what joy feels like.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:17:39.61299+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [73] Joker
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (475557, 'Joker', 2019, 'https://image.tmdb.org/t/p/w500/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg', 'https://image.tmdb.org/t/p/w1280/rlay2M5QYvi6igbGcFjq8jxeusY.jpg', 'During the 1980s, a failed stand-up comedian is driven insane and turns to a life of crime and chaos in Gotham City while becoming an infamous psychopathic crime figure.', '["Crime","Thriller","Drama"]'::jsonb, 122, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":1,"visual":8.5,"fun":1}'::jsonb, '[]'::jsonb, '', ARRAY['dc', 'batman']::text[], true, 'completed', '2026-09-06 14:38:50.217483+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [74] Captain America: The First Avenger
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1771, 'Captain America: The First Avenger', 2011, 'https://image.tmdb.org/t/p/w500/vSNxAJTlD0r02V9sPYpOjqDZXUK.jpg', 'https://image.tmdb.org/t/p/w1280/yFuKvT4Vm3sKHdFY4eG6I4ldAnn.jpg', 'During World War II, Steve Rogers is a sickly man from Brooklyn who''s transformed into super-soldier Captain America to aid in the war effort. Rogers must stop the Red Skull – Adolf Hitler''s ruthless head of weaponry, and the leader of an organization that intends to use a mysterious device of untold powers for world domination.', '["Action","Adventure","Science Fiction"]'::jsonb, 124, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8,"action":7,"visual":7.5,"fun":6.5}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'Steve Rogers'' character development is the best part — he goes from skinny kid to super soldier to dancing mascot to actual hero and earns every bit of it, the skinny Chris Evans effect still looks great, the WWII setting is a cool concept that works perfectly for the character, and the movie is surprisingly brutal and serious with actual blood and gore. The montage sequences are horrendous and ruins the pacing completely. Red Skull is just the same "bad guy has same powers but different color" trope again. And the whole movie feels like a setup and advertisement for The Avengers. Still, it''s a solid movie. A good origin story with a lot of heart. Just maybe skip the montages', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 09:11:43.85574+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [75] Batman Begins
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (272, 'Batman Begins', 2005, 'https://image.tmdb.org/t/p/w500/sPX89Td70IDDjVr85jdSBb4rWGr.jpg', 'https://image.tmdb.org/t/p/w1280/9IIBboV7MCT0bTxzXHmWK1Hq558.jpg', 'Driven by tragedy, billionaire Bruce Wayne dedicates his life to uncovering and defeating the corruption that plagues his home, Gotham City.  Unable to work within the system, he instead creates a new identity, a symbol of fear for the criminal underworld - The Batman.', '["Drama","Crime","Action"]'::jsonb, 140, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":6,"visual":9,"fun":6}'::jsonb, '[]'::jsonb, 'the origin story is detailed and emotional with the Tibetan monk training being cool, the cinematography is great with Gotham looking dark and real, the cast is stacked with Michael Caine and Gary Oldman and Cillian Murphy and Liam Neeson being perfect, and Hans Zimmer''s score is memorable. The action is lackluster with early 2000s quick cuts and no cool ninja stuff, Christian Bale is a good Bruce Wayne but not a good Batman because of the voice, and the non-linear structure with all the flashbacks is confusing. It''s a great start to the trilogy. A solid foundation. But it''s not perfect.', ARRAY['dc', 'batman']::text[], true, 'completed', '2026-09-06 12:54:52.718959+00'::timestamptz, '2026-09-12 05:02:10.39248+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [76] X2
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (36658, 'X2', 2003, 'https://image.tmdb.org/t/p/w500/bst4alFUXCxISwdRUKSMhhkrX1M.jpg', 'https://image.tmdb.org/t/p/w1280/7TYITrR804tLITNur3b8VLCK6tw.jpg', 'Professor Charles Xavier and his team of genetically gifted superheroes face a rising tide of anti-mutant sentiment led by Col. William Stryker. Storm, Wolverine and Jean Grey must join Magneto and Mystique to unhinge Stryker''s scheme to exterminate all mutants.', '["Adventure","Action","Science Fiction"]'::jsonb, 133, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8,"action":7.5,"visual":7,"fun":8}'::jsonb, '[{"amount":1,"label":"mystique"}]'::jsonb, 'the action is surprisingly better with the Nightcrawler opening being one of the best in comic book movies and Wolverine finally being brutal, we get to see more mutant powers with Colossus and Iceman and Pyro being fun, Brian Cox as Stryker is a terrifyingly grounded villain with disappointed dad energy, and the story is great with the mutants teaming up against a common enemy. but Magneto goes from sassy gay uncle to genocidal maniac in thirty seconds. the mutant coming out scene is very on the nose with Ian McKellen definitely pitching it, Cyclops is still sidelined and Storm''s accent is gone somehow, and the Wolverine origin teases are pointless setup that goes nowhere. Still, it''s the best X-Men movie. A great sequel that improves on the original. It''s got action. It''s got heart', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 09:55:44.872468+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [77] Ghost Rider
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1250, 'Ghost Rider', 2007, 'https://image.tmdb.org/t/p/w500/4quwR1VwZouD0YF9AaD72kQAjxH.jpg', 'https://image.tmdb.org/t/p/w1280/zbV32WKHFuEYLXLTpr0rmVjQn11.jpg', 'In order to save his dying father, young stunt cyclist Johnny Blaze sells his soul to Mephistopheles and sadly parts from the pure-hearted Roxanne Simpson, the love of his life. Years later, Johnny''s path crosses again with Roxanne, now a go-getting reporter, and also with Mephistopheles, who offers to release Johnny''s soul if Johnny becomes the fabled, fiery ''Ghost Rider''.', '["Thriller","Action","Fantasy"]'::jsonb, 114, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4,"action":6,"visual":5,"fun":7}'::jsonb, '[{"amount":1,"label":"Ghost Rider"}]'::jsonb, 'it''s Ghost Rider and the concept alone is HELL YEAH even if the movie doesn''t always deliver, Nicolas Cage is awesome and clearly just being himself with the first transformation scene being crazy, and Sam Elliott as the old Ghost Rider riding a flaming horse like a cowboy from hell is the hardest thing ever. What I didn''t like? The story is formulaic and boring with not enough Ghost Rider action, Blackheart is anticlimactic with a boring fight and forgettable elemental goons, and the CGI is definitely dated with rough fire textures and bad elemental effects. It''s a fun movie if you turn your brain off.', ARRAY['marvel']::text[], true, 'completed', '2026-09-06 11:55:32.302319+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [78] Suicide Squad
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (297761, 'Suicide Squad', 2016, 'https://image.tmdb.org/t/p/w500/sk3FZgh3sRrmr8vyhaitNobMcfh.jpg', 'https://image.tmdb.org/t/p/w1280/wAk0yKrhAmvsoMvlKs4QImhvK5X.jpg', 'From DC Comics comes the Suicide Squad, an antihero team of incarcerated supervillains who act as deniable assets for the United States government, undertaking high-risk black ops missions in exchange for commuted prison sentences.', '["Action","Adventure","Fantasy"]'::jsonb, 122, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":2,"action":3.5,"visual":5,"fun":2}'::jsonb, '[{"amount":-1,"label":"JARED LETO JOKER"},{"amount":-1,"label":"BIG CGI MONSTER"}]'::jsonb, 'Margot Robbie as Harley Quinn is good and Will Smith is fun even though his character is boring. What I didn''t like? Everything else. The movie is tonally confused because the studio panicked after BvS and tried to make it like Deadpool, the editing is awful with weird cuts and montages and too many needle drops, the characters are boring with no personality and a roster that makes no sense, the dialogue is cringey with people pretending to be family, the action is generic shooting in the dark, the visuals are dark and ugly with bad CGI, the final fight is a big CGI monster with a sky beam, and Jared Leto''s Joker is the worst ever. This is one of the worst superhero movies ever made. It''s right there with Morbius and Fant4stic. The unholy trinity just became an unholy quartet', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 13:09:38.600226+00'::timestamptz, '2026-09-13 05:07:05.068921+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [79] Captain America: Civil War
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (271110, 'Captain America: Civil War', 2016, 'https://image.tmdb.org/t/p/w500/rAGiXaUfPzY7CDEyNKUofk3Kw2e.jpg', 'https://image.tmdb.org/t/p/w1280/wdwcOBMkt3zmPQuEMxB3FUtMio2.jpg', 'Following the events of Age of Ultron, the collective governments of the world pass an act designed to regulate all superhuman activity. This polarizes opinion amongst the Avengers, causing two factions to side with Iron Man or Captain America, which causes an epic battle between former allies.', '["Adventure","Action","Science Fiction"]'::jsonb, 147, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":8,"visual":7,"fun":9.5}'::jsonb, '[{"amount":-0.5,"label":"Bland Lighting"}]'::jsonb, 'the "good guy versus good guy" concept actually works here when so many other movies failed at it, the serious spy thriller tone with the Sokovia Accords debate gives both sides valid points and the twist at the end shifts it to personal stakes perfectly, the new characters like Black Panther and Spider-Man are great additions, Zemo is a grounded villain who uses patience as his power, and the final battle between Cap and Iron Man is brutal, emotional, and better than the airport fight. The visual The color is so muted and bland that even the fun airport fight looks visually boring, there are no real stakes in that fight because nobody except Black Panther wants to kill anyone, some of the character are underutilized or have no real reason to be there.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 10:59:40.335446+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [80] Spider-Man: Into the Spider-Verse
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (324857, 'Spider-Man: Into the Spider-Verse', 2018, 'https://image.tmdb.org/t/p/w500/iiZZdoQBEYBv6id8su7ImL0oCbD.jpg', 'https://image.tmdb.org/t/p/w1280/8mnXR9rey5uQ08rZAvzojKWbDQS.jpg', 'Struggling to find his place in the world while juggling school and family, Brooklyn teenager Miles Morales is unexpectedly bitten by a radioactive spider and develops unfathomable powers just like the one and only Spider-Man. While wrestling with the implications of his new abilities, Miles discovers a super collider created by the madman Wilson "Kingpin" Fisk, causing others from across the Spider-Verse to be inadvertently transported to his dimension.', '["Animation","Action","Adventure","Science Fiction"]'::jsonb, 117, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":9,"action":9,"visual":10,"fun":10}'::jsonb, '[{"amount":0.5,"label":"Peak Soundtrack"}]'::jsonb, '', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-11 05:52:02.962507+00'::timestamptz, '2026-09-11 05:54:08.511068+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [81] Dark Phoenix
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (320288, 'Dark Phoenix', 2019, 'https://image.tmdb.org/t/p/w500/cCTJPelKGLhALq3r51A9uMonxKj.jpg', 'https://image.tmdb.org/t/p/w1280/cjRUhKyt2Jo3V1KNzc5tpPNfccG.jpg', 'The X-Men face their most formidable and powerful foe when one of their own, Jean Grey, starts to spiral out of control. During a rescue mission in outer space, Jean is nearly killed when she''s hit by a mysterious cosmic force. Once she returns home, this force not only makes her infinitely more powerful, but far more unstable. The X-Men must now band together to save her soul and battle aliens that want to use Grey''s new abilities to rule the galaxy.', '["Science Fiction","Action","Adventure"]'::jsonb, 114, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5.5,"action":8,"visual":7.5,"fun":7}'::jsonb, '[{"amount":-0.5,"label":"killing mystique"},{"amount":1,"label":"Hans Zimmer"}]'::jsonb, 'I don’t hate this movie like other people do.  the train sequence is a great action scene with creative power use and brutal intensity, the actors gave their best performances despite the bad script with Sophie Turner and Nicholas Hoult standing out, the gritty grounded emotional concept is cool in theory, and Hans Zimmer''s score is incredible. What I didn''t like? Simon Kinberg screwed up Dark Phoenix twice and should never be allowed near this storyline again, the costumes are a downgrade with generic yellow and black and lazy Mystique makeup, the movie was clearly sabotaged by rewrites and reshoots because of the MCU and Captain Marvel, and there''s a better movie beneath what we got that I''ll never see. It''s not the worst X-Men movie. But it''s the most frustrating one. Because it could have been great.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 10:57:00.736194+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [82] Spider-Man: Brand New Day
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (969681, 'Spider-Man: Brand New Day', 2026, 'https://image.tmdb.org/t/p/w500/bjiS5ipwxb9JFy3XRRN4OAilSeX.jpg', 'https://image.tmdb.org/t/p/w1280/qeQJx07rK2xm8SD2sJxFKhE7gs0.jpg', 'Fighting crime full-time as Spider-Man in a world that doesn''t remember him—and the pressure of seeing his old friends move on without him—sparks a change in Peter Parker he may not have the power to control. But that transformation might also be the only thing that can stop a shocking new threat to the city and those he loves - a powerful villain no one can even see.', '["Science Fiction","Action","Adventure"]'::jsonb, 145, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8,"action":10,"visual":9,"fun":9}'::jsonb, '[{"amount":-2,"label":"hijacked story"},{"amount":2,"label":"Hulk"}]'::jsonb, '', ARRAY['mcu', 'marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 06:50:30.769627+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [83] Doctor Strange
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (284052, 'Doctor Strange', 2016, 'https://image.tmdb.org/t/p/w500/uGBVj3bEbCoZbDjjl9wTxcygko1.jpg', 'https://image.tmdb.org/t/p/w1280/kkoiH8ZWxJ9WSAjOadGtuHUQxbm.jpg', 'After his career is destroyed, a brilliant but arrogant surgeon gets a new lease on life when a sorcerer takes him under her wing and trains him to defend the world against evil.', '["Fantasy","Adventure","Action"]'::jsonb, 115, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6.5,"action":8,"visual":9,"fun":7}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'the movie feels like three Christopher Nolan movies in one, the visuals are great  the action being creative, the cast is stacked all played their roles perfectly, and the Dormammu ending is awesome with the time loop trick being smart and iconic. What I didn''t like? It''s too formulaic with Strange being just Tony Stark without the charm, the mentor death isn''t that emotional because we didn''t know her long enough, and the villain is technically the "same power as hero but different color" trope again. Still, it''s a solid movie. A visual spectacle with a great cast. Just don''t expect anything revolutionary in the story department.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 11:00:45.161515+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [84] The Avengers
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (24428, 'The Avengers', 2012, 'https://image.tmdb.org/t/p/w500/RYMX2wcKCBAr24UyPD7xwmjaTn.jpg', 'https://image.tmdb.org/t/p/w1280/nNmJRkg8wWnRmzQDe2FwKbPIsJV.jpg', 'When an unexpected enemy emerges and threatens global safety and security, Nick Fury, director of the international peacekeeping agency known as S.H.I.E.L.D., finds himself in need of a team to pull the world back from the brink of disaster. Spanning the globe, a daring recruitment effort begins!', '["Science Fiction","Action","Adventure"]'::jsonb, 143, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7.5,"action":8,"visual":6,"fun":8.5}'::jsonb, '[{"amount":3,"label":"Hulk"},{"amount":-1,"label":"poor lighting"}]'::jsonb, 'The crossover concept is genuinely great and paid off beautifully, the chemistry between the characters is mostly fantastic with the big three fighting each other being the highlight, the argument and fight scenes are iconic, and Nick Fury is low-key the main character and best part of the movie while Loki remains the best antagonist. but also This movie created the worst trend in cinema where every studio tried to copy the cinematic universe formula and failed, the cinematography is bland and looks like a TV show instead of a movie, Captain America''s costume is the worst thing ever put on screen, and the alien threat is weak as hell. Still, it''s a great time. A landmark movie that''s both a blessing and a curse. Mostly a blessing if you just watch it and don''t think about what came after.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 09:56:52.587633+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [85] Aquaman
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (297802, 'Aquaman', 2018, 'https://image.tmdb.org/t/p/w500/ufl63EFcc5XpByEV2Ecdw6WJZAI.jpg', 'https://image.tmdb.org/t/p/w1280/9QusGjxcYvfPD1THg6oW3RLeNn7.jpg', 'Half-human, half-Atlantean Arthur Curry is taken on the journey of his lifetime to discover if he is worth of being a king.', '["Action","Adventure","Fantasy"]'::jsonb, 143, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6.5,"action":9,"visual":8.5,"fun":8}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'the action is great with James Wan knowing how to shoot it and long takes and wide shots making it visible, the visuals are bright and colorful with the underwater cities looking cool and the Indiana Jones side quest being fun, Jason Momoa makes Aquaman not boring and actually cool, and talking to fish being an important plot point is neat. What I didn''t like? Willem Dafoe is wasted as an exposition machine when he could have been the Joker, Aquaman is still invincible so there''s no tension, the plot is basic must-reclaim-the-throne tropes like Black Panther but with more CGI, Orm is the same power as Aquaman but different color and boring, Black Manta is pointless, and the final battle is confusing CGI noise with crab armies and sea monsters. It''s a fun movie. A dumb movie. But a fun movie. The kind of movie you watch once and enjoy. And then forget about. Except for the drum-playing octopus. That was cool.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:01:13.382361+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [86] Guardians of the Galaxy
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (118340, 'Guardians of the Galaxy', 2014, 'https://image.tmdb.org/t/p/w500/r7vmZjiyZw9rpJMQJdXpjgiCOk9.jpg', 'https://image.tmdb.org/t/p/w1280/uLtVbjvS1O7gXL8lUOwsFOH4man.jpg', 'Light years from Earth, 26 years after being abducted, Peter Quill finds himself the prime target of a manhunt after discovering an orb wanted by Ronan the Accuser.', '["Action","Science Fiction","Adventure"]'::jsonb, 121, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8,"action":7.5,"visual":8,"fun":8.5}'::jsonb, '[]'::jsonb, 'this is the first space movie in a long time that made me forget about physics and actually enjoy the setting, the ensemble cast of unknown heroes works perfectly and they made me care about nobody characters better than Justice League did with the most famous heroes ever, the movie focuses on character and motivation instead of exposition about powers, and the emotional moments genuinely hit hard with Peter Quill''s backstory and Groot''s death.  The comedy works but it poisoned the future MCU because every movie after this tried to copy the tone, Ronan is the same generic villain as Malekith with a cooler design, and i dont care about the needle drop musics because I didn''t grow up in the 80s. Also, this movie made me hate Star Wars even more because it''s a better Star Wars movie than anything Disney has made. It''s a great movie. One of the best in the MCU. Even with the weak villain and the overplayed soundtrack. It''s got heart.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 10:14:46.890769+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [87] Venom
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (335983, 'Venom', 2018, 'https://image.tmdb.org/t/p/w500/2uNW4WbgBXL25BAbXGLnLqX71Sw.jpg', 'https://image.tmdb.org/t/p/w1280/hNsYUryiwxcdeTMkaBcPF3iEg0p.jpg', 'Investigative journalist Eddie Brock attempts a comeback following a scandal, but accidentally becomes the host of Venom, a violent, super powerful alien symbiote. Soon, he must rely on his newfound powers to protect the world from a shadowy organization looking for a symbiote of their own.', '["Science Fiction","Action"]'::jsonb, 112, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":6.5,"visual":7,"fun":6.5}'::jsonb, '[{"amount":-0.5,"label":"erjb"}]'::jsonb, 'Tom Hardy as Eddie Brock works because he''s weird and twitchy and committed, the Venom and Eddie dynamic is entertaining like a buddy cop alien movie, the action is fun especially when he first gets his powers, and the CGI is actually not that bad with Venom looking big and menacing. What I didn''t like? It''s a very basic formulaic superhero origin movie that adds nothing new, the bad guy has the same power as the hero with barely different colors so the final fight is confusing, and somehow this isn''t R-rated even though Venom is supposed to be a horror character who bites heads off. It''s a fun movie. A weird movie. A movie that shouldn''t work but somehow does.', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 11:39:30.804065+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [88] The Amazing Spider-Man
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1930, 'The Amazing Spider-Man', 2012, 'https://image.tmdb.org/t/p/w500/jexoNYnPd6vVrmygwF6QZmWPFdu.jpg', 'https://image.tmdb.org/t/p/w1280/HVcza6tJtWFrLriuh3Ano4Vt46.jpg', 'A teenage Peter Parker grapples with both high school and amazing super-human crises as his alter-ego Spider-Man.', '["Action","Adventure","Science Fiction"]'::jsonb, 136, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7,"action":7.5,"visual":7,"fun":7.5}'::jsonb, '[]'::jsonb, 'Andrew Garfield is the best Spider-Man with the mannerisms and quips and swag, Emma Stone as Gwen Stacy is perfect and actually useful with the best chemistry in any Spider-Man movie, the action is great with swaggy swinging and spider-like movement, and the movie is emotional with Andrew''s acting carrying it. What I didn''t like? They clearly tried to copy The Dark Knight with darker lighting and unnecessary childhood scenes which doesn''t work for Spider-Man, the parents conspiracy subplot is boring and abandoned halfway through, and the Lizard is poorly designed as a big naked monster man with a wrong face and no white lab coat. It''s a good movie. A fresh start for Spider-Man. Andrew Garfield deserved better than what came next. But that''s for the next review. For now, this is a solid reboot.', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 11:20:18.112307+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [89] The Batman
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (414906, 'The Batman', 2022, 'https://image.tmdb.org/t/p/w500/74xTEgt7R36Fpooo50r9T25onhq.jpg', 'https://image.tmdb.org/t/p/w1280/rvtdN5XkWAfGX6xDuPL6yYS2seK.jpg', 'In his second year of fighting crime, Batman uncovers corruption in Gotham City that connects to his own family while facing a serial killer known as the Riddler.', '["Crime","Mystery","Thriller"]'::jsonb, 177, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":9,"action":9,"visual":8.5,"fun":9.5}'::jsonb, '[]'::jsonb, 'the fresh take on Batman as a detective is great with Se7en and Zodiac vibes, Robert Pattinson works as Batman with his raw unhinged ferocity and detective work, the supporting cast is great with Colin Farrell being unrecognizable as Penguin and Paul Dano being a perfect Riddler, and the action is great with brutal hand-to-hand combat.  Gotham is way too dark with a one-lightbulb-per-house policy, Robert Pattinson doesn''t work as Bruce Wayne because he''s just as brooding and emo out of the suit, and they tease Joker again even though I''m sick of him. It''s a great movie. A fresh take on Batman. But it''s also very dark. And very long. And very wet. Everyone is always wet in this movie. It''s always raining. Which adds to the darkness. And the emo vibe. And the Nirvana soundtrack.', ARRAY['dc', 'batman']::text[], true, 'completed', '2026-09-06 13:02:40.747105+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [90] Black Adam
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (436270, 'Black Adam', 2022, 'https://image.tmdb.org/t/p/w500/rCtreCr4xiYEWDQTebybolIh6Xe.jpg', 'https://image.tmdb.org/t/p/w1280/bQXAqRx2Fgc46uCVWgoPz5L5Dtr.jpg', 'Nearly 5,000 years after he was bestowed with the almighty powers of the Egyptian gods—and imprisoned just as quickly—Black Adam is freed from his earthly tomb, ready to unleash his unique form of justice on the modern world.', '["Action","Adventure","Science Fiction"]'::jsonb, 125, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":5,"action":8,"visual":8,"fun":7.5}'::jsonb, '[{"amount":-2,"label":"BIG CGI FRAUD MONSTER WITH SAME POWER"}]'::jsonb, 'the action is fun with lots of explosions and big punches being a more exciting version of Shazam, the cinematography is better with great color grading and cool Snyder-esque slow motion, Doctor Fate is cool as fuck and basically Doctor Strange but better, and Hawkman is great with actual personality. What I didn''t like? The Rock is just playing The Rock with no personality and no accent and a line about changing the hierarchy that aged terribly, Black Adam is invincible so there''s no tension, the other Justice Society members and the family subplot are boring, the villain is the worst combination of same power as hero and big CGI monster and fraud villain, and the third act fumbles with pointless skeleton fights. It''s a fun movie. But it''s a dumb movie. And it''s the last gasp of the DCEU before it died. So at least it went out with a punch.', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:13:29.418992+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [91] Eternals
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (524434, 'Eternals', 2021, 'https://image.tmdb.org/t/p/w500/lFByFSLV5WDJEv3KabbdAF959F2.jpg', 'https://image.tmdb.org/t/p/w1280/c6H7Z4u73ir3cIoCteuhJh7UCAR.jpg', 'The Eternals are a team of ancient aliens who have been living on Earth in secret for thousands of years. When an unexpected tragedy forces them out of the shadows, they are forced to reunite against mankind’s most ancient enemy, the Deviants.', '["Science Fiction","Action","Adventure"]'::jsonb, 156, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":3,"action":6,"visual":9,"fun":3}'::jsonb, '[{"amount":-1,"label":"overcomplicated lore"}]'::jsonb, 'The cinematography is good with real sets and London somehow not being grey, and the heroes are cool with Makkari the speedster being genuinely impressive and Ikaris being a decent Superman stand-in. but The diversity is clearly forced and they were gunning for Oscar bait but forgot to write a good story, the movie is so boring with too much time spent recruiting characters and talking and dancing, the villain is meh, FRAUD VILLAINS  with the Deviants being generic CGI monsters and Ikaris being a bland twist villain, and the biggest crime is that the movie retcons everything and creates unnecessary lore that has zero effect on future movies. It''s a beautiful movie. But it''s also a boring one. And that''s worse. A bad movie can be fun. A boring movie is just a waste of time. This is a waste of time. With pretty visuals.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:05:08.842222+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [92] Deadpool
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (293660, 'Deadpool', 2016, 'https://image.tmdb.org/t/p/w500/3E53WEZJqP6aM84D8CckXx4pIHw.jpg', 'https://image.tmdb.org/t/p/w1280/rFj9IKlL75B2pXhZA60jkNWvxeW.jpg', 'The origin story of former Special Forces operative turned mercenary Wade Wilson, who, after being subjected to a rogue experiment that leaves him with accelerated healing powers, adopts the alter ego Deadpool. Armed with his new abilities and a dark, twisted sense of humor, Deadpool hunts down the man who nearly destroyed his life.', '["Action","Adventure","Comedy"]'::jsonb, 108, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":7.5,"action":8.5,"visual":7,"fun":9}'::jsonb, '[]'::jsonb, 'they finally got Deadpool right with Ryan Reynolds being straight out of the comic, the meta humor and fourth wall breaks are hilarious, the brutal action works because the gore comes from Deadpool himself getting mutilated, the small stakes and romance tone is refreshing, and the supporting cast works with TJ Miller being funny and Colossus being comic accurate. What I didn''t like? The movie sometimes looks grey but it works for the tone, and the villain is just a forgettable guy with swords who''s offended by his real name. It''s a great movie. A breath of fresh air. It proved that R-rated superhero movies could work.', ARRAY['marvel', 'x-men']::text[], true, 'completed', '2026-09-06 11:35:28.273846+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [93] Iron Man 2
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (10138, 'Iron Man 2', 2010, 'https://image.tmdb.org/t/p/w500/6WBeq4fCfn7AN0o21W9qNcRF2l9.jpg', 'https://image.tmdb.org/t/p/w1280/7lmBufEG7P7Y1HClYK3gCxYrkgS.jpg', 'With the world now aware of his dual life as the armored superhero Iron Man, billionaire inventor Tony Stark faces pressure from the government, the press and the public to share his technology with the military. Unwilling to let go of his invention, Stark, with Pepper Potts and James ''Rhodey'' Rhodes at his side, must forge new alliances – and confront powerful enemies.', '["Adventure","Action","Science Fiction"]'::jsonb, 124, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":4.5,"action":7,"visual":7.5,"fun":7}'::jsonb, '[{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'the CGI and armor still look great, the briefcase suit-up is iconic, Justin Hammer is a genuinely funny and underrated villain, and the Black Widow section is cool to watch.  The villain is another "BAD GUY WITH SAME POWER AS HEROES BUT DIFFRENT COLOR" but this time russian, and weaker, and likes bird, the movie has way too many plotlines crammed in instead of focusing on the Iron Man and War Machine rivalry, and there''s way less action than the first film — Tony''s mostly drunk and dying the whole time, and even the final fight is underwhelming. It''s not terrible just dissapointing.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 09:05:45.00917+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [94] Black Panther: Wakanda Forever
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (505642, 'Black Panther: Wakanda Forever', 2022, 'https://image.tmdb.org/t/p/w500/sv1xJUazXeYqALzczSZ3O6nkH75.jpg', 'https://image.tmdb.org/t/p/w1280/83H0C66AcvkwpG2738VCTHMY9uv.jpg', 'Queen Ramonda, Shuri, M’Baku, Okoye and the Dora Milaje fight to protect their nation from intervening world powers in the wake of King T’Challa’s death.  As the Wakandans strive to embrace their next chapter, the heroes must band together with the help of War Dog Nakia and Everett Ross and forge a new path for the kingdom of Wakanda.', '["Action","Adventure","Science Fiction"]'::jsonb, 162, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":5,"visual":9,"fun":4.5}'::jsonb, '[{"amount":-2,"label":"Hijacked story"},{"amount":1,"label":"cyring"}]'::jsonb, '', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 05:16:08.875357+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [95] The Incredible Hulk
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (1724, 'The Incredible Hulk', 2008, 'https://image.tmdb.org/t/p/w500/gKzYx79y0AQTL4UAk1cBQJ3nvrm.jpg', 'https://image.tmdb.org/t/p/w1280/jPu8yiadqgzwFPGKJmGo637ASVP.jpg', 'Scientist Bruce Banner scours the planet for an antidote to the unbridled force of rage within him: the Hulk. But when the military masterminds who dream of exploiting his powers force him back to civilization, he finds himself coming face to face with a new, deadly foe.', '["Science Fiction","Action","Adventure"]'::jsonb, 114, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":2.5,"action":9.5,"visual":5,"fun":10}'::jsonb, '[{"amount":5,"label":"HULK"},{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'it''s the Hulk doing actual Hulk things in a way no other Marvel movie has captured, the darker, more serious tone is something I genuinely miss, and the music score is low-key great.  Edward Norton is a fantastic actor but he''s just wrong for this role and looks nothing like his own Hulk, the movie has zero message beyond "two monsters fight," the villain is "BAD GUY WITH SAME POWER AS HERO" but this time its same fuckin color, and the CGI looks like a PS2 game — . Still my favorite MCU movie though. Flaws and all.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-05 08:56:56.297344+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [96] Birds of Prey (and the Fantabulous Emancipation of One Harley Quinn)
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (495764, 'Birds of Prey (and the Fantabulous Emancipation of One Harley Quinn)', 2020, 'https://image.tmdb.org/t/p/w500/h4VB6m0RwcicVEZvzftYZyKXs6K.jpg', 'https://image.tmdb.org/t/p/w1280/uozb2VeD87YmhoUP1RrGWfzuCrr.jpg', 'Harley Quinn joins forces with a singer, an assassin and a police detective to help a young girl who had a hit placed on her after she stole a rare diamond from a crime lord.', '["Action","Crime"]'::jsonb, 109, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":6,"action":6,"visual":7.5,"fun":5}'::jsonb, '[{"amount":-0.5,"label":"Hijacked movie"}]'::jsonb, 'Margot Robbie is back as Harley Quinn and she''s still fun, the movie is smaller and more practical and more colorful which is refreshing, Mary Elizabeth Winstead is here and she''s gorgeous and my queen, Ewan McGregor as Black Mask is actually having fun, and there''s no more Jared Leto Joker. What I didn''t like? The title is way too long and the movie isn''t really about the Birds of Prey, it''s a straight rip-off of Deadpool and Pirates of the Caribbean with Harley mostly using luck instead of skill, the MacGuffin girl is boring and nothing like her comic counterpart, and the Birds of Prey characters are underdeveloped and don''t feel like a team. It''s a fun movie. But it''s also a mess', ARRAY['dc', 'dceu']::text[], true, 'completed', '2026-09-06 14:05:01.448408+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [97] Morbius
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (526896, 'Morbius', 2022, 'https://image.tmdb.org/t/p/w500/Av8Z2jZhEm1FLkFzMThzz9hndJF.jpg', 'https://image.tmdb.org/t/p/w1280/jzWT0zd8U77fqWg5WgUfYaMzSFz.jpg', 'Dangerously ill with a rare blood disorder, and determined to save others suffering his same fate, Dr. Michael Morbius attempts a desperate gamble. What at first appears to be a radical success soon reveals itself to be a remedy potentially worse than the disease.', '["Action","Science Fiction","Fantasy"]'::jsonb, 105, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":1.5,"action":2,"visual":2,"fun":1}'::jsonb, '[{"amount":1,"label":"ITS MORBIN TIME"},{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'what I liked is pretty simple: the memes are funny but they''re not even from the movie. What I didn''t like? Everything. Nobody asked for this movie, it''s somehow more formulaic than Venom and makes it boring, Jared Leto is not good with no personality or character arc and everyone else reads the script with flat faces, there''s minimal action and when it happens it''s boring CGI noise, and the villain is the same power with no visual difference. This is one of the worst movies ever made. It''s right there with Quantumania and Fant4stic. The unholy trinity. The trifecta of trash. The three horsemen of the apocalypse. And the only good thing about it is the memes. And the memes are making fun of it', ARRAY['marvel', 'spiderman']::text[], true, 'completed', '2026-09-06 11:48:36.326082+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  -- [98] Black Panther
  INSERT INTO public.movies (tmdb_id, title, year, poster_url, backdrop_url, overview, tmdb_genres, runtime, created_by)
  VALUES (284054, 'Black Panther', 2018, 'https://image.tmdb.org/t/p/w500/uxzzxijgPIY7slzFvMotPv8wjKA.jpg', 'https://image.tmdb.org/t/p/w1280/b6ZJZHUdMEFECvGiDpJjlfUWela.jpg', 'King T''Challa returns home to the reclusive, technologically advanced African nation of Wakanda to serve as his country''s new leader. However, T''Challa soon finds that he is challenged for the throne by factions within his own country as well as without. Using powers reserved to Wakandan kings, T''Challa assumes the Black Panther mantle to join with ex-girlfriend Nakia, the queen-mother, his princess-kid sister, members of the Dora Milaje (the Wakandan ''special forces'') and an American secret agent, to prevent Wakanda from being dragged into a world war.', '["Action","Adventure","Science Fiction"]'::jsonb, 135, v_user_id)
  ON CONFLICT (tmdb_id) DO UPDATE SET
    title = EXCLUDED.title,
    year = COALESCE(EXCLUDED.year, public.movies.year),
    poster_url = CASE WHEN EXCLUDED.poster_url <> '' THEN EXCLUDED.poster_url ELSE public.movies.poster_url END,
    backdrop_url = CASE WHEN EXCLUDED.backdrop_url <> '' THEN EXCLUDED.backdrop_url ELSE public.movies.backdrop_url END,
    overview = CASE WHEN EXCLUDED.overview <> '' THEN EXCLUDED.overview ELSE public.movies.overview END,
    tmdb_genres = EXCLUDED.tmdb_genres,
    runtime = COALESCE(EXCLUDED.runtime, public.movies.runtime),
    updated_at = now()
  RETURNING id INTO v_movie_id;
  INSERT INTO public.reviews (user_id, movie_id, category_slug, metric_scores, biases, review_text, tags, is_public, status, created_at, updated_at)
  VALUES (v_user_id, v_movie_id, 'blockbuster', '{"story":8.5,"action":7,"visual":8,"fun":6}'::jsonb, '[{"amount":-1,"label":"Horrible CGI nanotech"},{"amount":-0.5,"label":"ERJB"}]'::jsonb, 'the Afro-futuristic style of Wakanda is visually cool, the costume design with African themes is mostly great, Killmonger is an excellent villain with clear motivation and Michael B. Jordan delivers one of the best performances in the MCU, the music by Ludwig Göransson and Kendrick Lamar is fantastic,. But They fumbled Killmonger at the end by turning him into the "bad guy with same power as hero but different color" trope with an ugly gold suit, the final battle is the only time the movie looks ugly with PS2-level CGI, the Black Panther costume is a downgrade from Civil War and started the nanotech trend that ruined MCU costume design, and the movie accidentally started the trend of every video game black character having the Killmonger hairstyle. Still, it''s a good movie. A cultural moment. A step forward for representation. But it''s not perfect. And the final act proves that even great movies can fumble the ending.', ARRAY['mcu', 'marvel']::text[], true, 'completed', '2026-09-06 03:47:33.845305+00'::timestamptz, '2026-09-09 09:55:51.02891+00'::timestamptz)
  ON CONFLICT (user_id, movie_id, category_slug) DO UPDATE SET
    metric_scores = EXCLUDED.metric_scores,
    biases = EXCLUDED.biases,
    review_text = EXCLUDED.review_text,
    tags = EXCLUDED.tags,
    is_public = EXCLUDED.is_public,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  RAISE NOTICE 'Successfully imported % blockbuster reviews for user %', 98, v_user_id;
END $$;