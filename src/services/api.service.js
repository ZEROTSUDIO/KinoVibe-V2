// KinoVibe V2 — Supabase Client Singleton
import { createClient } from '@supabase/supabase-js';
import { APP_CONFIG, isSupabaseConfigured } from '../config.js';

let supabaseInstance = null;

export function getSupabase() {
  if (supabaseInstance) return supabaseInstance;

  if (!isSupabaseConfigured()) {
    throw new Error(
      'Supabase belum dikonfigurasi. Pastikan VITE_SUPABASE_URL dan VITE_SUPABASE_PUBLISHABLE_KEY sudah diisi di .env'
    );
  }

  supabaseInstance = createClient(APP_CONFIG.supabaseUrl, APP_CONFIG.supabaseKey, {
    auth: {
      persistSession: true,
      autoRefreshToken: true,
      detectSessionInUrl: true
    }
  });

  return supabaseInstance;
}
