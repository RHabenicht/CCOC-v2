# CCOC-v2

Update of the original CCOC program for Shadowrun III targeted for Windows 10/11.

## Upstream
Original project: https://sourceforge.net/projects/ccoc/ (cgrushko and venndigram). Preserve upstream license and attribution when importing source. Source import is pending.

## Rules baseline
- Shadowrun, Third Edition: cyberdecks and utilities, pp. 205 onward.
- Matrix (FanPro 7909): expanded cyberterminal construction, upgrades, custom orders and programming.

Apply expanded Matrix rules where they supersede core rules. Keep rules calculations separate from the UI. Do not commit rulebook PDFs or reproduced rulebook prose.

## Development sequence
1. Import and inspect original Delphi source and license.
2. Audit calculations and legacy data against SR3 and Matrix.
3. Implement construction, programming, upgrades and pricing, with automated tests.
4. Modernize Windows UI, save/load and deck-sheet export.
5. Validate Windows 10/11 builds and package installer.

## Initial acceptance tests
- MPCP 8 permits a total persona rating of 24; no individual persona rating exceeds 8 (SR3 p. 205).
- A change in MPCP requires compatible replacement components (Matrix p. 58; confirm printed page during full audit).
- Custom-order pricing must reproduce the published SuzyQ example (Matrix pp. 66–67).

Status: planning and upstream acquisition; no working application claimed.
