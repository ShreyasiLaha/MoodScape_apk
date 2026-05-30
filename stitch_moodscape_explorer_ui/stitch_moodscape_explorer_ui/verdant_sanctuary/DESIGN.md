---
name: Verdant Sanctuary
colors:
  surface: '#fcf9f8'
  surface-dim: '#dcd9d9'
  surface-bright: '#fcf9f8'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f3f2'
  surface-container: '#f0eded'
  surface-container-high: '#eae7e7'
  surface-container-highest: '#e4e2e1'
  on-surface: '#1b1c1c'
  on-surface-variant: '#434843'
  inverse-surface: '#303030'
  inverse-on-surface: '#f3f0f0'
  outline: '#737973'
  outline-variant: '#c3c8c1'
  surface-tint: '#4d6453'
  primary: '#061b0e'
  on-primary: '#ffffff'
  primary-container: '#1b3022'
  on-primary-container: '#819986'
  inverse-primary: '#b4cdb8'
  secondary: '#5f5e5b'
  on-secondary: '#ffffff'
  secondary-container: '#e5e2dd'
  on-secondary-container: '#656461'
  tertiary: '#735c00'
  on-tertiary: '#ffffff'
  tertiary-container: '#cba72f'
  on-tertiary-container: '#4e3d00'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d0e9d4'
  primary-fixed-dim: '#b4cdb8'
  on-primary-fixed: '#0b2013'
  on-primary-fixed-variant: '#364c3c'
  secondary-fixed: '#e5e2dd'
  secondary-fixed-dim: '#c9c6c2'
  on-secondary-fixed: '#1c1c19'
  on-secondary-fixed-variant: '#474743'
  tertiary-fixed: '#ffe088'
  tertiary-fixed-dim: '#e9c349'
  on-tertiary-fixed: '#241a00'
  on-tertiary-fixed-variant: '#574500'
  background: '#fcf9f8'
  on-background: '#1b1c1c'
  surface-variant: '#e4e2e1'
typography:
  display-lg:
    fontFamily: Playfair Display
    fontSize: 48px
    fontWeight: '700'
    lineHeight: '1.1'
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: Playfair Display
    fontSize: 36px
    fontWeight: '700'
    lineHeight: '1.2'
  headline-md:
    fontFamily: Playfair Display
    fontSize: 32px
    fontWeight: '600'
    lineHeight: '1.3'
  headline-sm:
    fontFamily: Playfair Display
    fontSize: 24px
    fontWeight: '600'
    lineHeight: '1.4'
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: '1.6'
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: '1.6'
  label-caps:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: '1.0'
    letterSpacing: 0.1em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 8px
  container-max: 1280px
  gutter: 24px
  margin-mobile: 20px
  margin-desktop: 64px
---

## Brand & Style
The design system is centered on the concept of "Atmospheric Discovery." It targets discerning explorers seeking hidden, serene locations. The personality is cinematic, secretive, and premium—evoking the feeling of a fog-lifting morning in an ancient forest.

The aesthetic blends **Glassmorphism** with **Minimalism**. It utilizes deep, layered backgrounds to create a sense of vastness, while UI elements sit on translucent "mist" surfaces. The interface should feel like a high-end editorial piece that has come to life, prioritizing high-quality nature photography and expansive negative space to allow the user to breathe.

## Colors
This design system uses a palette inspired by the natural world’s deep shadows and soft morning light.

- **Primary (Deep Forest):** Used for primary actions, branding elements, and deep immersion sections.
- **Background (Misty Beige):** The canvas of the application, providing a warm, organic alternative to pure white.
- **Text (Charcoal):** Provides high legibility while appearing softer and more natural than true black.
- **Accent (Gold):** Reserved for highlights, premium status indicators, and subtle ornamental flourishes.
- **Functional (SOS Red):** Used exclusively for critical alerts or emergency states within remote locations.

## Typography
The typography strategy creates a tension between the expressive, editorial nature of **Playfair Display** and the functional precision of **Inter**. 

Headlines should be treated as design elements; use `display-lg` for hero sections with tight tracking to emphasize the cinematic feel. Body text relies on `Inter` with generous line-height to ensure readability against photographic backgrounds. The `label-caps` style is used for metadata, such as coordinates or difficulty levels, to provide a structured, "journal-like" feel.

## Layout & Spacing
The layout follows a **Fixed Grid** philosophy for desktop to maintain the feel of a luxury magazine, while transitioning to a fluid model for mobile. 

- **Desktop:** 12-column grid with 64px outer margins to create a "framed" effect.
- **Mobile:** Single column with 20px margins, emphasizing vertical scrolling and full-bleed imagery.
- **Rhythm:** Use an 8px base unit. Negative space is a first-class citizen; when in doubt, increase padding between sections to maintain the "calm" atmosphere.

## Elevation & Depth
Depth is achieved through **Glassmorphism** and **Ambient Shadows**. Surfaces do not simply sit on top of each other; they interact with the light of the background.

- **Level 1 (Base):** Misty Beige background or full-screen nature photography.
- **Level 2 (Glass):** UI panels use a 70% opacity white fill with a 20px Backdrop Blur. A 1px solid border at 10% opacity white defines the edges.
- **Level 3 (Floating):** Primary cards and modals use a soft, multi-layered "ambient" shadow (0px 10px 40px rgba(27, 48, 34, 0.08)) to appear as if floating just above the surface.

## Shapes
The shape language is organic and approachable. Sharp corners are avoided to mirror the curves found in nature. 

Standard components use `0.5rem` (8px) for a structured look, while primary "Discovery Cards" and "Action Buttons" use `rounded-xl` (1.5rem/24px) to create a soft, inviting tactile quality.

## Components
Consistent application of these component styles ensures the premium feel is maintained throughout the explorer journey:

- **Buttons:** Primary buttons use the Deep Forest Green with White text. Secondary buttons are "Ghost" style with a 1px Forest Green border and Gold text for a hint of luxury.
- **Cards:** White surfaces with a `1px` border in `#E5E2DD`. Apply a 24px corner radius. Image content within cards should have a subtle inner-shadow to give the impression of depth.
- **Inputs:** Use the Misty Beige as the fill, with a subtle underline in Charcoal. Focus states should transition the underline to Gold.
- **Chips:** Small, pill-shaped elements for tags (e.g., "Waterfall," "Remote"). Use a semi-transparent Forest Green background with white text.
- **Atmospheric Overlays:** Use a subtle radial gradient (Transparent to `rgba(27, 48, 34, 0.2)`) on the edges of the screen to focus the user's eye on the central content.