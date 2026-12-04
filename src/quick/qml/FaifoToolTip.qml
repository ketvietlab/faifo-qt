// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Tooltip; it draws faifo::tooltipRecipe, as faifo::Style does for QToolTip. Use it as a
// child: FaifoToolTip { visible: parent.hovered; text: "…" }.
Basic.ToolTip {
    id: tip

    readonly property var recipe: FaifoTheme.tooltipRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    width: Math.min(implicitWidth, recipe.maxWidth)
    delay: recipe.delayMs
    leftPadding: recipe.paddingInline
    rightPadding: recipe.paddingInline
    topPadding: recipe.paddingBlock
    bottomPadding: recipe.paddingBlock
    font.family: FaifoTheme.fontFamily
    font.pixelSize: recipe.fontPixels

    contentItem: Text {
        text: tip.text
        font: tip.font
        color: tip.recipe.text
        wrapMode: Text.Wrap
    }

    background: Rectangle {
        radius: tip.recipe.radius
        color: tip.recipe.background
    }
}
