/** @type {import('tailwindcss').Config} */
export default {
  content: [
    './*.html',
    './src/**/*.{js,html}'
  ],
  theme: {
    extend: {
      colors: {
        // Base Surfaces (Zerotsudios UI)
        paper: '#FFFFFF',
        dim: '#F4F1FA',
        ink: '#0A090D',
        'ink-soft': '#4B4556',
        obsidian: '#0A0812',
        midnight: '#140C24',

        // Hybrid Multi-Color Accents (Zerotsudios UI + Zerotsudio Manga UI)
        burst: '#E8631F',     // Action / Blockbuster
        crimson: '#D91E2B',   // Horror / Thriller
        gold: '#D4A318',      // Comedy & S-Tier Rank Gold
        teal: '#1B8F9E',      // Animation (Mecha Teal)
        cyan: '#5BB8D4',      // Drafting Cyan
        violet: {
          DEFAULT: '#7C3AED', // Drama & Studio Primary
          deep: '#5B1AA0',
          light: '#C06BF0',   // Lilac (always pair with #0A090D text!)
          soft: '#DDD6FE'
        }
      },
      fontFamily: {
        display: ['Anton', 'sans-serif'],
        mono: ['Space Mono', 'monospace'],
        body: ['Archivo', 'sans-serif']
      },
      boxShadow: {
        brutal: '4px 4px 0 #0A090D',
        'brutal-md': '6px 6px 0 #0A090D',
        'brutal-lg': '8px 8px 0 #0A090D',
        'brutal-xl': '10px 10px 0 #0A090D'
      }
    }
  },
  plugins: []
};
