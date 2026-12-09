import '../styles/main.css';
import { AuthService } from '../services/auth.service.js';
import { CategoryService } from '../services/category.service.js';
import { ProfileService } from '../services/profile.service.js';
import { calcOverallScore, getTierForScore, formatScore } from '../utils/scoring.js';
import { renderTierList } from '../utils/tierlist.js';
import { SOCIAL_PLATFORMS, AVATAR_EMOJI_PRESETS, normalizeSocialLink } from '../utils/socials.js';
import { renderNavbar, renderPagination, showToast, escapeHtml } from '../utils/ui.js';

let currentUser = null;
let profile = null;
let isOwner = false;
let categories = [];
let reviews = [];

let activeCategorySlug = 'all';
let activeTab = 'reviews'; // 'reviews' | 'tiers'
let searchQuery = '';
let currentPage = 1;
let pageSize = 12;

// DOM
const loadingEl = document.getElementById('profileLoading');
const errorEl = document.getElementById('profileError');
const errorMsg = document.getElementById('profileErrorMsg');
const contentEl = document.getElementById('profileContent');

const accentTopBar = document.getElementById('profileAccentTopBar');
const avatarFrame = document.getElementById('profileAvatarFrame');
const favBadge = document.getElementById('profileFavBadge');
const handleTag = document.getElementById('profileHandleTag');
const displayNameEl = document.getElementById('profileDisplayName');
const bioEl = document.getElementById('profileBio');
const socialsBar = document.getElementById('profileSocialsBar');
const shareProfileBtn = document.getElementById('shareProfileBtn');
const editProfileBtn = document.getElementById('editProfileBtn');

const statTotalReviews = document.getElementById('statTotalReviews');
const statUniqueFilms = document.getElementById('statUniqueFilms');
const statAvgScore = document.getElementById('statAvgScore');
const statSTierCount = document.getElementById('statSTierCount');
const collectionStrip = document.getElementById('profileCollectionStrip');
const clearCatBtn = document.getElementById('profileClearCatBtn');

const tabReviewsBtn = document.getElementById('tabProfileReviews');
const tabTiersBtn = document.getElementById('tabProfileTiers');
const searchInput = document.getElementById('profileSearchInput');
const reviewsEmpty = document.getElementById('profileReviewsEmpty');
const reviewsGrid = document.getElementById('profileReviewsGrid');
const paginationEl = document.getElementById('profilePagination');
const tierListRoot = document.getElementById('profileTierListRoot');

// Edit Modal DOM
const editModal = document.getElementById('editProfileModal');
const closeEditBtn = document.getElementById('closeEditProfileBtn');
const cancelEditBtn = document.getElementById('cancelEditProfileBtn');
const editForm = document.getElementById('editProfileForm');
const editAvatarPreview = document.getElementById('editAvatarPreview');
const editAvatarInput = document.getElementById('editAvatarInput');
const avatarEmojiGrid = document.getElementById('avatarEmojiGrid');
const editDisplayNameInput = document.getElementById('editDisplayNameInput');
const editUsernameInput = document.getElementById('editUsernameInput');
const editFavCategorySelect = document.getElementById('editFavCategorySelect');
const editBioInput = document.getElementById('editBioInput');
const editSocialsFields = document.getElementById('editSocialsFields');
const saveProfileBtn = document.getElementById('saveProfileBtn');

function getCategory(slug) {
  return categories.find((c) => c.slug === slug) || categories[0];
}

function showError(msg) {
  loadingEl.classList.add('hidden');
  contentEl.classList.add('hidden');
  errorEl.classList.remove('hidden');
  errorMsg.textContent = msg;
}

function renderAvatarContent(rawUrl, displayName, sizeClass = 'text-5xl') {
  const val = String(rawUrl || '').trim();
  const initials = (displayName || 'KV').slice(0, 2).toUpperCase();

  if (val && (val.startsWith('http://') || val.startsWith('https://'))) {
    return `<img src="${escapeHtml(val)}" alt="${escapeHtml(displayName)}" class="w-full h-full object-cover" />`;
  }
  if (val && val.length <= 4) {
    return `<span class="${sizeClass} leading-none select-none">${escapeHtml(val)}</span>`;
  }
  return `<div class="w-full h-full bg-obsidian text-white flex items-center justify-center font-display ${sizeClass}">${escapeHtml(initials)}</div>`;
}

function renderHeader() {
  const favCat = getCategory(profile.favorite_category || 'blockbuster');
  const displayName = profile.display_name || profile.username || 'Cinephile';

  document.title = `${displayName} — KinoVibe Profile`;

  accentTopBar.style.background = favCat.accent;
  avatarFrame.style.boxShadow = `6px 6px 0 ${favCat.accent}`;
  avatarFrame.innerHTML = renderAvatarContent(profile.avatar_url, displayName, 'text-5xl');

  favBadge.textContent = `FAV: ${favCat.shortName.toUpperCase()}`;
  favBadge.style.setProperty('--lens-accent', favCat.accent);
  favBadge.style.setProperty('--lens-ink', favCat.accentInk);

  if (profile.username) {
    handleTag.textContent = `@${profile.username}`;
    handleTag.classList.remove('hidden');
  } else {
    handleTag.classList.add('hidden');
  }

  displayNameEl.textContent = displayName;
  bioEl.textContent = profile.bio || (isOwner ? 'No bio yet — click Edit Profile to add your film taste tagline and social links.' : 'KinoVibe Multi-Lens Cinephile.');

  // Social badges
  const socials = profile.socials || {};
  const badges = SOCIAL_PLATFORMS
    .map((p) => normalizeSocialLink(p.key, socials[p.key]))
    .filter(Boolean);

  socialsBar.innerHTML = badges.map((s) => `
    <a
      href="${escapeHtml(s.url)}"
      target="_blank"
      rel="noopener noreferrer"
      class="inline-flex items-center gap-1.5 px-2.5 py-1 border-[1.5px] border-white/30 font-mono text-[10px] font-bold uppercase hover:-translate-y-0.5 transition-transform"
      style="background:${s.bg}; color:${s.ink};"
    >
      <span>${escapeHtml(s.label)}</span>
      <span>↗</span>
    </a>
  `).join('');

  if (isOwner) {
    editProfileBtn.classList.remove('hidden');
  }
}

function renderStatsAndBreakdown() {
  const uniqueMovieIds = new Set(reviews.map((r) => r.movie_id));
  const avg = reviews.length > 0 ? calcOverallScore(reviews) : 0;
  const sTierCount = reviews.filter((r) => Number(r.final_score) >= 9.0).length;

  statTotalReviews.textContent = String(reviews.length);
  statUniqueFilms.textContent = String(uniqueMovieIds.size);
  statAvgScore.textContent = formatScore(avg);
  statSTierCount.textContent = String(sTierCount);

  clearCatBtn.classList.toggle('hidden', activeCategorySlug === 'all');

  collectionStrip.innerHTML = categories.map((cat) => {
    const catRevs = reviews.filter((r) => r.category_slug === cat.slug);
    const catAvg = catRevs.length > 0 ? calcOverallScore(catRevs) : null;
    const isActive = activeCategorySlug === cat.slug;

    return `
      <button
        type="button"
        data-prof-cat="${cat.slug}"
        class="text-left border-2 border-ink overflow-hidden transition-all ${isActive ? '-translate-y-1 shadow-[5px_5px_0_#0A090D]' : 'bg-paper hover:-translate-y-0.5 shadow-[3px_3px_0_#0A090D]'}"
        style="${isActive ? `background:${cat.accent}; color:${cat.accentInk};` : ''}"
      >
        <div
          class="px-3 py-1.5 font-mono text-[10px] font-bold uppercase flex items-center justify-between border-b-[1.5px] border-ink"
          style="background:${cat.accent}; color:${cat.accentInk};"
        >
          <span>${cat.code} · ${escapeHtml(cat.shortName)}</span>
          <span>${catRevs.length}</span>
        </div>
        <div class="p-3 flex items-baseline justify-between">
          <span class="font-display text-2xl leading-none">${catAvg !== null ? formatScore(catAvg) : '—'}</span>
          <span class="font-mono text-[9px] uppercase opacity-75">AVG SCORE</span>
        </div>
      </button>
    `;
  }).join('');

  collectionStrip.querySelectorAll('[data-prof-cat]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const slug = btn.dataset.profCat;
      activeCategorySlug = activeCategorySlug === slug ? 'all' : slug;
      currentPage = 1;
      renderStatsAndBreakdown();
      renderShowcase();
    });
  });
}

function getScopedReviews() {
  return reviews.filter((r) => {
    if (activeCategorySlug !== 'all' && r.category_slug !== activeCategorySlug) return false;
    if (searchQuery) {
      const q = searchQuery.toLowerCase();
      const titleMatch = (r.movie?.title || '').toLowerCase().includes(q);
      const tagMatch = (r.tags || []).some((t) => String(t).toLowerCase().includes(q));
      if (!titleMatch && !tagMatch) return false;
    }
    return true;
  });
}

function renderShowcase() {
  const scoped = getScopedReviews();
  const displayName = profile.display_name || profile.username || 'Cinephile';

  if (activeTab === 'tiers') {
    reviewsGrid.classList.add('hidden');
    paginationEl.classList.add('hidden');
    reviewsEmpty.classList.add('hidden');
    tierListRoot.classList.remove('hidden');

    if (activeCategorySlug === 'all') {
      // Group by movie for Overall Tier List
      const map = new Map();
      for (const r of scoped) {
        if (!map.has(r.movie_id)) map.set(r.movie_id, { movie: r.movie, list: [] });
        map.get(r.movie_id).list.push(r);
      }
      const items = [...map.values()].map((g) => ({
        movieId: g.movie.id,
        title: g.movie.title,
        year: g.movie.year,
        posterUrl: g.movie.poster_url,
        score: calcOverallScore(g.list),
        href: `/view.html?id=${encodeURIComponent(g.movie.id)}&u=${encodeURIComponent(profile.id)}`,
        metaLabel: g.list.length > 1 ? `${g.list.length} LENSES` : ''
      }));

      renderTierList(tierListRoot, items, {
        title: `${displayName}'S OVERALL TIER LIST`,
        subtitle: profile.username ? `@${profile.username} · ALL COLLECTIONS` : 'ALL COLLECTIONS COMBINED',
        accent: '#D4A318',
        accentInk: '#0A090D'
      });
    } else {
      const cat = getCategory(activeCategorySlug);
      const items = scoped.map((r) => ({
        movieId: r.movie.id,
        title: r.movie.title,
        year: r.movie.year,
        posterUrl: r.movie.poster_url,
        score: Number(r.final_score || 0),
        href: `/view.html?id=${encodeURIComponent(r.movie.id)}&lens=${encodeURIComponent(cat.slug)}&u=${encodeURIComponent(profile.id)}`
      }));

      renderTierList(tierListRoot, items, {
        title: `${displayName}'S ${cat.shortName.toUpperCase()} TIER LIST`,
        subtitle: `COLLECTION ${cat.code} · S–F RANKING`,
        accent: cat.accent,
        accentInk: cat.accentInk
      });
    }
    return;
  }

  // Reviews Grid View
  tierListRoot.classList.add('hidden');

  if (scoped.length === 0) {
    reviewsGrid.classList.add('hidden');
    paginationEl.classList.add('hidden');
    reviewsEmpty.classList.remove('hidden');
    return;
  }

  reviewsEmpty.classList.add('hidden');
  reviewsGrid.classList.remove('hidden');

  const effectiveSize = pageSize === 'all' ? scoped.length : pageSize;
  const totalPages = Math.max(1, Math.ceil(scoped.length / effectiveSize));
  if (currentPage > totalPages) currentPage = totalPages;
  const start = (currentPage - 1) * effectiveSize;
  const paged = scoped.slice(start, start + effectiveSize);

  const activeCatObj = activeCategorySlug === 'all' ? null : getCategory(activeCategorySlug);

  reviewsGrid.innerHTML = paged.map((r, idx) => {
    const m = r.movie;
    const cat = getCategory(r.category_slug);
    const tier = getTierForScore(r.final_score);
    const tilt = idx % 2 === 0 ? '-0.5deg' : '0.5deg';
    const dossierHref = `/view.html?id=${encodeURIComponent(m.id)}&lens=${encodeURIComponent(cat.slug)}&u=${encodeURIComponent(profile.id)}`;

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
    const shortExcerpt = excerpt.length > 100 ? `${excerpt.slice(0, 100)}…` : excerpt;

    return `
      <article class="card-tilty flex flex-col justify-between overflow-hidden" style="--r:${tilt}; --lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
        <div>
          <div class="title-bar" style="background:${cat.accent}; color:${cat.accentInk}; border-bottom:1.5px solid #0A090D;">
            <span>${cat.code} // ${escapeHtml(cat.shortName)}</span>
            <span>${m.year || 'TBA'}</span>
          </div>

          <a href="${dossierHref}" class="block relative h-36 bg-obsidian border-b-[1.5px] border-ink overflow-hidden group">
            ${m.backdrop_url || m.poster_url
              ? `<img src="${escapeHtml(m.backdrop_url || m.poster_url)}" alt="${escapeHtml(m.title)}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" />`
              : `<div class="w-full h-full flex items-center justify-center font-mono text-xs text-white/40">NO IMAGE</div>`
            }
            <div class="absolute inset-0 bg-gradient-to-t from-obsidian/90 via-obsidian/20 to-transparent"></div>
            <div class="absolute bottom-2.5 left-3.5 right-3.5 flex items-end justify-between gap-2">
              <h3 class="font-display text-xl text-white uppercase leading-tight drop-shadow truncate">${escapeHtml(m.title)}</h3>
              <div class="tier-stamp shrink-0" style="background:${tier.color}; color:${tier.ink};">${tier.label}</div>
            </div>
          </a>

          <div class="p-4 space-y-3">
            <div class="flex items-baseline gap-2">
              <span class="font-display text-3xl leading-none" style="color:${cat.accent === '#D4A318' ? '#0A090D' : cat.accent};">${formatScore(r.final_score)}</span>
              <span class="font-mono text-[10px] text-ink-soft">BASE ${formatScore(r.base_score)}</span>
            </div>
            <div class="grid grid-cols-2 gap-1.5">
              ${metricChips}
            </div>
            ${shortExcerpt ? `<p class="font-body text-xs text-ink-soft leading-relaxed border-l-2 pl-2.5" style="border-color:${cat.accent};">"${escapeHtml(shortExcerpt)}"</p>` : ''}
          </div>
        </div>

        <a href="${dossierHref}" class="px-4 py-2.5 bg-obsidian text-white font-mono text-[10px] font-bold uppercase flex items-center justify-between hover:opacity-90">
          <span>OPEN REVIEW DOSSIER</span>
          <span>→</span>
        </a>
      </article>
    `;
  }).join('');

  renderPagination(paginationEl, {
    page: currentPage,
    pageSize,
    totalItems: scoped.length,
    accent: activeCatObj ? activeCatObj.accent : '#0A0812',
    accentInk: activeCatObj ? activeCatObj.accentInk : '#FFFFFF',
    onPageChange: (nextPage) => {
      currentPage = nextPage;
      renderShowcase();
      reviewsGrid.scrollIntoView({ behavior: 'smooth', block: 'start' });
    },
    onPageSizeChange: (nextSize) => {
      pageSize = nextSize;
      currentPage = 1;
      renderShowcase();
    }
  });
}

// ─── Edit Profile Modal ───────────────────────────────────────────────
function openEditModal() {
  if (!isOwner || !profile) return;

  editDisplayNameInput.value = profile.display_name || '';
  editUsernameInput.value = profile.username || '';
  editBioInput.value = profile.bio || '';
  editAvatarInput.value = profile.avatar_url || '';

  editFavCategorySelect.innerHTML = categories.map((c) => `
    <option value="${escapeHtml(c.slug)}" ${c.slug === (profile.favorite_category || 'blockbuster') ? 'selected' : ''}>
      ${c.code} · ${escapeHtml(c.name)}
    </option>
  `).join('');

  avatarEmojiGrid.innerHTML = AVATAR_EMOJI_PRESETS.map((emoji) => `
    <button
      type="button"
      data-emoji-preset="${emoji}"
      class="w-9 h-9 bg-paper border-[1.5px] border-ink hover:-translate-y-0.5 hover:shadow-[2px_2px_0_#0A090D] transition-all text-lg flex items-center justify-center"
    >${emoji}</button>
  `).join('');

  avatarEmojiGrid.querySelectorAll('[data-emoji-preset]').forEach((btn) => {
    btn.addEventListener('click', () => {
      editAvatarInput.value = btn.dataset.emojiPreset;
      updateEditAvatarPreview();
    });
  });

  const socials = profile.socials || {};
  editSocialsFields.innerHTML = SOCIAL_PLATFORMS.map((p) => `
    <div>
      <label for="social-${p.key}" class="block font-mono text-[10px] font-bold uppercase text-ink-soft mb-1">
        ${escapeHtml(p.label)}
      </label>
      <input
        id="social-${p.key}"
        data-social-key="${p.key}"
        type="text"
        value="${escapeHtml(socials[p.key] || '')}"
        placeholder="${escapeHtml(p.placeholder)}"
        class="input-brutal w-full py-1.5 text-xs"
      />
    </div>
  `).join('');

  updateEditAvatarPreview();
  editModal.classList.remove('hidden');
}

function closeEditModal() {
  editModal.classList.add('hidden');
}

function updateEditAvatarPreview() {
  const name = editDisplayNameInput.value.trim() || profile?.display_name || 'KV';
  editAvatarPreview.innerHTML = renderAvatarContent(editAvatarInput.value, name, 'text-3xl');
}

editAvatarInput.addEventListener('input', updateEditAvatarPreview);
editDisplayNameInput.addEventListener('input', updateEditAvatarPreview);
editProfileBtn.addEventListener('click', openEditModal);
closeEditBtn.addEventListener('click', closeEditModal);
cancelEditBtn.addEventListener('click', closeEditModal);
editModal.addEventListener('click', (e) => {
  if (e.target === editModal) closeEditModal();
});
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && !editModal.classList.contains('hidden')) closeEditModal();
});

editForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  if (!isOwner || !currentUser) return;

  saveProfileBtn.disabled = true;
  const origLabel = saveProfileBtn.textContent;
  saveProfileBtn.textContent = 'SAVING...';

  try {
    const socialsPayload = {};
    editSocialsFields.querySelectorAll('[data-social-key]').forEach((inp) => {
      const val = inp.value.trim();
      if (val) socialsPayload[inp.dataset.socialKey] = val;
    });

    const updated = await ProfileService.updateOwnProfile(currentUser.id, {
      display_name: editDisplayNameInput.value,
      username: editUsernameInput.value,
      avatar_url: editAvatarInput.value,
      bio: editBioInput.value,
      favorite_category: editFavCategorySelect.value,
      socials: socialsPayload
    });

    profile = updated;
    if (profile.username) {
      window.history.replaceState({}, '', `/profile.html?u=${encodeURIComponent(profile.username)}`);
    }

    renderHeader();
    renderShowcase();
    await renderNavbar({ active: 'profile' });
    closeEditModal();
    showToast('Profile updated successfully!', 'success');
  } catch (err) {
    showToast(err.message || 'Failed to update profile.', 'error');
  } finally {
    saveProfileBtn.disabled = false;
    saveProfileBtn.textContent = origLabel;
  }
});

// Share Profile Link
shareProfileBtn.addEventListener('click', async () => {
  if (!profile) return;
  const sharePath = profile.username
    ? `/profile.html?u=${encodeURIComponent(profile.username)}`
    : `/profile.html?id=${encodeURIComponent(profile.id)}`;
  const fullUrl = `${window.location.origin}${sharePath}`;

  try {
    await navigator.clipboard.writeText(fullUrl);
    showToast('Profile share link copied to clipboard!', 'success');
  } catch {
    showToast(fullUrl, 'info', 5000);
  }
});

// Showcase Controls
tabReviewsBtn.addEventListener('click', () => {
  activeTab = 'reviews';
  tabReviewsBtn.classList.add('is-active');
  tabTiersBtn.classList.remove('is-active');
  renderShowcase();
});

tabTiersBtn.addEventListener('click', () => {
  activeTab = 'tiers';
  tabTiersBtn.classList.add('is-active');
  tabReviewsBtn.classList.remove('is-active');
  renderShowcase();
});

searchInput.addEventListener('input', () => {
  searchQuery = searchInput.value.trim();
  currentPage = 1;
  renderShowcase();
});

clearCatBtn.addEventListener('click', () => {
  activeCategorySlug = 'all';
  currentPage = 1;
  renderStatsAndBreakdown();
  renderShowcase();
});

// Init
async function init() {
  await renderNavbar({ active: 'profile' });

  try {
    currentUser = await AuthService.getCurrentUser().catch(() => null);
    categories = await CategoryService.getAll();

    const params = new URLSearchParams(window.location.search);
    const paramUsername = params.get('u');
    const paramId = params.get('id');

    if (paramUsername) {
      profile = await ProfileService.getByUsername(paramUsername);
    } else if (paramId) {
      profile = await ProfileService.getById(paramId);
    } else if (currentUser) {
      profile = await ProfileService.getById(currentUser.id);
    } else {
      window.location.href = '/login.html?next=%2Fprofile.html';
      return;
    }

    if (!profile) {
      showError('This cinephile profile does not exist.');
      return;
    }

    isOwner = Boolean(currentUser && currentUser.id === profile.id);
    reviews = await ProfileService.getProfileReviews(profile.id, { publicOnly: !isOwner });

    loadingEl.classList.add('hidden');
    contentEl.classList.remove('hidden');

    renderHeader();
    renderStatsAndBreakdown();
    renderShowcase();
  } catch (err) {
    showError(err.message || 'Failed to load profile.');
  }
}

init();
