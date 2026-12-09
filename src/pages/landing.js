import '../styles/main.css';
import { PRESET_CATEGORIES, getCategory } from '../categories.js';
import { renderNavbar } from '../utils/ui.js';

renderNavbar({ active: 'home' });

// Sample Multi-Lens Showcase Data (Demonstrates 1 Movie -> Multiple Category Reviews)
const SAMPLE_REVIEWS = [
  {
    id: 'rev-1',
    movieId: 'deadpool',
    title: 'Deadpool',
    year: 2016,
    category: 'blockbuster',
    finalScore: 8.4,
    tier: 'A',
    bias: '+0.4',
    metrics: { story: 7.5, action: 8.8, visual: 8.0, fun: 9.0 },
    excerpt: 'Brutal action with sharp choreography and relentless pacing despite a leaner budget than typical tentpoles.'
  },
  {
    id: 'rev-2',
    movieId: 'deadpool',
    title: 'Deadpool',
    year: 2016,
    category: 'comedy',
    finalScore: 9.0,
    tier: 'S',
    bias: '+0.6',
    metrics: { story: 8.0, visual: 8.5, humor: 9.6, fun: 9.3 },
    excerpt: 'Meta fourth-wall humor that lands almost every single beat — the freshest superhero comedy around.'
  },
  {
    id: 'rev-3',
    movieId: 'hereditary',
    title: 'Hereditary',
    year: 2018,
    category: 'horror',
    finalScore: 9.2,
    tier: 'S',
    bias: '+0.4',
    metrics: { story: 9.0, visual: 9.2, scary: 9.4, atmosphere: 9.6 },
    excerpt: 'Slow-burn psychological dread that suffocates without relying on cheap jumpscares.'
  },
  {
    id: 'rev-4',
    movieId: 'spiderverse',
    title: 'Spider-Man: Across the Spider-Verse',
    year: 2023,
    category: 'animation',
    finalScore: 9.5,
    tier: 'S',
    bias: '+0.5',
    metrics: { story: 9.0, animation: 10.0, character: 9.2, vibe: 9.5 },
    excerpt: 'A new benchmark for modern animation — every dimension bursts with its own art direction and rhythm.'
  },
  {
    id: 'rev-5',
    movieId: 'past-lives',
    title: 'Past Lives',
    year: 2023,
    category: 'drama',
    finalScore: 9.1,
    tier: 'S',
    bias: '+0.3',
    metrics: { story: 9.0, acting: 9.4, emotion: 9.5, visual: 8.5 },
    excerpt: 'Quiet, mature, and devastating without melodrama. The final scene lingers long after credits roll.'
  },
  {
    id: 'rev-6',
    movieId: 'shaun',
    title: 'Shaun of the Dead',
    year: 2004,
    category: 'comedy',
    finalScore: 8.8,
    tier: 'A',
    bias: '+0.2',
    metrics: { story: 8.5, visual: 8.8, humor: 9.2, fun: 8.9 },
    excerpt: 'Precision Edgar Wright comedic editing — every single dialogue setup pays off brilliantly.'
  },
  {
    id: 'rev-7',
    movieId: 'shaun',
    title: 'Shaun of the Dead',
    year: 2004,
    category: 'horror',
    finalScore: 7.4,
    tier: 'B',
    bias: '0.0',
    metrics: { story: 8.0, visual: 7.5, scary: 6.5, atmosphere: 7.6 },
    excerpt: 'As a zombie thriller, it still delivers genuine gore and third-act stakes.'
  }
];

const TIER_STYLES = {
  S: { bg: '#D4A318', ink: '#0A090D' },
  A: { bg: '#E8631F', ink: '#FFFFFF' },
  B: { bg: '#1B8F9E', ink: '#FFFFFF' },
  C: { bg: '#7C3AED', ink: '#FFFFFF' }
};

let activeLens = 'overall';

function buildOverallMovies() {
  const map = new Map();
  for (const r of SAMPLE_REVIEWS) {
    if (!map.has(r.movieId)) {
      map.set(r.movieId, {
        movieId: r.movieId,
        title: r.title,
        year: r.year,
        reviews: []
      });
    }
    map.get(r.movieId).reviews.push(r);
  }
  return Array.from(map.values()).map((m) => {
    const avg = m.reviews.reduce((sum, r) => sum + r.finalScore, 0) / m.reviews.length;
    const rounded = Math.round(avg * 10) / 10;
    const tier = rounded >= 9 ? 'S' : rounded >= 8 ? 'A' : rounded >= 7 ? 'B' : 'C';
    return { ...m, overallScore: rounded, tier };
  });
}

function renderLensTabs() {
  const container = document.getElementById('lensTabsContainer');
  if (!container) return;

  const overallActive = activeLens === 'overall';
  const tabsHtml = [
    `<button type="button" data-lens="overall" class="lens-tab ${overallActive ? 'is-active' : ''}" style="--lens-accent:#0A0812; --lens-ink:#FFFFFF;">
      <span class="lens-tab-dot" style="background:#D4A318;"></span>
      ALL / OVERALL
    </button>`,
    ...PRESET_CATEGORIES.map((cat) => {
      const isActive = activeLens === cat.slug;
      return `<button type="button" data-lens="${cat.slug}" class="lens-tab ${isActive ? 'is-active' : ''}" style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
        <span class="lens-tab-dot"></span>
        ${cat.code} · ${cat.shortName}
      </button>`;
    })
  ].join('');

  container.innerHTML = tabsHtml;
  container.querySelectorAll('[data-lens]').forEach((btn) => {
    btn.addEventListener('click', () => {
      activeLens = btn.dataset.lens;
      renderAll();
    });
  });
}

function renderDemoCards() {
  const grid = document.getElementById('demoCardsGrid');
  const header = document.getElementById('demoStackedHeader');
  if (!grid || !header) return;

  if (activeLens === 'overall') {
    header.style.setProperty('--lens-accent', '#D4A318');
    header.style.setProperty('--lens-ink', '#0A090D');
    header.querySelector('.title-bar-tag').textContent = 'GLOBAL VIEW // OVERALL SCORE AVERAGE';
    header.querySelector('.title-bar-main').textContent = 'ALL MOVIES (OVERALL)';

    const movies = buildOverallMovies();
    grid.innerHTML = movies.map((m, idx) => {
      const tilt = idx % 2 === 0 ? '-0.8deg' : '0.8deg';
      const ts = TIER_STYLES[m.tier] || TIER_STYLES.B;
      const lensPills = m.reviews.map((r) => {
        const cat = getCategory(r.category);
        return `<span class="badge-lens ${cat.badgeClass} text-[10px] py-0.5 px-2">${cat.shortName} · ${r.finalScore.toFixed(1)}</span>`;
      }).join('');

      return `
        <article class="card-tilty flex flex-col justify-between overflow-hidden" style="--r:${tilt};">
          <div>
            <div class="title-bar">
              <span>${m.year} · ${m.reviews.length} ${m.reviews.length > 1 ? 'LENSES' : 'LENS'}</span>
              <span>OVERALL AVG</span>
            </div>
            <div class="p-5">
              <div class="flex items-start justify-between gap-3 mb-3">
                <h3 class="font-display text-2xl uppercase leading-tight">${m.title}</h3>
                <div class="tier-stamp shrink-0" style="background:${ts.bg}; color:${ts.ink};">${m.tier}</div>
              </div>
              <div class="flex items-baseline gap-2 mb-4">
                <span class="font-display text-4xl leading-none">${m.overallScore.toFixed(1)}</span>
                <span class="font-mono text-xs text-ink-soft">/ 10.0 OVERALL</span>
              </div>
              <div class="flex flex-wrap gap-1.5">
                ${lensPills}
              </div>
            </div>
          </div>
          <div class="px-5 py-3 bg-dim border-t border-ink font-mono text-[10px] text-ink-soft flex justify-between">
            <span>${m.reviews.length > 1 ? 'MULTI-LENS COMBINED' : 'SINGLE LENS'}</span>
            <span>SWITCH TAB FOR DETAILS →</span>
          </div>
        </article>
      `;
    }).join('');
    return;
  }

  const cat = getCategory(activeLens);
  header.style.setProperty('--lens-accent', cat.accent);
  header.style.setProperty('--lens-ink', cat.accentInk);
  header.querySelector('.title-bar-tag').textContent = `CATEGORY LENS ${cat.code} // ${cat.defaultX.toUpperCase()} VS ${cat.defaultY.toUpperCase()}`;
  header.querySelector('.title-bar-main').textContent = cat.name;

  const filtered = SAMPLE_REVIEWS.filter((r) => r.category === activeLens);
  grid.innerHTML = filtered.map((r, idx) => {
    const tilt = idx % 2 === 0 ? '-1deg' : '1deg';
    const ts = TIER_STYLES[r.tier] || TIER_STYLES.B;
    const metricChips = cat.metrics.map((m) => {
      const val = r.metrics[m.key] ?? 0;
      return `
        <div class="metric-chip" style="--lens-accent:${cat.accent};">
          <span class="flex items-center gap-1.5">
            <span class="metric-chip-dot"></span>
            ${m.label}
          </span>
          <span>${Number(val).toFixed(1)}</span>
        </div>
      `;
    }).join('');

    return `
      <article class="card-tilty flex flex-col justify-between overflow-hidden" style="--r:${tilt}; --lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
        <div>
          <div class="title-bar" style="background:${cat.accent}; color:${cat.accentInk}; border-bottom:1.5px solid #0A090D;">
            <span>${cat.code} // ${cat.shortName}</span>
            <span>${r.year} · BIAS ${r.bias}</span>
          </div>
          <div class="p-5">
            <div class="flex items-start justify-between gap-3 mb-3">
              <h3 class="font-display text-2xl uppercase leading-tight">${r.title}</h3>
              <div class="tier-stamp shrink-0" style="background:${ts.bg}; color:${ts.ink};">${r.tier}</div>
            </div>
            <div class="flex items-baseline gap-2 mb-4">
              <span class="font-display text-4xl leading-none" style="color:${cat.accent === '#D4A318' ? '#0A090D' : cat.accent};">${r.finalScore.toFixed(1)}</span>
              <span class="font-mono text-xs text-ink-soft">/ 10.0 ${cat.shortName.toUpperCase()}</span>
            </div>
            <div class="grid grid-cols-2 gap-2 mb-4">
              ${metricChips}
            </div>
            <p class="font-body text-xs text-ink-soft leading-relaxed border-l-2 pl-3" style="border-color:${cat.accent};">
              "${r.excerpt}"
            </p>
          </div>
        </div>
        <div class="px-5 py-2.5 bg-obsidian text-white font-mono text-[10px] flex justify-between items-center">
          <span>MATRIX DEFAULT: ${cat.defaultX.toUpperCase()} × ${cat.defaultY.toUpperCase()}</span>
          <span style="color:${cat.accent === '#D4A318' ? '#D4A318' : '#DDD6FE'};">LENS VIEW</span>
        </div>
      </article>
    `;
  }).join('');
}

function renderCategoryPalette() {
  const grid = document.getElementById('categoryPaletteGrid');
  if (!grid) return;

  grid.innerHTML = PRESET_CATEGORIES.map((cat) => {
    const metricsList = cat.metrics.map((m) => `
      <span class="metric-chip text-[10px] py-1 px-2" style="--lens-accent:${cat.accent};">
        <span class="flex items-center gap-1.5">
          <span class="metric-chip-dot"></span>
          ${m.label}
        </span>
      </span>
    `).join('');

    return `
      <div class="panel-offset overflow-hidden flex flex-col justify-between" style="--lens-accent:${cat.accent}; --lens-ink:${cat.accentInk};">
        <div>
          <div class="title-bar" style="background:${cat.accent}; color:${cat.accentInk}; border-bottom:1.5px solid #0A090D;">
            <span>PRESET ${cat.code}</span>
            <span>${cat.accent}</span>
          </div>
          <div class="p-5">
            <h3 class="font-display text-2xl uppercase mb-1">${cat.name}</h3>
            <p class="font-mono text-[11px] text-ink-soft mb-4">${cat.subtitle}</p>
            <div class="flex flex-wrap gap-1.5 mb-4">
              ${metricsList}
            </div>
          </div>
        </div>
        <div class="px-5 py-2.5 bg-dim border-t border-ink font-mono text-[10px] flex justify-between">
          <span>DEFAULT 2D MATRIX</span>
          <span class="font-bold uppercase">${cat.defaultX} vs ${cat.defaultY}</span>
        </div>
      </div>
    `;
  }).join('');
}

function renderAll() {
  renderLensTabs();
  renderDemoCards();
}

renderCategoryPalette();
renderAll();
