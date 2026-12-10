# Changelog

All notable changes to `lumen_glass` are documented here.

## Unreleased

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

CI currently passes package formatting checks for the example, static analysis,
package tests, publish-archive validation, Android and iOS release builds, and
the web fallback example build. Native-device visual and performance profiling
remain release-qualification work. No package release has been published.
