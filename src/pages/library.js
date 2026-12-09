import '../styles/main.css';
import { AuthService } from '../services/auth.service.js';
import { CategoryService } from '../services/category.service.js';
import { MovieService } from '../services/movie.service.js';
import { calcOverallScore, getTierForScore, formatScore } from '../utils/scoring.js';
import { renderTierList } from '../utils/tierlist.js';
import { renderNavbar, renderPagination, showToast, escapeHtml } from '../utils/ui.js';

let currentUser = null;
let categories = [];
let allReviews = [];
let searchQuery = '';
let sortBy = 'score_desc';
let statusFilter = 'completed';
let overallViewMode = 'grid'; // 'grid' | 'tiers'
let currentPage = 1;
let pageSize = 12;

const hubStatsPill = document.getElementById('hubStatsPill');
const collectionsLoading = document.getElementById('collectionsLoading');
const collectionsGrid = document.getElementById('collectionsGrid');
const overallSearchInput = document.getElementById('overallSearchInput');
const overallSortSelect = document.getElementById('overallSortSelect');
const overallStatusFilter = document.getElementById('overallStatusFilter');
const overallViewGridBtn = document.getElementById('overallViewGridBtn');
const overallViewTierBtn = document.getElementById('overallViewTierBtn');
const overallEmpty = document.getElementById('overallEmpty');
const overallEmptyText = document.getElementById('overallEmptyText');
const overallGrid = document.getElementById('overallGrid');
const overallPagination = document.getElementById('overallPagination');
const overallTierListRoot = document.getElementById('overallTierListRoot');

function getCategory(slug) {
  return categories.find((c) => c.slug === slug) || categories[0];
}

function renderCollectionsHub() {
  const uniqueMovies = new Set(allReviews.map((r) => r.movie_id)).size;
  hubStatsPill.innerHTML = `<span class="status-dot"></span><span>${categories.length} COLLECTIONS · ${uniqueMovies} FILMS · ${allReviews.length} REVIEWS</span>`;

  collectionsGrid.innerHTML = categories.map((cat) => {
    const catReviews = allReviews.filter((r) => r.category_slug === cat.slug);
    const completed = catReviews.filter((r) => r.status === 'completed');
    const avg = completed.length > 0 ? calcOverallScore(completed) : null;
    const topReview = [...completed].sort((a, b) => Number(b.final_score) - Number(a.final_score))[0];

    const metricTags = cat.metrics.map((m) => `
      <span class="metric-chip py-0.5 px-2 text-[10px]" style="--lens-accent:${cat.accent};">
        <span class="metric-chip-dot"></span>
        ${escapeHtml(m.label)}
      </span>
    `).join('');

    return `
      <article class="panel-offset flex flex-col justify-between overflow-hidden" style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
        <div>
          <div class="title-bar" style="background:${cat.accent}; color:${cat.accentInk}; border-bottom:1.5px solid #0A090D;">
            <span>COLLECTION ${cat.code}</span>
            <span>${catReviews.length} ${catReviews.length === 1 ? 'FILM' : 'FILMS'}</span>
          </div>

          <div class="p-5 space-y-4">
            <div class="flex items-start justify-between gap-3">
              <div>
                <h2 class="font-display text-3xl uppercase leading-none">${escapeHtml(cat.name)}</h2>
                <p class="font-mono text-[10px] text-ink-soft mt-1.5">${escapeHtml(cat.subtitle)}</p>
              </div>
              <div class="text-right shrink-0">
                <div class="font-display text-3xl leading-none" style="color:${cat.accent === '#D4A318' ? '#0A090D' : cat.accent};">
                  ${avg !== null ? formatScore(avg) : '—'}
                </div>
                <div class="font-mono text-[9px] text-ink-soft uppercase">AVG SCORE</div>
              </div>
            </div>

            <div class="flex flex-wrap gap-1.5">
              ${metricTags}
            </div>

            ${topReview?.movie ? `
              <div class="p-2.5 bg-dim border border-ink flex items-center justify-between gap-2 font-mono text-[10px]">
                <span class="truncate">★ TOP: <strong>${escapeHtml(topReview.movie.title)}</strong></span>
                <span class="font-bold shrink-0">${formatScore(topReview.final_score)}</span>
              </div>
            ` : `
              <div class="p-2.5 bg-dim border border-dashed border-ink/50 font-mono text-[10px] text-ink-soft">
                No films in this collection yet.
              </div>
            `}
          </div>
        </div>

        <div class="grid grid-cols-12 border-t-[1.5px] border-ink font-mono text-[11px] font-bold uppercase">
          <a
            href="/collection.html?cat=${encodeURIComponent(cat.slug)}"
            class="col-span-8 px-4 py-3 bg-obsidian text-white hover:opacity-90 transition-opacity flex items-center justify-between"
          >
            <span>OPEN COLLECTION</span>
            <span>→</span>
          </a>
          <a
            href="/add.html?category=${encodeURIComponent(cat.slug)}"
            class="col-span-4 px-2 py-3 text-center border-l-[1.5px] border-ink hover:opacity-90 transition-opacity"
            style="background:${cat.accent}; color:${cat.accentInk};"
          >
            + FILM
          </a>
        </div>
      </article>
    `;
  }).join('');

  collectionsLoading.classList.add('hidden');
  collectionsGrid.classList.remove('hidden');
}

function renderOverallSection() {
  const filtered = allReviews.filter((r) => {
    if (statusFilter !== 'all' && r.status !== statusFilter) return false;
    if (searchQuery) {
      const q = searchQuery.toLowerCase();
      const titleMatch = (r.movie?.title || '').toLowerCase().includes(q);
      const tagMatch = (r.tags || []).some((t) => String(t).toLowerCase().includes(q));
      if (!titleMatch && !tagMatch) return false;
    }
    return true;
  });

  const map = new Map();
  for (const r of filtered) {
    if (!r.movie) continue;
    if (!map.has(r.movie_id)) {
      map.set(r.movie_id, {
        movie: r.movie,
        movie_id: r.movie_id,
        reviews: [],
        latestAt: r.updated_at || r.created_at
      });
    }
    const entry = map.get(r.movie_id);
    entry.reviews.push(r);
    if ((r.updated_at || '') > (entry.latestAt || '')) {
      entry.latestAt = r.updated_at;
    }
  }

  const movies = Array.from(map.values()).map((entry) => ({
    ...entry,
    overallScore: calcOverallScore(entry.reviews)
  }));

  movies.sort((a, b) => {
    switch (sortBy) {
      case 'score_asc': return a.overallScore - b.overallScore;
      case 'recent': return (b.latestAt || '').localeCompare(a.latestAt || '');
      case 'year_desc': return Number(b.movie.year || 0) - Number(a.movie.year || 0);
      case 'title_asc': return (a.movie.title || '').localeCompare(b.movie.title || '');
      case 'score_desc':
      default:
        return b.overallScore - a.overallScore;
    }
  });

  if (overallViewMode === 'tiers') {
    overallGrid.classList.add('hidden');
    overallPagination.classList.add('hidden');
    overallEmpty.classList.add('hidden');
    overallTierListRoot.classList.remove('hidden');

    // Tier List always ranks completed movies matching search
    const completedMovies = movies.filter((item) => item.reviews.some((r) => r.status === 'completed'));
    const tierItems = completedMovies.map((item) => ({
      movieId: item.movie.id,
      title: item.movie.title,
      year: item.movie.year,
      posterUrl: item.movie.poster_url,
      score: item.overallScore,
      href: `/view.html?id=${encodeURIComponent(item.movie.id)}`,
      metaLabel: `${item.reviews.length} ${item.reviews.length === 1 ? 'LENS' : 'LENSES'}`
    }));

    renderTierList(overallTierListRoot, tierItems, {
      title: 'OVERALL TIER LIST',
      subtitle: 'ALL COLLECTIONS COMBINED · S–F RANKING',
      accent: '#D4A318',
      accentInk: '#0A090D',
      emptyCtaHref: '/add.html',
      emptyCtaLabel: '+ Add Your First Film'
    });
    return;
  }

  overallTierListRoot.classList.add('hidden');

  if (movies.length === 0) {
    overallGrid.classList.add('hidden');
    overallPagination.classList.add('hidden');
    overallEmpty.classList.remove('hidden');
    overallEmptyText.textContent = searchQuery
      ? `No films matched "${searchQuery}".`
      : 'Choose a Category Collection above to log your first film review!';
    return;
  }

  overallEmpty.classList.add('hidden');
  overallGrid.classList.remove('hidden');

  const effectiveSize = pageSize === 'all' ? movies.length : pageSize;
  const totalPages = Math.max(1, Math.ceil(movies.length / effectiveSize));
  if (currentPage > totalPages) currentPage = totalPages;
  const start = (currentPage - 1) * effectiveSize;
  const pagedMovies = movies.slice(start, start + effectiveSize);

  overallGrid.innerHTML = pagedMovies.map((item, idx) => {
    const m = item.movie;
    const tilt = idx % 2 === 0 ? '-0.6deg' : '0.6deg';
    const tier = getTierForScore(item.overallScore);
    const lensPills = item.reviews.map((r) => {
      const cat = getCategory(r.category_slug);
      return `
        <a
          href="/view.html?id=${encodeURIComponent(m.id)}&lens=${encodeURIComponent(r.category_slug)}"
          class="badge-lens text-[10px] py-0.5 px-2 hover:scale-105 transition-transform"
          style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};"
        >
          ${escapeHtml(cat.shortName)} · ${formatScore(r.final_score)}
        </a>
      `;
    }).join('');

    return `
      <article class="card-tilty flex flex-col justify-between overflow-hidden" style="--r:${tilt};">
        <div>
          <div class="title-bar">
            <span>${m.year || 'TBA'} · ${item.reviews.length} ${item.reviews.length === 1 ? 'LENS' : 'LENSES'}</span>
            <span>OVERALL AVG</span>
          </div>

          <a href="/view.html?id=${encodeURIComponent(m.id)}" class="block relative h-44 bg-obsidian border-b-[1.5px] border-ink overflow-hidden group">
            ${m.backdrop_url || m.poster_url
              ? `<img src="${escapeHtml(m.backdrop_url || m.poster_url)}" alt="${escapeHtml(m.title)}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" />`
              : `<div class="w-full h-full flex items-center justify-center font-mono text-xs text-white/40">NO IMAGE</div>`
            }
            <div class="absolute inset-0 bg-gradient-to-t from-obsidian/90 via-obsidian/20 to-transparent"></div>
            <div class="absolute bottom-3 left-4 right-4 flex items-end justify-between gap-2">
              <h3 class="font-display text-2xl text-white uppercase leading-tight drop-shadow">${escapeHtml(m.title)}</h3>
              <div class="tier-stamp shrink-0" style="background:${tier.color}; color:${tier.ink};">${tier.label}</div>
            </div>
          </a>

          <div class="p-4 space-y-3">
            <div class="flex items-baseline gap-2">
              <span class="font-display text-4xl leading-none">${formatScore(item.overallScore)}</span>
              <span class="font-mono text-[11px] text-ink-soft">/ 10.0 OVERALL</span>
            </div>
            <div class="flex flex-wrap gap-1.5">
              ${lensPills}
            </div>
          </div>
        </div>

        <a href="/view.html?id=${encodeURIComponent(m.id)}" class="px-4 py-2.5 bg-dim border-t border-ink font-mono text-[10px] font-bold uppercase flex items-center justify-between hover:bg-obsidian hover:text-white transition-colors">
          <span>OPEN FILM DOSSIER</span>
          <span>→</span>
        </a>
      </article>
    `;
  }).join('');

  renderPagination(overallPagination, {
    page: currentPage,
    pageSize,
    totalItems: movies.length,
    accent: '#D4A318',
    accentInk: '#0A090D',
    onPageChange: (nextPage) => {
      currentPage = nextPage;
      renderOverallSection();
      overallGrid.scrollIntoView({ behavior: 'smooth', block: 'start' });
    },
    onPageSizeChange: (nextSize) => {
      pageSize = nextSize;
      currentPage = 1;
      renderOverallSection();
    }
  });
}

overallSearchInput.addEventListener('input', () => {
  searchQuery = overallSearchInput.value.trim();
  currentPage = 1;
  renderOverallSection();
});

overallSortSelect.addEventListener('change', () => {
  sortBy = overallSortSelect.value;
  currentPage = 1;
  renderOverallSection();
});

overallStatusFilter.addEventListener('change', () => {
  statusFilter = overallStatusFilter.value;
  currentPage = 1;
  renderOverallSection();
});

function setOverallViewMode(mode) {
  overallViewMode = mode;
  overallViewGridBtn.classList.toggle('is-active', mode === 'grid');
  overallViewTierBtn.classList.toggle('is-active', mode === 'tiers');
  renderOverallSection();
}

overallViewGridBtn.addEventListener('click', () => setOverallViewMode('grid'));
overallViewTierBtn.addEventListener('click', () => setOverallViewMode('tiers'));

async function init() {
  await renderNavbar({ active: 'library' });
  currentUser = await AuthService.requireAuth('/login.html');
  if (!currentUser) return;

  try {
    categories = await CategoryService.getAll();
    allReviews = await MovieService.getUserReviews(currentUser.id);
    renderCollectionsHub();
    renderOverallSection();
  } catch (err) {
    collectionsLoading.classList.add('hidden');
    showToast(err.message || 'Failed to load Collections Hub.', 'error');
  }
}

init();
