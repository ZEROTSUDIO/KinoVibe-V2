import '../styles/main.css';
import { AuthService } from '../services/auth.service.js';
import { CategoryService } from '../services/category.service.js';
import { MovieService } from '../services/movie.service.js';
import { calcOverallScore, getTierForScore, formatScore } from '../utils/scoring.js';
import { renderNavbar, showToast, escapeHtml } from '../utils/ui.js';

// State
let currentUser = null;
let categories = [];
let allReviews = [];
let activeLens = 'overall'; // 'overall' | category_slug
let searchQuery = '';
let sortBy = 'score_desc';
let statusFilter = 'completed';

// DOM
const stackedHeader = document.getElementById('libraryStackedHeader');
const headerTag = document.getElementById('libraryHeaderTag');
const headerTitle = document.getElementById('libraryHeaderTitle');
const statsPill = document.getElementById('libraryStatsPill');
const addBtn = document.getElementById('libraryAddBtn');
const lensTabs = document.getElementById('libraryLensTabs');
const searchInput = document.getElementById('librarySearchInput');
const sortSelect = document.getElementById('librarySortSelect');
const statusSelect = document.getElementById('libraryStatusFilter');
const loadingEl = document.getElementById('libraryLoading');
const emptyEl = document.getElementById('libraryEmpty');
const emptyText = document.getElementById('libraryEmptyText');
const emptyCta = document.getElementById('libraryEmptyCta');
const gridEl = document.getElementById('libraryGrid');

function getCategory(slug) {
  return categories.find((c) => c.slug === slug) || categories[0];
}

function getFilteredReviews() {
  return allReviews.filter((r) => {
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
}

function groupOverallMovies(reviews) {
  const map = new Map();
  for (const r of reviews) {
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

  return Array.from(map.values()).map((entry) => ({
    ...entry,
    overallScore: calcOverallScore(entry.reviews)
  }));
}

function sortItems(items, isOverall) {
  const list = [...items];
  list.sort((a, b) => {
    const scoreA = isOverall ? a.overallScore : Number(a.final_score || 0);
    const scoreB = isOverall ? b.overallScore : Number(b.final_score || 0);
    const titleA = (a.movie?.title || '').toLowerCase();
    const titleB = (b.movie?.title || '').toLowerCase();
    const yearA = Number(a.movie?.year || 0);
    const yearB = Number(b.movie?.year || 0);
    const dateA = isOverall ? (a.latestAt || '') : (a.updated_at || a.created_at || '');
    const dateB = isOverall ? (b.latestAt || '') : (b.updated_at || b.created_at || '');

    switch (sortBy) {
      case 'score_asc': return scoreA - scoreB;
      case 'recent': return dateB.localeCompare(dateA);
      case 'year_desc': return yearB - yearA;
      case 'title_asc': return titleA.localeCompare(titleB);
      case 'score_desc':
      default:
        return scoreB - scoreA;
    }
  });
  return list;
}

function renderLensTabs() {
  const statusScoped = allReviews.filter((r) => statusFilter === 'all' || r.status === statusFilter);
  const uniqueMovieCount = new Set(statusScoped.map((r) => r.movie_id)).size;

  const countByCat = {};
  for (const r of statusScoped) {
    countByCat[r.category_slug] = (countByCat[r.category_slug] || 0) + 1;
  }

  const overallActive = activeLens === 'overall';
  lensTabs.innerHTML = [
    `<button type="button" data-lens="overall" class="lens-tab ${overallActive ? 'is-active' : ''}" style="--lens-accent:#0A0812; --lens-ink:#FFFFFF;">
      <span class="lens-tab-dot" style="background:#D4A318;"></span>
      <span>ALL / OVERALL</span>
      <span class="px-1.5 py-0.5 text-[10px] border border-current opacity-85">${uniqueMovieCount}</span>
    </button>`,
    ...categories.map((cat) => {
      const isActive = activeLens === cat.slug;
      const cnt = countByCat[cat.slug] || 0;
      return `<button type="button" data-lens="${cat.slug}" class="lens-tab ${isActive ? 'is-active' : ''}" style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
        <span class="lens-tab-dot"></span>
        <span>${cat.code} · ${escapeHtml(cat.shortName)}</span>
        <span class="px-1.5 py-0.5 text-[10px] border border-current opacity-85">${cnt}</span>
      </button>`;
    })
  ].join('');

  lensTabs.querySelectorAll('[data-lens]').forEach((btn) => {
    btn.addEventListener('click', () => {
      activeLens = btn.dataset.lens;
      const url = new URL(window.location.href);
      if (activeLens === 'overall') {
        url.searchParams.delete('lens');
      } else {
        url.searchParams.set('lens', activeLens);
      }
      window.history.replaceState({}, '', url.toString());
      render();
    });
  });
}

function updateHeaderTheme(displayCount) {
  if (activeLens === 'overall') {
    stackedHeader.style.setProperty('--lens-accent', '#D4A318');
    stackedHeader.style.setProperty('--lens-ink', '#0A090D');
    headerTag.textContent = 'GLOBAL COLLECTION // OVERALL AVERAGE';
    headerTitle.textContent = 'ALL MOVIES (OVERALL)';
    addBtn.href = '/add.html';
    addBtn.style.setProperty('--lens-accent', '#E8631F');
    addBtn.style.setProperty('--lens-ink', '#FFFFFF');
    statsPill.innerHTML = `<span class="status-dot"></span><span>${displayCount} FILM · ${allReviews.length} TOTAL LENSA</span>`;
  } else {
    const cat = getCategory(activeLens);
    stackedHeader.style.setProperty('--lens-accent', cat.accent);
    stackedHeader.style.setProperty('--lens-ink', cat.accentInk);
    headerTag.textContent = `CATEGORY LENS ${cat.code} // ${cat.metrics.map((m) => m.label).join(' · ')}`;
    headerTitle.textContent = cat.name;
    addBtn.href = `/add.html?category=${encodeURIComponent(cat.slug)}`;
    addBtn.style.setProperty('--lens-accent', cat.accent);
    addBtn.style.setProperty('--lens-ink', cat.accentInk);
    statsPill.innerHTML = `<span class="status-dot" style="background:${cat.accent};"></span><span>${displayCount} REVIEW ${cat.shortName.toUpperCase()}</span>`;
  }
}

function renderOverallCards(movies) {
  gridEl.innerHTML = movies.map((item, idx) => {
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
            <span>${m.year || 'TBA'} · ${item.reviews.length} LENSA</span>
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
            <div class="flex items-baseline justify-between">
              <div class="flex items-baseline gap-2">
                <span class="font-display text-4xl leading-none">${formatScore(item.overallScore)}</span>
                <span class="font-mono text-[11px] text-ink-soft">/ 10.0 OVERALL</span>
              </div>
              <a href="/add.html?movieId=${encodeURIComponent(m.id)}" class="font-mono text-[10px] font-bold uppercase underline hover:text-burst">
                + Lensa
              </a>
            </div>
            <div class="flex flex-wrap gap-1.5">
              ${lensPills}
            </div>
          </div>
        </div>

        <a href="/view.html?id=${encodeURIComponent(m.id)}" class="px-4 py-2.5 bg-dim border-t border-ink font-mono text-[10px] font-bold uppercase flex items-center justify-between hover:bg-obsidian hover:text-white transition-colors">
          <span>BUKA DOSSIER FILM</span>
          <span>→</span>
        </a>
      </article>
    `;
  }).join('');
}

function renderCategoryCards(reviews) {
  const cat = getCategory(activeLens);

  gridEl.innerHTML = reviews.map((r, idx) => {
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
            <span>${cat.code} // ${escapeHtml(cat.shortName)}</span>
            <span>${m.year || 'TBA'} · BIAS ${biasLabel}</span>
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
          <span>LIHAT DOSSIER ${escapeHtml(cat.shortName)}</span>
          <span>→</span>
        </a>
      </article>
    `;
  }).join('');
}

function render() {
  renderLensTabs();
  const filtered = getFilteredReviews();

  if (activeLens === 'overall') {
    const grouped = sortItems(groupOverallMovies(filtered), true);
    updateHeaderTheme(grouped.length);

    if (grouped.length === 0) {
      gridEl.classList.add('hidden');
      emptyEl.classList.remove('hidden');
      emptyText.textContent = searchQuery
        ? `Tidak ada film yang cocok dengan kata kunci "${searchQuery}".`
        : 'Library kamu masih kosong. Mulai tambahkan review film pertamamu sekarang!';
      emptyCta.href = '/add.html';
      emptyCta.textContent = '+ Tambah Review Pertama';
    } else {
      emptyEl.classList.add('hidden');
      gridEl.classList.remove('hidden');
      renderOverallCards(grouped);
    }
    return;
  }

  const cat = getCategory(activeLens);
  const catReviews = sortItems(filtered.filter((r) => r.category_slug === activeLens), false);
  updateHeaderTheme(catReviews.length);

  if (catReviews.length === 0) {
    gridEl.classList.add('hidden');
    emptyEl.classList.remove('hidden');
    emptyText.textContent = searchQuery
      ? `Tidak ada review ${cat.name} yang cocok dengan "${searchQuery}".`
      : `Belum ada review di kategori ${cat.name}. Tambahkan film dengan lensa ${cat.shortName}!`;
    emptyCta.href = `/add.html?category=${encodeURIComponent(cat.slug)}`;
    emptyCta.textContent = `+ Tambah Review ${cat.shortName}`;
  } else {
    emptyEl.classList.add('hidden');
    gridEl.classList.remove('hidden');
    renderCategoryCards(catReviews);
  }
}

searchInput.addEventListener('input', () => {
  searchQuery = searchInput.value.trim();
  render();
});

sortSelect.addEventListener('change', () => {
  sortBy = sortSelect.value;
  render();
});

statusSelect.addEventListener('change', () => {
  statusFilter = statusSelect.value;
  render();
});

async function init() {
  await renderNavbar({ active: 'library' });
  currentUser = await AuthService.requireAuth('/login.html');
  if (!currentUser) return;

  try {
    categories = await CategoryService.getAll();
    const params = new URLSearchParams(window.location.search);
    const paramLens = params.get('lens');
    if (paramLens && categories.some((c) => c.slug === paramLens)) {
      activeLens = paramLens;
    }

    allReviews = await MovieService.getUserReviews(currentUser.id);
    loadingEl.classList.add('hidden');
    render();
  } catch (err) {
    loadingEl.classList.add('hidden');
    showToast(err.message || 'Gagal memuat koleksi film.', 'error');
  }
}

init();
