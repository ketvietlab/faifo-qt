# 0007: Icons come from Porto Faifo Symbols

Status: accepted

## Context

The kit's icons were Két Symbol 0.12.0 (CC BY 4.0), pinned to an unreleased commit. Két Symbol
is now published as Porto Faifo Symbols: part of the public Porto Faifo project, released with
its fonts and under the same SIL Open Font License 1.1.
Every code the kit vendors (`ketplus-map.json`, 96 codes) is in Porto Faifo Symbols 1.1.1
under the same name, and their drawings are identical at every vendored size and weight.

## Decision

- `third_party/porto-faifo-symbols` replaces `third_party/ket-symbol`. Its SVGs and `OFL.txt`
  are copied unedited from `PFSymbols-1.1.1.zip` of the Porto Faifo v1.1.1 release, pinned
  by SHA-256 in `SOURCE.json`. `tools/generate_icons.py --dist` vendors a release folder.
- `ketplus-map.json` stays the kit's list of codes and Lucide names; the release's manifest
  only has to contain each code.
- Resources move to `:/pf-symbols/<weight>/<size>/<code>.svg`, generated from
  `src/icons/generated/pf-symbols.qrc` and `PortoFaifoSymbols.inc` (`PF_SYMBOL_*`). Codes,
  sizes (14, 16, 20, 24) and weights (Light, Regular) do not change.
- `cmake --install` installs the OFL text as `LICENSE.porto-faifo-symbols`.

## Consequences

- Apps draw the same icons; only resource paths, names and the credit change. Apps that
  built `:/ket-symbol/...` paths themselves use `faifo::Icons::resourcePath()` instead.
- Apps ship the OFL text with the icons, and the CC BY 4.0 credit for Két Symbol goes away.
- New codes come from the same pinned release: `bell` was added after this decision, so
  the kit now vendors 97 codes.
- Medium and Bold, which Porto Faifo Symbols also publishes, are not vendored until a
  component needs them.

## Kit icons

A component or app can need a drawing the release does not have. The first is `devices`
(Lucide `monitor-smartphone`, a screen on its stand with an upright phone at the bottom right),
for a Connections button: Porto Faifo Symbols 1.1.1 and 1.1.2 have `display`, `computer` and
`smartphone` but no combined icon.

- Such icons live in `src/icons/kit/` (`kit-map.json` and `svg/`), never in
  `third_party/porto-faifo-symbols`, which stays an unedited copy of the release.
  `tools/generate_icons.py` reads both and fails when a code is in both; `--dist` also fails
  when a new release publishes a kit code, so the kit then drops its own drawing.
- `devices` was drawn for the kit at every vendored size and weight. No outline is copied from
  the release; stroke widths, margins and corner radii follow its `display` and `smartphone`
  so the icons sit together.
- Kit icons are under the SIL Open Font License 1.1 (`src/icons/kit/OFL.txt`, Copyright 2026
  The FaifoQt Authors), like the rest of the set, installed as `LICENSE.faifoqt-icons`. The
  Porto Faifo `OFL.txt` declares no Reserved Font Name.

## Alternatives considered

- Keeping Két Symbol: the set is no longer maintained under that name.
- Fetching the release at configure time: the kit keeps its icons in the tree so a build
  needs no network and the generated tables can be checked in tests.
