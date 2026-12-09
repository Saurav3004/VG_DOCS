const fs = require('fs')
const path = require('path')
const plugin = require('tailwindcss/plugin')

// Keep vg-tokens.scss as the single palette source for CSS and build-time theming.
// DaisyUI 3 needs concrete colors rather than CSS var() expressions here.
const vgTokenSource = fs.readFileSync(path.join(__dirname, 'app/javascript/styles/vg-tokens.scss'), 'utf8')
const vgColors = Object.fromEntries(
  [...vgTokenSource.matchAll(/--vg-color-([a-z0-9-]+):\s*(#[A-F0-9]{6});/g)].map((match) => [match[1], match[2]])
)
const vgColor = (name) => {
  if (!vgColors[name]) throw new Error(`Missing VG palette token: ${name}`)
  return vgColors[name]
}

// Foregrounds, focus colors, and base/state colors are all explicit. Do not let
// DaisyUI generate darkened colors or infer inaccessible text combinations.
const vgTheme = {
  'color-scheme': 'light',
  primary: vgColor('blue'),
  'primary-content': vgColor('white'),
  'primary-focus': vgColor('dark-gray'),
  secondary: vgColor('dark-gray'),
  'secondary-content': vgColor('white'),
  'secondary-focus': vgColor('blue'),
  accent: vgColor('red-tint'),
  'accent-content': vgColor('blue'),
  'accent-focus': vgColor('red-tint'),
  neutral: vgColor('blue'),
  'neutral-content': vgColor('white'),
  'neutral-focus': vgColor('dark-gray'),
  'base-100': vgColor('white'),
  'base-200': vgColor('ice-100'),
  'base-300': vgColor('ice-200'),
  'base-content': vgColor('blue'),
  info: vgColor('steel'),
  'info-content': vgColor('white'),
  success: vgColor('teal-tint'),
  'success-content': vgColor('blue'),
  warning: vgColor('red-tint'),
  'warning-content': vgColor('blue'),
  error: vgColor('maroon'),
  'error-content': vgColor('white'),
  '--rounded-btn': '.25rem',
  '--rounded-box': '.5rem',
  '--tab-border': '1px',
  '--tab-radius': '.25rem'
}

// DaisyUI 3 rounds HSL channels. Preserve exact palette RGB values by overriding
// its theme channels with unrounded equivalents, only for the new opt-in theme.
const vgHslChannels = (hex) => {
  const [r, g, b] = hex.slice(1).match(/../g).map((channel) => parseInt(channel, 16) / 255)
  const max = Math.max(r, g, b)
  const min = Math.min(r, g, b)
  const delta = max - min
  const lightness = (max + min) / 2
  const saturation = delta === 0 ? 0 : delta / (1 - Math.abs(2 * lightness - 1))
  let hue = 0
  if (delta !== 0) {
    if (max === r) hue = ((g - b) / delta) % 6
    else if (max === g) hue = (b - r) / delta + 2
    else hue = (r - g) / delta + 4
    hue = (hue * 60 + 360) % 360
  }
  return `${hue} ${saturation * 100}% ${lightness * 100}%`
}
const vgThemeChannels = {
  primary: '--p', 'primary-content': '--pc', 'primary-focus': '--pf',
  secondary: '--s', 'secondary-content': '--sc', 'secondary-focus': '--sf',
  accent: '--a', 'accent-content': '--ac', 'accent-focus': '--af',
  neutral: '--n', 'neutral-content': '--nc', 'neutral-focus': '--nf',
  'base-100': '--b1', 'base-200': '--b2', 'base-300': '--b3', 'base-content': '--bc',
  info: '--in', 'info-content': '--inc', success: '--su', 'success-content': '--suc',
  warning: '--wa', 'warning-content': '--wac', error: '--er', 'error-content': '--erc'
}
const vgExactColors = plugin(({ addBase }) => {
  addBase({
    '[data-theme="vg"]': Object.fromEntries(
      Object.entries(vgThemeChannels).map(([name, channel]) => [channel, vgHslChannels(vgTheme[name])])
    )
  })
})

// Existing role indices and status classes stay intact. Their presentation
// colors resolve to the supplied data palette, including document overlays.
const vgLegacyFamily = (tint, pale, solid) => ({
  50: vgColor(tint), 100: vgColor(tint), 200: vgColor(pale), 300: vgColor(pale),
  400: vgColor(solid), 500: vgColor(solid), 600: vgColor(solid),
  700: vgColor('blue'), 800: vgColor('blue'), 900: vgColor('blue'), 950: vgColor('blue')
})
const vgRoleColors = {
  red: vgLegacyFamily('maroon-tint', 'maroon-pale', 'maroon'),
  sky: vgLegacyFamily('data-blue-tint', 'data-blue-pale', 'steel'),
  emerald: vgLegacyFamily('teal-tint', 'teal-pale', 'teal'),
  yellow: vgLegacyFamily('red-tint', 'red-200', 'scarlet'),
  purple: vgLegacyFamily('steel-tint', 'steel-pale', 'blue'),
  pink: vgLegacyFamily('maroon-tint', 'maroon-pale', 'maroon-light'),
  cyan: vgLegacyFamily('teal-tint', 'teal-pale', 'teal-light'),
  orange: vgLegacyFamily('red-tint', 'red-200', 'red'),
  lime: vgLegacyFamily('ice-100', 'ice-300', 'dark-gray'),
  indigo: vgLegacyFamily('data-blue-tint', 'data-blue-pale', 'data-blue'),
  green: vgLegacyFamily('teal-tint', 'teal-pale', 'steel'),
  amber: vgLegacyFamily('red-tint', 'red-200', 'maroon'),
  blue: vgLegacyFamily('data-blue-tint', 'data-blue-pale', 'steel'),
  teal: vgLegacyFamily('teal-tint', 'teal-pale', 'teal'),
  rose: vgLegacyFamily('maroon-tint', 'maroon-pale', 'maroon'),
  violet: vgLegacyFamily('steel-tint', 'steel-pale', 'blue'),
  fuchsia: vgLegacyFamily('maroon-tint', 'maroon-pale', 'maroon')
}

module.exports = {
  future: {
    hoverOnlyWhenSupported: true
  },
  plugins: [
    require('daisyui'),
    vgExactColors
  ],
  theme: {
    extend: {
      colors: {
        ...vgRoleColors,
        // Legacy interface utilities now resolve through the same VG palette.
        // Document/recipient inline colors retain their existing values.
        gray: { 50: vgColor('ice-50'), 100: vgColor('slate-tint'), 200: vgColor('light-gray'), 300: vgColor('border-gray'), 400: vgColor('slate'), 500: vgColor('dark-gray'), 600: vgColor('dark-gray'), 700: vgColor('blue'), 800: vgColor('blue'), 900: vgColor('blue') },
        neutral: { 50: vgColor('ice-50'), 100: vgColor('slate-tint'), 200: vgColor('light-gray'), 300: vgColor('border-gray'), 400: vgColor('slate'), 500: vgColor('dark-gray'), 600: vgColor('dark-gray'), 700: vgColor('blue'), 800: vgColor('blue'), 900: vgColor('blue') },
        vg: {
          ...Object.fromEntries(Object.keys(vgColors).map((name) => [name, `var(--vg-color-${name})`])),
          primary: 'var(--vg-primary)',
          'primary-foreground': 'var(--vg-primary-foreground)',
          accent: 'var(--vg-accent)',
          'accent-foreground': 'var(--vg-accent-foreground)',
          background: 'var(--vg-background)',
          surface: 'var(--vg-surface)',
          text: 'var(--vg-text-primary)',
          'text-secondary': 'var(--vg-text-secondary)',
          border: 'var(--vg-border)',
          focus: 'var(--vg-focus)'
        }
      },
      fontFamily: {
        vg: ['var(--vg-font-family)']
      }
    }
  },
  daisyui: {
    themes: [
      { vg: vgTheme }
    ]
  }
}
