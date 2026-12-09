import '../styles/main.css';
import { AuthService } from '../services/auth.service.js';
import { CategoryService } from '../services/category.service.js';
import { MovieService } from '../services/movie.service.js';
import { CommunityService } from '../services/community.service.js';
import { getTierForScore, formatScore } from '../utils/scoring.js';
import { renderNavbar, showToast, escapeHtml } from '../utils/ui.js';

let currentUser = null;
let targetAuthor = null;
let isViewingOwnDossier = true;
let categories = [];
let dossier = null;
let activeCategorySlug = null;

// DOM
const loadingEl = document.getElementById('dossierLoading');
const errorEl = document.getElementById('dossierError');
const errorMsg = document.getElementById('dossierErrorMsg');
const contentEl = document.getElementById('dossierContent');

const backdropEl = document.getElementById('dossierBackdrop');
const tmdbTagEl = document.getElementById('dossierTmdbTag');
const posterEl = document.getElementById('dossierPoster');
const posterFallbackEl = document.getElementById('dossierPosterFallback');
const metaLineEl = document.getElementById('dossierMetaLine');
const titleEl = document.getElementById('dossierTitle');
const genresEl = document.getElementById('dossierGenres');
const overviewEl = document.getElementById('dossierOverview');
const overallScoreEl = document.getElementById('dossierOverallScore');
const overallTierEl = document.getElementById('dossierOverallTier');
const lensCountEl = document.getElementById('dossierLensCount');
const addAnotherLensBtn = document.getElementById('addAnotherLensBtn');
const quickCollectionPicker = document.getElementById('quickCollectionPicker');
const quickCollectionPickerList = document.getElementById('quickCollectionPickerList');
const lensTabsEl = document.getElementById('dossierLensTabs');
const activeLensPanel = document.getElementById('activeLensPanel');

function getCategory(slug) {
  return categories.find((c) => c.slug === slug) || categories[0];
}

function showError(msg) {
  loadingEl.classList.add('hidden');
  contentEl.classList.add('hidden');
  errorEl.classList.remove('hidden');
  errorMsg.textContent = msg;
}

function renderHero() {
  const { movie, reviews, overallScore } = dossier;
  document.title = `${movie.title} — KinoVibe Dossier`;

  if (movie.backdrop_url) {
    backdropEl.style.backgroundImage = `url('${movie.backdrop_url}')`;
  }

  if (targetAuthor) {
    const authorHref = targetAuthor.username
      ? `/profile.html?u=${encodeURIComponent(targetAuthor.username)}`
      : `/profile.html?id=${encodeURIComponent(targetAuthor.id)}`;
    const authorName = targetAuthor.display_name || targetAuthor.username || 'Cinephile';
    tmdbTagEl.innerHTML = `
      <a href="${authorHref}" class="hover:text-gold underline transition-colors">REVIEWED BY ${escapeHtml(authorName.toUpperCase())}</a>
      · ${movie.tmdb_id ? `TMDB #${movie.tmdb_id}` : 'MANUAL ENTRY'}
    `;
  } else {
    tmdbTagEl.textContent = movie.tmdb_id ? `TMDB #${movie.tmdb_id}` : 'MANUAL ENTRY';
  }

  if (movie.poster_url) {
    posterEl.src = movie.poster_url;
    posterEl.alt = movie.title;
    posterEl.classList.remove('hidden');
    posterFallbackEl.classList.add('hidden');
  }

  metaLineEl.textContent = [
    movie.year || 'TBA',
    movie.runtime ? `${movie.runtime} MIN` : null,
    `${reviews.length} ${reviews.length === 1 ? 'COLLECTION' : 'COLLECTIONS'}`
  ].filter(Boolean).join(' · ');

  titleEl.textContent = movie.title;
  overviewEl.textContent = movie.overview || 'No synopsis available for this film.';

  genresEl.innerHTML = (movie.tmdb_genres || []).map((g) => `
    <span class="px-2 py-0.5 bg-white/10 border border-white/25 font-mono text-[10px] uppercase text-white/85">
      ${escapeHtml(g)}
    </span>
  `).join('');

  const tier = getTierForScore(overallScore);
  overallScoreEl.textContent = formatScore(overallScore);
  overallTierEl.textContent = tier.label;
  overallTierEl.style.background = tier.color;
  overallTierEl.style.color = tier.ink;
  lensCountEl.textContent = `${reviews.length} ACTIVE ${reviews.length === 1 ? 'LENS' : 'LENSES'}`;

  const existingSlugs = new Set(reviews.map((r) => r.category_slug));
  const remainingCats = categories.filter((c) => !existingSlugs.has(c.slug));

  if (!isViewingOwnDossier || remainingCats.length === 0) {
    addAnotherLensBtn.classList.add('hidden');
    quickCollectionPicker.classList.add('hidden');
  } else {
    quickCollectionPickerList.innerHTML = remainingCats.map((cat) => `
      <a
        href="/add.html?category=${encodeURIComponent(cat.slug)}&movieId=${encodeURIComponent(movie.id)}"
        class="badge-lens text-xs py-1.5 px-3 hover:scale-105 transition-transform"
        style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};"
      >
        + ${cat.code} · ${escapeHtml(cat.shortName)}
      </a>
    `).join('');

    addAnotherLensBtn.onclick = () => {
      quickCollectionPicker.classList.toggle('hidden');
    };
  }
}

function renderLensTabs() {
  const { reviews } = dossier;
  const tabsHtml = reviews.map((r) => {
    const cat = getCategory(r.category_slug);
    const isActive = r.category_slug === activeCategorySlug;
    return `
      <button
        type="button"
        data-lens-tab="${cat.slug}"
        class="lens-tab ${isActive ? 'is-active' : ''}"
        style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};"
      >
        <span class="lens-tab-dot"></span>
        <span>${cat.code} · ${escapeHtml(cat.shortName)}</span>
        <span class="px-1.5 py-0.5 text-[10px] border border-current font-bold">${formatScore(r.final_score)}</span>
      </button>
    `;
  }).join('');

  lensTabsEl.innerHTML = tabsHtml;

  lensTabsEl.querySelectorAll('[data-lens-tab]').forEach((btn) => {
    btn.addEventListener('click', () => {
      activeCategorySlug = btn.dataset.lensTab;
      const url = new URL(window.location.href);
      url.searchParams.set('lens', activeCategorySlug);
      window.history.replaceState({}, '', url.toString());
      renderLensTabs();
      renderActiveLensPanel();
    });
  });
}

function renderActiveLensPanel() {
  const review = dossier.reviews.find((r) => r.category_slug === activeCategorySlug) || dossier.reviews[0];
  if (!review) {
    activeLensPanel.innerHTML = `<div class="p-8 text-center font-mono text-xs text-ink-soft">No reviews available for this film yet.</div>`;
    return;
  }

  const cat = getCategory(review.category_slug);
  const tier = getTierForScore(review.final_score);
  const isOwner = currentUser && currentUser.id === review.user_id;

  const biases = Array.isArray(review.biases) ? review.biases : [];
  const totalBias = biases.reduce((sum, b) => sum + (Number(b.amount) || 0), 0);
  const biasText = totalBias > 0 ? `+${totalBias.toFixed(1)}` : totalBias.toFixed(1);

  const metricsHtml = cat.metrics.map((m) => {
    const val = Number(review.metric_scores?.[m.key] ?? 0);
    const pct = Math.max(0, Math.min(100, val * 10));
    return `
      <div class="p-4 border-[1.5px] border-ink bg-paper space-y-2">
        <div class="flex items-start justify-between gap-3">
          <div>
            <div class="font-display text-xl uppercase leading-none">${escapeHtml(m.label)}</div>
            <div class="font-mono text-[10px] text-ink-soft mt-1">${escapeHtml(m.description || '')}</div>
          </div>
          <div class="font-display text-3xl leading-none" style="color:${cat.accent === '#D4A318' ? '#0A090D' : cat.accent};">
            ${val.toFixed(1)}
          </div>
        </div>
        <div class="h-2.5 bg-dim border border-ink overflow-hidden">
          <div class="h-full" style="width:${pct}%; background:${cat.accent};"></div>
        </div>
      </div>
    `;
  }).join('');

  const biasesHtml = biases.length > 0
    ? biases.map((b) => {
        const amt = Number(b.amount) || 0;
        const pos = amt >= 0;
        return `
          <div class="inline-flex items-center gap-2 px-3 py-1.5 border-[1.5px] border-ink font-mono text-xs" style="background:${pos ? '#1B8F9E' : '#D91E2B'}; color:#FFFFFF;">
            <span class="font-bold">${pos ? '+' : ''}${amt.toFixed(1)}</span>
            <span>${escapeHtml(b.label || 'Personal Bias')}</span>
          </div>
        `;
      }).join('')
    : `<span class="font-mono text-xs text-ink-soft">No Personal Bias applied on this lens.</span>`;

  const tagsHtml = (review.tags || []).length > 0
    ? review.tags.map((t) => `<span class="badge-white text-[10px]">#${escapeHtml(t)}</span>`).join('')
    : '';

  const ownerActionsHtml = isOwner
    ? `
      <div class="flex flex-wrap gap-2">
        <a href="/add.html?edit=${encodeURIComponent(review.id)}" class="btn-brutal text-xs py-2 px-3.5" style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk}; background:var(--lens-accent); color:var(--lens-ink);">
          Edit Review
        </a>
        <button type="button" id="deleteActiveLensBtn" class="btn-brutal text-xs py-2 px-3.5" style="--lens-accent:#D91E2B; --lens-ink:#FFFFFF; background:var(--lens-accent); color:var(--lens-ink);">
          Delete Lens
        </button>
      </div>
    `
    : '';

  activeLensPanel.innerHTML = `
    <div class="title-bar" style="background:${cat.accent}; color:${cat.accentInk}; border-bottom:2px solid #0A090D;">
      <span>LENS ${cat.code} // ${escapeHtml(cat.name)}</span>
      <span>STATUS: ${escapeHtml(review.status).toUpperCase()} · ${review.is_public ? 'PUBLIC' : 'PRIVATE'}</span>
    </div>

    <div class="p-6 sm:p-8 space-y-8 bg-paper">

      <!-- Top Score Breakdown + Owner Controls -->
      <div class="flex flex-col md:flex-row md:items-center justify-between gap-6 pb-6 border-b-2 border-ink">
        <div class="flex items-center gap-5">
          <div class="tier-stamp text-4xl min-w-[64px] h-[64px]" style="background:${tier.color}; color:${tier.ink};">
            ${tier.label}
          </div>
          <div>
            <div class="font-mono text-[10px] uppercase tracking-widest text-ink-soft">FINAL ${escapeHtml(cat.shortName)} SCORE</div>
            <div class="flex items-baseline gap-2.5">
              <span class="font-display text-6xl leading-none" style="color:${cat.accent === '#D4A318' ? '#0A090D' : cat.accent};">
                ${formatScore(review.final_score)}
              </span>
              <span class="font-mono text-xs text-ink-soft">/ 10.0 (${tier.desc})</span>
            </div>
            <div class="font-mono text-xs text-ink-soft mt-1">
              BASE <strong class="text-ink">${formatScore(review.base_score)}</strong> · BIAS <strong class="text-ink">${biasText}</strong>
            </div>
          </div>
        </div>
        ${ownerActionsHtml}
      </div>

      <!-- 4 Category Metrics Grid -->
      <div>
        <div class="font-mono text-xs font-bold uppercase tracking-wider mb-3">${escapeHtml(cat.shortName)} METRIC BREAKDOWN</div>
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
          ${metricsHtml}
        </div>
      </div>

      <!-- Personal Biases -->
      <div>
        <div class="font-mono text-xs font-bold uppercase tracking-wider mb-3">PERSONAL BIAS</div>
        <div class="flex flex-wrap gap-2">
          ${biasesHtml}
        </div>
      </div>

      <!-- Written Review -->
      <div>
        <div class="font-mono text-xs font-bold uppercase tracking-wider mb-3">REVIEW NOTES</div>
        <div class="p-5 bg-dim border-[1.5px] border-ink font-body text-sm leading-relaxed whitespace-pre-line">
          ${review.review_text ? escapeHtml(review.review_text) : '<span class="font-mono text-xs text-ink-soft italic">No written notes for this lens yet.</span>'}
        </div>
      </div>

      ${tagsHtml ? `<div class="flex flex-wrap gap-1.5 pt-2">${tagsHtml}</div>` : ''}

    </div>
  `;

  const delBtn = activeLensPanel.querySelector('#deleteActiveLensBtn');
  if (delBtn) {
    delBtn.addEventListener('click', async () => {
      const ok = window.confirm(`Delete ${cat.name} review for "${dossier.movie.title}"?`);
      if (!ok) return;
      try {
        await MovieService.deleteReview(review.id);
        showToast(`${cat.shortName} lens deleted.`, 'info');
        dossier.reviews = dossier.reviews.filter((r) => r.id !== review.id);
        if (dossier.reviews.length === 0) {
          setTimeout(() => { window.location.href = '/library.html'; }, 450);
          return;
        }
        activeCategorySlug = dossier.reviews[0].category_slug;
        window.location.href = `/view.html?id=${encodeURIComponent(dossier.movie.id)}&lens=${encodeURIComponent(activeCategorySlug)}`;
      } catch (err) {
        showToast(err.message || 'Failed to delete lens.', 'error');
      }
    });
  }
}

async function init() {
  const params = new URLSearchParams(window.location.search);
  const movieId = params.get('id');
  const requestedLens = params.get('lens');
  const requestedUserId = params.get('u');

  await renderNavbar({ active: requestedUserId ? 'community' : 'library' });

  if (!movieId) {
    showError('Missing ?id parameter in URL.');
    return;
  }

  try {
    currentUser = await AuthService.getCurrentUser().catch(() => null);
    categories = await CategoryService.getAll();

    const targetUserId = requestedUserId || currentUser?.id || null;
    isViewingOwnDossier = Boolean(currentUser && (!requestedUserId || requestedUserId === currentUser.id));

    dossier = await MovieService.getMovieDossier(movieId, targetUserId);

    if (!dossier.reviews || dossier.reviews.length === 0) {
      showError('No reviews found for this film.');
      return;
    }

    const authorId = dossier.reviews[0]?.user_id;
    if (authorId) {
      targetAuthor = await CommunityService.getProfileById(authorId).catch(() => null);
    }

    activeCategorySlug = (requestedLens && dossier.reviews.some((r) => r.category_slug === requestedLens))
      ? requestedLens
      : dossier.reviews[0].category_slug;

    loadingEl.classList.add('hidden');
    contentEl.classList.remove('hidden');

    renderHero();
    renderLensTabs();
    renderActiveLensPanel();
  } catch (err) {
    showError(err.message || 'Failed to load film dossier.');
  }
}

init();
