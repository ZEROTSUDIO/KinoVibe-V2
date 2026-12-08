// KinoVibe V2 — Generalized N-Metric, Personal Bias & Multi-Lens Overall Scoring Engine
// Mirrors PostgreSQL trigger `calculate_review_scores()` 1:1.

export const TIERS = [
  { label: 'S', min: 9.0, max: 10.0, color: '#D4A318', ink: '#0A090D', desc: 'Masterpiece' },
  { label: 'A', min: 8.0, max: 8.9,  color: '#E8631F', ink: '#FFFFFF', desc: 'Great' },
  { label: 'B', min: 7.0, max: 7.9,  color: '#1B8F9E', ink: '#FFFFFF', desc: 'Good' },
  { label: 'C', min: 6.0, max: 6.9,  color: '#7C3AED', ink: '#FFFFFF', desc: 'Decent' },
  { label: 'D', min: 5.0, max: 5.9,  color: '#5BB8D4', ink: '#0A090D', desc: 'Mediocre' },
  { label: 'E', min: 4.0, max: 4.9,  color: '#D91E2B', ink: '#FFFFFF', desc: 'Poor' },
  { label: 'F', min: 0.0, max: 3.9,  color: '#4B4556', ink: '#FFFFFF', desc: 'Skip' }
];

function parseNumeric(raw, fallback = 0) {
  if (typeof raw === 'number') return Number.isFinite(raw) ? raw : fallback;
  if (raw === null || raw === undefined) return fallback;
  const clean = String(raw).trim().replace(/\s+/g, '').replace(',', '.');
  const parsed = parseFloat(clean);
  return Number.isFinite(parsed) ? parsed : fallback;
}

function clamp(val, min, max) {
  return Math.max(min, Math.min(max, val));
}

function round1(val) {
  return Math.round(val * 10) / 10;
}

/**
 * Calculates base_score, totalBias, and final_score for ANY category with N metrics.
 *
 * Base  = round(sum(metrics) / N, 1)
 * Final = clamp(0, 10, round((sum(metrics) + totalBias) / N, 1))
 *
 * @param {Record<string, number>} metricScores - e.g. { story: 8.5, scary: 9.0, visual: 8.0, atmosphere: 9.2 }
 * @param {string[] | Array<{key: string}>} metricDefs - ordered metric keys or metric definition objects
 * @param {Array<number | {label?: string, amount: number|string}>} biases
 */
export function calcCategoryScores(metricScores = {}, metricDefs = [], biases = []) {
  const keys = metricDefs.length > 0
    ? metricDefs.map((m) => (typeof m === 'string' ? m : m.key))
    : Object.keys(metricScores || {});

  const count = keys.length || 1;
  let metricSum = 0;

  if (keys.length === 0) {
    metricSum = 5.0;
  } else {
    for (const key of keys) {
      const val = clamp(parseNumeric(metricScores?.[key], 5.0), 0, 10);
      metricSum += val;
    }
  }

  const totalBias = (biases || []).reduce((sum, b) => {
    if (b === null || b === undefined) return sum;
    const rawVal = typeof b === 'object' ? b.amount : b;
    return sum + parseNumeric(rawVal, 0);
  }, 0);

  const base = round1(metricSum / count);
  const roundedBias = round1(totalBias);
  const rawFinal = round1((metricSum + totalBias) / count);
  const final = clamp(rawFinal, 0, 10);

  return {
    base,
    totalBias: roundedBias,
    final,
    metricCount: count
  };
}

/**
 * Calculates Overall Score across multiple category reviews for the same movie.
 * Overall = round(avg(final_score), 1)
 *
 * @param {Array<{final_score?: number, finalScore?: number}>} reviews
 */
export function calcOverallScore(reviews = []) {
  if (!Array.isArray(reviews) || reviews.length === 0) return 0;
  const total = reviews.reduce((sum, r) => {
    const score = r?.final_score ?? r?.finalScore ?? 0;
    return sum + clamp(parseNumeric(score, 0), 0, 10);
  }, 0);
  return round1(total / reviews.length);
}

/**
 * Returns tier metadata object for a given score (0.0 - 10.0)
 */
export function getTierForScore(score) {
  const num = parseNumeric(score, 0);
  for (const tier of TIERS) {
    if (num >= tier.min) return tier;
  }
  return TIERS[TIERS.length - 1];
}

/**
 * Returns score level ('high' | 'mid' | 'low')
 */
export function getScoreLevel(score) {
  const num = parseNumeric(score, 0);
  if (num >= 7.5) return 'high';
  if (num >= 5.0) return 'mid';
  return 'low';
}

/**
 * Formats score to 1 decimal place
 */
export function formatScore(num) {
  return parseNumeric(num, 0).toFixed(1);
}
