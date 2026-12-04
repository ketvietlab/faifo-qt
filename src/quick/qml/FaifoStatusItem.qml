// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// One muted item in a FaifoStatusBar: an optional symbol icon and its text.
Row {
    id: item

    property string text
    property string iconName
    readonly property var recipe: FaifoTheme.statusBarRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    // FaifoStatusBar's rows only lay out x; centre the item in the row's height.
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    spacing: recipe.itemGap
    Accessible.role: Accessible.StaticText
    Accessible.name: text

    FaifoIcon {
        anchors.verticalCenter: parent.verticalCenter
        visible: item.iconName !== ""
        name: item.iconName
        box: item.recipe.iconSize
        color: item.recipe.text
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: item.text !== ""
        text: item.text
        color: item.recipe.text
        font.family: FaifoTheme.fontFamily
        font.pixelSize: item.recipe.fontPixels
    }
}
