# Onboarding Image Assets

This directory should contain 5 fallback images for the onboarding screen in case videos cannot be played:

## Required Images:

1. **nutrition.png** - Fallback image for "Fuel Your Body Right" page
2. **fitness.png** - Fallback image for "Move Stronger, Live Longer" page  
3. **sleep.png** - Fallback image for "Recharge with Better Rest" page
4. **wellness.png** - Fallback image for "Find Your Calm, Build Resilience" page
5. **summary.png** - Fallback image for "Balance It All in One Place" page

## Image Requirements:

- **Format**: PNG or JPG
- **Resolution**: 1080x1920 (portrait) or 1080x1080 (square) recommended
- **Quality**: High resolution for crisp display on all devices
- **Content**: Should relate to the theme (nutrition, fitness, sleep, etc.)
- **Style**: Should be visually appealing and match the app's aesthetic

## Fallback Hierarchy:

The onboarding screen uses a 3-tier fallback system:

1. **Primary**: Video background (MP4 files in `assets/videos/`)
2. **Secondary**: Static image fallback (PNG files in this directory)  
3. **Tertiary**: Colored gradient fallback (if both video and image fail)

## Fallback Colors:

If both video and image fail, these gradient colors will be used:
- Nutrition: Green gradient
- Fitness: Red gradient  
- Sleep: Purple gradient
- Mental Wellness: Blue gradient
- Summary: Orange gradient

## How to Add Images:

1. Place your PNG/JPG files in this directory with the exact names listed above
2. Run `flutter pub get` to refresh assets
3. The images will automatically be used as fallbacks when videos cannot play

The onboarding screen is designed to work gracefully across all scenarios - with videos, with images only, or with color gradients only.
