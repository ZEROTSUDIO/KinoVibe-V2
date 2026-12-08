// KinoVibe V2 — Category Service (Loads from Supabase with instant preset fallback)
import { getSupabase } from './api.service.js';
import { PRESET_CATEGORIES, CATEGORY_MAP } from '../categories.js';

let cachedCategories = null;

function normalizeCategoryRow(row) {
  const preset = CATEGORY_MAP[row.slug];
  return {
    slug: row.slug,
    code: row.code || preset?.code || '00',
    name: row.name,
    shortName: row.short_name || row.shortName || row.name,
    subtitle: row.subtitle || '',
    accent: row.accent || preset?.accent || '#7C3AED',
    accentInk: row.accent_ink || row.accentInk || preset?.accentInk || '#FFFFFF',
    badgeClass: preset?.badgeClass || 'badge-drama',
    defaultX: row.default_x || row.defaultX || 'story',
    defaultY: row.default_y || row.defaultY || 'visual',
    metrics: Array.isArray(row.metrics) ? row.metrics : (preset?.metrics || []),
    isSystem: row.is_system ?? true,
    sortOrder: row.sort_order ?? 100
  };
}

export const CategoryService = {
  async getAll({ forceRefresh = false } = {}) {
    if (cachedCategories && !forceRefresh) return cachedCategories;

    try {
      const supabase = getSupabase();
      const { data, error } = await supabase
        .from('categories')
        .select('*')
        .order('sort_order', { ascending: true });

      if (error || !data || data.length === 0) {
        return PRESET_CATEGORIES;
      }

      cachedCategories = data.map(normalizeCategoryRow);
      return cachedCategories;
    } catch {
      return PRESET_CATEGORIES;
    }
  },

  async getBySlug(slug) {
    const all = await this.getAll();
    return all.find((c) => c.slug === slug) || all[0];
  },

  clearCache() {
    cachedCategories = null;
  }
};
