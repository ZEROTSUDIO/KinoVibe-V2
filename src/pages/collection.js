import '../styles/main.css';
import { AuthService } from '../services/auth.service.js';
import { CategoryService } from '../services/category.service.js';
import { MovieService } from '../services/movie.service.js';
import { calcOverallScore, getTierForScore, formatScore } from '../utils/scoring.js';
import { renderTierList } from '../utils/tierlist.js';
import { renderDynamicMatrix } from '../utils/matrix.js';
import { renderNavbar, renderPagination, showToast, escapeHtml } from '../utils/ui.js';

let currentUser = null;
let categories = [];
let activeCategory = null;
let reviews = [];
let activeSubtab = 'films'; // 'films' | 'tiers' | 'matrix'
let searchQuery = '';
let sortBy = 'score_desc';
let statusFilter = 'completed';
let currentPage = 1;
let pageSize = 12;

// DOM
const quickCollectionLinks = document.getElementById('quickCollectionLinks');
const stackedHeader = document.getElementById('collectionStackedHeader');
const headerTag = document.getElementById('collectionHeaderTag');
const headerTitle = document.getElementById('collectionHeaderTitle');
const statsPill = document.getElementById('collectionStatsPill');
const addMovieBtn = document.getElementById('collectionAddMovieBtn');

const subtabButtons = document.querySelectorAll('[data-subtab]');
const panelFilms = document.getElementById('panelFilms');
const panelTiers = document.getElementById('panelTiers');
const panelMatrix = document.getElementById('panelMatrix');
const tierListRoot = document.getElementById('collectionTierListRoot');
const matrixRoot = document.getElementById('collectionMatrixRoot');

const searchInput = document.getElementById('colSearchInput');
const sortSelect = document.getElementById('colSortSelect');
const statusSelect = document.getElementById('colStatusFilter');
const loadingEl = document.getElementById('colLoading');
const emptyEl = document.getElementById('colEmpty');
const emptyText = document.getElementById('colEmptyText');
const emptyCta = document.getElementById('colEmptyCta');
const gridEl = document.getElementById('colGrid');
const paginationEl = document.getElementById('colPagination');

function applyCollectionTheme() {
  const cat = activeCategory;
  document.title = `${cat.name} — KinoVibe`;

  stackedHeader.style.setProperty('--lens-accent', cat.accent);
  stackedHeader.style.setProperty('--lens-ink', cat.accentInk);
  headerTag.textContent = `COLLECTION ${cat.code} // ${cat.metrics.map((m) => m.label).join(' · ')}`;
  headerTitle.textContent = cat.name;

  addMovieBtn.href = `/add.html?category=${encodeURIComponent(cat.slug)}`;
  addMovieBtn.textContent = `+ Add to ${cat.shortName}`;
  addMovieBtn.style.setProperty('--lens-accent', cat.accent);
  addMovieBtn.style.setProperty('--lens-ink', cat.accentInk);

  emptyCta.href = `/add.html?category=${encodeURIComponent(cat.slug)}`;
  emptyCta.textContent = `+ Add Film to ${cat.shortName}`;
  emptyCta.style.setProperty('--lens-accent', cat.accent);
  emptyCta.style.setProperty('--lens-ink', cat.accentInk);
  emptyCta.style.background = cat.accent;
  emptyCta.style.color = cat.accentInk;

  subtabButtons.forEach((btn) => {
    btn.style.setProperty('--lens-accent', cat.accent);
    btn.style.setProperty('--lens-ink', cat.accentInk);
  });

  quickCollectionLinks.innerHTML = categories.map((c) => {
    const isCurrent = c.slug === cat.slug;
    return `
      <a
        href="/collection.html?cat=${encodeURIComponent(c.slug)}"
        class="px-2.5 py-1 border-[1.5px] border-ink font-mono text-[10px] font-bold uppercase transition-transform hover:-translate-y-0.5"
        style="${isCurrent ? `background:${c.accent}; color:${c.accentInk}; box-shadow:2px 2px 0 #0A090D;` : 'background:#FFFFFF; color:#0A090D;'}"
      >
        ${c.code} · ${escapeHtml(c.shortName)}
      </a>
    `;
  }).join('');
}

function setSubtab(tab) {
  activeSubtab = tab;
  function renderCollectionTierList() {
  const cat = activeCategory;
  const completedItems = reviews
    .filter((r) => r.status === 'completed' && r.movie)
    .map((r) => ({
      movieId: r.movie.id,
      title: r.movie.title,
      year: r.movie.year,
      posterUrl: r.movie.poster_url,
      score: Number(r.final_score || 0),
      href: `/view.html?id=${encodeURIComponent(r.movie.id)}&lens=${encodeURIComponent(cat.slug)}`
    }));

  renderTierList(tierListRoot, completedItems, {
    title: `${cat.name.toUpperCase()} TIER LIST`,
    subtitle: `COLLECTION ${cat.code} · S–F RANKING`,
    accent: cat.accent,
    accentInk: cat.accentInk,
    emptyCtaHref: `/add.html?category=${encodeURIComponent(cat.slug)}`,
    emptyCtaLabel: `+ Add Film to ${cat.shortName}`
  });
}

subtabButtons.forEach((btn) => {
    btn.classList.toggle('is-active', btn.dataset.subtab === tab);
  });

  panelFilms.classList.toggle('hidden', tab !== 'films');
  panelTiers.classList.toggle('hidden', tab !== 'tiers');
  panelMatrix.classList.toggle('hidden', tab !== 'matrix');

  const url = new URL(window.location.href);
  if (tab === 'films') url.searchParams.delete('tab');
  else url.searchParams.set('tab', tab);
  window.history.replaceState({}, '', url.toString());
}

function renderFilms() {
  const cat = activeCategory;
  const completed = reviews.filter((r) => r.status === 'completed');
  const avg = completed.length > 0 ? calcOverallScore(completed) : null;

  statsPill.innerHTML = `
    <span class="status-dot" style="background:${cat.accent};"></span>
    <span>${reviews.length} ${reviews.length === 1 ? 'FILM' : 'FILMS'}${avg !== null ? ` · AVG ${formatScore(avg)}` : ''}</span>
  `;

  const filtered = reviews.filter((r) => {
    if (statusFilter !== 'all' && r.status !== statusFilter) return false;
    if (searchQuery) {
      const q = searchQuery.toLowerCase();
      const titleMatch = (r.movie?.title || '').toLowerCase().includes(q);
      const tagMatch = (r.tags || []).some((t) => String(t).toLowerCase().includes(q));
      const textMatch = (r.review_text || '').toLowerCase().includes(q);
      if (!titleMatch && !tagMatch && !textMatch) return false;
    }
    return true;
  });

  filtered.sort((a, b) => {
    switch (sortBy) {
      case 'score_asc': return Number(a.final_score) - Number(b.final_score);
      case 'recent': return (b.updated_at || '').localeCompare(a.updated_at || '');
      case 'year_desc': return Number(b.movie?.year || 0) - Number(a.movie?.year || 0);
      case 'title_asc': return (a.movie?.title || '').localeCompare(b.movie?.title || '');
      case 'score_desc':
      default:
        return Number(b.final_score) - Number(a.final_score);
    }
  });

  if (filtered.length === 0) {
    gridEl.classList.add('hidden');
    paginationEl.classList.add('hidden');
    emptyEl.classList.remove('hidden');
    emptyText.textContent = searchQuery
      ? `No films in ${cat.name} matched "${searchQuery}".`
      : `Your ${cat.name} collection is empty. Log your first film here!`;
    return;
  }

  emptyEl.classList.add('hidden');
  gridEl.classList.remove('hidden');

  const effectiveSize = pageSize === 'all' ? filtered.length : pageSize;
  const totalPages = Math.max(1, Math.ceil(filtered.length / effectiveSize));
  if (currentPage > totalPages) currentPage = totalPages;
  const start = (currentPage - 1) * effectiveSize;
  const paged = filtered.slice(start, start + effectiveSize);

  gridEl.innerHTML = paged.map((r, idx) => {
    const m = r.movie || {};
    const tilt = idx % 2 === 0 ? '-0.6deg' : '0.6deg';
    const tier = getTierForScore(r.final_score);
    const totalBias = (r.biases || []).reduce((sum, b) => sum + (Number(b.amount) || 0), 0);
    const biasLabel = totalBias === 0 ? '0.0' : (totalBias > 0 ? `+${totalBias.toFixed(1)}` : totalBias.toFixed(1));

    const metricChips = cat.metrics.map((met) => {
      const val = Number(r.metric_scores?.[met.key] ?? 0);
      return `
        <div class="metric-chip py-1 px-2 text-[10px]" style="--lens-accent:${cat.accent};">
          <span class="flex items-center gap-1.5 truncate">
            <span class="metric-chip-dot"></span>
            ${escapeHtml(met.label)}
          </span>
          <span>${val.toFixed(1)}</span>
        </div>
      `;
    }).join('');

    const excerpt = (r.review_text || '').trim();
    const shortExcerpt = excerpt.length > 110 ? `${excerpt.slice(0, 110)}…` : excerpt;

    return `
      <article class="card-tilty flex flex-col justify-between overflow-hidden" style="--r:${tilt}; --lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
        <div>
          <div class="title-bar" style="background:${cat.accent}; color:${cat.accentInk}; border-bottom:1.5px solid #0A090D;">
            <span>${m.year || 'TBA'} · BIAS ${biasLabel}</span>
            <span>${escapeHtml(r.status).toUpperCase()}</span>
          </div>

          <a href="/view.html?id=${encodeURIComponent(m.id)}&lens=${encodeURIComponent(cat.slug)}" class="block relative h-40 bg-obsidian border-b-[1.5px] border-ink overflow-hidden group">
            ${m.backdrop_url || m.poster_url
              ? `<img src="${escapeHtml(m.backdrop_url || m.poster_url)}" alt="${escapeHtml(m.title)}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" />`
              : `<div class="w-full h-full flex items-center justify-center font-mono text-xs text-white/40">NO IMAGE</div>`
            }
            <div class="absolute inset-0 bg-gradient-to-t from-obsidian/90 via-obsidian/20 to-transparent"></div>
            <div class="absolute bottom-3 left-4 right-4 flex items-end justify-between gap-2">
              <h3 class="font-display text-2xl text-white uppercase leading-tight drop-shadow">${escapeHtml(m.title || 'Untitled')}</h3>
              <div class="tier-stamp shrink-0" style="background:${tier.color}; color:${tier.ink};">${tier.label}</div>
            </div>
          </a>

          <div class="p-4 space-y-3">
            <div class="flex items-baseline justify-between">
              <div class="flex items-baseline gap-2">
                <span class="font-display text-4xl leading-none" style="color:${cat.accent === '#D4A318' ? '#0A090D' : cat.accent};">${formatScore(r.final_score)}</span>
                <span class="font-mono text-[10px] text-ink-soft">BASE ${formatScore(r.base_score)}</span>
              </div>
              <a href="/add.html?edit=${encodeURIComponent(r.id)}" class="font-mono text-[10px] font-bold uppercase underline hover:text-burst">
                Edit
              </a>
            </div>

            <div class="grid grid-cols-2 gap-1.5">
              ${metricChips}
            </div>

            ${shortExcerpt ? `<p class="font-body text-xs text-ink-soft leading-relaxed border-l-2 pl-2.5" style="border-color:${cat.accent};">"${escapeHtml(shortExcerpt)}"</p>` : ''}
          </div>
        </div>

        <a href="/view.html?id=${encodeURIComponent(m.id)}&lens=${encodeURIComponent(cat.slug)}" class="px-4 py-2.5 bg-obsidian text-white font-mono text-[10px] font-bold uppercase flex items-center justify-between hover:opacity-90 transition-opacity">
          <span>OPEN FILM DOSSIER</span>
          <span>→</span>
        </a>
      </article>
    `;
  }).join('');

  renderPagination(paginationEl, {
    page: currentPage,
    pageSize,
    totalItems: filtered.length,
    accent: cat.accent,
    accentInk: cat.accentInk,
    onPageChange: (nextPage) => {
      currentPage = nextPage;
      renderFilms();
      panelFilms.scrollIntoView({ behavior: 'smooth', block: 'start' });
    },
    onPageSizeChange: (nextSize) => {
      pageSize = nextSize;
      currentPage = 1;
      renderFilms();
    }
  });
}

function renderCollectionTierList() {
  const cat = activeCategory;
  const completedItems = reviews
    .filter((r) => r.status === 'completed' && r.movie)
    .map((r) => ({
      movieId: r.movie.id,
      title: r.movie.title,
      year: r.movie.year,
      posterUrl: r.movie.poster_url,
      score: Number(r.final_score || 0),
      href: `/view.html?id=${encodeURIComponent(r.movie.id)}&lens=${encodeURIComponent(cat.slug)}`
    }));

  renderTierList(tierListRoot, completedItems, {
    title: `${cat.name.toUpperCase()} TIER LIST`,
    subtitle: `COLLECTION ${cat.code} · S–F RANKING`,
    accent: cat.accent,
    accentInk: cat.accentInk,
    emptyCtaHref: `/add.html?category=${encodeURIComponent(cat.slug)}`,
    emptyCtaLabel: `+ Add Film to ${cat.shortName}`
  });
}

subtabButtons.forEach((btn) => {
  btn.addEventListener('click', () => setSubtab(btn.dataset.subtab));
});

searchInput.addEventListener('input', () => {
  searchQuery = searchInput.value.trim();
  currentPage = 1;
  renderFilms();
});

sortSelect.addEventListener('change', () => {
  sortBy = sortSelect.value;
  currentPage = 1;
  renderFilms();
});

statusSelect.addEventListener('change', () => {
  statusFilter = statusSelect.value;
  currentPage = 1;
  renderFilms();
});

async function init() {
  await renderNavbar({ active: 'library' });
  currentUser = await AuthService.requireAuth('/login.html');
  if (!currentUser) return;

  try {
    categories = await CategoryService.getAll();
    const params = new URLSearchParams(window.location.search);
    const catSlug = params.get('cat') || params.get('category');
    const tabParam = params.get('tab');

    activeCategory = categories.find((c) => c.slug === catSlug);
    if (!activeCategory) {
      window.location.href = '/library.html';
      return;
    }

    applyCollectionTheme();
    if (tabParam && ['films', 'tiers', 'matrix'].includes(tabParam)) {
      setSubtab(tabParam);
    }

    reviews = await MovieService.getUserReviews(currentUser.id, { categorySlug: activeCategory.slug });
    loadingEl.classList.add('hidden');
    renderFilms();
    renderCollectionTierList();
    renderDynamicMatrix(matrixRoot, reviews, activeCategory);
  } catch (err) {
    loadingEl.classList.add('hidden');
    showToast(err.message || 'Failed to load collection workspace.', 'error');
  }
}

init();
