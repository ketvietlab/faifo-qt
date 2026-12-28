# FaifoQt

Faifo Design components for Qt 6.8 or later, shared by KetPlus, KétChat and Lampion
OS. Qt Widgets and Qt Quick draw the same components from the same tokens and recipes, so an
app looks the same in both toolkits and on macOS, Windows and Linux.

- `FaifoQt::Tokens`: design-system tokens generated from the pinned Faifo Design `tokens.css`,
  the shared theme state (`faifo::Appearance`) and component recipes.
- `FaifoQt::Icons`: Porto Faifo Symbols icons with their size and weight rules (`faifo::Icons`).
- `FaifoQt::Widgets`: `faifo::Style` (Fusion-based), `faifo::Button`, `faifo::IconButton`,
  `faifo::Badge`, `faifo::Tag`, `faifo::Icon`, `faifo::TextField`, `faifo::Select`, `faifo::Checkbox`,
  `faifo::Radio`, `faifo::Choice`, `faifo::FieldRow`, `faifo::Banner`, `faifo::Toast`, `faifo::Dialog`,
  `faifo::NavItem`, `faifo::Kbd`, `faifo::SegmentedControl`, `faifo::ActivityIndicator`,
  `faifo::EmptyState`, `faifo::ConversationRow`, `faifo::Composer`, `faifo::UserMessage`,
  `faifo::AssistantMessage`, `faifo::ReadingText`, `faifo::DayDivider`, `faifo::ActivityRow`,
  `faifo::MarkdownView`, `faifo::MarkdownText`, `faifo::CodeBlock`, `faifo::MentionPicker`,
  `faifo::UsageRing`, `faifo::Popover`, `faifo::HoverCard`, `faifo::Meter`, `faifo::AttachmentChip`,
  `faifo::Suggestion`, `faifo::QuestionCard`, `faifo::ActivityGroup`, `faifo::Gallery`,
  `faifo::StepSlider`, `faifo::Avatar`, `faifo::TreeItem`, `faifo::GroupHeader`,
  `faifo::SidebarRepositoryHeader`, `faifo::SidebarTeamBranch`, `faifo::SidebarSectionLabel`,
  `faifo::SidebarRow`, `faifo::SidebarTreeGuide`, `faifo::RouteTabs`,
  `faifo::StatusBar`, `faifo::Breadcrumb`, `faifo::PaneHeader`, `faifo::CommandPalette`,
  `faifo::FileRow`, `faifo::ChangedFiles`, `faifo::DiffView`, `faifo::TaskBar`, `faifo::TaskRow`,
  `faifo::UpdateCard`, `faifo::UpdatePill`, `faifo::ThemeCard`, `faifo::AccentSwatch`,
  `faifo::Lightbox`, `faifo::LightboxThumb`, `faifo::LightboxButton`;
  `faifo::Style` also draws every `QMenu`, the select popup, `QToolTip`, top
  `QTabBar`s, horizontal `QProgressBar`s and horizontal `QSlider`s.
- `FaifoQt::Quick`: the QML module `Faifo` with `FaifoTheme`, `FaifoButton`, `FaifoIconButton`,
  `FaifoBadge`, `FaifoTag`, `FaifoIcon`, `FaifoTextField`, `FaifoSelect`, `FaifoCheckbox`, `FaifoRadio`,
  `FaifoChoice`, `FaifoFieldRow`, `FaifoBanner`, `FaifoToast`, `FaifoDialog`, `FaifoMenu`, `FaifoMenuItem`,
  `FaifoMenuSeparator`, `FaifoMenuSection`, `FaifoToolTip`, `FaifoNavItem`, `FaifoKbd`, `FaifoSegmentedControl`, `FaifoTabBar`,
  `FaifoTabButton`, `FaifoProgressBar`, `FaifoActivityIndicator`, `FaifoEmptyState`,
  `FaifoConversationRow`, `FaifoComposer`, `FaifoUserMessage`, `FaifoAssistantMessage`, `FaifoReadingText`,
  `FaifoDayDivider`, `FaifoActivityRow`, `FaifoMarkdown`, `FaifoMarkdownText`, `FaifoCodeBlock`,
  `FaifoMentionPicker`, `FaifoUsageRing`, `FaifoPopover`, `FaifoPopoverText`, `FaifoPopoverDivider`, `FaifoHoverCard`,
  `FaifoMeter`, `FaifoAttachmentChip`, `FaifoSuggestion`, `FaifoQuestionCard`, `FaifoActivityGroup`,
  `FaifoGallery`, `FaifoSlider`, `FaifoStepSlider`, `FaifoAvatar`, `FaifoTreeItem`, `FaifoGroupHeader`,
  `FaifoSidebarRepositoryHeader`, `FaifoSidebarTeamBranch`, `FaifoSidebarSectionLabel`,
  `FaifoSidebarRow`, `FaifoSidebarTreeGuide`,
  `FaifoRouteTabs`, `FaifoStatusBar`, `FaifoStatusItem`, `FaifoBreadcrumb`, `FaifoPaneHeader`,
  `FaifoCommandPalette`, `FaifoCommandResult`, `FaifoFileRow`, `FaifoChangedFiles`, `FaifoDiffView`,
  `FaifoTaskBar`, `FaifoTaskRow`, `FaifoUpdateCard`, `FaifoUpdatePill`, `FaifoThemeCard`,
  `FaifoAccentSwatch`, `FaifoLightbox`, `FaifoLightboxThumb`, `FaifoLightboxButton`.

Components follow the new KetPlus desktop mock and are added in the order KetPlus uses
them; see [docs/architecture.md](docs/architecture.md#component-scope-and-source).

See [docs/architecture.md](docs/architecture.md),
[decision 0001](docs/decisions/0001-shared-qt-component-kit.md) and
[decision 0002](docs/decisions/0002-product-profiles-and-lampion.md) (product profiles, Lampion OS).
The kit's names changed from Ket to Faifo in
[decision 0005](docs/decisions/0005-faifo-rename.md), which lists them;
`tools/rename_ket_to_faifo.py` moves an app to the new names.

## Build and test

```sh
cmake -S . -B build -G Ninja -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/<platform>
cmake --build build
ctest --test-dir build --output-on-failure
```

Tests run with `QT_QPA_PLATFORM=offscreen`, except `tst_x11_overlays`, which runs on its own
Xvfb and is built on Linux when Qt has its X11 plugin and `xvfb-run` is installed.

## Kitchensink

`examples/kitchensink` shows every foundation (colours, typography, spacing and radius,
elevation, all tokens) and every component, with the Qt Widgets version above its Qt Quick
twin in each variant, size and state. Theme and zoom switch live from the toolbar.

```sh
open build/examples/kitchensink/faifoqt_kitchensink.app        # macOS
build/examples/kitchensink/faifoqt_kitchensink                 # Windows, Linux
faifoqt_kitchensink --page=button --dark --zoom=1.25 --screenshot=button-dark.png
faifoqt_kitchensink --page=overlays --light --full --screenshot=overlays.png   # pin a theme
faifoqt_kitchensink --page=forms --full --screenshot=forms.png   # the whole scrolled page
faifoqt_kitchensink --smoke   # every page, light and dark; non-zero on QML errors (a CTest)
```

## Using it

```cpp
#include "FaifoButton.h"
#include "FaifoProfile.h"
#include "FaifoStyle.h"

faifo::Profile::setCurrent(faifo::Profile::ketPlus()); // or designSystem(), or a product's own
faifo::Style::install(app);
auto* save = new faifo::Button(tr("Save"), faifo::ButtonVariant::Primary);
```

```qml
import Faifo

FaifoButton { text: qsTr("Save"); variant: FaifoTheme.ButtonVariant.Primary }
```

## Licence

FaifoQt is licensed under the [Mozilla Public License 2.0](LICENSE). The pinned
`third_party/faifo-design/tokens.css` comes from the faifo-design package and is
MIT-licensed ([licence](third_party/faifo-design/LICENSE); its icon and font sections cover
files that are not vendored here). The Porto Faifo Symbols icons in
`third_party/porto-faifo-symbols/` are separate files under the SIL Open Font License 1.1
([licence](third_party/porto-faifo-symbols/OFL.txt)), copied unedited from the Porto Faifo
1.1.1 release: "Porto Faifo Symbols, Copyright 2026 The Porto Faifo Project Authors". Icons the
release does not have are in `src/icons/kit/`, under the same licence
([licence](src/icons/kit/OFL.txt), Copyright 2026 The FaifoQt Authors). Run
`python3 tools/generate_icons.py` after changing either. Qt is used under its LGPL 3.0,
GPL or commercial terms as the consuming app chooses.

## Runtime colors

Applications can replace existing color-token values without changing the pinned
names or metrics. The same values feed Widgets and QML recipes:

```cpp
#include "FaifoAppearance.h"

auto& appearance = faifo::Appearance::instance();
const QStringList rejected = appearance.setColorOverrides(faifo::Theme::Dark, {
    {QStringLiteral("page-bg"), QColor(24, 28, 32)},
    {QStringLiteral("action-primary-bg"), QColor(80, 120, 200)}
});
// Handle rejected names, non-color tokens or invalid colors in the host UI.
appearance.clearColorOverrides(faifo::Theme::Dark);
```

Set/clear on the GUI thread. Each call emits one `themeChanged` notification after
publishing the complete branch, so existing Widgets and `FaifoTheme` bindings refresh
in place. Clear restores the generated defaults. See
[the override contract](docs/architecture.md#runtime-color-overrides) for replacement,
alpha, threading and notification semantics. No application or file-format policy
is added to the kit.
