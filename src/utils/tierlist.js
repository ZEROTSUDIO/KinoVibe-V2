// KinoVibe V2 — Reusable Neobrutalist Auto Tier List (S–F) Renderer
import { TIERS, getTierForScore, formatScore } from './scoring.js';
import { escapeHtml } from './ui.js';

/**
 * Renders an interactive S–F Tier List into `container`.
 *
 * @param {HTMLElement} container
 * @param {Array<{
 *   movieId: string,
 *   title: string,
 *   year?: number|null,
 *   posterUrl?: string,
 *   score: number,
 *   href: string,
 *   metaLabel?: string
 * }>} items - Completed films to rank
 * @param {{
 *   title?: string,
 *   subtitle?: string,
 *   accent?: string,
 *   accentInk?: string,
 *   emptyCtaHref?: string,
 *   emptyCtaLabel?: string
 * }} options
 */
export function renderTierList(container, items = [], options = {}) {
  if (!container) return;

  const {
    title = 'TIER LIST (S–F)',
    subtitle = 'AUTO-RANKED BY SCORE',
    accent = '#D4A318',
    accentInk = '#0A090D',
    emptyCtaHref = '/library.html',
    emptyCtaLabel = '+ Add a Film'
  } = options;

  // Persist local UI preferences per container via dataset
  let hideEmpty = container.dataset.hideEmpty === 'true';
  let compactMode = container.dataset.compactMode === 'true';

  const draw = () => {
    container.dataset.hideEmpty = String(hideEmpty);
    container.dataset.compactMode = String(compactMode);

    if (!items || items.length === 0) {
      container.innerHTML = `
        <div class="panel-offset overflow-hidden">
          <div class="title-bar" style="background:${accent}; color:${accentInk}; border-bottom:1.5px solid #0A090D;">
            <span>${escapeHtml(title)}</span>
            <span>0 RANKED</span>
          </div>
          <div class="p-10 text-center space-y-4 bg-dim/40">
            <div class="font-display text-4xl uppercase">NO COMPLETED FILMS TO RANK</div>
            <p class="font-body text-sm text-ink-soft max-w-md mx-auto">
              Only films marked as <strong>Completed</strong> appear on the S–F Tier List. Log a completed review to start building your ranking!
            </p>
            <a
              href="${escapeHtml(emptyCtaHref)}"
              class="btn-brutal text-xs"
              style="--lens-accent:${accent}; --lens-ink:${accentInk}; background:${accent}; color:${accentInk};"
            >
              ${escapeHtml(emptyCtaLabel)}
            </a>
          </div>
        </div>
      `;
      return;
    }

    // Group & sort items into S–F buckets
    const buckets = new Map(TIERS.map((t) => [t.label, []]));
    for (const item of items) {
      const tier = getTierForScore(item.score);
      buckets.get(tier.label).push(item);
    }
    for (const list of buckets.values()) {
      list.sort((a, b) => Number(b.score) - Number(a.score) || String(a.title).localeCompare(String(b.title)));
    }

    const sCount = buckets.get('S')?.length || 0;
    const avgScore = items.reduce((sum, i) => sum + Number(i.score || 0), 0) / items.length;

    const visibleTiers = hideEmpty
      ? TIERS.filter((t) => (buckets.get(t.label)?.length || 0) > 0)
      : TIERS;

    const rowsHtml = visibleTiers.map((tier) => {
      const tierItems = buckets.get(tier.label) || [];

      const tilesHtml = tierItems.length === 0
        ? `<div class="flex items-center px-3 py-4 font-mono text-[11px] text-ink-soft/60 uppercase tracking-wider italic">Empty Tier</div>`
        : tierItems.map((item) => {
            if (compactMode) {
              return `
                <a
                  href="${escapeHtml(item.href)}"
                  class="group inline-flex items-center gap-2 px-3 py-2 bg-paper border-[1.5px] border-ink shadow-[3px_3px_0_#0A090D] hover:-translate-x-0.5 hover:-translate-y-0.5 hover:shadow-[5px_5px_0_#0A090D] transition-all"
                  title="${escapeHtml(item.title)} (${formatScore(item.score)})"
                >
                  <span class="font-display text-base uppercase leading-none text-ink group-hover:underline">${escapeHtml(item.title)}</span>
                  <span class="px-1.5 py-0.5 font-mono text-[10px] font-bold border border-ink" style="background:${tier.color}; color:${tier.ink};">
                    ${formatScore(item.score)}
                  </span>
                </a>
              `;
            }

            return `
              <a
                href="${escapeHtml(item.href)}"
                class="group w-[112px] sm:w-[126px] shrink-0 bg-paper border-[1.5px] border-ink shadow-[3px_3px_0_#0A090D] hover:-translate-y-1 hover:shadow-[5px_5px_0_#0A090D] transition-all overflow-hidden flex flex-col"
                title="${escapeHtml(item.title)} — ${formatScore(item.score)}/10"
              >
                <div class="relative aspect-[2/3] bg-obsidian border-b-[1.5px] border-ink overflow-hidden flex items-center justify-center">
                  ${item.posterUrl
                    ? `<img src="${escapeHtml(item.posterUrl)}" alt="${escapeHtml(item.title)}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" />`
                    : `<span class="font-mono text-[9px] text-white/40 text-center px-2">${escapeHtml(item.title)}</span>`
                  }
                  <span
                    class="absolute top-1.5 right-1.5 px-1.5 py-0.5 font-mono text-[10px] font-extrabold border border-ink shadow-[2px_2px_0_#0A090D]"
                    style="background:${tier.color}; color:${tier.ink};"
                  >
                    ${formatScore(item.score)}
                  </span>
                  ${item.metaLabel ? `
                    <span class="absolute bottom-1.5 left-1.5 px-1.5 py-0.5 bg-obsidian/90 text-white font-mono text-[8px] font-bold uppercase border border-white/25">
                      ${escapeHtml(item.metaLabel)}
                    </span>
                  ` : ''}
                </div>
                <div class="p-2 bg-paper flex-1 flex flex-col justify-between">
                  <div class="font-display text-sm uppercase leading-tight line-clamp-2 text-ink">${escapeHtml(item.title)}</div>
                  <div class="font-mono text-[9px] text-ink-soft mt-1">${item.year || 'TBA'}</div>
                </div>
              </a>
            `;
          }).join('');

      return `
        <div class="grid grid-cols-1 sm:grid-cols-12 border-b-2 border-ink last:border-b-0 bg-paper">
          <!-- Tier Letter Plate -->
          <div
            class="sm:col-span-2 lg:col-span-2 p-3 sm:p-4 flex sm:flex-col items-center justify-between sm:justify-center gap-2 border-b-[1.5px] sm:border-b-0 sm:border-r-2 border-ink select-none"
            style="background:${tier.color}; color:${tier.ink};"
          >
            <div class="flex sm:flex-col items-center gap-2 sm:gap-0.5">
              <div class="font-display text-4xl sm:text-5xl leading-none tracking-tight">${tier.label}</div>
              <div class="font-mono text-[10px] font-extrabold uppercase tracking-wider">${tier.desc}</div>
            </div>
            <div class="font-mono text-[9px] font-bold opacity-85 px-1.5 py-0.5 border border-current">
              ${tier.min.toFixed(1)}–${tier.max.toFixed(1)} · ${tierItems.length}
            </div>
          </div>

          <!-- Film Shelf -->
          <div class="sm:col-span-10 lg:col-span-10 p-3 sm:p-4 bg-dim/35 flex flex-wrap items-stretch gap-3">
            ${tilesHtml}
          </div>
        </div>
      `;
    }).join('');

    container.innerHTML = `
      <div class="border-2 border-ink shadow-[6px_6px_0_#0A090D] bg-paper overflow-hidden">
        <!-- Header Strip -->
        <div class="title-bar" style="background:${accent}; color:${accentInk}; border-bottom:2px solid #0A090D;">
          <span>${escapeHtml(title)} // ${escapeHtml(subtitle)}</span>
          <span>${items.length} RANKED · ${sCount} S-TIER · AVG ${formatScore(avgScore)}</span>
        </div>

        <!-- Controls Toolbar -->
        <div class="px-4 py-3 bg-obsidian text-white border-b-2 border-ink flex flex-wrap items-center justify-between gap-3">
          <div class="flex flex-wrap items-center gap-4 font-mono text-[11px]">
            <label class="inline-flex items-center gap-2 cursor-pointer select-none">
              <input type="checkbox" data-tier-hide-empty ${hideEmpty ? 'checked' : ''} class="w-3.5 h-3.5 accent-gold" />
              <span>HIDE EMPTY TIERS</span>
            </label>
            <label class="inline-flex items-center gap-2 cursor-pointer select-none">
              <input type="checkbox" data-tier-compact ${compactMode ? 'checked' : ''} class="w-3.5 h-3.5 accent-gold" />
              <span>COMPACT MODE</span>
            </label>
          </div>
          <!-- Reserved Export Slot for Sub-Phase 2C -->
          <div class="flex items-center gap-2" data-tier-export-slot></div>
        </div>

        <!-- Tier Rows -->
        <div>
          ${rowsHtml}
        </div>
      </div>
    `;

    const hideCb = container.querySelector('[data-tier-hide-empty]');
    const compactCb = container.querySelector('[data-tier-compact]');
    if (hideCb) {
      hideCb.addEventListener('change', () => {
        hideEmpty = hideCb.checked;
        draw();
      });
    }
    if (compactCb) {
      compactCb.addEventListener('change', () => {
        compactMode = compactCb.checked;
        draw();
      });
    }
  };

  draw();
}
