# Changelog

All notable changes to `lumen_glass` are documented here.

## Unreleased (0.1.0)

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

Release qualification is not complete until Flutter formatting, static
analysis, the full test suite, platform builds, native performance profiling,
web fallback checks and a package dry-run pass.
