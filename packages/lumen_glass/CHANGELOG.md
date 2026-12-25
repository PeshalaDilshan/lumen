# Changelog

All notable changes to `lumen_glass` are documented here.

## Unreleased

- Refine floating glass controls with animated navigation selection and restrained touch-responsive motion.

## 0.1.0

- Add floating glass navigation, circular icon actions, responsive floating
  control groups, and shared pill-shaped toolbars.
- Keep navigation selection controlled and preserve Lumen button keyboard,
  disabled, and semantic behavior.

- Add `LumenGlassContrast`, an opaque content plate that selects inherited text and icon colors meeting the 4.5:1 WCAG AA target.
- Add contrast regression tests for custom light, dark, and mid-tone surface colors.
- Document why translucent glass alone cannot guarantee contrast over arbitrary moving content.

- Added typed material-extension metadata so core component material resolution
  preserves extension configuration without depending on rendering packages.
- Added Lumen-owned Regular and Clear glass variants mapped to fitted,
  brightness-aware optical and color-response profiles.
- Added renderer-level optical settings, adaptive material presets, and
  accessibility adjustments for high contrast and reduced transparency.
- Added a shared layer scope that enforces one optical variant per layer.
- Made capability reporting conservative: full refraction is advertised only
  after the Flutter GPU geometry resources initialize.
- Improved core fallback behavior so glass materials remain visible when the
  optional renderer is absent or unsupported.
- Removed vendored engine types from the public package barrel.
- Added architecture, accessibility, usage and performance guidance.


