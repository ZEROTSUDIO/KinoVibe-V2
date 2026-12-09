// KinoVibe V2 — Compact Neobrutalist Auto Tier List (S–F) Renderer
// Sized for high visibility (64px tier plates, 68×102px full-bleed poster tiles) inspired by KinoVibe v1.
import { TIERS, getTierForScore, formatScore } from './scoring.js';
import { openExportModal } from './export-image.js';
import { escapeHtml } from './ui.js';

/**
 * Renders an interactive compact S–F Tier List into `container`.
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
        ? `<div class="flex items-center px-2 py-2 font-mono text-[10px] text-ink-soft/60 uppercase tracking-wider italic">Empty</div>`
        : tierItems.map((item) => {
            if (compactMode) {
              return `
                <a
                  href="${escapeHtml(item.href)}"
                  class="group inline-flex items-center gap-1.5 px-2 py-1 bg-paper border-[1.5px] border-ink shadow-[2px_2px_0_#0A090D] hover:-translate-y-0.5 hover:shadow-[3px_3px_0_#0A090D] transition-all"
                  title="${escapeHtml(item.title)} (${item.year || 'TBA'}) — ${formatScore(item.score)}/10"
                >
                  <span class="font-body text-xs font-bold leading-none text-ink group-hover:underline">${escapeHtml(item.title)}</span>
                  <span class="px-1 py-0.5 font-mono text-[9px] font-extrabold border border-ink leading-none" style="background:${tier.color}; color:${tier.ink};">
                    ${formatScore(item.score)}
                  </span>
                </a>
              `;
            }

            // Compact full-bleed 68x102px poster tile (54x81px on mobile) — fits ~13 per row!
            return `
              <a
                href="${escapeHtml(item.href)}"
                class="group relative w-[54px] h-[81px] sm:w-[68px] sm:h-[102px] shrink-0 bg-obsidian border-[1.5px] border-ink shadow-[2px_2px_0_#0A090D] hover:-translate-y-1 hover:scale-105 hover:z-20 hover:shadow-[4px_4px_0_#0A090D] transition-all overflow-hidden block"
                title="${escapeHtml(item.title)} (${item.year || 'TBA'}) — ${formatScore(item.score)}/10"
              >
                ${item.posterUrl
                  ? `<img src="${escapeHtml(item.posterUrl)}" alt="${escapeHtml(item.title)}" class="w-full h-full object-cover block" loading="lazy" />`
                  : `<div class="w-full h-full flex flex-col items-center justify-center p-1 text-center bg-obsidian">
                       <span class="font-display text-lg text-white/30 leading-none">${escapeHtml((item.title || '?').slice(0, 1))}</span>
                       <span class="font-mono text-[7px] text-white/70 leading-tight line-clamp-2 mt-0.5">${escapeHtml(item.title)}</span>
                     </div>`
                }

                <!-- Hover Title Overlay -->
                <div class="absolute inset-x-0 top-0 bg-obsidian/90 px-1 py-0.5 opacity-0 group-hover:opacity-100 transition-opacity pointer-events-none">
                  <div class="font-mono text-[8px] font-bold text-white leading-tight line-clamp-2">${escapeHtml(item.title)}</div>
                </div>

                <!-- Crisp Score Pill (bottom-right) -->
                <span
                  class="absolute bottom-0.5 right-0.5 px-1 py-0.5 font-mono text-[9px] font-extrabold leading-none border border-ink"
                  style="background:${tier.color}; color:${tier.ink};"
                >
                  ${formatScore(item.score)}
                </span>

                ${item.metaLabel ? `
                  <span class="absolute top-0.5 left-0.5 px-1 py-0.5 bg-obsidian/90 text-white font-mono text-[7px] font-bold leading-none border border-white/25 group-hover:opacity-0 transition-opacity">
                    ${escapeHtml(item.metaLabel)}
                  </span>
                ` : ''}
              </a>
            `;
          }).join('');

      return `
        <div class="flex items-stretch border-b-2 border-ink last:border-b-0 bg-paper min-h-[72px] sm:min-h-[86px]">
          <!-- Compact 56px/68px Tier Letter Plate -->
          <div
            class="w-[56px] sm:w-[68px] shrink-0 py-2 px-1 flex flex-col items-center justify-center gap-0.5 border-r-2 border-ink select-none text-center"
            style="background:${tier.color}; color:${tier.ink};"
            title="${tier.label}-Tier (${tier.desc}): ${tier.min.toFixed(1)}–${tier.max.toFixed(1)}"
          >
            <div class="font-display text-3xl sm:text-4xl leading-none tracking-tight">${tier.label}</div>
            <div class="font-mono text-[8px] font-extrabold uppercase tracking-tight opacity-85">${tierItems.length}</div>
          </div>

          <!-- Dense Film Shelf -->
          <div class="flex-1 p-2 sm:p-2.5 bg-dim/35 flex flex-wrap items-center gap-1.5 sm:gap-2">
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

        <!-- Compact Controls Toolbar -->
        <div class="px-3.5 py-2.5 bg-obsidian text-white border-b-2 border-ink flex flex-wrap items-center justify-between gap-3">
          <div class="flex flex-wrap items-center gap-4 font-mono text-[10px]">
            <label class="inline-flex items-center gap-1.5 cursor-pointer select-none">
              <input type="checkbox" data-tier-hide-empty ${hideEmpty ? 'checked' : ''} class="w-3.5 h-3.5 accent-gold" />
              <span>HIDE EMPTY TIERS</span>
            </label>
            <label class="inline-flex items-center gap-1.5 cursor-pointer select-none">
              <input type="checkbox" data-tier-compact ${compactMode ? 'checked' : ''} class="w-3.5 h-3.5 accent-gold" />
              <span>TITLE CHIPS MODE</span>
            </label>
          </div>
          <div class="flex items-center gap-2" data-tier-export-slot>
            <button
              type="button"
              data-tier-export-btn
              class="btn-brutal py-1 px-3 text-[10px]"
              style="--lens-accent:${accent}; --lens-ink:${accentInk}; background:${accent}; color:${accentInk};"
            >
              📸 Export PNG
            </button>
          </div>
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

    const exportBtn = container.querySelector('[data-tier-export-btn]');
    if (exportBtn) {
      exportBtn.addEventListener('click', () => {
        openExportModal({
          type: 'tierlist',
          title,
          subtitle,
          accent,
          accentInk,
          items,
          hideEmpty,
          filenameSlug: `${title}-tierlist`
        });
      });
    }
  };

  draw();
}
