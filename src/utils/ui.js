// KinoVibe V2 — Shared UI Utilities (Navbar, Neobrutalist Toast, Escape)
import { AuthService } from '../services/auth.service.js';
import { isSupabaseConfigured } from '../config.js';

export function escapeHtml(str) {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

const TOAST_STYLES = {
  success: { bg: '#1B8F9E', ink: '#FFFFFF', tag: 'OK' },
  error:   { bg: '#D91E2B', ink: '#FFFFFF', tag: 'ERR' },
  warning: { bg: '#D4A318', ink: '#0A090D', tag: 'WARN' },
  info:    { bg: '#0A0812', ink: '#FFFFFF', tag: 'INFO' }
};

export function showToast(message, type = 'info', duration = 3600) {
  let root = document.getElementById('kv-toast-root');
  if (!root) {
    root = document.createElement('div');
    root.id = 'kv-toast-root';
    root.className = 'fixed bottom-5 right-5 z-50 flex flex-col gap-2.5 max-w-sm w-[calc(100vw-2.5rem)] pointer-events-none';
    document.body.appendChild(root);
  }

  const style = TOAST_STYLES[type] || TOAST_STYLES.info;
  const el = document.createElement('div');
  el.className = 'pointer-events-auto border-2 border-ink shadow-[4px_4px_0_#0A090D] px-4 py-3 flex items-start gap-3 font-mono text-xs transition-all duration-200 translate-y-2 opacity-0';
  el.style.background = style.bg;
  el.style.color = style.ink;

  el.innerHTML = `
    <span class="px-1.5 py-0.5 border border-current text-[10px] font-bold shrink-0">${style.tag}</span>
    <span class="flex-1 leading-snug font-bold">${escapeHtml(message)}</span>
    <button type="button" class="opacity-80 hover:opacity-100 font-bold leading-none ml-1" aria-label="Close">✕</button>
  `;

  const close = () => {
    el.classList.add('opacity-0', 'translate-y-2');
    setTimeout(() => el.remove(), 200);
  };

  el.querySelector('button').addEventListener('click', close);
  root.appendChild(el);

  requestAnimationFrame(() => {
    el.classList.remove('translate-y-2', 'opacity-0');
  });

  if (duration > 0) {
    setTimeout(close, duration);
  }
}

/**
 * Renders the global KinoVibe V2 top navigation bar into #kv-navbar (if present).
 * Automatically reflects Supabase auth state.
 */
export async function renderNavbar({ active = '' } = {}) {
  const host = document.getElementById('kv-navbar');
  if (!host) return;

  let user = null;
  let profile = null;

  if (isSupabaseConfigured()) {
    try {
      user = await AuthService.getCurrentUser();
      if (user) {
        profile = await AuthService.getCurrentProfile().catch(() => null);
      }
    } catch {
      user = null;
    }
  }

  const navLink = (href, label, key) => {
    const isActive = active === key;
    return `<a href="${href}" class="px-3 py-1.5 border-[1.5px] transition-colors ${
      isActive
        ? 'bg-obsidian text-white border-ink shadow-[2px_2px_0_#E8631F]'
        : 'border-transparent hover:border-ink hover:bg-dim text-ink'
    }">${label}</a>`;
  };

  const displayName = profile?.display_name || user?.user_metadata?.display_name || user?.email?.split('@')[0] || '';

  const authControls = user
    ? `
      <a href="/add.html" class="btn-brutal py-1.5 px-3 text-[11px]" style="--lens-accent:#E8631F; --lens-ink:#FFFFFF; background:var(--lens-accent); color:var(--lens-ink);">
        + Review
      </a>
      <span class="hidden sm:inline-flex items-center gap-1.5 font-mono text-[11px] font-bold px-2.5 py-1 border-[1.5px] border-ink bg-dim">
        <span class="w-2 h-2 rounded-full bg-teal border border-ink"></span>
        ${escapeHtml(displayName)}
      </span>
      <button type="button" id="kv-logout-btn" class="btn-brutal py-1.5 px-3 text-[11px]">
        Logout
      </button>
    `
    : `
      <a href="/login.html" class="btn-brutal btn-brutal-dark py-1.5 px-4 text-[11px]">
        Login / Daftar
      </a>
    `;

  host.innerHTML = `
    <header class="sticky top-0 z-40 bg-paper border-b-2 border-ink">
      <div class="max-w-6xl mx-auto px-4 sm:px-6 h-16 flex items-center justify-between gap-4">
        <a href="/" class="flex items-center gap-3 group">
          <div class="w-9 h-9 bg-obsidian border-2 border-ink shadow-[3px_3px_0_#E8631F] flex items-center justify-center font-display text-white text-xl tracking-wider group-hover:-translate-y-0.5 transition-transform">
            KV
          </div>
          <div>
            <div class="font-display text-2xl leading-none tracking-wide uppercase">KINOVIBE</div>
            <div class="font-mono text-[10px] tracking-[0.14em] uppercase text-ink-soft">MULTI-LENS DOSSIER</div>
          </div>
        </a>

        <nav class="hidden md:flex items-center gap-1.5 font-mono text-xs font-bold uppercase">
          ${navLink('/', 'Home', 'home')}
          ${navLink('/library.html', 'Library', 'library')}
          ${navLink('/add.html', 'Add Review', 'add')}
        </nav>

        <div class="flex items-center gap-2">
          ${authControls}
        </div>
      </div>
    </header>
  `;

  const logoutBtn = host.querySelector('#kv-logout-btn');
  if (logoutBtn) {
    logoutBtn.addEventListener('click', async () => {
      try {
        await AuthService.signOut();
        showToast('Berhasil logout.', 'info');
        setTimeout(() => {
          window.location.href = '/login.html';
        }, 450);
      } catch (err) {
        showToast(err.message || 'Gagal logout', 'error');
      }
    });
  }
}
