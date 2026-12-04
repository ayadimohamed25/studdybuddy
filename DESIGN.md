# StudyBuddy Mobile App Design

## Project and accessible screens

Project: **StudyBuddy Mobile App**

The following nine screens are accessible in the Stitch project:

1. Quiz Results & Review
2. Login
3. Quiz Preparation
4. Subjects
5. AI Quiz Generation
6. Sign Up
7. Subject Notes
8. Quiz Question
9. Forgot Password

## Color palette

The retrieved Stitch theme defines these color tokens:

| Token | Color |
| --- | --- |
| Surface / background | `#f8f9ff` |
| Surface dim | `#cbdbf5` |
| Surface container low | `#eff4ff` |
| Surface container | `#e5eeff` |
| Surface container high | `#dce9ff` |
| Surface container highest / variant | `#d3e4fe` |
| Surface container lowest | `#ffffff` |
| On surface / on background | `#0b1c30` |
| On surface variant | `#434655` |
| Primary | `#004ac6` |
| Primary container | `#2563eb` |
| On primary | `#ffffff` |
| Secondary | `#565e74` |
| Secondary container | `#dae2fd` |
| Tertiary | `#0051b1` |
| Tertiary container | `#0f69dc` |
| Error | `#ba1a1a` |
| Error container | `#ffdad6` |
| Outline | `#737686` |
| Outline variant | `#c3c6d7` |

The Stitch design notes document these color overrides:

| Override | Color |
| --- | --- |
| Primary | `#2563eb` |
| Secondary | `#0f172a` |
| Tertiary | `#3b82f6` |
| Neutral | `#64748b` |

The design notes also describe `#f8fafc` as the background/canvas color, `#ffffff` for cards and surfaces, `#e2e8f0` for dividers and outlines, `#10b981` for mastered/correct feedback, and `#ef4444` for incorrect/urgent feedback. These differ from some retrieved theme tokens (for example, the theme surface is `#f8f9ff`, and its error token is `#ba1a1a`); both sets are retained here as separately documented values rather than treating them as interchangeable.

## Typography

Inter is the documented font family for headlines, body text, and labels. The retrieved type scale spans:

- Headlines: 18–36 px; mobile variants include 24 px and 28 px.
- Body: 12–16 px.
- Labels: 10–14 px.

The Stitch theme specifies headline weights of 600–700, body weight 400, and label weights 500–600. Line heights range from 14 px for the smallest labels to 44 px for the largest headline. Individual styles include their own line heights and, for some headings and labels, letter spacing.

## Spacing and responsive margins

- Base spacing rhythm: 4 px.
- Documented spacing steps: 4 px, 8 px, 16 px, 20 px, and 32 px.
- Mobile margin and gutter: 16 px.
- Tablet margin: 24 px; tablet gutter: 20 px.
- Desktop margin: 40 px; desktop gutter: 24 px.
- The design notes specify a maximum content width of 720 px for focused reading and quiz streams.

## Cards, buttons, and controls

- **Cards:** White surface, 16 px corner radius, 1 px `#e2e8f0` border, and 16 px internal padding. The notes specify subtle ambient shadow for default cards and stronger elevation for interactive/floating modules.
- **Buttons:** Primary buttons use `#2563eb` fill and white text, an 8 px radius, and a 48 px minimum touch height. Secondary buttons use a white surface, 1 px `#e2e8f0` border, and `#0f172a` text. The notes describe red `#ef4444` for destructive actions.
- **Inputs:** 48 px high, white background, 1 px `#e2e8f0` border, and 8 px radius. Focus uses `#2563eb` with a subtle outer ring; leading and trailing icons are 20 px and `#64748b`.
- **Chips:** 32 px high and pill-shaped. Default chips use `#f1f5f9` with `#64748b` text; selected chips use `#2563eb` with white text.
- **Checkboxes and radio controls:** 20 px controls. Checkboxes use a 4 px corner radius; checked controls use `#2563eb`. Radio selection uses a centered 8 px `#2563eb` disc.
- **Quiz options:** Selecting an option uses a 2 px `#2563eb` border and `#eff6ff` wash; evaluated states use `#10b981` for correct and `#ef4444` for incorrect.

## Mobile-first layout guidelines

The project is marked as mobile and its accessible screens are mobile screens. The documented guidance calls for:

- A fluid layout adapting from mobile to tablet and wider desktop displays.
- 16 px mobile outer margins, increasing to 24–40 px at wider sizes, with focused reading/quiz content constrained to 720 px.
- 8–16 px gaps for related elements, with 32 px separation for larger sections.
- Separate course and module list cards with 8 px vertical gaps to preserve distinct tap zones.
- Clear, high-legibility hierarchy and predictable navigation to reduce cognitive load.

Screen-specific layout measurements beyond the mobile designation and the shared design guidance are **unverified**.
