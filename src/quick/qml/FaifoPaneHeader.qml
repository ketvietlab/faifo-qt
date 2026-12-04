// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// A side pane's header (`.context-tabs`), as faifo::PaneHeader draws it: the icon and title,
// then the pane's actions (children) on the right.
Item {
    id: header

    property string title
    property string iconName
    default property alias actions: actionRow.data
    readonly property var recipe: FaifoTheme.paneHeaderRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    implicitHeight: recipe.height
    implicitWidth: FaifoTheme.px(FaifoTheme.t.space16 * 5, FaifoTheme.zoom)
    Accessible.role: Accessible.Heading
    Accessible.name: title

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: header.recipe.border
    }

    Row {
        x: header.recipe.paddingStart
        height: parent.height - 1
        width: actionRow.x - x - header.recipe.spacing
        spacing: header.recipe.spacing

        FaifoIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: header.iconName !== ""
            name: header.iconName
            box: header.recipe.iconSize
            color: header.recipe.icon
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - (header.iconName !== "" ? header.recipe.iconSize + parent.spacing : 0)
            text: header.title
            elide: Text.ElideMiddle
            color: header.recipe.text
            font.family: FaifoTheme.fontFamily
            font.pixelSize: header.recipe.fontPixels
        }
    }

    Row {
        id: actionRow
        x: parent.width - header.recipe.paddingEnd - width
        height: parent.height - 1
        spacing: FaifoTheme.px(FaifoTheme.t.space1, FaifoTheme.zoom)
    }
}
