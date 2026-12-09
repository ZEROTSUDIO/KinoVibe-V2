// KinoVibe V2 — TMDB Client Service (calls secure /api/tmdb/* serverless proxy)
import { APP_CONFIG } from '../config.js';

export function buildTmdbImageUrl(path, size = 'w500') {
  if (!path) return '';
  if (path.startsWith('http://') || path.startsWith('https://')) return path;
  return `${APP_CONFIG.tmdbImageBase}/${size}${path}`;
}

export const TmdbService = {
  async searchMovies(query, page = 1) {
    const q = (query || '').trim();
    if (q.length < 2) return [];

    const res = await fetch(`/api/tmdb/search?query=${encodeURIComponent(q)}&page=${page}`);
    if (!res.ok) {
      const errBody = await res.json().catch(() => ({}));
      throw new Error(errBody.error || `TMDB search failed (${res.status})`);
    }

    const data = await res.json();
    return (data.results || []).map((item) => ({
      tmdb_id: item.id,
      title: item.title || item.original_title || '',
      year: item.release_date ? Number(item.release_date.slice(0, 4)) : null,
      poster_url: buildTmdbImageUrl(item.poster_path, 'w342'),
      backdrop_url: buildTmdbImageUrl(item.backdrop_path, 'w780'),
      overview: item.overview || ''
    }));
  },

  async getMovieDetails(tmdbId) {
    if (!tmdbId) throw new Error('TMDB ID is required.');

    const res = await fetch(`/api/tmdb/details?id=${encodeURIComponent(tmdbId)}`);
    if (!res.ok) {
      const errBody = await res.json().catch(() => ({}));
      throw new Error(errBody.error || `Failed to load TMDB details (${res.status})`);
    }

    const item = await res.json();
    return {
      tmdb_id: item.id,
      title: item.title || item.original_title || '',
      year: item.release_date ? Number(item.release_date.slice(0, 4)) : null,
      poster_url: buildTmdbImageUrl(item.poster_path, 'w500'),
      backdrop_url: buildTmdbImageUrl(item.backdrop_path, 'w1280'),
      overview: item.overview || '',
      tmdb_genres: Array.isArray(item.genres) ? item.genres.map((g) => g.name) : [],
      runtime: item.runtime || null
    };
  }
};
