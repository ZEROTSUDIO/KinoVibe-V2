// KinoVibe V2 — Community Public Reviews Feed Service
import { getSupabase } from './api.service.js';

export const CommunityService = {
  /**
   * Fetches completed public reviews across all users, joined with movies and enriched with author profiles.
   */
  async getPublicFeed({ limit = 250 } = {}) {
    const supabase = getSupabase();

    const { data: reviews, error } = await supabase
      .from('reviews')
      .select('*, movie:movies(*)')
      .eq('is_public', true)
      .eq('status', 'completed')
      .order('updated_at', { ascending: false })
      .limit(limit);

    if (error) throw error;
    const list = (reviews || []).filter((r) => r.movie);

    // Batch-fetch public author profiles in one query (safe regardless of FK topology)
    const userIds = [...new Set(list.map((r) => r.user_id).filter(Boolean))];
    const profileMap = new Map();

    if (userIds.length > 0) {
      const { data: profiles } = await supabase
        .from('profiles')
        .select('id, username, display_name, avatar_url, favorite_category')
        .in('id', userIds);

      for (const p of (profiles || [])) {
        profileMap.set(p.id, p);
      }
    }

    return list.map((r) => ({
      ...r,
      author: profileMap.get(r.user_id) || {
        id: r.user_id,
        username: null,
        display_name: 'Cinephile',
        avatar_url: ''
      }
    }));
  },

  /**
   * Fetches a single public profile by user ID (used for reviewer attribution in view.html).
   */
  async getProfileById(userId) {
    if (!userId) return null;
    const supabase = getSupabase();
    const { data } = await supabase
      .from('profiles')
      .select('id, username, display_name, avatar_url, bio, favorite_category')
      .eq('id', userId)
      .maybeSingle();
    return data || null;
  }
};
