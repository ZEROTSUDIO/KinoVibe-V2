// KinoVibe V2 — Supabase Client Singleton
import { createClient } from '@supabase/supabase-js';
import { APP_CONFIG, isSupabaseConfigured } from '../config.js';

let supabaseInstance = null;

export function getSupabase() {
  if (supabaseInstance) return supabaseInstance;

  if (!isSupabaseConfigured()) {
    throw new Error(
      'Supabase is not configured. Please set VITE_SUPABASE_URL and VITE_SUPABASE_PUBLISHABLE_KEY in .env'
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
