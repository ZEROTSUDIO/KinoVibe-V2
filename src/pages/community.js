import '../styles/main.css';
import { CategoryService } from '../services/category.service.js';
import { CommunityService } from '../services/community.service.js';
import { getTierForScore, formatScore } from '../utils/scoring.js';
import { renderNavbar, renderPagination, showToast, escapeHtml } from '../utils/ui.js';

let categories = [];
let allPublicReviews = [];
let activeCategory = 'all'; // 'all' | category_slug
let feedMode = 'recent'; // 'recent' | 'stier' | 'top'
let activeTag = '';
let searchQuery = '';
let currentPage = 1;
let pageSize = 12;

// DOM
const stackedHeader = document.getElementById('communityStackedHeader');
const headerTag = document.getElementById('communityHeaderTag');
const headerTitle = document.getElementById('communityHeaderTitle');
const statsPill = document.getElementById('communityStatsPill');
const categoryTabs = document.getElementById('communityCategoryTabs');
const feedModeBtns = document.querySelectorAll('[data-feed-mode]');
const searchInput = document.getElementById('communitySearchInput');
const tagBar = document.getElementById('communityTagBar');
const loadingEl = document.getElementById('communityLoading');
const emptyEl = document.getElementById('communityEmpty');
const emptyText = document.getElementById('communityEmptyText');
const resetBtn = document.getElementById('communityResetBtn');
const gridEl = document.getElementById('communityGrid');
const paginationEl = document.getElementById('communityPagination');

function getCategory(slug) {
  return categories.find((c) => c.slug === slug) || categories[0];
}

function formatShortDate(isoStr) {
  if (!isoStr) return '';
  try {
    const d = new Date(isoStr);
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  } catch {
    return '';
  }
}

function renderAvatar(author) {
  const raw = (author?.avatar_url || '').trim();
  const name = author?.display_name || author?.username || 'C';
  const initials = name.slice(0, 2).toUpperCase();

  if (raw && (raw.startsWith('http://') || raw.startsWith('https://'))) {
    return `<img src="${escapeHtml(raw)}" alt="${escapeHtml(name)}" class="w-7 h-7 object-cover border-[1.5px] border-ink shrink-0 bg-obsidian" />`;
  }
  if (raw && raw.length <= 4) {
    // Emoji preset
    return `<span class="w-7 h-7 flex items-center justify-center border-[1.5px] border-ink bg-paper text-sm shrink-0">${escapeHtml(raw)}</span>`;
  }
  return `<span class="w-7 h-7 flex items-center justify-center border-[1.5px] border-ink bg-obsidian text-white font-mono text-[10px] font-bold shrink-0">${escapeHtml(initials)}</span>`;
}

function renderCategoryTabs() {
  const counts = {};
  for (const r of allPublicReviews) {
    counts[r.category_slug] = (counts[r.category_slug] || 0) + 1;
  }

  const allActive = activeCategory === 'all';
  categoryTabs.innerHTML = [
    `<button type="button" data-cat-tab="all" class="lens-tab ${allActive ? 'is-active' : ''}" style="--lens-accent:#0A0812; --lens-ink:#FFFFFF;">
      <span class="lens-tab-dot" style="background:#D4A318;"></span>
      <span>ALL COLLECTIONS</span>
      <span class="px-1.5 py-0.5 text-[10px] border border-current opacity-85">${allPublicReviews.length}</span>
    </button>`,
    ...categories.map((cat) => {
      const isActive = activeCategory === cat.slug;
      const cnt = counts[cat.slug] || 0;
      return `
        <button type="button" data-cat-tab="${cat.slug}" class="lens-tab ${isActive ? 'is-active' : ''}" style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
          <span class="lens-tab-dot"></span>
          <span>${cat.code} · ${escapeHtml(cat.shortName)}</span>
          <span class="px-1.5 py-0.5 text-[10px] border border-current opacity-85">${cnt}</span>
        </button>
      `;
    })
  ].join('');

  categoryTabs.querySelectorAll('[data-cat-tab]').forEach((btn) => {
    btn.addEventListener('click', () => {
      activeCategory = btn.dataset.catTab;
      currentPage = 1;
      const url = new URL(window.location.href);
      if (activeCategory === 'all') url.searchParams.delete('cat');
      else url.searchParams.set('cat', activeCategory);
      window.history.replaceState({}, '', url.toString());
      render();
    });
  });
}

function renderTopTags(scopedReviews) {
  const tagCounts = new Map();
  for (const r of scopedReviews) {
    for (const rawTag of (r.tags || [])) {
      const t = String(rawTag).trim().toLowerCase();
      if (t) tagCounts.set(t, (tagCounts.get(t) || 0) + 1);
    }
  }

  const topTags = [...tagCounts.entries()]
    .sort((a, b) => b[1] - a[1])
    .slice(0, 12);

  if (topTags.length === 0) {
    tagBar.classList.add('hidden');
    return;
  }

  tagBar.classList.remove('hidden');
  tagBar.innerHTML = [
    `<span class="font-mono text-[10px] font-bold uppercase text-ink-soft mr-1">TAGS:</span>`,
    `<button type="button" data-tag-filter="" class="px-2 py-1 border-[1.5px] border-ink font-mono text-[10px] font-bold uppercase transition-colors ${!activeTag ? 'bg-obsidian text-white' : 'bg-paper hover:bg-dim'}">All</button>`,
    ...topTags.map(([tag, cnt]) => {
      const isActive = activeTag === tag;
      return `
        <button type="button" data-tag-filter="${escapeHtml(tag)}" class="px-2 py-1 border-[1.5px] border-ink font-mono text-[10px] font-bold uppercase transition-colors ${isActive ? 'bg-gold text-ink shadow-[2px_2px_0_#0A090D]' : 'bg-paper hover:bg-dim'}">
          #${escapeHtml(tag)} <span class="opacity-65">${cnt}</span>
        </button>
      `;
    })
  ].join('');

  tagBar.querySelectorAll('[data-tag-filter]').forEach((btn) => {
    btn.addEventListener('click', () => {
      activeTag = btn.dataset.tagFilter;
      currentPage = 1;
      render();
    });
  });
}

function updateHeaderAndStats(filteredCount) {
  const uniqueAuthors = new Set(allPublicReviews.map((r) => r.user_id)).size;

  if (activeCategory === 'all') {
    stackedHeader.style.setProperty('--lens-accent', '#E8631F');
    stackedHeader.style.setProperty('--lens-ink', '#FFFFFF');
    headerTag.textContent = 'PUBLIC DISPATCH // ALL COLLECTIONS';
    headerTitle.textContent = 'COMMUNITY FEED';
    statsPill.innerHTML = `<span class="status-dot"></span><span>${filteredCount} REVIEWS · ${uniqueAuthors} ${uniqueAuthors === 1 ? 'REVIEWER' : 'REVIEWERS'}</span>`;
  } else {
    const cat = getCategory(activeCategory);
    stackedHeader.style.setProperty('--lens-accent', cat.accent);
    stackedHeader.style.setProperty('--lens-ink', cat.accentInk);
    headerTag.textContent = `COMMUNITY // COLLECTION ${cat.code} · ${cat.metrics.map((m) => m.label).join(' · ')}`;
    headerTitle.textContent = `${cat.name.toUpperCase()} FEED`;
    statsPill.innerHTML = `<span class="status-dot" style="background:${cat.accent};"></span><span>${filteredCount} PUBLIC ${cat.shortName.toUpperCase()} REVIEWS</span>`;
  }
}

function render() {
  renderCategoryTabs();

  // 1. Category scope
  const categoryScoped = activeCategory === 'all'
    ? allPublicReviews
    : allPublicReviews.filter((r) => r.category_slug === activeCategory);

  renderTopTags(categoryScoped);

  // 2. Feed mode, tag, & search filters
  let filtered = categoryScoped.filter((r) => {
    if (feedMode === 'stier' && Number(r.final_score) < 9.0) return false;
    if (activeTag) {
      const hasTag = (r.tags || []).some((t) => String(t).trim().toLowerCase() === activeTag);
      if (!hasTag) return false;
    }
    if (searchQuery) {
      const q = searchQuery.toLowerCase();
      const titleMatch = (r.movie?.title || '').toLowerCase().includes(q);
      const textMatch = (r.review_text || '').toLowerCase().includes(q);
      const tagMatch = (r.tags || []).some((t) => String(t).toLowerCase().includes(q));
      const authorName = (r.author?.display_name || '').toLowerCase();
      const authorUser = (r.author?.username || '').toLowerCase();
      if (!titleMatch && !textMatch && !tagMatch && !authorName.includes(q) && !authorUser.includes(q)) {
        return false;
      }
    }
    return true;
  });

  // 3. Sort based on feedMode
  filtered = [...filtered].sort((a, b) => {
    if (feedMode === 'top' || feedMode === 'stier') {
      const scoreDiff = Number(b.final_score) - Number(a.final_score);
      if (scoreDiff !== 0) return scoreDiff;
    }
    return (b.updated_at || b.created_at || '').localeCompare(a.updated_at || a.created_at || '');
  });

  updateHeaderAndStats(filtered.length);

  if (filtered.length === 0) {
    gridEl.classList.add('hidden');
    paginationEl.classList.add('hidden');
    emptyEl.classList.remove('hidden');
    emptyText.textContent = searchQuery || activeTag || feedMode === 'stier'
      ? 'No public reviews matched your active filters. Try clearing search or switching mode.'
      : 'No public reviews have been posted in this collection yet.';
    return;
  }

  emptyEl.classList.add('hidden');
  gridEl.classList.remove('hidden');

  const effectiveSize = pageSize === 'all' ? filtered.length : pageSize;
  const totalPages = Math.max(1, Math.ceil(filtered.length / effectiveSize));
  if (currentPage > totalPages) currentPage = totalPages;
  const start = (currentPage - 1) * effectiveSize;
  const paged = filtered.slice(start, start + effectiveSize);

  const activeAccent = activeCategory === 'all' ? '#0A0812' : getCategory(activeCategory).accent;
  const activeAccentInk = activeCategory === 'all' ? '#FFFFFF' : getCategory(activeCategory).accentInk;

  gridEl.innerHTML = paged.map((r, idx) => {
    const m = r.movie;
    const cat = getCategory(r.category_slug);
    const tier = getTierForScore(r.final_score);
    const tilt = idx % 2 === 0 ? '-0.5deg' : '0.5deg';

    const author = r.author || {};
    const authorLabel = author.display_name || author.username || 'Cinephile';
    const authorHandle = author.username ? `@${author.username}` : '';
    const profileHref = author.username
      ? `/profile.html?u=${encodeURIComponent(author.username)}`
      : `/profile.html?id=${encodeURIComponent(r.user_id)}`;

    const dossierHref = `/view.html?id=${encodeURIComponent(m.id)}&lens=${encodeURIComponent(cat.slug)}&u=${encodeURIComponent(r.user_id)}`;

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
    const shortExcerpt = excerpt.length > 120 ? `${excerpt.slice(0, 120)}…` : excerpt;

    return `
      <article class="card-tilty flex flex-col justify-between overflow-hidden" style="--r:${tilt}; --lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
        <div>
          <!-- Category Bar -->
          <div class="title-bar" style="background:${cat.accent}; color:${cat.accentInk}; border-bottom:1.5px solid #0A090D;">
            <span>${cat.code} // ${escapeHtml(cat.shortName)}</span>
            <span>${formatShortDate(r.updated_at || r.created_at)}</span>
          </div>

          <!-- Poster / Backdrop Banner -->
          <a href="${dossierHref}" class="block relative h-40 bg-obsidian border-b-[1.5px] border-ink overflow-hidden group">
            ${m.backdrop_url || m.poster_url
              ? `<img src="${escapeHtml(m.backdrop_url || m.poster_url)}" alt="${escapeHtml(m.title)}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" />`
              : `<div class="w-full h-full flex items-center justify-center font-mono text-xs text-white/40">NO IMAGE</div>`
            }
            <div class="absolute inset-0 bg-gradient-to-t from-obsidian/90 via-obsidian/20 to-transparent"></div>
            <div class="absolute bottom-3 left-4 right-4 flex items-end justify-between gap-2">
              <div class="min-w-0">
                <h3 class="font-display text-2xl text-white uppercase leading-tight drop-shadow truncate">${escapeHtml(m.title)}</h3>
                <div class="font-mono text-[10px] text-white/70">${m.year || 'TBA'}</div>
              </div>
              <div class="tier-stamp shrink-0" style="background:${tier.color}; color:${tier.ink};">${tier.label}</div>
            </div>
          </a>

          <!-- Reviewer Attribution Strip -->
          <div class="px-4 py-2 bg-dim border-b border-ink flex items-center justify-between gap-2">
            <a href="${profileHref}" class="flex items-center gap-2 min-w-0 group">
              ${renderAvatar(author)}
              <div class="min-w-0">
                <div class="font-mono text-[11px] font-bold text-ink truncate group-hover:underline">${escapeHtml(authorLabel)}</div>
                ${authorHandle ? `<div class="font-mono text-[9px] text-ink-soft truncate">${escapeHtml(authorHandle)}</div>` : ''}
              </div>
            </a>
            <span class="font-display text-2xl leading-none shrink-0" style="color:${cat.accent === '#D4A318' ? '#0A090D' : cat.accent};">
              ${formatScore(r.final_score)}
            </span>
          </div>

          <!-- Metrics & Excerpt -->
          <div class="p-4 space-y-3">
            <div class="grid grid-cols-2 gap-1.5">
              ${metricChips}
            </div>
            ${shortExcerpt ? `<p class="font-body text-xs text-ink-soft leading-relaxed border-l-2 pl-2.5" style="border-color:${cat.accent};">"${escapeHtml(shortExcerpt)}"</p>` : ''}
          </div>
        </div>

        <a href="${dossierHref}" class="px-4 py-2.5 bg-obsidian text-white font-mono text-[10px] font-bold uppercase flex items-center justify-between hover:opacity-90 transition-opacity">
          <span>OPEN REVIEW DOSSIER</span>
          <span>→</span>
        </a>
      </article>
    `;
  }).join('');

  renderPagination(paginationEl, {
    page: currentPage,
    pageSize,
    totalItems: filtered.length,
    accent: activeAccent,
    accentInk: activeAccentInk,
    onPageChange: (nextPage) => {
      currentPage = nextPage;
      render();
      gridEl.scrollIntoView({ behavior: 'smooth', block: 'start' });
    },
    onPageSizeChange: (nextSize) => {
      pageSize = nextSize;
      currentPage = 1;
      render();
    }
  });
}

// Wire controls
feedModeBtns.forEach((btn) => {
  btn.addEventListener('click', () => {
    feedMode = btn.dataset.feedMode;
    currentPage = 1;
    feedModeBtns.forEach((b) => b.classList.toggle('is-active', b.dataset.feedMode === feedMode));
    render();
  });
});

searchInput.addEventListener('input', () => {
  searchQuery = searchInput.value.trim();
  currentPage = 1;
  render();
});

resetBtn.addEventListener('click', () => {
  activeCategory = 'all';
  feedMode = 'recent';
  activeTag = '';
  searchQuery = '';
  currentPage = 1;
  searchInput.value = '';
  feedModeBtns.forEach((b) => b.classList.toggle('is-active', b.dataset.feedMode === 'recent'));
  render();
});

async function init() {
  await renderNavbar({ active: 'community' });

  try {
    categories = await CategoryService.getAll();
    const params = new URLSearchParams(window.location.search);
    const paramCat = params.get('cat') || params.get('category');
    if (paramCat && categories.some((c) => c.slug === paramCat)) {
      activeCategory = paramCat;
    }

    allPublicReviews = await CommunityService.getPublicFeed();
    loadingEl.classList.add('hidden');
    render();
  } catch (err) {
    loadingEl.classList.add('hidden');
    showToast(err.message || 'Failed to load Community Feed.', 'error');
  }
}

init();
