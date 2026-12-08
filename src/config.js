// KinoVibe V2 — Application & Environment Configuration

export const APP_CONFIG = {
  name: 'KinoVibe',
  version: '2.0.0-alpha.1',
  tmdbImageBase: 'https://image.tmdb.org/t/p',
  supabaseUrl: (import.meta.env.VITE_SUPABASE_URL || '').trim(),
  // Supports Supabase's new Publishable key (sb_publishable_...) with legacy anon fallback
  supabaseKey: (
    import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY ||
    import.meta.env.VITE_SUPABASE_ANON_KEY ||
    ''
  ).trim()
};

export function isSupabaseConfigured() {
  const { supabaseUrl, supabaseKey } = APP_CONFIG;
  if (!supabaseUrl || !supabaseKey) return false;
  if (supabaseUrl.includes('your-project.supabase.co')) return false;
  if (supabaseKey.includes('your_key_here') || supabaseKey.includes('your-supabase-anon-key')) return false;
  return true;
}
