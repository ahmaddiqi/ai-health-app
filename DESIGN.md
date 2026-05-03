# GulaSmart Design System

UI mockups: `mock-ui/` folder (Stitch exports — use as visual reference, not strict spec)

## App Name
GulaSmart

## Colors
| Token | Hex | Usage |
|---|---|---|
| primary | #00685f | Main brand, CTAs, healthy status |
| primaryContainer | #89f5e7 | Tinted backgrounds |
| secondary | #006780 | AI/interactive elements, camera button |
| secondaryContainer | #76dcff | Secondary tinted backgrounds |
| tertiary | #924628 | Warning/caution states |
| error | #ba1a1a | Error states, danger status |
| background | #f5faf8 | App background |
| surface | #ffffff | Cards, sheets |
| surfaceContainerLow | #f0f5f2 | Subtle containers |
| onSurface | #171d1c | Primary text |
| onSurfaceVariant | #3d4947 | Secondary text |
| outline | #6d7a77 | Borders, dividers |
| statusHealthy | #00685f | Sugar within limit |
| statusCaution | #b06000 | >80% of sugar limit |
| statusDanger | #ba1a1a | Over sugar limit |

## Typography
| Style | Font | Size | Weight |
|---|---|---|---|
| display | Plus Jakarta Sans | 32px | 700 |
| h1 | Plus Jakarta Sans | 24px | 700 |
| h2 | Plus Jakarta Sans | 20px | 600 |
| bodyLarge | Plus Jakarta Sans | 16px | 400 |
| bodyMedium | Plus Jakarta Sans | 14px | 400 |
| labelMedium | Inter | 12px | 500 |
| labelSmall | Inter | 11px | 600 |

## Spacing (4px base)
- xs: 4px, sm: 8px, md: 16px, lg: 24px, xl: 32px
- Screen horizontal margin: 20px
- Grid gutter: 16px

## Border Radius
- xs: 4px, sm: 8px, md: 12px, lg: 16px, pill: 24px

## Cards
- Background: white (#ffffff)
- Shadow: `BoxShadow(color: Color(0x0D0D9484), blurRadius: 20, offset: Offset(0,4))`
- Border radius: 16px
- Padding: 16px

## Sugar Progress Bar
- Height: 8px, rounded ends
- Color: statusHealthy → statusCaution (>80%) → statusDanger (>100%)

## Buttons
- Primary action: primary (#00685f), border radius 8px
- Camera/AI action: secondary (#006780), pill shape (24px radius)
