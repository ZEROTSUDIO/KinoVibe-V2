// KinoVibe V2 — Shareable Neobrutalist PNG Poster Exporter (HTML5 Canvas)
// Supports 1:1 Square, 9:16 Story, and 16:9 Wide for both Tier Lists and Dynamic 2D Matrices.
import { TIERS, getTierForScore, formatScore } from './scoring.js';
import { showToast, escapeHtml } from './ui.js';

const FORMATS = {
  square: { id: 'square', label: '1:1 Square', desc: 'X / IG Feed', width: 1080, height: 1080 },
  story:  { id: 'story',  label: '9:16 Story', desc: 'IG / TikTok', width: 1080, height: 1920 },
  wide:   { id: 'wide',   label: '16:9 Wide',  desc: 'Discord / X', width: 1600, height: 900 }
};

// Cache CORS-safe loaded poster images in memory to keep format switching snappy
const imageCache = new Map();

function toSmallTmdbUrl(url) {
  if (!url) return '';
  return url.replace(/\/t\/p\/(w\d+|original)\//, '/t/p/w185/');
}

function loadCorsImage(url) {
  const target = toSmallTmdbUrl(url);
  if (!target) return Promise.resolve(null);
  if (imageCache.has(target)) return Promise.resolve(imageCache.get(target));

  return new Promise((resolve) => {
    const img = new Image();
    img.crossOrigin = 'anonymous';
    const timer = setTimeout(() => resolve(null), 5000);
    img.onload = () => {
      clearTimeout(timer);
      imageCache.set(target, img);
      resolve(img);
    };
    img.onerror = () => {
      clearTimeout(timer);
      resolve(null);
    };
    img.src = target;
  });
}

function drawRoundedCoverImage(ctx, img, x, y, w, h) {
  const imgRatio = img.width / img.height;
  const boxRatio = w / h;
  let sx = 0, sy = 0, sw = img.width, sh = img.height;
  if (imgRatio > boxRatio) {
    sw = img.height * boxRatio;
    sx = (img.width - sw) / 2;
  } else {
    sh = img.width / boxRatio;
    sy = (img.height - sh) / 2;
  }
  ctx.drawImage(img, sx, sy, sw, sh, x, y, w, h);
}

function drawHalftoneDots(ctx, x, y, w, h, color = 'rgba(10,9,13,0.08)', spacing = 18) {
  ctx.save();
  ctx.fillStyle = color;
  for (let gx = x; gx < x + w; gx += spacing) {
    for (let gy = y; gy < y + h; gy += spacing) {
      ctx.beginPath();
      ctx.arc(gx, gy, 1.3, 0, Math.PI * 2);
      ctx.fill();
    }
  }
  ctx.restore();
}

function truncateText(ctx, text, maxWidth) {
  const str = String(text || '');
  if (ctx.measureText(str).width <= maxWidth) return str;
  let out = str;
  while (out.length > 1 && ctx.measureText(`${out}…`).width > maxWidth) {
    out = out.slice(0, -1);
  }
  return `${out}…`;
}

async function renderTierListCanvas(canvas, {
  format = 'square',
  title = 'TIER LIST',
  subtitle = 'KINOVIBE',
  accent = '#D4A318',
  accentInk = '#0A090D',
  items = [],
  hideEmpty = false,
  watermark = 'KINOVIBE // MULTI-LENS'
}) {
  const spec = FORMATS[format] || FORMATS.square;
  canvas.width = spec.width;
  canvas.height = spec.height;
  const ctx = canvas.getContext('2d');
  const W = spec.width;
  const H = spec.height;

  // 1. Canvas Paper Backdrop + Drafting Dots
  ctx.fillStyle = '#F4F1FA';
  ctx.fillRect(0, 0, W, H);
  drawHalftoneDots(ctx, 16, 16, W - 32, H - 32, 'rgba(10,9,13,0.09)', 22);

  // Outer Poster Frame with mechanical drop shadow
  const pad = Math.round(Math.min(W, H) * 0.038);
  const frameX = pad;
  const frameY = pad;
  const frameW = W - pad * 2 - 10;
  const frameH = H - pad * 2 - 10;

  ctx.fillStyle = '#0A090D';
  ctx.fillRect(frameX + 10, frameY + 10, frameW, frameH);
  ctx.fillStyle = '#FFFFFF';
  ctx.fillRect(frameX, frameY, frameW, frameH);
  ctx.lineWidth = 4;
  ctx.strokeStyle = '#0A090D';
  ctx.strokeRect(frameX, frameY, frameW, frameH);

  // 2. Top Category Accent Bar + Obsidian Title Header
  const barH = 44;
  ctx.fillStyle = accent;
  ctx.fillRect(frameX, frameY, frameW, barH);
  ctx.strokeStyle = '#0A090D';
  ctx.lineWidth = 3;
  ctx.beginPath();
  ctx.moveTo(frameX, frameY + barH);
  ctx.lineTo(frameX + frameW, frameY + barH);
  ctx.stroke();

  ctx.fillStyle = accentInk;
  ctx.font = '700 18px "Space Mono", monospace';
  ctx.textBaseline = 'middle';
  ctx.textAlign = 'left';
  ctx.fillText(subtitle.toUpperCase(), frameX + 20, frameY + barH / 2);

  const avgScore = items.length > 0
    ? items.reduce((s, i) => s + Number(i.score || 0), 0) / items.length
    : 0;
  ctx.textAlign = 'right';
  ctx.fillText(`${items.length} FILMS · AVG ${formatScore(avgScore)}`, frameX + frameW - 20, frameY + barH / 2);

  // Main Title Strip
  const headerH = format === 'wide' ? 74 : 88;
  const headerY = frameY + barH;
  ctx.fillStyle = '#0A0812';
  ctx.fillRect(frameX, headerY, frameW, headerH);
  ctx.fillStyle = '#FFFFFF';
  ctx.font = `900 ${format === 'wide' ? 42 : 50}px "Anton", Impact, sans-serif`;
  ctx.textAlign = 'left';
  ctx.textBaseline = 'middle';
  ctx.fillText(truncateText(ctx, title.toUpperCase(), frameW - 180), frameX + 24, headerY + headerH / 2 + 2);

  // KV Stamp on right
  ctx.fillStyle = accent;
  ctx.fillRect(frameX + frameW - 76, headerY + (headerH - 46) / 2, 52, 46);
  ctx.strokeStyle = '#FFFFFF';
  ctx.lineWidth = 2;
  ctx.strokeRect(frameX + frameW - 76, headerY + (headerH - 46) / 2, 52, 46);
  ctx.fillStyle = accentInk;
  ctx.font = '900 28px "Anton", Impact, sans-serif';
  ctx.textAlign = 'center';
  ctx.fillText('KV', frameX + frameW - 50, headerY + headerH / 2 + 2);

  // 3. Prepare Buckets & Preload Posters
  const buckets = new Map(TIERS.map((t) => [t.label, []]));
  for (const item of items) {
    const t = getTierForScore(item.score);
    buckets.get(t.label).push(item);
  }
  for (const list of buckets.values()) {
    list.sort((a, b) => Number(b.score) - Number(a.score) || String(a.title).localeCompare(String(b.title)));
  }

  const visibleTiers = hideEmpty
    ? TIERS.filter((t) => (buckets.get(t.label)?.length || 0) > 0)
    : TIERS;

  const footerH = 44;
  const bodyY = headerY + headerH;
  const bodyH = frameH - barH - headerH - footerH;
  const labelW = format === 'wide' ? 88 : 82;
  const shelfW = frameW - labelW;

  // Dynamic row heights proportional to item density (with sensible minimum)
  const totalVisible = Math.max(1, visibleTiers.length);
  const baseRowH = bodyH / totalVisible;

  // Determine optimal poster size so dense tiers fit cleanly across 1 or 2 sub-rows
  const maxInAnyTier = Math.max(1, ...visibleTiers.map((t) => buckets.get(t.label).length));
  const rowPad = 8;
  const gap = 6;
  let posterH = Math.min(baseRowH - rowPad * 2, format === 'story' ? 148 : 96);
  let posterW = Math.round(posterH * (2 / 3));

  // If dense (e.g. 20+ movies in one tier), automatically allow 2 rows per tier with smaller crisp posters
  const singleRowCapacity = Math.max(1, Math.floor((shelfW - rowPad * 2 + gap) / (posterW + gap)));
  let subRows = 1;
  if (maxInAnyTier > singleRowCapacity && baseRowH >= 100) {
    subRows = 2;
    posterH = Math.max(46, Math.floor((baseRowH - rowPad * 2 - gap) / 2));
    posterW = Math.max(31, Math.round(posterH * (2 / 3)));
  }

  const colsPerRow = Math.max(1, Math.floor((shelfW - rowPad * 2 + gap) / (posterW + gap)));
  const maxTilesPerTier = colsPerRow * subRows;

  // Preload only the images we'll actually draw
  const itemsToDraw = [];
  for (const t of visibleTiers) {
    const list = buckets.get(t.label);
    const limit = list.length > maxTilesPerTier ? maxTilesPerTier - 1 : list.length;
    for (let i = 0; i < limit; i++) {
      itemsToDraw.push(list[i]);
    }
  }
  const loadedEntries = await Promise.all(
    itemsToDraw.map(async (it) => [it.posterUrl, await loadCorsImage(it.posterUrl)])
  );
  const imgMap = new Map(loadedEntries);

  // 4. Draw Each Tier Row
  visibleTiers.forEach((tier, idx) => {
    const rowY = bodyY + idx * baseRowH;
    const tierItems = buckets.get(tier.label) || [];

    // Row background
    ctx.fillStyle = idx % 2 === 0 ? '#FFFFFF' : '#F8F6FC';
    ctx.fillRect(frameX + labelW, rowY, shelfW, baseRowH);

    // Tier Label Plate
    ctx.fillStyle = tier.color;
    ctx.fillRect(frameX, rowY, labelW, baseRowH);

    // Tier Letter
    ctx.fillStyle = tier.ink;
    ctx.font = `900 ${Math.min(52, Math.max(28, Math.round(baseRowH * 0.44)))}px "Anton", Impact, sans-serif`;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(tier.label, frameX + labelW / 2, rowY + baseRowH / 2 - 6);

    ctx.font = '700 12px "Space Mono", monospace';
    ctx.fillText(`${tierItems.length}`, frameX + labelW / 2, rowY + baseRowH / 2 + Math.min(24, baseRowH * 0.25));

    // Row dividers
    ctx.strokeStyle = '#0A090D';
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.moveTo(frameX, rowY);
    ctx.lineTo(frameX + frameW, rowY);
    ctx.moveTo(frameX + labelW, rowY);
    ctx.lineTo(frameX + labelW, rowY + baseRowH);
    ctx.stroke();

    if (tierItems.length === 0) {
      ctx.fillStyle = 'rgba(75,69,86,0.45)';
      ctx.font = '700 14px "Space Mono", monospace';
      ctx.textAlign = 'left';
      ctx.textBaseline = 'middle';
      ctx.fillText('— EMPTY TIER', frameX + labelW + 18, rowY + baseRowH / 2);
      return;
    }

    const overflowCount = tierItems.length > maxTilesPerTier
      ? tierItems.length - (maxTilesPerTier - 1)
      : 0;
    const drawLimit = overflowCount > 0 ? maxTilesPerTier - 1 : tierItems.length;

    const totalGridH = subRows === 1 || tierItems.length <= colsPerRow
      ? posterH
      : posterH * 2 + gap;
    const startY = rowY + Math.max(rowPad, (baseRowH - totalGridH) / 2);

    for (let i = 0; i < drawLimit; i++) {
      const item = tierItems[i];
      const col = i % colsPerRow;
      const sRow = Math.floor(i / colsPerRow);
      const tx = frameX + labelW + rowPad + col * (posterW + gap);
      const ty = startY + sRow * (posterH + gap);

      // Poster shadow + box
      ctx.fillStyle = '#0A090D';
      ctx.fillRect(tx + 2, ty + 2, posterW, posterH);
      ctx.fillStyle = '#140C24';
      ctx.fillRect(tx, ty, posterW, posterH);

      const img = imgMap.get(item.posterUrl);
      if (img) {
        drawRoundedCoverImage(ctx, img, tx, ty, posterW, posterH);
      } else {
        ctx.fillStyle = 'rgba(255,255,255,0.75)';
        ctx.font = `700 ${Math.max(8, Math.round(posterW * 0.22))}px "Space Mono", monospace`;
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        ctx.fillText(truncateText(ctx, item.title, posterW - 6), tx + posterW / 2, ty + posterH / 2);
      }

      ctx.strokeStyle = '#0A090D';
      ctx.lineWidth = 2;
      ctx.strokeRect(tx, ty, posterW, posterH);

      // Score corner pill
      const pillW = Math.max(24, Math.round(posterW * 0.56));
      const pillH = Math.max(13, Math.round(posterH * 0.19));
      ctx.fillStyle = tier.color;
      ctx.fillRect(tx + posterW - pillW, ty + posterH - pillH, pillW, pillH);
      ctx.strokeStyle = '#0A090D';
      ctx.lineWidth = 1.5;
      ctx.strokeRect(tx + posterW - pillW, ty + posterH - pillH, pillW, pillH);
      ctx.fillStyle = tier.ink;
      ctx.font = `800 ${Math.max(9, Math.round(pillH * 0.72))}px "Space Mono", monospace`;
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText(formatScore(item.score), tx + posterW - pillW / 2, ty + posterH - pillH / 2 + 0.5);
    }

    // Draw "+N MORE" badge tile if tier overflowed
    if (overflowCount > 0) {
      const i = drawLimit;
      const col = i % colsPerRow;
      const sRow = Math.floor(i / colsPerRow);
      const tx = frameX + labelW + rowPad + col * (posterW + gap);
      const ty = startY + sRow * (posterH + gap);

      ctx.fillStyle = '#0A0812';
      ctx.fillRect(tx, ty, posterW, posterH);
      ctx.strokeStyle = '#0A090D';
      ctx.lineWidth = 2;
      ctx.strokeRect(tx, ty, posterW, posterH);

      ctx.fillStyle = tier.color;
      ctx.font = `900 ${Math.max(14, Math.round(posterW * 0.36))}px "Anton", Impact, sans-serif`;
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText(`+${overflowCount}`, tx + posterW / 2, ty + posterH / 2 - 5);
      ctx.fillStyle = '#FFFFFF';
      ctx.font = '700 9px "Space Mono", monospace';
      ctx.fillText('MORE', tx + posterW / 2, ty + posterH / 2 + 11);
    }
  });

  // 5. Bottom Watermark Bar
  const footerY = frameY + frameH - footerH;
  ctx.fillStyle = '#0A0812';
  ctx.fillRect(frameX, footerY, frameW, footerH);
  ctx.strokeStyle = '#0A090D';
  ctx.lineWidth = 3;
  ctx.beginPath();
  ctx.moveTo(frameX, footerY);
  ctx.lineTo(frameX + frameW, footerY);
  ctx.stroke();

  ctx.fillStyle = '#FFFFFF';
  ctx.font = '700 15px "Space Mono", monospace';
  ctx.textAlign = 'left';
  ctx.textBaseline = 'middle';
  ctx.fillText(watermark.toUpperCase(), frameX + 20, footerY + footerH / 2);

  ctx.fillStyle = '#D4A318';
  ctx.textAlign = 'right';
  ctx.fillText('KINOVIBE · MULTI-LENS COLLECTIONS', frameX + frameW - 20, footerY + footerH / 2);
}

async function renderMatrixCanvas(canvas, {
  format = 'square',
  title = '2D MATRIX',
  subtitle = 'KINOVIBE',
  accent = '#E8631F',
  accentInk = '#FFFFFF',
  points = [],
  xLabel = 'Story',
  yLabel = 'Action',
  minBound = 0,
  midVal = 5.0,
  nodeStyle = 'dots',
  watermark = 'KINOVIBE // MULTI-LENS'
}) {
  const spec = FORMATS[format] || FORMATS.square;
  canvas.width = spec.width;
  canvas.height = spec.height;
  const ctx = canvas.getContext('2d');
  const W = spec.width;
  const H = spec.height;

  // 1. Dark Obsidian Editorial Poster Base
  ctx.fillStyle = '#0A0812';
  ctx.fillRect(0, 0, W, H);
  drawHalftoneDots(ctx, 16, 16, W - 32, H - 32, 'rgba(255,255,255,0.06)', 24);

  const pad = Math.round(Math.min(W, H) * 0.036);
  const frameX = pad;
  const frameY = pad;
  const frameW = W - pad * 2 - 10;
  const frameH = H - pad * 2 - 10;

  ctx.fillStyle = accent;
  ctx.fillRect(frameX + 10, frameY + 10, frameW, frameH);
  ctx.fillStyle = '#0F0D18';
  ctx.fillRect(frameX, frameY, frameW, frameH);
  ctx.strokeStyle = '#FFFFFF';
  ctx.lineWidth = 3;
  ctx.strokeRect(frameX, frameY, frameW, frameH);

  // 2. Top Accent Strip + Title
  const barH = 44;
  ctx.fillStyle = accent;
  ctx.fillRect(frameX, frameY, frameW, barH);
  ctx.fillStyle = accentInk;
  ctx.font = '700 17px "Space Mono", monospace';
  ctx.textBaseline = 'middle';
  ctx.textAlign = 'left';
  ctx.fillText(subtitle.toUpperCase(), frameX + 20, frameY + barH / 2);
  ctx.textAlign = 'right';
  ctx.fillText(`${points.length} FILMS · ${xLabel.toUpperCase()} × ${yLabel.toUpperCase()} (${minBound}–10)`, frameX + frameW - 20, frameY + barH / 2);

  const headerH = 80;
  const headerY = frameY + barH;
  ctx.fillStyle = '#0A0812';
  ctx.fillRect(frameX, headerY, frameW, headerH);
  ctx.fillStyle = '#FFFFFF';
  ctx.font = '900 46px "Anton", Impact, sans-serif';
  ctx.textAlign = 'left';
  ctx.fillText(truncateText(ctx, title.toUpperCase(), frameW - 140), frameX + 24, headerY + headerH / 2 + 2);

  // 3. Compute Square Coordinate Board Geometry
  const footerH = 46;
  const contentY = headerY + headerH + 20;
  const contentH = frameH - barH - headerH - footerH - 40;
  const contentW = frameW - 60;

  const boardSize = format === 'wide'
    ? Math.min(contentH - 36, Math.round(contentW * 0.56))
    : Math.min(contentW - 44, contentH - (format === 'story' ? 280 : 60));

  const boardX = format === 'wide'
    ? frameX + 64
    : frameX + Math.round((frameW - boardSize) / 2);
  const boardY = contentY + Math.round((contentH - boardSize - (format === 'story' ? 180 : 14)) / 2);

  // Board Box
  ctx.fillStyle = '#08070D';
  ctx.fillRect(boardX, boardY, boardSize, boardSize);
  ctx.strokeStyle = 'rgba(255,255,255,0.45)';
  ctx.lineWidth = 2.5;
  ctx.strokeRect(boardX, boardY, boardSize, boardSize);

  // Subtle Quarter Grid Lines
  ctx.strokeStyle = 'rgba(255,255,255,0.09)';
  ctx.lineWidth = 1;
  [0.25, 0.75].forEach((r) => {
    const gx = boardX + boardSize * (0.04 + r * 0.92);
    const gy = boardY + boardSize * (0.04 + r * 0.92);
    ctx.beginPath();
    ctx.moveTo(gx, boardY);
    ctx.lineTo(gx, boardY + boardSize);
    ctx.moveTo(boardX, gy);
    ctx.lineTo(boardX + boardSize, gy);
    ctx.stroke();
  });

  // Midpoint Crosshairs
  ctx.save();
  ctx.setLineDash([7, 6]);
  ctx.strokeStyle = 'rgba(255,255,255,0.35)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.moveTo(boardX + boardSize / 2, boardY);
  ctx.lineTo(boardX + boardSize / 2, boardY + boardSize);
  ctx.moveTo(boardX, boardY + boardSize / 2);
  ctx.lineTo(boardX + boardSize, boardY + boardSize / 2);
  ctx.stroke();
  ctx.restore();

  // Quadrant Watermarks
  const quadrants = { tr: 0, tl: 0, br: 0, bl: 0 };
  for (const p of points) {
    if (p.x >= midVal && p.y >= midVal) quadrants.tr++;
    else if (p.x < midVal && p.y >= midVal) quadrants.tl++;
    else if (p.x >= midVal && p.y < midVal) quadrants.br++;
    else quadrants.bl++;
  }

  ctx.font = '700 13px "Space Mono", monospace';
  ctx.textBaseline = 'top';
  ctx.textAlign = 'right';
  ctx.fillStyle = '#D4A318';
  ctx.fillText(`★ PEAK (${quadrants.tr})`, boardX + boardSize - 14, boardY + 12);

  ctx.textAlign = 'left';
  ctx.fillStyle = 'rgba(255,255,255,0.65)';
  ctx.fillText(`HIGH ${yLabel.toUpperCase()} (${quadrants.tl})`, boardX + 14, boardY + 12);

  ctx.textBaseline = 'bottom';
  ctx.textAlign = 'right';
  ctx.fillText(`HIGH ${xLabel.toUpperCase()} (${quadrants.br})`, boardX + boardSize - 14, boardY + boardSize - 12);

  ctx.textAlign = 'left';
  ctx.fillStyle = '#D91E2B';
  ctx.fillText(`SKIP (${quadrants.bl})`, boardX + 14, boardY + boardSize - 12);

  // Axis Labels
  ctx.fillStyle = 'rgba(255,255,255,0.8)';
  ctx.font = '700 14px "Space Mono", monospace';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'top';
  ctx.fillText(`← ${xLabel.toUpperCase()} (${minBound}–10) →`, boardX + boardSize / 2, boardY + boardSize + 12);

  ctx.save();
  ctx.translate(boardX - 22, boardY + boardSize / 2);
  ctx.rotate(-Math.PI / 2);
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText(`← ${yLabel.toUpperCase()} (${minBound}–10) →`, 0, 0);
  ctx.restore();

  // 4. Preload Posters if Poster Mode
  const imgMap = new Map();
  if (nodeStyle === 'posters') {
    const loaded = await Promise.all(
      points.map(async (p) => [p.movie.poster_url, await loadCorsImage(p.movie.poster_url)])
    );
    loaded.forEach(([k, v]) => imgMap.set(k, v));
  }

  // Draw Plotted Nodes
  const pinW = Math.round(boardSize * 0.052);
  const pinH = Math.round(pinW * 1.5);
  const dotR = Math.max(7, Math.round(boardSize * 0.012));

  for (const p of points) {
    const px = boardX + boardSize * (0.04 + p.normX * 0.92);
    const py = boardY + boardSize * (0.96 - p.normY * 0.92);

    if (nodeStyle === 'posters') {
      const rx = px - pinW / 2;
      const ry = py - pinH / 2;
      ctx.fillStyle = '#0A090D';
      ctx.fillRect(rx + 2, ry + 2, pinW, pinH);
      ctx.fillStyle = '#140C24';
      ctx.fillRect(rx, ry, pinW, pinH);
      const img = imgMap.get(p.movie.poster_url);
      if (img) {
        drawRoundedCoverImage(ctx, img, rx, ry, pinW, pinH);
      }
      ctx.strokeStyle = p.tier.color;
      ctx.lineWidth = 2.5;
      ctx.strokeRect(rx, ry, pinW, pinH);
    } else {
      ctx.beginPath();
      ctx.arc(px, py, dotR, 0, Math.PI * 2);
      ctx.fillStyle = p.tier.color;
      ctx.fill();
      ctx.lineWidth = 2;
      ctx.strokeStyle = '#0A090D';
      ctx.stroke();
    }
  }

  // 5. Extra Top-Ranked Highlight Panel for Wide / Story Formats
  const top3 = [...points]
    .sort((a, b) => Number(b.review.final_score) - Number(a.review.final_score))
    .slice(0, format === 'story' ? 5 : 4);

  if (format === 'wide') {
    const panelX = boardX + boardSize + 36;
    const panelW = frameX + frameW - panelX - 24;
    let cy = boardY;

    ctx.fillStyle = accent;
    ctx.fillRect(panelX, cy, panelW, 34);
    ctx.fillStyle = accentInk;
    ctx.font = '700 14px "Space Mono", monospace';
    ctx.textAlign = 'left';
    ctx.textBaseline = 'middle';
    ctx.fillText('QUADRANT BREAKDOWN', panelX + 12, cy + 17);
    cy += 48;

    const qRows = [
      ['★ PEAK', quadrants.tr, '#D4A318'],
      [`HIGH ${yLabel.toUpperCase()}`, quadrants.tl, '#FFFFFF'],
      [`HIGH ${xLabel.toUpperCase()}`, quadrants.br, '#FFFFFF'],
      ['SKIP ZONE', quadrants.bl, '#D91E2B']
    ];
    for (const [lbl, cnt, col] of qRows) {
      ctx.fillStyle = '#14111F';
      ctx.fillRect(panelX, cy, panelW, 42);
      ctx.strokeStyle = 'rgba(255,255,255,0.2)';
      ctx.lineWidth = 1.5;
      ctx.strokeRect(panelX, cy, panelW, 42);
      ctx.fillStyle = col;
      ctx.font = '700 13px "Space Mono", monospace';
      ctx.textAlign = 'left';
      ctx.fillText(lbl, panelX + 12, cy + 21);
      ctx.fillStyle = '#FFFFFF';
      ctx.font = '900 22px "Anton", Impact, sans-serif';
      ctx.textAlign = 'right';
      ctx.fillText(String(cnt), panelX + panelW - 14, cy + 22);
      cy += 50;
    }

    cy += 16;
    ctx.fillStyle = 'rgba(255,255,255,0.6)';
    ctx.font = '700 12px "Space Mono", monospace';
    ctx.textAlign = 'left';
    ctx.fillText('TOP RATED IN COLLECTION', panelX, cy);
    cy += 18;

    for (const p of top3) {
      ctx.fillStyle = '#14111F';
      ctx.fillRect(panelX, cy, panelW, 40);
      ctx.fillStyle = p.tier.color;
      ctx.fillRect(panelX, cy, 8, 40);
      ctx.fillStyle = '#FFFFFF';
      ctx.font = '700 14px "Space Mono", monospace';
      ctx.textAlign = 'left';
      ctx.fillText(truncateText(ctx, p.movie.title, panelW - 76), panelX + 18, cy + 20);
      ctx.fillStyle = p.tier.color;
      ctx.textAlign = 'right';
      ctx.fillText(formatScore(p.review.final_score), panelX + panelW - 12, cy + 20);
      cy += 48;
    }
  } else if (format === 'story') {
    let cy = boardY + boardSize + 54;
    const panelX = frameX + 28;
    const panelW = frameW - 56;
    ctx.fillStyle = accent;
    ctx.fillRect(panelX, cy, panelW, 34);
    ctx.fillStyle = accentInk;
    ctx.font = '700 15px "Space Mono", monospace';
    ctx.textAlign = 'left';
    ctx.textBaseline = 'middle';
    ctx.fillText('TOP FILMS ON THIS MATRIX', panelX + 14, cy + 17);
    cy += 46;

    for (const p of top3) {
      if (cy + 46 > frameY + frameH - footerH - 12) break;
      ctx.fillStyle = '#14111F';
      ctx.fillRect(panelX, cy, panelW, 42);
      ctx.fillStyle = p.tier.color;
      ctx.fillRect(panelX, cy, 10, 42);
      ctx.fillStyle = '#FFFFFF';
      ctx.font = '700 15px "Space Mono", monospace';
      ctx.textAlign = 'left';
      ctx.fillText(truncateText(ctx, `${p.movie.title} (${p.movie.year || 'TBA'})`, panelW - 180), panelX + 20, cy + 21);
      ctx.fillStyle = p.tier.color;
      ctx.textAlign = 'right';
      ctx.fillText(`${p.tier.label} · ${formatScore(p.review.final_score)}`, panelX + panelW - 16, cy + 21);
      cy += 50;
    }
  }

  // 6. Footer Watermark
  const footerY = frameY + frameH - footerH;
  ctx.fillStyle = '#0A0812';
  ctx.fillRect(frameX, footerY, frameW, footerH);
  ctx.strokeStyle = 'rgba(255,255,255,0.25)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.moveTo(frameX, footerY);
  ctx.lineTo(frameX + frameW, footerY);
  ctx.stroke();

  ctx.fillStyle = '#FFFFFF';
  ctx.font = '700 15px "Space Mono", monospace';
  ctx.textAlign = 'left';
  ctx.textBaseline = 'middle';
  ctx.fillText(watermark.toUpperCase(), frameX + 20, footerY + footerH / 2);

  ctx.fillStyle = '#D4A318';
  ctx.textAlign = 'right';
  ctx.fillText('KINOVIBE · MULTI-LENS COLLECTIONS', frameX + frameW - 20, footerY + footerH / 2);
}

/**
 * Opens an interactive Neobrutalist Export Poster Modal for either a Tier List or 2D Matrix.
 */
export function openExportModal(config) {
  let existing = document.getElementById('kv-export-modal');
  if (existing) existing.remove();

  let activeFormat = 'square';
  let hideEmpty = Boolean(config.hideEmpty);
  let nodeStyle = config.nodeStyle || 'dots';
  let isRendering = false;

  const modal = document.createElement('div');
  modal.id = 'kv-export-modal';
  modal.className = 'fixed inset-0 z-50 flex items-center justify-center p-4 bg-obsidian/80 backdrop-blur-[2px]';

  const formatBtnsHtml = Object.values(FORMATS).map((f) => `
    <button
      type="button"
      data-exp-format="${f.id}"
      class="lens-tab py-1.5 px-3 text-[11px] ${f.id === activeFormat ? 'is-active' : ''}"
      style="--lens-accent:${config.accent || '#E8631F'}; --lens-ink:${config.accentInk || '#FFFFFF'};"
    >
      <span>${f.label}</span>
      <span class="opacity-70 text-[9px] hidden sm:inline">(${f.desc})</span>
    </button>
  `).join('');

  const extraControlHtml = config.type === 'tierlist'
    ? `
      <label class="inline-flex items-center gap-2 font-mono text-[11px] font-bold cursor-pointer select-none">
        <input type="checkbox" id="kv-exp-hide-empty" ${hideEmpty ? 'checked' : ''} class="w-4 h-4 accent-obsidian" />
        <span>HIDE EMPTY TIERS</span>
      </label>
    `
    : `
      <button type="button" id="kv-exp-node-toggle" class="btn-brutal py-1.5 px-3 text-[11px]">
        ${nodeStyle === 'posters' ? 'Switch to Clean Dots' : 'Switch to Poster Pins'}
      </button>
    `;

  modal.innerHTML = `
    <div class="w-full max-w-4xl max-h-[92vh] bg-paper border-2 border-ink shadow-[10px_10px_0_#0A090D] flex flex-col overflow-hidden">
      <!-- Top Bar -->
      <div class="title-bar" style="background:${config.accent || '#0A0812'}; color:${config.accentInk || '#FFFFFF'}; border-bottom:2px solid #0A090D;">
        <span>EXPORT POSTER PNG // ${escapeHtml((config.title || 'KINOVIBE').toUpperCase())}</span>
        <button type="button" id="kv-exp-close" class="px-2 py-0.5 border border-current font-mono text-xs font-bold hover:opacity-75">
          ESC ✕
        </button>
      </div>

      <!-- Controls -->
      <div class="p-4 bg-dim border-b-2 border-ink flex flex-wrap items-center justify-between gap-3">
        <div class="flex flex-wrap items-center gap-2">
          ${formatBtnsHtml}
        </div>
        <div class="flex items-center gap-3">
          ${extraControlHtml}
        </div>
      </div>

      <!-- Canvas Preview Stage -->
      <div class="flex-1 overflow-auto p-5 bg-[#12101A] flex items-center justify-center relative min-h-[320px]">
        <div id="kv-exp-loading" class="hidden absolute inset-0 bg-obsidian/75 flex items-center justify-center z-10 font-mono text-xs font-bold text-gold uppercase tracking-widest">
          RENDERING HIGH-RES POSTER...
        </div>
        <canvas
          id="kv-exp-canvas"
          class="max-w-full max-h-[54vh] w-auto h-auto border-2 border-white/20 shadow-[6px_6px_0_#0A090D]"
        ></canvas>
      </div>

      <!-- Action Footer -->
      <div class="p-4 bg-paper border-t-2 border-ink flex flex-wrap items-center justify-between gap-3">
        <span id="kv-exp-dims" class="font-mono text-[11px] text-ink-soft">1080 × 1080 px · High-DPI PNG</span>
        <div class="flex flex-wrap items-center gap-2.5">
          <button type="button" id="kv-exp-copy" class="btn-brutal text-xs py-2.5 px-4">
            Copy Image
          </button>
          <button
            type="button"
            id="kv-exp-download"
            class="btn-brutal text-xs py-2.5 px-5"
            style="--lens-accent:${config.accent || '#E8631F'}; --lens-ink:${config.accentInk || '#FFFFFF'}; background:var(--lens-accent); color:var(--lens-ink);"
          >
            ↓ Download PNG
          </button>
        </div>
      </div>
    </div>
  `;

  document.body.appendChild(modal);

  const canvas = modal.querySelector('#kv-exp-canvas');
  const loadingEl = modal.querySelector('#kv-exp-loading');
  const dimsEl = modal.querySelector('#kv-exp-dims');
  const downloadBtn = modal.querySelector('#kv-exp-download');
  const copyBtn = modal.querySelector('#kv-exp-copy');

  const closeModal = () => {
    modal.remove();
    document.removeEventListener('keydown', onKeyDown);
  };
  const onKeyDown = (e) => {
    if (e.key === 'Escape') closeModal();
  };

  modal.addEventListener('click', (e) => {
    if (e.target === modal) closeModal();
  });
  modal.querySelector('#kv-exp-close').addEventListener('click', closeModal);
  document.addEventListener('keydown', onKeyDown);

  const renderPreview = async () => {
    if (isRendering) return;
    isRendering = true;
    loadingEl.classList.remove('hidden');

    const spec = FORMATS[activeFormat];
    dimsEl.textContent = `${spec.width} × ${spec.height} px · High-Res PNG`;

    try {
      if (document.fonts?.ready) {
        await document.fonts.ready;
      }
      if (config.type === 'tierlist') {
        await renderTierListCanvas(canvas, {
          ...config,
          format: activeFormat,
          hideEmpty
        });
      } else {
        await renderMatrixCanvas(canvas, {
          ...config,
          format: activeFormat,
          nodeStyle
        });
      }
    } catch (err) {
      showToast(err.message || 'Failed to render poster preview.', 'error');
    } finally {
      loadingEl.classList.add('hidden');
      isRendering = false;
    }
  };

  modal.querySelectorAll('[data-exp-format]').forEach((btn) => {
    btn.addEventListener('click', () => {
      activeFormat = btn.dataset.expFormat;
      modal.querySelectorAll('[data-exp-format]').forEach((b) => {
        b.classList.toggle('is-active', b.dataset.expFormat === activeFormat);
      });
      renderPreview();
    });
  });

  const hideCb = modal.querySelector('#kv-exp-hide-empty');
  if (hideCb) {
    hideCb.addEventListener('change', () => {
      hideEmpty = hideCb.checked;
      renderPreview();
    });
  }

  const nodeToggleBtn = modal.querySelector('#kv-exp-node-toggle');
  if (nodeToggleBtn) {
    nodeToggleBtn.addEventListener('click', () => {
      nodeStyle = nodeStyle === 'posters' ? 'dots' : 'posters';
      nodeToggleBtn.textContent = nodeStyle === 'posters' ? 'Switch to Clean Dots' : 'Switch to Poster Pins';
      renderPreview();
    });
  }

  downloadBtn.addEventListener('click', () => {
    canvas.toBlob((blob) => {
      if (!blob) {
        showToast('Could not generate PNG file.', 'error');
        return;
      }
      const slug = (config.filenameSlug || 'kinovibe-poster').replace(/[^a-z0-9-_]/gi, '-').toLowerCase();
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `${slug}-${activeFormat}.png`;
      document.body.appendChild(a);
      a.click();
      a.remove();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
      showToast('Poster PNG downloaded!', 'success');
    }, 'image/png');
  });

  copyBtn.addEventListener('click', async () => {
    if (!navigator.clipboard || typeof window.ClipboardItem === 'undefined') {
      showToast('Clipboard image copy is not supported in this browser — use Download PNG instead.', 'warning');
      return;
    }
    canvas.toBlob(async (blob) => {
      if (!blob) return;
      try {
        await navigator.clipboard.write([new window.ClipboardItem({ 'image/png': blob })]);
        showToast('Poster image copied to clipboard!', 'success');
      } catch {
        showToast('Clipboard write blocked — use Download PNG instead.', 'warning');
      }
    }, 'image/png');
  });

  renderPreview();
}
