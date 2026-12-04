// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// Live FaifoButtons: hover, press and Tab through them.
Row {
    spacing: FaifoTheme.px(FaifoTheme.t.space2, FaifoTheme.zoom)

    FaifoButton { text: "Primary"; variant: FaifoTheme.ButtonVariant.Primary }
    FaifoButton { text: "Secondary" }
    FaifoButton { text: "Ghost"; variant: FaifoTheme.ButtonVariant.Ghost }
    FaifoButton { text: "Danger"; variant: FaifoTheme.ButtonVariant.Danger }
    FaifoButton { text: "Ghost danger"; variant: FaifoTheme.ButtonVariant.GhostDanger }
}
