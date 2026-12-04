# 0006: Take tokens from Faifo Design

Status: accepted (2026-12-04)

## Context

Decision 0005 renamed the kit to Faifo and kept the pinned Két DS `tokens.css`
(`@ketvietlab/design-system` 0.1.44) as the token source until a separate change. Faifo
Design (`faifo-design`, <https://github.com/ketvietlab/faifo-design>) is now the web design
system the kit follows. Its v0.4.0 `tokens.css` names properties `--faifo-*`, scopes them to
`[data-faifo-design]` in the `faifo.theme` layer, and differs from Két DS 0.1.44:

- 37 tokens are new and none is removed: the `grouped-*` surfaces, `border-width-*`,
  `layer-local-*`, `label-font-size`, `selection-bg`, `scrollbar-thumb`, `qr-code-*`,
  `action-logo-*`, `flat-bg`, and `shadow-control`, `shadow-control-highlight`,
  `shadow-dialog` and `focus-ring-danger`.
- 40 values change. The light canvas and panels are warmer greys (`page-bg` `#f7f5f5` to
  `#f0eeee`, `panel-bg` `#ffffff` to `#faf9f9`) and the dark ones a step lighter. Disabled
  controls in dark are translucent. `font-sans` names Porto Faifo Sans and `font-mono`
  Porto Faifo Mono before the previous stacks.
- `shadow-xs` to `shadow-float` have two layers each with a negative spread, tinted with
  `#181a1f` in light instead of black.

## Decision

- `third_party/faifo-design/` holds `tokens.css` from the v0.4.0 tag, the package
  `LICENSE` and `SOURCE.json`. The generator reads the `--faifo-` prefix and the plain
  `[data-faifo-design]` block, and evaluates `calc(a - b)` on px lengths
  (`label-font-size`). Token names do not change, so no recipe or application changes a
  token name.
- The kit draws one layer per shadow, as before, now the widest layer of the token with
  its spread (`Shadow::spread`, `shadowSpread` in QML recipes). Drawing every layer would
  add painting cost to every popover for a contact shadow that is barely visible.
- The kit still bundles no font. An application that wants Porto Faifo registers it
  (SIL OFL 1.1); otherwise Inter or the platform font is used, as before for KÉT Sans.
