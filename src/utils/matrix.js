// KinoVibe V2 — Dynamic 2D Scatter Matrix Console (Obsidian Plate × Manga UI)
import { getTierForScore, formatScore } from './scoring.js';
import { escapeHtml } from './ui.js';

/**
 * Deterministic micro-offset so films sharing identical (x, y) scores
 * fan out in a tiny neat spiral instead of hiding directly behind one another.
 */
function computeJitteredPositions(points) {
  const bucketMap = new Map();
  return points.map((pt) => {
    const key = `${pt.x.toFixed(1)}_${pt.y.toFixed(1)}`;
    const idx = bucketMap.get(key) || 0;
    bucketMap.set(key, idx + 1);

    if (idx === 0) {
      return { ...pt, plotX: pt.x, plotY: pt.y };
    }

    const angle = idx * 2.399963; // golden angle radians
    const radius = Math.min(0.42, 0.16 * Math.sqrt(idx));
    const plotX = Math.max(0.15, Math.min(9.85, pt.x + Math.cos(angle) * radius));
    const plotY = Math.max(0.15, Math.min(9.85, pt.y + Math.sin(angle) * radius));
    return { ...pt, plotX, plotY };
  });
}

function getMetricValue(review, axisKey) {
  if (axisKey === 'final_score') return Number(review.final_score ?? 0);
  if (axisKey === 'base_score') return Number(review.base_score ?? 0);
  return Number(review.metric_scores?.[axisKey] ?? 0);
}

/**
 * Renders the Dynamic 2D Matrix Console into `container`.
 *
 * @param {HTMLElement} container
 * @param {Array} reviews - Completed reviews for the active collection
 * @param {object} category - Active category definition ({ slug, code, name, shortName, accent, accentInk, defaultX, defaultY, metrics })
 */
export function renderDynamicMatrix(container, reviews = [], category) {
  if (!container || !category) return;

  const axisOptions = [
    ...category.metrics.map((m) => ({ key: m.key, label: m.label })),
    { key: 'final_score', label: 'Final Score' },
    { key: 'base_score', label: 'Base Score' }
  ];

  const getAxisLabel = (key) => axisOptions.find((a) => a.key === key)?.label || key;

  let xAxis = category.defaultX || category.metrics[0]?.key || 'story';
  let yAxis = category.defaultY || category.metrics[1]?.key || 'visual';
  let nodeStyle = reviews.length > 35 ? 'dots' : 'posters'; // auto-pick clean dots for dense collections
  let highlightQuery = '';
  let focusedNodeId = null;

  // Expose state getter on container so Sub-Phase 2C PNG exporter can read active axes cleanly
  container._getMatrixState = () => ({
    xAxis,
    yAxis,
    xLabel: getAxisLabel(xAxis),
    yLabel: getAxisLabel(yAxis),
    nodeStyle,
    highlightQuery
  });

  const draw = () => {
    const completed = reviews.filter((r) => r.status === 'completed' && r.movie);

    if (completed.length === 0) {
      container.innerHTML = `
        <div class="border-2 border-ink bg-obsidian text-white shadow-[6px_6px_0_#0A090D] overflow-hidden">
          <div class="title-bar" style="background:${category.accent}; color:${category.accentInk}; border-bottom:2px solid #0A090D;">
            <span>${escapeHtml(category.name.toUpperCase())} // 2D MATRIX</span>
            <span>0 PLOTTED</span>
          </div>
          <div class="p-10 text-center space-y-4">
            <div class="font-display text-4xl uppercase">NO COMPLETED FILMS TO PLOT</div>
            <p class="font-body text-sm text-white/70 max-w-md mx-auto">
              Log completed films in <strong>${escapeHtml(category.name)}</strong> to map them across <strong>${escapeHtml(getAxisLabel(xAxis))}</strong> vs <strong>${escapeHtml(getAxisLabel(yAxis))}</strong>.
            </p>
            <a
              href="/add.html?category=${encodeURIComponent(category.slug)}"
              class="btn-brutal text-xs"
              style="--lens-accent:${category.accent}; --lens-ink:${category.accentInk}; background:${category.accent}; color:${category.accentInk};"
            >
              + Add Film to ${escapeHtml(category.shortName)}
            </a>
          </div>
        </div>
      `;
      return;
    }

    const xLabel = getAxisLabel(xAxis);
    const yLabel = getAxisLabel(yAxis);
    const q = highlightQuery.trim().toLowerCase();

    const rawPoints = completed.map((r) => {
      const x = Math.max(0, Math.min(10, getMetricValue(r, xAxis)));
      const y = Math.max(0, Math.min(10, getMetricValue(r, yAxis)));
      const tier = getTierForScore(r.final_score);
      const isMatch = !q
        || (r.movie.title || '').toLowerCase().includes(q)
        || (r.tags || []).some((t) => String(t).toLowerCase().includes(q));

      return {
        review: r,
        movie: r.movie,
        x,
        y,
        tier,
        isMatch,
        href: `/view.html?id=${encodeURIComponent(r.movie.id)}&lens=${encodeURIComponent(category.slug)}`
      };
    });

    const points = computeJitteredPositions(rawPoints);

    // Quadrant counts
    const quadrants = { tr: 0, tl: 0, br: 0, bl: 0 };
    for (const p of points) {
      if (p.x >= 5 && p.y >= 5) quadrants.tr++;
      else if (p.x < 5 && p.y >= 5) quadrants.tl++;
      else if (p.x >= 5 && p.y < 5) quadrants.br++;
      else quadrants.bl++;
    }

    const axisSelectOptions = (selectedKey) => axisOptions.map((opt) => `
      <option value="${escapeHtml(opt.key)}" ${opt.key === selectedKey ? 'selected' : ''}>
        ${escapeHtml(opt.label)}
      </option>
    `).join('');

    const nodesHtml = points.map((p) => {
      // Map [0..10] -> [5%..95%] padding so edge nodes stay fully inside canvas
      const leftPct = 5 + (p.plotX / 10) * 90;
      const bottomPct = 5 + (p.plotY / 10) * 90;
      const dimmed = q && !p.isMatch;
      const highlighted = q && p.isMatch;
      const zIdx = highlighted ? 25 : (dimmed ? 5 : 12);

      if (nodeStyle === 'posters') {
        return `
          <a
            href="${escapeHtml(p.href)}"
            data-matrix-node="${escapeHtml(p.review.id)}"
            class="group absolute -translate-x-1/2 translate-y-1/2 transition-all duration-150 hover:!z-40 hover:scale-125 focus:!z-40"
            style="left:${leftPct.toFixed(2)}%; bottom:${bottomPct.toFixed(2)}%; z-index:${zIdx}; opacity:${dimmed ? '0.18' : '1'};"
            title="${escapeHtml(p.movie.title)} — ${escapeHtml(xLabel)}: ${p.x.toFixed(1)}, ${escapeHtml(yLabel)}: ${p.y.toFixed(1)}"
          >
            <div
              class="w-9 h-12 sm:w-10 sm:h-14 bg-obsidian overflow-hidden border-2 shadow-[2px_2px_0_#0A090D]"
              style="border-color:${highlighted ? '#D4A318' : p.tier.color}; ${highlighted ? 'box-shadow:0 0 0 2px #D4A318, 3px 3px 0 #0A090D;' : ''}"
            >
              ${p.movie.poster_url
                ? `<img src="${escapeHtml(p.movie.poster_url)}" alt="${escapeHtml(p.movie.title)}" class="w-full h-full object-cover" loading="lazy" />`
                : `<div class="w-full h-full flex items-center justify-center font-mono text-[7px] text-white/70 text-center p-0.5">${escapeHtml(p.movie.title.slice(0, 6))}</div>`
              }
            </div>
          </a>
        `;
      }

      // Clean Dots mode (scales effortlessly to 100+ films)
      return `
        <a
          href="${escapeHtml(p.href)}"
          data-matrix-node="${escapeHtml(p.review.id)}"
          class="group absolute -translate-x-1/2 translate-y-1/2 transition-all duration-150 hover:!z-40 hover:scale-150 focus:!z-40"
          style="left:${leftPct.toFixed(2)}%; bottom:${bottomPct.toFixed(2)}%; z-index:${zIdx}; opacity:${dimmed ? '0.16' : '1'};"
          title="${escapeHtml(p.movie.title)} — ${escapeHtml(xLabel)}: ${p.x.toFixed(1)}, ${escapeHtml(yLabel)}: ${p.y.toFixed(1)}"
        >
          <span
            class="block rounded-full border-2 border-ink shadow-[2px_2px_0_#0A090D]"
            style="width:${highlighted ? '18px' : '14px'}; height:${highlighted ? '18px' : '14px'}; background:${p.tier.color}; ${highlighted ? 'box-shadow:0 0 0 2px #FFFFFF, 0 0 12px #D4A318;' : ''}"
          ></span>
        </a>
      `;
    }).join('');

    // Grid ticks (2, 4, 6, 8)
    const gridLinesHtml = [2, 4, 6, 8].map((v) => {
      const pos = 5 + (v / 10) * 90;
      return `
        <div class="absolute top-0 bottom-0 border-l border-white/10 pointer-events-none" style="left:${pos}%;"></div>
        <div class="absolute left-0 right-0 border-t border-white/10 pointer-events-none" style="bottom:${pos}%;"></div>
      `;
    }).join('');

    const activePoint = points.find((p) => p.review.id === focusedNodeId) || points[0];

    container.innerHTML = `
      <div class="border-2 border-ink bg-obsidian text-white shadow-[8px_8px_0_#0A090D] overflow-hidden">

        <!-- Title Strip -->
        <div class="title-bar" style="background:${category.accent}; color:${category.accentInk}; border-bottom:2px solid #0A090D;">
          <span>${escapeHtml(category.name.toUpperCase())} // DYNAMIC 2D MATRIX</span>
          <span>${points.length} FILMS · ${escapeHtml(xLabel.toUpperCase())} × ${escapeHtml(yLabel.toUpperCase())}</span>
        </div>

        <!-- Axis & View Controls -->
        <div class="p-4 bg-[#12101A] border-b border-white/15 grid grid-cols-1 lg:grid-cols-12 gap-3 items-end">
          <div class="lg:col-span-3">
            <label class="block font-mono text-[10px] uppercase tracking-wider text-white/60 mb-1">X-Axis (Horizontal →)</label>
            <select data-matrix-x class="input-brutal w-full py-2 text-xs">
              ${axisSelectOptions(xAxis)}
            </select>
          </div>
          <div class="lg:col-span-3">
            <label class="block font-mono text-[10px] uppercase tracking-wider text-white/60 mb-1">Y-Axis (Vertical ↑)</label>
            <select data-matrix-y class="input-brutal w-full py-2 text-xs">
              ${axisSelectOptions(yAxis)}
            </select>
          </div>
          <div class="lg:col-span-3">
            <label class="block font-mono text-[10px] uppercase tracking-wider text-white/60 mb-1">Highlight Film / Tag</label>
            <input
              type="text"
              data-matrix-search
              value="${escapeHtml(highlightQuery)}"
              placeholder="e.g. Spider, Marvel..."
              class="input-brutal w-full py-2 text-xs"
            />
          </div>
          <div class="lg:col-span-3 flex flex-wrap items-center gap-2 justify-start lg:justify-end">
            <button type="button" data-matrix-swap class="btn-brutal py-2 px-2.5 text-[10px]" title="Swap X and Y axes">
              ⇄ Swap
            </button>
            <button type="button" data-matrix-mode class="btn-brutal py-2 px-2.5 text-[10px]" style="--lens-accent:${category.accent}; --lens-ink:${category.accentInk}; background:${category.accent}; color:${category.accentInk};">
              ${nodeStyle === 'posters' ? '● Dots' : '▤ Posters'}
            </button>
            <!-- Reserved Export Slot for Sub-Phase 2C -->
            <div data-matrix-export-slot class="inline-flex"></div>
          </div>
        </div>

        <!-- Live Telemetry Inspector Strip -->
        <div id="matrixTelemetryBar" class="px-4 py-3 bg-[#09080E] border-b border-white/15 flex flex-wrap items-center justify-between gap-3 font-mono text-xs">
          ${renderTelemetryInner(activePoint, xLabel, yLabel, category)}
        </div>

        <!-- 2D Scatter Canvas -->
        <div class="p-4 sm:p-6 bg-obsidian">
          <div class="relative w-full aspect-[4/3] sm:aspect-[16/10] bg-[#0D0B14] border-2 border-white/25 overflow-hidden select-none">

            <!-- Subtle Grid & Center Crosshair (5.0, 5.0) -->
            ${gridLinesHtml}
            <div class="absolute top-0 bottom-0 left-1/2 border-l-2 border-dashed border-white/30 pointer-events-none"></div>
            <div class="absolute left-0 right-0 top-1/2 border-t-2 border-dashed border-white/30 pointer-events-none"></div>

            <!-- Quadrant Watermarks -->
            <div class="absolute top-3 right-3 px-2 py-1 bg-gold/15 border border-gold/40 font-mono text-[9px] sm:text-[10px] font-bold uppercase text-gold pointer-events-none">
              ★ PEAK · HIGH ${escapeHtml(xLabel)} &amp; ${escapeHtml(yLabel)}
            </div>
            <div class="absolute top-3 left-3 px-2 py-1 bg-white/5 border border-white/15 font-mono text-[9px] sm:text-[10px] font-bold uppercase text-white/65 pointer-events-none">
              HIGH ${escapeHtml(yLabel)} · LOW ${escapeHtml(xLabel)}
            </div>
            <div class="absolute bottom-3 right-3 px-2 py-1 bg-white/5 border border-white/15 font-mono text-[9px] sm:text-[10px] font-bold uppercase text-white/65 pointer-events-none">
              HIGH ${escapeHtml(xLabel)} · LOW ${escapeHtml(yLabel)}
            </div>
            <div class="absolute bottom-3 left-3 px-2 py-1 bg-crimson/15 border border-crimson/40 font-mono text-[9px] sm:text-[10px] font-bold uppercase text-crimson pointer-events-none">
              SKIP ZONE
            </div>

            <!-- Axis Edge Captions -->
            <div class="absolute bottom-1 left-1/2 -translate-x-1/2 font-mono text-[9px] tracking-widest uppercase text-white/55 pointer-events-none">
              ← ${escapeHtml(xLabel)} (0–10) →
            </div>
            <div class="absolute left-1 top-1/2 -translate-y-1/2 -rotate-90 origin-center font-mono text-[9px] tracking-widest uppercase text-white/55 pointer-events-none whitespace-nowrap">
              ← ${escapeHtml(yLabel)} (0–10) →
            </div>

            <!-- Plotted Movie Nodes -->
            ${nodesHtml}

          </div>

          <!-- Legend & Quadrant Summary Strip -->
          <div class="mt-4 grid grid-cols-2 sm:grid-cols-4 gap-2.5 font-mono text-[10px]">
            <div class="p-2.5 bg-[#12101A] border border-white/15 flex items-center justify-between">
              <span class="text-gold uppercase">Peak (≥5, ≥5)</span>
              <strong class="text-white text-xs">${quadrants.tr}</strong>
            </div>
            <div class="p-2.5 bg-[#12101A] border border-white/15 flex items-center justify-between">
              <span class="text-white/70 uppercase">High ${escapeHtml(yLabel)}</span>
              <strong class="text-white text-xs">${quadrants.tl}</strong>
            </div>
            <div class="p-2.5 bg-[#12101A] border border-white/15 flex items-center justify-between">
              <span class="text-white/70 uppercase">High ${escapeHtml(xLabel)}</span>
              <strong class="text-white text-xs">${quadrants.br}</strong>
            </div>
            <div class="p-2.5 bg-[#12101A] border border-white/15 flex items-center justify-between">
              <span class="text-crimson uppercase">Skip (&lt;5, &lt;5)</span>
              <strong class="text-white text-xs">${quadrants.bl}</strong>
            </div>
          </div>
        </div>
      </div>
    `;

    // Wire Controls
    const xSel = container.querySelector('[data-matrix-x]');
    const ySel = container.querySelector('[data-matrix-y]');
    const swapBtn = container.querySelector('[data-matrix-swap]');
    const modeBtn = container.querySelector('[data-matrix-mode]');
    const searchInp = container.querySelector('[data-matrix-search]');
    const telemetryBar = container.querySelector('#matrixTelemetryBar');

    xSel.addEventListener('change', () => {
      xAxis = xSel.value;
      draw();
    });

    ySel.addEventListener('change', () => {
      yAxis = ySel.value;
      draw();
    });

    swapBtn.addEventListener('click', () => {
      const prevX = xAxis;
      xAxis = yAxis;
      yAxis = prevX;
      draw();
    });

    modeBtn.addEventListener('click', () => {
      nodeStyle = nodeStyle === 'posters' ? 'dots' : 'posters';
      draw();
    });

    searchInp.addEventListener('input', () => {
      highlightQuery = searchInp.value;
      const cursorPos = searchInp.selectionStart;
      draw();
      const refreshedInp = container.querySelector('[data-matrix-search]');
      if (refreshedInp) {
        refreshedInp.focus();
        refreshedInp.setSelectionRange(cursorPos, cursorPos);
      }
    });

    // Live hover telemetry inspector (no full redraw needed!)
    const pointById = new Map(points.map((p) => [p.review.id, p]));
    container.querySelectorAll('[data-matrix-node]').forEach((nodeEl) => {
      const showNode = () => {
        const pt = pointById.get(nodeEl.dataset.matrixNode);
        if (pt && telemetryBar) {
          focusedNodeId = pt.review.id;
          telemetryBar.innerHTML = renderTelemetryInner(pt, xLabel, yLabel, category);
        }
      };
      nodeEl.addEventListener('mouseenter', showNode);
      nodeEl.addEventListener('focus', showNode);
    });
  };

  draw();
}

function renderTelemetryInner(pt, xLabel, yLabel, category) {
  if (!pt) {
    return `<span class="text-white/50">Hover any film node to inspect its coordinates · Click to open full Dossier</span>`;
  }
  return `
    <div class="flex items-center gap-3 min-w-0">
      <span class="px-2 py-0.5 font-display text-sm border border-ink" style="background:${pt.tier.color}; color:${pt.tier.ink};">
        ${pt.tier.label}
      </span>
      <div class="truncate">
        <a href="${escapeHtml(pt.href)}" class="font-display text-lg uppercase text-white hover:text-gold transition-colors">
          ${escapeHtml(pt.movie.title)}
        </a>
        <span class="text-white/50 ml-1.5">${pt.movie.year || ''}</span>
      </div>
    </div>
    <div class="flex flex-wrap items-center gap-3 text-[11px]">
      <span class="px-2 py-0.5 bg-white/10 border border-white/20">
        ${escapeHtml(xLabel.toUpperCase())}: <strong class="text-white">${pt.x.toFixed(1)}</strong>
      </span>
      <span class="px-2 py-0.5 bg-white/10 border border-white/20">
        ${escapeHtml(yLabel.toUpperCase())}: <strong class="text-white">${pt.y.toFixed(1)}</strong>
      </span>
      <span class="px-2 py-0.5 border border-ink font-bold" style="background:${category.accent}; color:${category.accentInk};">
        FINAL ${formatScore(pt.review.final_score)}
      </span>
    </div>
  `;
}
