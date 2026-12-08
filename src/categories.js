// KinoVibe V2 — 5 Official Preset Categories (MVP)
// Schema is designed so future custom user categories follow the exact same shape.

export const PRESET_CATEGORIES = [
  {
    slug: 'blockbuster',
    code: '01',
    name: 'Action / Blockbuster',
    shortName: 'Blockbuster',
    subtitle: 'Includes Sci-Fi & Fantasy Spectacles',
    accent: '#E8631F',      // Burst Orange (Manga UI)
    accentInk: '#FFFFFF',
    badgeClass: 'badge-blockbuster',
    defaultX: 'story',
    defaultY: 'action',
    metrics: [
      { key: 'story', label: 'Story', description: 'Plot structure, pacing, stakes & screenplay' },
      { key: 'action', label: 'Action', description: 'Choreography, set pieces, tension & spectacle' },
      { key: 'visual', label: 'Visual', description: 'Cinematography, VFX, production design & style' },
      { key: 'fun', label: 'Fun', description: 'Pure entertainment value, hype & rewatchability' }
    ]
  },
  {
    slug: 'horror',
    code: '02',
    name: 'Horror / Thriller',
    shortName: 'Horror',
    subtitle: 'Dread, Suspense & Psychological Terror',
    accent: '#D91E2B',      // Crimson Attack (Manga UI)
    accentInk: '#FFFFFF',
    badgeClass: 'badge-horror',
    defaultX: 'story',
    defaultY: 'scary',
    metrics: [
      { key: 'story', label: 'Story', description: 'Mystery, lore, twist payoff & narrative grip' },
      { key: 'visual', label: 'Visual', description: 'Lighting, creature design, framing & sound' },
      { key: 'scary', label: 'Scary', description: 'Effective scares, dread & lasting chills' },
      { key: 'atmosphere', label: 'Atmosphere', description: 'Mood, tension build-up & immersive unease' }
    ]
  },
  {
    slug: 'comedy',
    code: '03',
    name: 'Comedy',
    shortName: 'Comedy',
    subtitle: 'Satire, Buddy Comedy & Chaos',
    accent: '#D4A318',      // Rank Gold (Manga UI — always #0A090D text!)
    accentInk: '#0A090D',
    badgeClass: 'badge-comedy',
    defaultX: 'story',
    defaultY: 'humor',
    metrics: [
      { key: 'story', label: 'Story', description: 'Premise, comedic setup & payoff structure' },
      { key: 'visual', label: 'Visual', description: 'Visual gags, editing timing & presentation' },
      { key: 'humor', label: 'Humor', description: 'Laugh-out-loud hit rate & witty writing' },
      { key: 'fun', label: 'Fun', description: 'Good vibes, chemistry & comfort rewatch factor' }
    ]
  },
  {
    slug: 'animation',
    code: '04',
    name: 'Animation',
    shortName: 'Animation',
    subtitle: 'Anime, 2D Craft & Stylized Features',
    accent: '#1B8F9E',      // Mecha Teal (Manga UI)
    accentInk: '#FFFFFF',
    badgeClass: 'badge-animation',
    defaultX: 'story',
    defaultY: 'animation',
    metrics: [
      { key: 'story', label: 'Story', description: 'Narrative depth, themes & emotional arc' },
      { key: 'animation', label: 'Animation', description: 'Sakuga, art direction, fluidity & craft' },
      { key: 'character', label: 'Character', description: 'Memorable cast, voice acting & chemistry' },
      { key: 'vibe', label: 'Vibe', description: 'Soundtrack, world feel & artistic soul' }
    ]
  },
  {
    slug: 'drama',
    code: '05',
    name: 'Drama',
    shortName: 'Drama',
    subtitle: 'Character Studies, Romance & Prestige',
    accent: '#7C3AED',      // Electric Violet (Zerotsudios UI)
    accentInk: '#FFFFFF',
    badgeClass: 'badge-drama',
    defaultX: 'story',
    defaultY: 'emotion',
    metrics: [
      { key: 'story', label: 'Story', description: 'Screenplay, dialogue depth & thematic weight' },
      { key: 'acting', label: 'Acting', description: 'Lead/supporting performances & authenticity' },
      { key: 'emotion', label: 'Emotion', description: 'Heartbreak, resonance & lingering impact' },
      { key: 'visual', label: 'Visual', description: 'Direction, cinematography & visual storytelling' }
    ]
  }
];

export const CATEGORY_MAP = Object.fromEntries(
  PRESET_CATEGORIES.map((cat) => [cat.slug, cat])
);

export function getCategory(slug) {
  return CATEGORY_MAP[slug] || PRESET_CATEGORIES[0];
}
