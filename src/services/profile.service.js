// KinoVibe V2 — Cinephile Profile Repository Service
import { getSupabase } from './api.service.js';

export const ProfileService = {
  async getByUsername(rawUsername) {
    const clean = String(rawUsername || '').trim().replace(/^@/, '').toLowerCase();
    if (!clean) return null;

    const supabase = getSupabase();
    const { data, error } = await supabase
      .from('profiles')
      .select('id, username, display_name, avatar_url, bio, socials, favorite_category, created_at')
      .ilike('username', clean)
      .maybeSingle();

    if (error) throw error;
    return data;
  },

  async getById(userId) {
    if (!userId) return null;

    const supabase = getSupabase();
    const { data, error } = await supabase
      .from('profiles')
      .select('id, username, display_name, avatar_url, bio, socials, favorite_category, created_at')
      .eq('id', userId)
      .maybeSingle();

    if (error) throw error;
    return data;
  },

  async updateOwnProfile(userId, { display_name, username, avatar_url, bio, favorite_category, socials }) {
    const supabase = getSupabase();

    let cleanUsername = null;
    if (username && username.trim()) {
      cleanUsername = username.trim().replace(/^@/, '').toLowerCase();
      if (!/^[a-z0-9_]{3,24}$/.test(cleanUsername)) {
        throw new Error('Username must be 3–24 characters using only letters, numbers, or underscores.');
      }
    }

    const payload = {
      display_name: (display_name || '').trim() || 'Cinephile',
      username: cleanUsername,
      avatar_url: (avatar_url || '').trim(),
      bio: (bio || '').trim(),
      favorite_category: favorite_category || 'blockbuster',
      socials: socials || {},
      updated_at: new Date().toISOString()
    };

    const { data, error } = await supabase
      .from('profiles')
      .update(payload)
      .eq('id', userId)
      .select('id, username, display_name, avatar_url, bio, socials, favorite_category, created_at')
      .single();

    if (error) {
      if (error.code === '23505') {
        throw new Error('That @username is already taken. Please choose another one.');
      }
      throw error;
    }

    return data;
  },

  /**
   * Loads completed reviews for a profile.
   * RLS automatically restricts non-owners to `is_public = true`, while owners see all their completed reviews.
   */
  async getProfileReviews(userId, { publicOnly = true } = {}) {
    const supabase = getSupabase();
    let query = supabase
      .from('reviews')
      .select('*, movie:movies(*)')
      .eq('user_id', userId)
      .eq('status', 'completed')
      .order('final_score', { ascending: false });

    if (publicOnly) {
      query = query.eq('is_public', true);
    }

    const { data, error } = await query;
    if (error) throw error;
    return (data || []).filter((r) => r.movie);
  }
};
