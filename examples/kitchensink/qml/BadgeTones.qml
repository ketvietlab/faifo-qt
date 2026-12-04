// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// FaifoBadge in every tone; ComponentPages.cpp draws the Widgets twin.
Row {
    spacing: FaifoTheme.px(FaifoTheme.t.space15, FaifoTheme.zoom)

    FaifoBadge { text: "Neutral" }
    FaifoBadge { text: "Accent (brand)"; tone: FaifoTheme.BadgeTone.Accent }
    FaifoBadge { text: "Info"; tone: FaifoTheme.BadgeTone.Info }
    FaifoBadge { text: "Success"; tone: FaifoTheme.BadgeTone.Success }
    FaifoBadge { text: "Warning"; tone: FaifoTheme.BadgeTone.Warning }
    FaifoBadge { text: "Danger"; tone: FaifoTheme.BadgeTone.Danger }
}
