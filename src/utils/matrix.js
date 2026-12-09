// KinoVibe V2 — Compact Dynamic 2D Scatter Matrix Console (Obsidian Plate × Manga UI)
// Sized to fit comfortably within one screen (~640px centered square board) with 0-10 & Focused 3-10 range.
import { getTierForScore, formatScore } from './scoring.js';
import { openExportModal } from './export-image.js';
import { escapeHtml } from './ui.js';

function computeJitteredPositions(points, minBound, maxBound) {
  const span = maxBound - minBound;
  const bucketMap = new Map();
  return points.map((pt) => {
    const clampedX = Math.max(minBound, Math.min(maxBound, pt.x));
    const clampedY = Math.max(minBound, Math.min(maxBound, pt.y));
    const key = `${clampedX.toFixed(1)}_${clampedY.toFixed(1)}`;
    const idx = bucketMap.get(key) || 0;
    bucketMap.set(key, idx + 1);

    const normX = (clampedX - minBound) / span;
    const normY = (clampedY - minBound) / span;

    if (idx === 0) {
      return { ...pt, normX, normY };
    }

    const angle = idx * 2.399963; // golden angle
    const radius = Math.min(0.045, 0.017 * Math.sqrt(idx));
    return {
      ...pt,
      normX: Math.max(0.015, Math.min(0.985, normX + Math.cos(angle) * radius)),
      normY: Math.max(0.015, Math.min(0.985, normY + Math.sin(angle) * radius))
    };
  });
}

function getMetricValue(review, axisKey) {
  if (axisKey === 'final_score') return Number(review.final_score ?? 0);
  if (axisKey === 'base_score') return Number(review.base_score ?? 0);
  return Number(review.metric_scores?.[axisKey] ?? 0);
}

/**
 * Renders the Compact Dynamic 2D Matrix Console into `container`.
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
  let rangeMode = 'full'; // 'full' (0-10, mid 5.0) | 'focused' (3-10, mid 6.5)
  let nodeStyle = reviews.length > 40 ? 'dots' : 'posters';
  let highlightQuery = '';
  let focusedNodeId = null;

  container._getMatrixState = () => ({
    xAxis,
    yAxis,
    xLabel: getAxisLabel(xAxis),
    yLabel: getAxisLabel(yAxis),
    rangeMode,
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

    const minBound = rangeMode === 'focused' ? 3 : 0;
    const maxBound = 10;
    const midVal = rangeMode === 'focused' ? 6.5 : 5.0;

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

    const points = computeJitteredPositions(rawPoints, minBound, maxBound);

    const quadrants = { tr: 0, tl: 0, br: 0, bl: 0 };
    for (const p of points) {
      if (p.x >= midVal && p.y >= midVal) quadrants.tr++;
      else if (p.x < midVal && p.y >= midVal) quadrants.tl++;
      else if (p.x >= midVal && p.y < midVal) quadrants.br++;
      else quadrants.bl++;
    }

    const axisSelectOptions = (selectedKey) => axisOptions.map((opt) => `
      <option value="${escapeHtml(opt.key)}" ${opt.key === selectedKey ? 'selected' : ''}>
        ${escapeHtml(opt.label)}
      </option>
    `).join('');

    const nodesHtml = points.map((p) => {
      const leftPct = 4 + p.normX * 92;
      const bottomPct = 4 + p.normY * 92;
      const dimmed = q && !p.isMatch;
      const highlighted = q && p.isMatch;
      const zIdx = highlighted ? 25 : (dimmed ? 5 : 12);

      if (nodeStyle === 'posters') {
        // Compact 28x42px poster pin (matching KinoVibe v1 matrix density)
        return `
          <a
            href="${escapeHtml(p.href)}"
            data-matrix-node="${escapeHtml(p.review.id)}"
            class="group absolute -translate-x-1/2 translate-y-1/2 transition-all duration-150 hover:!z-40 hover:scale-150 focus:!z-40"
            style="left:${leftPct.toFixed(2)}%; bottom:${bottomPct.toFixed(2)}%; z-index:${zIdx}; opacity:${dimmed ? '0.16' : '1'};"
            title="${escapeHtml(p.movie.title)} — ${escapeHtml(xLabel)}: ${p.x.toFixed(1)}, ${escapeHtml(yLabel)}: ${p.y.toFixed(1)}"
          >
            <div
              class="w-[24px] h-[36px] sm:w-[30px] sm:h-[45px] bg-obsidian overflow-hidden border-[1.5px] shadow-[2px_2px_0_#0A090D]"
              style="border-color:${highlighted ? '#D4A318' : p.tier.color}; ${highlighted ? 'box-shadow:0 0 0 2px #D4A318, 2px 2px 0 #0A090D;' : ''}"
            >
              ${p.movie.poster_url
                ? `<img src="${escapeHtml(p.movie.poster_url)}" alt="${escapeHtml(p.movie.title)}" class="w-full h-full object-cover" loading="lazy" />`
                : `<div class="w-full h-full flex items-center justify-center font-mono text-[6px] text-white/70 text-center p-0.5">${escapeHtml(p.movie.title.slice(0, 4))}</div>`
              }
            </div>
          </a>
        `;
      }

      return `
        <a
          href="${escapeHtml(p.href)}"
          data-matrix-node="${escapeHtml(p.review.id)}"
          class="group absolute -translate-x-1/2 translate-y-1/2 transition-all duration-150 hover:!z-40 hover:scale-150 focus:!z-40"
          style="left:${leftPct.toFixed(2)}%; bottom:${bottomPct.toFixed(2)}%; z-index:${zIdx}; opacity:${dimmed ? '0.15' : '1'};"
          title="${escapeHtml(p.movie.title)} — ${escapeHtml(xLabel)}: ${p.x.toFixed(1)}, ${escapeHtml(yLabel)}: ${p.y.toFixed(1)}"
        >
          <span
            class="block rounded-full border-[1.5px] border-ink shadow-[1px_1px_0_#0A090D]"
            style="width:${highlighted ? '15px' : '11px'}; height:${highlighted ? '15px' : '11px'}; background:${p.tier.color}; ${highlighted ? 'box-shadow:0 0 0 2px #FFFFFF, 0 0 10px #D4A318;' : ''}"
          ></span>
        </a>
      `;
    }).join('');

    const gridLinesHtml = [0.25, 0.75].map((ratio) => {
      const pos = 4 + ratio * 92;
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
          <span>${points.length} FILMS · ${escapeHtml(xLabel.toUpperCase())} × ${escapeHtml(yLabel.toUpperCase())} (${minBound}–10)</span>
        </div>

        <!-- Compact Axis & View Controls -->
        <div class="p-3 bg-[#12101A] border-b border-white/15 flex flex-wrap items-end gap-2.5">
          <div class="w-36 sm:w-40">
            <label class="block font-mono text-[9px] uppercase tracking-wider text-white/60 mb-1">X-Axis (→)</label>
            <select data-matrix-x class="input-brutal w-full py-1.5 px-2 text-[11px]">
              ${axisSelectOptions(xAxis)}
            </select>
          </div>
          <div class="w-36 sm:w-40">
            <label class="block font-mono text-[9px] uppercase tracking-wider text-white/60 mb-1">Y-Axis (↑)</label>
            <select data-matrix-y class="input-brutal w-full py-1.5 px-2 text-[11px]">
              ${axisSelectOptions(yAxis)}
            </select>
          </div>
          <div class="flex-1 min-w-[150px]">
            <label class="block font-mono text-[9px] uppercase tracking-wider text-white/60 mb-1">Highlight Film / Tag</label>
            <input
              type="text"
              data-matrix-search
              value="${escapeHtml(highlightQuery)}"
              placeholder="e.g. Spider, Marvel..."
              class="input-brutal w-full py-1.5 px-2.5 text-[11px]"
            />
          </div>
          <div class="flex flex-wrap items-center gap-1.5">
            <button type="button" data-matrix-swap class="btn-brutal py-1.5 px-2.5 text-[10px]" title="Swap X and Y axes">
              ⇄ Swap
            </button>
            <button type="button" data-matrix-range class="btn-brutal py-1.5 px-2.5 text-[10px]" title="Toggle 0–10 full scale vs 3–10 focused scale">
              ${rangeMode === 'focused' ? '3–10 Zoom' : '0–10 Full'}
            </button>
            <button type="button" data-matrix-mode class="btn-brutal py-1.5 px-2.5 text-[10px]" style="--lens-accent:${category.accent}; --lens-ink:${category.accentInk}; background:${category.accent}; color:${category.accentInk};">
              ${nodeStyle === 'posters' ? '● Dots' : '▤ Posters'}
            </button>
            <div data-matrix-export-slot class="inline-flex">
              <button
                type="button"
                data-matrix-export-btn
                class="btn-brutal py-1.5 px-2.5 text-[10px]"
                title="Export 2D Matrix as shareable PNG poster"
              >
                📸 Export PNG
              </button>
            </div>
          </div>
        </div>

        <!-- Live Telemetry Inspector Strip -->
        <div id="matrixTelemetryBar" class="px-4 py-2 bg-[#09080E] border-b border-white/15 flex flex-wrap items-center justify-between gap-2 font-mono text-xs">
          ${renderTelemetryInner(activePoint, xLabel, yLabel, category)}
        </div>

        <!-- Centered Compact Square 2D Board + Side Quadrant Stats on Desktop -->
        <div class="p-4 sm:p-5 bg-obsidian grid grid-cols-1 lg:grid-cols-12 gap-5 items-center">

          <!-- Compact Square Coordinate Plane (~580-620px max height so it fits 1 viewport!) -->
          <div class="lg:col-span-9 flex justify-center">
            <div class="relative w-full max-w-[600px] aspect-square bg-[#0D0B14] border-2 border-white/25 overflow-hidden select-none">

              ${gridLinesHtml}
              <div class="absolute top-0 bottom-0 left-1/2 border-l border-dashed border-white/30 pointer-events-none"></div>
              <div class="absolute left-0 right-0 top-1/2 border-t border-dashed border-white/30 pointer-events-none"></div>

              <!-- Center Tick Pill -->
              <div class="absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 px-1 py-0.5 bg-obsidian/90 border border-white/20 font-mono text-[8px] text-white/60 pointer-events-none">
                ${midVal.toFixed(1)}
              </div>

              <!-- Compact Quadrant Watermarks -->
              <div class="absolute top-2 right-2 px-1.5 py-0.5 bg-gold/15 border border-gold/40 font-mono text-[9px] font-bold uppercase text-gold pointer-events-none">
                ★ PEAK (${quadrants.tr})
              </div>
              <div class="absolute top-2 left-2 px-1.5 py-0.5 bg-white/5 border border-white/15 font-mono text-[9px] font-bold uppercase text-white/65 pointer-events-none">
                HIGH ${escapeHtml(yLabel)} (${quadrants.tl})
              </div>
              <div class="absolute bottom-2 right-2 px-1.5 py-0.5 bg-white/5 border border-white/15 font-mono text-[9px] font-bold uppercase text-white/65 pointer-events-none">
                HIGH ${escapeHtml(xLabel)} (${quadrants.br})
              </div>
              <div class="absolute bottom-2 left-2 px-1.5 py-0.5 bg-crimson/15 border border-crimson/40 font-mono text-[9px] font-bold uppercase text-crimson pointer-events-none">
                SKIP (${quadrants.bl})
              </div>

              <!-- Axis Edge Captions -->
              <div class="absolute bottom-0.5 left-1/2 -translate-x-1/2 font-mono text-[8px] tracking-widest uppercase text-white/55 pointer-events-none">
                ← ${escapeHtml(xLabel)} (${minBound}–10) →
              </div>
              <div class="absolute left-0.5 top-1/2 -translate-y-1/2 -rotate-90 origin-center font-mono text-[8px] tracking-widest uppercase text-white/55 pointer-events-none whitespace-nowrap">
                ← ${escapeHtml(yLabel)} (${minBound}–10) →
              </div>

              <!-- Plotted Movie Nodes -->
              ${nodesHtml}

            </div>
          </div>

          <!-- Side Compact Quadrant Breakdown & Legend -->
          <div class="lg:col-span-3 space-y-2.5 font-mono text-[10px]">
            <div class="text-[9px] uppercase tracking-widest text-white/50 pb-1 border-b border-white/15">
              QUADRANT SUMMARY (MID ${midVal.toFixed(1)})
            </div>
            <div class="p-2.5 bg-[#12101A] border border-gold/40 flex items-center justify-between">
              <span class="text-gold uppercase">★ Peak (≥${midVal.toFixed(1)})</span>
              <strong class="text-white text-sm">${quadrants.tr}</strong>
            </div>
            <div class="p-2.5 bg-[#12101A] border border-white/15 flex items-center justify-between">
              <span class="text-white/75 uppercase">High ${escapeHtml(yLabel)}</span>
              <strong class="text-white text-sm">${quadrants.tl}</strong>
            </div>
            <div class="p-2.5 bg-[#12101A] border border-white/15 flex items-center justify-between">
              <span class="text-white/75 uppercase">High ${escapeHtml(xLabel)}</span>
              <strong class="text-white text-sm">${quadrants.br}</strong>
            </div>
            <div class="p-2.5 bg-[#12101A] border border-crimson/40 flex items-center justify-between">
              <span class="text-crimson uppercase">Skip Zone</span>
              <strong class="text-white text-sm">${quadrants.bl}</strong>
            </div>
            <div class="pt-2 text-[9px] text-white/50 leading-relaxed">
              Tip: Use <strong>3–10 Zoom</strong> to spread out high-rated clusters, or type a tag/title to highlight specific franchises.
            </div>
          </div>

        </div>
      </div>
    `;

    // Wire Controls
    const xSel = container.querySelector('[data-matrix-x]');
    const ySel = container.querySelector('[data-matrix-y]');
    const swapBtn = container.querySelector('[data-matrix-swap]');
    const rangeBtn = container.querySelector('[data-matrix-range]');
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

    rangeBtn.addEventListener('click', () => {
      rangeMode = rangeMode === 'full' ? 'focused' : 'full';
      draw();
    });

    modeBtn.addEventListener('click', () => {
      nodeStyle = nodeStyle === 'posters' ? 'dots' : 'posters';
      draw();
    });

    const exportBtn = container.querySelector('[data-matrix-export-btn]');
    if (exportBtn) {
      exportBtn.addEventListener('click', () => {
        openExportModal({
          type: 'matrix',
          title: `${category.name} 2D Matrix`,
          subtitle: `COLLECTION ${category.code} // ${xLabel} VS ${yLabel}`,
          accent: category.accent,
          accentInk: category.accentInk,
          points,
          xLabel,
          yLabel,
          minBound,
          midVal,
          nodeStyle,
          filenameSlug: `kinovibe-${category.slug}-matrix-${xAxis}-vs-${yAxis}`
        });
      });
    }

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
    return `<span class="text-white/50">Hover any film node to inspect coordinates · Click to open full Dossier</span>`;
  }
  return `
    <div class="flex items-center gap-2.5 min-w-0">
      <span class="px-1.5 py-0.5 font-display text-sm border border-ink leading-none" style="background:${pt.tier.color}; color:${pt.tier.ink};">
        ${pt.tier.label}
      </span>
      <div class="truncate">
        <a href="${escapeHtml(pt.href)}" class="font-display text-base uppercase text-white hover:text-gold transition-colors">
          ${escapeHtml(pt.movie.title)}
        </a>
        <span class="text-white/50 text-[10px] ml-1">${pt.movie.year || ''}</span>
      </div>
    </div>
    <div class="flex flex-wrap items-center gap-2 text-[10px]">
      <span class="px-1.5 py-0.5 bg-white/10 border border-white/20">
        ${escapeHtml(xLabel.toUpperCase())}: <strong class="text-white">${pt.x.toFixed(1)}</strong>
      </span>
      <span class="px-1.5 py-0.5 bg-white/10 border border-white/20">
        ${escapeHtml(yLabel.toUpperCase())}: <strong class="text-white">${pt.y.toFixed(1)}</strong>
      </span>
      <span class="px-1.5 py-0.5 border border-ink font-bold" style="background:${category.accent}; color:${category.accentInk};">
        FINAL ${formatScore(pt.review.final_score)}
      </span>
    </div>
  `;
}
