// KinoVibe V2 — Multi-Lens Movie & Review Repository Service
import { getSupabase } from './api.service.js';
import { AuthService } from './auth.service.js';
import { calcOverallScore } from '../utils/scoring.js';

export const MovieService = {
  /**
   * Finds existing canonical movie by tmdb_id (if provided) or inserts a new movie record.
   */
  async upsertCanonicalMovie(moviePayload) {
    const supabase = getSupabase();
    const user = await AuthService.getCurrentUser();
    if (!user) throw new Error('Kamu harus login terlebih dahulu.');

    const cleanTitle = (moviePayload.title || '').trim();
    if (!cleanTitle) throw new Error('Judul film wajib diisi.');

    // 1. Check existing movie by tmdb_id first to avoid duplicates
    if (moviePayload.tmdb_id) {
      const { data: existing, error: findErr } = await supabase
        .from('movies')
        .select('*')
        .eq('tmdb_id', Number(moviePayload.tmdb_id))
        .maybeSingle();

      if (findErr) throw findErr;
      if (existing) return existing;
    }

    // 2. Insert new canonical movie
    const record = {
      tmdb_id: moviePayload.tmdb_id ? Number(moviePayload.tmdb_id) : null,
      title: cleanTitle,
      year: moviePayload.year ? Number(moviePayload.year) : null,
      poster_url: moviePayload.poster_url || '',
      backdrop_url: moviePayload.backdrop_url || '',
      overview: moviePayload.overview || '',
      tmdb_genres: Array.isArray(moviePayload.tmdb_genres) ? moviePayload.tmdb_genres : [],
      runtime: moviePayload.runtime ? Number(moviePayload.runtime) : null,
      created_by: user.id
    };

    const { data, error } = await supabase
      .from('movies')
      .insert(record)
      .select('*')
      .single();

    if (error) {
      // Handle race condition on unique tmdb_id
      if (error.code === '23505' && record.tmdb_id) {
        const { data: retry } = await supabase
          .from('movies')
          .select('*')
          .eq('tmdb_id', record.tmdb_id)
          .single();
        if (retry) return retry;
      }
      throw error;
    }

    return data;
  },

  /**
   * Creates a category-scoped review for a movie.
   * Server trigger automatically computes base_score & final_score.
   */
  async createReview({ movieId, categorySlug, metricScores, biases = [], reviewText = '', tags = [], isPublic = true, status = 'completed' }) {
    const supabase = getSupabase();
    const user = await AuthService.getCurrentUser();
    if (!user) throw new Error('Kamu harus login terlebih dahulu.');

    const { data, error } = await supabase
      .from('reviews')
      .insert({
        user_id: user.id,
        movie_id: movieId,
        category_slug: categorySlug,
        metric_scores: metricScores || {},
        biases: Array.isArray(biases) ? biases : [],
        review_text: reviewText || '',
        tags: Array.isArray(tags) ? tags : [],
        is_public: Boolean(isPublic),
        status: status || 'completed'
      })
      .select('*, movie:movies(*)')
      .single();

    if (error) {
      if (error.code === '23505') {
        throw new Error('Kamu sudah punya review untuk film ini di kategori tersebut. Edit review yang ada atau pilih kategori lain.');
      }
      throw error;
    }

    return data;
  },

  /**
   * Updates an existing category review.
   */
  async updateReview(reviewId, { categorySlug, metricScores, biases, reviewText, tags, isPublic, status }) {
    const supabase = getSupabase();
    const updates = {};

    if (categorySlug !== undefined) updates.category_slug = categorySlug;
    if (metricScores !== undefined) updates.metric_scores = metricScores;
    if (biases !== undefined) updates.biases = biases;
    if (reviewText !== undefined) updates.review_text = reviewText;
    if (tags !== undefined) updates.tags = tags;
    if (isPublic !== undefined) updates.is_public = Boolean(isPublic);
    if (status !== undefined) updates.status = status;

    const { data, error } = await supabase
      .from('reviews')
      .update(updates)
      .eq('id', reviewId)
      .select('*, movie:movies(*)')
      .single();

    if (error) {
      if (error.code === '23505') {
        throw new Error('Sudah ada review lain untuk film ini di kategori yang dipilih.');
      }
      throw error;
    }

    return data;
  },

  /**
   * Deletes a single category review.
   */
  async deleteReview(reviewId) {
    const supabase = getSupabase();
    const { error } = await supabase
      .from('reviews')
      .delete()
      .eq('id', reviewId);
    if (error) throw error;
  },

  /**
   * Fetches all reviews by a user (optionally filtered by categorySlug).
   */
  async getUserReviews(userId, { categorySlug = null } = {}) {
    const supabase = getSupabase();
    let query = supabase
      .from('reviews')
      .select('*, movie:movies(*)')
      .eq('user_id', userId)
      .order('updated_at', { ascending: false });

    if (categorySlug) {
      query = query.eq('category_slug', categorySlug);
    }

    const { data, error } = await query;
    if (error) throw error;
    return data || [];
  },

  /**
   * Fetches Overall View: 1 row per movie with aggregated overall_score + attached lens summaries.
   */
  async getUserOverallMovies(userId) {
    const supabase = getSupabase();
    const [overallsRes, reviewsRes] = await Promise.all([
      supabase
        .from('user_movie_overalls')
        .select('*')
        .eq('user_id', userId)
        .order('overall_score', { ascending: false }),
      supabase
        .from('reviews')
        .select('id, movie_id, category_slug, final_score, base_score, metric_scores, updated_at')
        .eq('user_id', userId)
        .eq('status', 'completed')
    ]);

    if (overallsRes.error) throw overallsRes.error;
    if (reviewsRes.error) throw reviewsRes.error;

    const reviewsByMovie = new Map();
    for (const r of (reviewsRes.data || [])) {
      if (!reviewsByMovie.has(r.movie_id)) reviewsByMovie.set(r.movie_id, []);
      reviewsByMovie.get(r.movie_id).push(r);
    }

    return (overallsRes.data || []).map((row) => ({
      ...row,
      lenses: reviewsByMovie.get(row.movie_id) || []
    }));
  },

  /**
   * Fetches a complete Movie Dossier: canonical movie + all category reviews by user + overall score.
   */
  async getMovieDossier(movieId, userId = null) {
    const supabase = getSupabase();
    const { data: movie, error: movieErr } = await supabase
      .from('movies')
      .select('*')
      .eq('id', movieId)
      .single();

    if (movieErr) throw movieErr;

    let revQuery = supabase
      .from('reviews')
      .select('*')
      .eq('movie_id', movieId)
      .order('created_at', { ascending: true });

    if (userId) {
      revQuery = revQuery.eq('user_id', userId);
    }

    const { data: reviews, error: revErr } = await revQuery;
    if (revErr) throw revErr;

    const completed = (reviews || []).filter((r) => r.status === 'completed');
    const overallScore = calcOverallScore(completed);

    return {
      movie,
      reviews: reviews || [],
      overallScore
    };
  },

  /**
   * Fetches a single review by ID (for edit mode).
   */
  async getReviewById(reviewId) {
    const supabase = getSupabase();
    const { data, error } = await supabase
      .from('reviews')
      .select('*, movie:movies(*)')
      .eq('id', reviewId)
      .single();

    if (error) throw error;
    return data;
  },

  /**
   * Fetches a single canonical movie by ID (for adding a second category lens to an existing movie).
   */
  async getMovieById(movieId) {
    const supabase = getSupabase();
    const { data, error } = await supabase
      .from('movies')
      .select('*')
      .eq('id', movieId)
      .single();

    if (error) throw error;
    return data;
  }
};
