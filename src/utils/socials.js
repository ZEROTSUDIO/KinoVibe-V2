// KinoVibe V2 — Social Platform Config & URL Normalizers

export const SOCIAL_PLATFORMS = [
  {
    key: 'letterboxd',
    label: 'Letterboxd',
    placeholder: '@username or full URL',
    bg: '#1B8F9E',
    ink: '#FFFFFF',
    buildUrl: (handle) => `https://letterboxd.com/${handle.replace(/^@/, '')}`
  },
  {
    key: 'x',
    label: 'X / Twitter',
    placeholder: '@handle or full URL',
    bg: '#0A0812',
    ink: '#FFFFFF',
    buildUrl: (handle) => `https://x.com/${handle.replace(/^@/, '')}`
  },
  {
    key: 'instagram',
    label: 'Instagram',
    placeholder: '@handle or full URL',
    bg: '#E8631F',
    ink: '#FFFFFF',
    buildUrl: (handle) => `https://instagram.com/${handle.replace(/^@/, '')}`
  },
  {
    key: 'youtube',
    label: 'YouTube',
    placeholder: '@channel or full URL',
    bg: '#D91E2B',
    ink: '#FFFFFF',
    buildUrl: (handle) => {
      const clean = handle.startsWith('@') ? handle : `@${handle}`;
      return `https://youtube.com/${clean}`;
    }
  },
  {
    key: 'website',
    label: 'Website',
    placeholder: 'https://yoursite.com',
    bg: '#7C3AED',
    ink: '#FFFFFF',
    buildUrl: (val) => (val.startsWith('http://') || val.startsWith('https://') ? val : `https://${val}`)
  }
];

export const AVATAR_EMOJI_PRESETS = ['🎬', '🍿', '🎥', '👑', '🦇', '🛸', '👻', '🔥', '🎭', '⚡'];

/**
 * Normalizes a user's handle or URL for a given social platform.
 */
export function normalizeSocialLink(platformKey, rawValue) {
  const val = String(rawValue || '').trim();
  if (!val) return null;

  const platform = SOCIAL_PLATFORMS.find((p) => p.key === platformKey);
  if (!platform) return null;

  let url = val;
  if (!/^https?:\/\//i.test(val)) {
    url = platform.buildUrl(val);
  }

  // Basic safety check: only allow http(s) URLs
  try {
    const parsed = new URL(url);
    if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') return null;
    return {
      ...platform,
      raw: val,
      url: parsed.toString()
    };
  } catch {
    return null;
  }
}
