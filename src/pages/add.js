import '../styles/main.css';
import { AuthService } from '../services/auth.service.js';
import { CategoryService } from '../services/category.service.js';
import { TmdbService } from '../services/tmdb.service.js';
import { MovieService } from '../services/movie.service.js';
import { calcCategoryScores, getTierForScore, formatScore } from '../utils/scoring.js';
import { renderNavbar, showToast, escapeHtml } from '../utils/ui.js';

// State
let currentUser = null;
let categories = [];
let lockedCategory = null;
let metricValues = {};
let biases = [];
let editReviewId = null;
let lockedMovieId = null;
let existingReviewInThisCategoryId = null;

let movieMeta = {
  id: null,
  tmdb_id: null,
  title: '',
  year: null,
  poster_url: '',
  backdrop_url: '',
  overview: '',
  tmdb_genres: [],
  runtime: null
};

// DOM References
const chooseCollectionScreen = document.getElementById('chooseCollectionScreen');
const chooseCollectionGrid = document.getElementById('chooseCollectionGrid');
const formScreen = document.getElementById('formScreen');

const pageStackedHeader = document.getElementById('pageStackedHeader');
const pageModeTag = document.getElementById('pageModeTag');
const pageHeading = document.getElementById('pageHeading');
const backToCollectionBtn = document.getElementById('backToCollectionBtn');
const duplicateCategoryWarning = document.getElementById('duplicateCategoryWarning');

const tmdbSearchWrapper = document.getElementById('tmdbSearchWrapper');
const tmdbSearchInput = document.getElementById('tmdbSearchInput');
const tmdbResultsDropdown = document.getElementById('tmdbResultsDropdown');
const tmdbStatusBadge = document.getElementById('tmdbStatusBadge');
const clearMovieBtn = document.getElementById('clearMovieBtn');
const lockedMovieNotice = document.getElementById('lockedMovieNotice');
const existingLensesBadge = document.getElementById('existingLensesBadge');

const movieTitleInput = document.getElementById('movieTitleInput');
const movieYearInput = document.getElementById('movieYearInput');
const moviePosterInput = document.getElementById('moviePosterInput');
const movieRuntimeInput = document.getElementById('movieRuntimeInput');

const metricsSectionBar = document.getElementById('metricsSectionBar');
const metricsSectionLabel = document.getElementById('metricsSectionLabel');
const dynamicMetricsContainer = document.getElementById('dynamicMetricsContainer');
const biasFormulaHint = document.getElementById('biasFormulaHint');
const biasListContainer = document.getElementById('biasListContainer');
const addBiasBtn = document.getElementById('addBiasBtn');

const reviewTextInput = document.getElementById('reviewTextInput');
const tagsInput = document.getElementById('tagsInput');
const statusSelect = document.getElementById('statusSelect');
const isPublicCheckbox = document.getElementById('isPublicCheckbox');

// Live Preview DOM
const liveDossierCard = document.getElementById('liveDossierCard');
const liveDossierTopBar = document.getElementById('liveDossierTopBar');
const liveLensBadge = document.getElementById('liveLensBadge');
const previewPosterImg = document.getElementById('previewPosterImg');
const previewPosterPlaceholder = document.getElementById('previewPosterPlaceholder');
const previewMovieTitle = document.getElementById('previewMovieTitle');
const previewMovieMeta = document.getElementById('previewMovieMeta');
const previewTmdbGenres = document.getElementById('previewTmdbGenres');
const liveFinalScore = document.getElementById('liveFinalScore');
const liveBaseScore = document.getElementById('liveBaseScore');
const liveBiasTotal = document.getElementById('liveBiasTotal');
const liveTierStamp = document.getElementById('liveTierStamp');
const liveTierDesc = document.getElementById('liveTierDesc');
const liveMetricsBreakdown = document.getElementById('liveMetricsBreakdown');
const submitReviewBtn = document.getElementById('submitReviewBtn');
const deleteReviewBtn = document.getElementById('deleteReviewBtn');
const reviewForm = document.getElementById('reviewForm');

function renderChooseCollectionScreen(movieIdParam = null) {
  chooseCollectionScreen.classList.remove('hidden');
  formScreen.classList.add('hidden');

  chooseCollectionGrid.innerHTML = categories.map((cat) => {
    const href = movieIdParam
      ? `/add.html?category=${encodeURIComponent(cat.slug)}&movieId=${encodeURIComponent(movieIdParam)}`
      : `/add.html?category=${encodeURIComponent(cat.slug)}`;

    return `
      <a
        href="${href}"
        class="panel-offset overflow-hidden flex flex-col justify-between group"
        style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};"
      >
        <div class="title-bar" style="background:${cat.accent}; color:${cat.accentInk}; border-bottom:1.5px solid #0A090D;">
          <span>KOLEKSI ${cat.code}</span>
          <span>PILIH →</span>
        </div>
        <div class="p-5 space-y-2">
          <h2 class="font-display text-3xl uppercase leading-none">${escapeHtml(cat.name)}</h2>
          <p class="font-mono text-[11px] text-ink-soft">${cat.metrics.map((m) => m.label).join(' · ')}</p>
        </div>
      </a>
    `;
  }).join('');
}

function ensureMetricDefaults(cat) {
  for (const m of cat.metrics) {
    if (metricValues[m.key] === undefined) {
      metricValues[m.key] = 7.0;
    }
  }
}

function applyCategoryTheme(cat) {
  document.title = editReviewId
    ? `Edit Review ${cat.shortName} — KinoVibe`
    : `Tambah ke ${cat.name} — KinoVibe`;

  pageStackedHeader.style.setProperty('--lens-accent', cat.accent);
  pageStackedHeader.style.setProperty('--lens-ink', cat.accentInk);
  pageModeTag.textContent = editReviewId
    ? `EDIT REVIEW // KOLEKSI ${cat.code} · ${cat.shortName.toUpperCase()}`
    : `KOLEKSI ${cat.code} // TAMBAH FILM BARU`;
  pageHeading.textContent = editReviewId
    ? `EDIT DI ${cat.shortName.toUpperCase()}`
    : `TAMBAH KE ${cat.name.toUpperCase()}`;

  backToCollectionBtn.href = `/collection.html?cat=${encodeURIComponent(cat.slug)}`;
  backToCollectionBtn.textContent = `← Ke Koleksi ${cat.shortName}`;

  metricsSectionBar.style.background = cat.accent;
  metricsSectionBar.style.color = cat.accentInk;
  metricsSectionBar.style.borderBottom = '1.5px solid #0A090D';
  metricsSectionLabel.textContent = `02 // PENILAIAN METRIK ${cat.shortName.toUpperCase()}`;
  biasFormulaHint.textContent = `(METRIK + BIAS) / ${cat.metrics.length}`;

  liveDossierCard.style.boxShadow = `8px 8px 0 ${cat.accent}`;
  liveDossierTopBar.style.background = cat.accent;
  liveDossierTopBar.style.color = cat.accentInk;
  liveLensBadge.textContent = cat.shortName.toUpperCase();

  submitReviewBtn.style.setProperty('--lens-accent', cat.accent);
  submitReviewBtn.style.setProperty('--lens-ink', cat.accentInk);
  submitReviewBtn.textContent = editReviewId
    ? `PERBARUI REVIEW ${cat.shortName.toUpperCase()} →`
    : `SIMPAN KE ${cat.shortName.toUpperCase()} →`;
}

function renderDynamicMetrics() {
  const cat = lockedCategory;
  ensureMetricDefaults(cat);

  dynamicMetricsContainer.innerHTML = cat.metrics.map((m) => {
    const val = Number(metricValues[m.key] ?? 7.0);
    return `
      <div class="p-4 border-[1.5px] border-ink bg-dim/50 space-y-2.5" style="--lens-accent:${cat.accent};">
        <div class="flex items-center justify-between gap-3">
          <div>
            <label for="metric-${m.key}" class="font-display text-xl uppercase tracking-wide leading-none block">
              ${escapeHtml(m.label)}
            </label>
            <p class="font-mono text-[10px] text-ink-soft mt-1">${escapeHtml(m.description || '')}</p>
          </div>
          <div class="flex items-center gap-2 shrink-0">
            <input
              type="number"
              min="0"
              max="10"
              step="0.1"
              data-metric-num="${m.key}"
              value="${val.toFixed(1)}"
              class="input-brutal w-16 text-center font-bold py-1.5 px-1 text-sm"
            />
          </div>
        </div>
        <input
          id="metric-${m.key}"
          type="range"
          min="0"
          max="10"
          step="0.1"
          data-metric-range="${m.key}"
          value="${val}"
          class="range-brutal"
        />
        <div class="flex justify-between font-mono text-[9px] text-ink-soft uppercase">
          <span>0.0 · Skip</span>
          <span>5.0 · Mid</span>
          <span>10.0 · Peak</span>
        </div>
      </div>
    `;
  }).join('');

  dynamicMetricsContainer.querySelectorAll('[data-metric-range]').forEach((slider) => {
    slider.addEventListener('input', () => {
      const key = slider.dataset.metricRange;
      const num = parseFloat(slider.value) || 0;
      metricValues[key] = num;
      const numInput = dynamicMetricsContainer.querySelector(`[data-metric-num="${key}"]`);
      if (numInput) numInput.value = num.toFixed(1);
      updateLivePreview();
    });
  });

  dynamicMetricsContainer.querySelectorAll('[data-metric-num]').forEach((numInput) => {
    numInput.addEventListener('input', () => {
      const key = numInput.dataset.metricNum;
      let num = parseFloat(numInput.value);
      if (Number.isNaN(num)) num = 0;
      num = Math.max(0, Math.min(10, num));
      metricValues[key] = num;
      const slider = dynamicMetricsContainer.querySelector(`[data-metric-range="${key}"]`);
      if (slider) slider.value = num;
      updateLivePreview();
    });
  });
}

function renderBiases() {
  if (biases.length === 0) {
    biasListContainer.innerHTML = `
      <div class="font-mono text-[11px] text-ink-soft italic">
        Belum ada Personal Bias. Klik tombol di bawah untuk menambahkan bonus (+) atau penalti (-).
      </div>
    `;
    return;
  }

  biasListContainer.innerHTML = biases.map((b, idx) => `
    <div class="grid grid-cols-12 gap-2 items-center" data-bias-row="${idx}">
      <div class="col-span-4 sm:col-span-3">
        <input
          type="number"
          step="0.1"
          min="-10"
          max="10"
          data-bias-amount="${idx}"
          value="${b.amount}"
          placeholder="+0.5"
          class="input-brutal w-full text-center font-bold"
        />
      </div>
      <div class="col-span-6 sm:col-span-7">
        <input
          type="text"
          data-bias-label="${idx}"
          value="${escapeHtml(b.label || '')}"
          placeholder="Alasan bias (misal: Soundtrack juara)"
          class="input-brutal w-full"
        />
      </div>
      <div class="col-span-2">
        <button
          type="button"
          data-bias-remove="${idx}"
          class="btn-brutal w-full py-2.5 px-2 text-xs"
          style="--lens-accent:#D91E2B; --lens-ink:#FFFFFF; background:var(--lens-accent); color:var(--lens-ink);"
          aria-label="Hapus bias"
        >✕</button>
      </div>
    </div>
  `).join('');

  biasListContainer.querySelectorAll('[data-bias-amount]').forEach((inp) => {
    inp.addEventListener('input', () => {
      const idx = Number(inp.dataset.biasAmount);
      biases[idx].amount = inp.value;
      updateLivePreview();
    });
  });

  biasListContainer.querySelectorAll('[data-bias-label]').forEach((inp) => {
    inp.addEventListener('input', () => {
      const idx = Number(inp.dataset.biasLabel);
      biases[idx].label = inp.value;
    });
  });

  biasListContainer.querySelectorAll('[data-bias-remove]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const idx = Number(btn.dataset.biasRemove);
      biases.splice(idx, 1);
      renderBiases();
      updateLivePreview();
    });
  });
}

function updateLivePreview() {
  const cat = lockedCategory;
  if (!cat) return;

  const title = movieTitleInput.value.trim() || 'JUDUL FILM';
  const year = movieYearInput.value.trim();
  const runtime = movieRuntimeInput.value.trim();
  const poster = moviePosterInput.value.trim();

  previewMovieTitle.textContent = title;
  previewMovieMeta.textContent = [
    year || 'TAHUN ?',
    runtime ? `${runtime} MIN` : null
  ].filter(Boolean).join(' · ');

  if (poster) {
    previewPosterImg.src = poster;
    previewPosterImg.classList.remove('hidden');
    previewPosterPlaceholder.classList.add('hidden');
  } else {
    previewPosterImg.classList.add('hidden');
    previewPosterPlaceholder.classList.remove('hidden');
  }

  previewTmdbGenres.innerHTML = (movieMeta.tmdb_genres || []).slice(0, 3).map((g) => `
    <span class="px-1.5 py-0.5 bg-white/10 border border-white/20 font-mono text-[9px] uppercase text-white/80">
      ${escapeHtml(g)}
    </span>
  `).join('');

  const currentScores = {};
  for (const m of cat.metrics) {
    currentScores[m.key] = Number(metricValues[m.key] ?? 7.0);
  }

  const result = calcCategoryScores(currentScores, cat.metrics, biases);
  const tier = getTierForScore(result.final);

  liveBaseScore.textContent = formatScore(result.base);
  liveBiasTotal.textContent = result.totalBias > 0
    ? `+${formatScore(result.totalBias)}`
    : formatScore(result.totalBias);
  liveFinalScore.textContent = formatScore(result.final);

  liveTierStamp.textContent = tier.label;
  liveTierStamp.style.background = tier.color;
  liveTierStamp.style.color = tier.ink;
  liveTierDesc.textContent = tier.desc;

  liveMetricsBreakdown.innerHTML = cat.metrics.map((m) => {
    const val = Number(currentScores[m.key] ?? 0);
    const pct = Math.max(0, Math.min(100, val * 10));
    return `
      <div class="space-y-1">
        <div class="flex justify-between">
          <span class="text-white/75 uppercase">${escapeHtml(m.label)}</span>
          <span class="font-bold text-white">${val.toFixed(1)}</span>
        </div>
        <div class="h-1.5 bg-white/10 border border-white/20 overflow-hidden">
          <div class="h-full transition-all duration-150" style="width:${pct}%; background:${cat.accent};"></div>
        </div>
      </div>
    `;
  }).join('');
}

function populateMovieFields(meta, { lockSearch = false } = {}) {
  movieMeta = { ...movieMeta, ...meta };
  movieTitleInput.value = movieMeta.title || '';
  movieYearInput.value = movieMeta.year || '';
  moviePosterInput.value = movieMeta.poster_url || '';
  movieRuntimeInput.value = movieMeta.runtime || '';

  if (lockSearch) {
    tmdbSearchWrapper.classList.add('hidden');
    lockedMovieNotice.classList.remove('hidden');
    movieTitleInput.readOnly = true;
    movieYearInput.readOnly = true;
  } else if (movieMeta.tmdb_id) {
    clearMovieBtn.classList.remove('hidden');
  }

  updateLivePreview();
}

async function checkDuplicateInLockedCategory(movieId) {
  existingReviewInThisCategoryId = null;
  duplicateCategoryWarning.classList.add('hidden');
  if (!movieId || !currentUser || !lockedCategory) return;

  try {
    const dossier = await MovieService.getMovieDossier(movieId, currentUser.id);
    existingLensesBadge.textContent = `${dossier.reviews.length} KOLEKSI`;
    const dup = dossier.reviews.find((r) => r.category_slug === lockedCategory.slug && r.id !== editReviewId);
    if (dup) {
      existingReviewInThisCategoryId = dup.id;
      duplicateCategoryWarning.classList.remove('hidden');
      duplicateCategoryWarning.innerHTML = `
        ⚠️ Film ini sudah ada di koleksi <strong>${escapeHtml(lockedCategory.name)}</strong>.
        <a href="/add.html?edit=${encodeURIComponent(dup.id)}" class="underline ml-1">Edit review yang sudah ada →</a>
      `;
    }
  } catch {
    // ignore
  }
}

// TMDB Autocomplete Search
let searchTimer = null;
tmdbSearchInput.addEventListener('input', () => {
  clearTimeout(searchTimer);
  const query = tmdbSearchInput.value.trim();

  if (query.length < 2) {
    tmdbResultsDropdown.classList.add('hidden');
    tmdbStatusBadge.textContent = 'READY';
    return;
  }

  tmdbStatusBadge.textContent = 'SEARCHING...';
  searchTimer = setTimeout(async () => {
    try {
      const results = await TmdbService.searchMovies(query);
      tmdbStatusBadge.textContent = `${results.length} HASIL`;

      if (results.length === 0) {
        tmdbResultsDropdown.innerHTML = `
          <div class="p-3 font-mono text-xs text-ink-soft">Tidak ada hasil di TMDB. Kamu tetap bisa isi judul secara manual di bawah.</div>
        `;
      } else {
        tmdbResultsDropdown.innerHTML = results.slice(0, 7).map((item) => `
          <button
            type="button"
            data-tmdb-id="${item.tmdb_id}"
            class="w-full text-left p-2.5 hover:bg-dim flex items-center gap-3 transition-colors"
          >
            <div class="w-10 h-14 shrink-0 bg-obsidian border border-ink overflow-hidden flex items-center justify-center">
              ${item.poster_url ? `<img src="${escapeHtml(item.poster_url)}" alt="" class="w-full h-full object-cover" />` : '<span class="font-mono text-[8px] text-white/50">N/A</span>'}
            </div>
            <div class="min-w-0 flex-1">
              <div class="font-display text-lg uppercase leading-tight truncate">${escapeHtml(item.title)}</div>
              <div class="font-mono text-[10px] text-ink-soft">${item.year || 'TBA'} · TMDB #${item.tmdb_id}</div>
            </div>
          </button>
        `).join('');

        tmdbResultsDropdown.querySelectorAll('[data-tmdb-id]').forEach((btn) => {
          btn.addEventListener('click', async () => {
            const id = Number(btn.dataset.tmdbId);
            tmdbResultsDropdown.classList.add('hidden');
            tmdbStatusBadge.textContent = 'LOADING DETAIL...';

            try {
              const detail = await TmdbService.getMovieDetails(id);
              populateMovieFields(detail);
              tmdbSearchInput.value = detail.title;
              tmdbStatusBadge.textContent = 'TMDB LINKED ✓';
              showToast(`Metadata "${detail.title}" berhasil dimuat dari TMDB!`, 'success');
            } catch (err) {
              tmdbStatusBadge.textContent = 'ERROR';
              showToast(err.message || 'Gagal mengambil detail TMDB', 'error');
            }
          });
        });
      }

      tmdbResultsDropdown.classList.remove('hidden');
    } catch (err) {
      tmdbStatusBadge.textContent = 'ERR';
      showToast(err.message || 'Gagal mencari di TMDB', 'error');
    }
  }, 320);
});

document.addEventListener('click', (e) => {
  if (!tmdbSearchWrapper.contains(e.target)) {
    tmdbResultsDropdown.classList.add('hidden');
  }
});

clearMovieBtn.addEventListener('click', () => {
  movieMeta = {
    id: null, tmdb_id: null, title: '', year: null,
    poster_url: '', backdrop_url: '', overview: '', tmdb_genres: [], runtime: null
  };
  tmdbSearchInput.value = '';
  movieTitleInput.value = '';
  movieYearInput.value = '';
  moviePosterInput.value = '';
  movieRuntimeInput.value = '';
  clearMovieBtn.classList.add('hidden');
  tmdbStatusBadge.textContent = 'READY';
  updateLivePreview();
});

[movieTitleInput, movieYearInput, moviePosterInput, movieRuntimeInput].forEach((el) => {
  el.addEventListener('input', updateLivePreview);
});

addBiasBtn.addEventListener('click', () => {
  biases.push({ amount: 0.5, label: '' });
  renderBiases();
  updateLivePreview();
});

// Submit Handler
reviewForm.addEventListener('submit', async (e) => {
  e.preventDefault();

  const cat = lockedCategory;
  const title = movieTitleInput.value.trim();
  if (!title) {
    showToast('Judul film wajib diisi.', 'warning');
    movieTitleInput.focus();
    return;
  }

  if (existingReviewInThisCategoryId) {
    showToast(`Film ini sudah ada di koleksi ${cat.shortName}. Klik link edit di banner kuning di atas.`, 'warning');
    return;
  }

  submitReviewBtn.disabled = true;
  const origLabel = submitReviewBtn.textContent;
  submitReviewBtn.textContent = 'MENYIMPAN...';

  try {
    let movieId = lockedMovieId || movieMeta.id;
    if (!movieId) {
      const savedMovie = await MovieService.upsertCanonicalMovie({
        tmdb_id: movieMeta.tmdb_id,
        title,
        year: movieYearInput.value ? Number(movieYearInput.value) : null,
        poster_url: moviePosterInput.value.trim(),
        backdrop_url: movieMeta.backdrop_url || '',
        overview: movieMeta.overview || '',
        tmdb_genres: movieMeta.tmdb_genres || [],
        runtime: movieRuntimeInput.value ? Number(movieRuntimeInput.value) : null
      });
      movieId = savedMovie.id;
      movieMeta.id = movieId;
    }

    const cleanScores = {};
    for (const m of cat.metrics) {
      cleanScores[m.key] = Math.max(0, Math.min(10, Number(metricValues[m.key] ?? 5.0)));
    }

    const cleanBiases = biases
      .map((b) => ({
        amount: parseFloat(String(b.amount).replace(',', '.')),
        label: String(b.label || '').trim()
      }))
      .filter((b) => Number.isFinite(b.amount) && b.amount !== 0);

    const cleanTags = tagsInput.value
      .split(',')
      .map((t) => t.trim().toLowerCase())
      .filter(Boolean);

    const reviewPayload = {
      movieId,
      categorySlug: cat.slug,
      metricScores: cleanScores,
      biases: cleanBiases,
      reviewText: reviewTextInput.value.trim(),
      tags: cleanTags,
      isPublic: isPublicCheckbox.checked,
      status: statusSelect.value
    };

    if (editReviewId) {
      await MovieService.updateReview(editReviewId, reviewPayload);
      showToast(`Review ${cat.shortName} untuk "${title}" berhasil diperbarui!`, 'success');
    } else {
      await MovieService.createReview(reviewPayload);
      showToast(`"${title}" berhasil ditambahkan ke koleksi ${cat.shortName}!`, 'success');
    }

    setTimeout(() => {
      window.location.href = `/view.html?id=${encodeURIComponent(movieId)}&lens=${encodeURIComponent(cat.slug)}`;
    }, 500);
  } catch (err) {
    showToast(err.message || 'Gagal menyimpan review.', 'error');
    submitReviewBtn.disabled = false;
    submitReviewBtn.textContent = origLabel;
  }
});

// Delete Handler (Edit Mode)
deleteReviewBtn.addEventListener('click', async () => {
  if (!editReviewId || !lockedCategory) return;
  const confirmed = window.confirm(`Hapus review dari koleksi ${lockedCategory.name}? Review film ini di koleksi lain tidak akan terhapus.`);
  if (!confirmed) return;

  try {
    await MovieService.deleteReview(editReviewId);
    showToast('Review berhasil dihapus.', 'info');
    setTimeout(() => {
      window.location.href = `/collection.html?cat=${encodeURIComponent(lockedCategory.slug)}`;
    }, 450);
  } catch (err) {
    showToast(err.message || 'Gagal menghapus review.', 'error');
  }
});

// Init
async function init() {
  await renderNavbar({ active: 'library' });
  currentUser = await AuthService.requireAuth('/login.html');
  if (!currentUser) return;

  categories = await CategoryService.getAll();
  const params = new URLSearchParams(window.location.search);
  const paramEdit = params.get('edit');
  const paramMovieId = params.get('movieId');
  const paramCategory = params.get('category') || params.get('cat');

  if (paramEdit) {
    editReviewId = paramEdit;
    try {
      const review = await MovieService.getReviewById(editReviewId);
      lockedCategory = categories.find((c) => c.slug === review.category_slug) || categories[0];
      lockedMovieId = review.movie_id;
      metricValues = { ...(review.metric_scores || {}) };
      biases = Array.isArray(review.biases) ? review.biases.map((b) => ({ ...b })) : [];

      formScreen.classList.remove('hidden');
      deleteReviewBtn.classList.remove('hidden');
      populateMovieFields(review.movie || {}, { lockSearch: true });
      reviewTextInput.value = review.review_text || '';
      tagsInput.value = Array.isArray(review.tags) ? review.tags.join(', ') : '';
      statusSelect.value = review.status || 'completed';
      isPublicCheckbox.checked = Boolean(review.is_public);
      await checkDuplicateInLockedCategory(lockedMovieId);
    } catch (err) {
      showToast(err.message || 'Gagal memuat review untuk diedit.', 'error');
      return;
    }
  } else {
    lockedCategory = categories.find((c) => c.slug === paramCategory);
    if (!lockedCategory) {
      // No valid category specified -> show Choose Collection screen first
      renderChooseCollectionScreen(paramMovieId);
      return;
    }

    formScreen.classList.remove('hidden');
    if (paramMovieId) {
      lockedMovieId = paramMovieId;
      try {
        const movie = await MovieService.getMovieById(lockedMovieId);
        populateMovieFields(movie, { lockSearch: true });
        await checkDuplicateInLockedCategory(lockedMovieId);
      } catch (err) {
        showToast(err.message || 'Gagal memuat data film.', 'error');
      }
    }
  }

  ensureMetricDefaults(lockedCategory);
  applyCategoryTheme(lockedCategory);
  renderDynamicMetrics();
  renderBiases();
  updateLivePreview();
}

init();
