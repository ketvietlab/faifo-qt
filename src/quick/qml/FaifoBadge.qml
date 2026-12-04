// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// Non-interactive status label; it draws faifo::badgeRecipe, as faifo::Badge does.
Rectangle {
    id: badge

    property string text
    property int tone: FaifoTheme.BadgeTone.Neutral
    readonly property var recipe: FaifoTheme.badgeRecipe(FaifoTheme.dark, FaifoTheme.zoom, tone)

    implicitHeight: recipe.height
    implicitWidth: label.implicitWidth + 2 * recipe.paddingInline
    radius: recipe.radius
    color: recipe.background
    border.width: 1
    border.color: recipe.border

    Text {
        id: label
        anchors.centerIn: parent
        text: badge.text
        color: badge.recipe.text
        font.family: FaifoTheme.fontFamily
        font.pixelSize: badge.recipe.fontPixels
        font.weight: badge.recipe.fontWeight
    }
}
