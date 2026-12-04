# 0005: Rename the kit to Faifo

Status: accepted (2026-12-04)

## Context

The web design system the kit follows is now Faifo Design (`ketvietlab/faifo-design`,
<https://design.faifo.app/>), and the desktop product moves to the Faifo name. The kit's
names still said Két: the `ket::` namespace, the `Ket*` C++ and QML types, the QML module
`Ket` and the `KetQt::` targets. The kit stays its own repository: Faifo Design is a
TypeScript package under MIT with its own sources and releases, the kit is C++ and QML
under MPL-2.0, and applications pin the kit by revision.

## Decision

Every kit name moves to Faifo in one change, with no aliases for the old names:

| Before | After |
|---|---|
| `namespace ket`, `ket::Button` | `namespace faifo`, `faifo::Button` |
| Style sheet selector `ket--Button` | `faifo--Button` |
| `KetTheme`, `KetButton`, every `Ket*` type and file | `FaifoTheme`, `FaifoButton`, `Faifo*` |
| QML module `Ket`, `import Ket`, `qrc:/qt/qml/Ket/` | `Faifo`, `import Faifo`, `qrc:/qt/qml/Faifo/` |
| `KetQt::Tokens`, `find_package(KetQt)`, `KETQT_*` options, `ketqt_*` targets | `FaifoQt::Tokens`, `find_package(FaifoQt)`, `FAIFOQT_*`, `faifoqt_*` |
| `Q_IMPORT_QML_PLUGIN(KetPlugin)` | `Q_IMPORT_QML_PLUGIN(FaifoPlugin)` |
| `ketDanger`, `ketWarning`, `ketDescription` properties | `faifoDanger`, `faifoWarning`, `faifoDescription` |
| `tokens/ket-tokens.json` | `tokens/faifo-tokens.json` |

`tools/rename_ket_to_faifo.py` made the change here and makes it in an application. It
renames only the kit's own names, from a fixed list, so an application's types that start
with Ket stay as they are.

The rename changes no token, recipe, metric or drawing. What does not change:

- The Két Symbol icons keep their name, files and notice (`third_party/ket-symbol`,
  `KET_SYMBOL_*`, `KetSymbol*`): it is the icon set's published name and its credit.
  Superseded for the icons by [decision 0007](0007-porto-faifo-symbols.md).
- The token source stays the pinned Két DS `tokens.css` until a separate change moves it to
  a Faifo Design release, with its own review of the values that differ.
  Decision 0006 made that move.
- `Profile::ketPlus()` and other product names stay until those products are renamed.
- The repository is renamed `faifo-qt` after this change lands; GitHub redirects the old
  address.

## Consequences

An application moves its pin past this change and runs the script in the same pull
request, then builds and tests. Old and new names do not work side by side, so the move is
one step per application. Applications on an earlier pin are unaffected until they move.

## Alternatives considered

Keeping the old names as aliases for a release would need a second QML module over the
same files, a second registration of the `KetTheme` singleton that shares one instance
(otherwise zoom and theme would split), and forwarding headers for about 140 names. Every
application pins the kit, so aliases would only spread the same one-time change over more
pull requests.

Putting the Qt kit inside Faifo Design would mix two licences, two toolchains and two
release cadences in one repository, which is also a copy kept in step with another source.
