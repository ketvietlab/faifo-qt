// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// Live FaifoIconButtons next to FaifoButtons with icons; hover them for tooltips.
Row {
    spacing: FaifoTheme.px(FaifoTheme.t.space1, FaifoTheme.zoom)

    FaifoIconButton { text: "New conversation"; iconName: "plus" }
    FaifoIconButton { text: "More actions"; iconName: "more" }
    FaifoIconButton { text: "Close"; iconName: "close" }
    Item { width: FaifoTheme.px(FaifoTheme.t.space3, FaifoTheme.zoom); height: 1 }
    FaifoButton {
        text: "Save changes"
        variant: FaifoTheme.ButtonVariant.Primary
        iconName: "check"
    }
    FaifoButton {
        text: "Tag this flow"
        variant: FaifoTheme.ButtonVariant.Ghost
        iconName: "plus"
    }
}
