# ListenLeaf colours (hand-tuned, WCAG AA verified)

## Neutrals
| Token | Light | Dark |
|---|---|---|
| background | #F7F8FA | #0F1220 |
| surface | #FFFFFF | #171B2D |
| text | #1B1F2A | #ECEFF7 |
| muted | #6B7280 | #9AA3B8 |

Contrast: text/bg 15.5:1 light, 16.2:1 dark. muted/bg 4.55:1 light, 7.4:1 dark.

## Accents (user picks 1 of 5)
`brand` = the spec colour (logo, swatches). `fill/deep/text/on` are the tuned UI values. "label ratio" = `on` text on `fill`.

| Accent | Brand | Light fill / deep / text / on | Dark fill / deep / text / on | Label ratio L / D |
|---|---|---|---|---|
| Focus Indigo | #4F46E5 | #4F46E5 / #3730A3 / #4338CA / #FFFFFF | #818CF8 / #4F46E5 / #A5B4FC / #14172A | 6.29 / 5.94 |
| Leaf Green | #16A34A | #15803D / #166534 / #15803D / #FFFFFF | #4ADE80 / #16A34A / #86EFAC / #14172A | 5.02 / 10.16 |
| Ocean Teal | #0D9488 | #0F766E / #115E59 / #0F766E / #FFFFFF | #2DD4BF / #0D9488 / #5EEAD4 / #14172A | 5.47 / 9.51 |
| Sunrise Amber | #F59E0B | #F59E0B / #B45309 / #B45309 / #14172A | #FBBF24 / #D97706 / #FCD34D / #14172A | 8.25 / 10.61 |
| Berry Rose | #E11D48 | #E11D48 / #9F1239 / #BE123C / #FFFFFF | #FB7185 / #E11D48 / #FDA4AF / #14172A | 4.70 / 6.58 |

Why tuned: the raw spec Leaf Green (#16A34A) fails AA with white labels (3.3:1) and raw Amber needs dark labels, so light-mode green/teal fills are one step deeper and amber uses a dark label. Brand values are kept for the logo only.

## Usage
- Buttons, progress, chips, active-line bar -> `fill` (button edge -> `deep`, label -> `on`).
- Active-line background -> `fill` at 15% alpha (`withAlpha(38)`).
- Accent-coloured text or small icons on the page background -> `text` (never `fill`).
- Default accent: Focus Indigo.
