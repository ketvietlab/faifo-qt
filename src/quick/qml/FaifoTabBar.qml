// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Underlined tab strip (`.file-tabs`); it draws faifo::tabBarRecipe, as faifo::Style draws
// QTabBar. Fill it with FaifoTabButton.
Basic.TabBar {
    id: control

    readonly property var recipe: FaifoTheme.tabBarRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    implicitHeight: recipe.height
    spacing: 0

    contentItem: ListView {
        // Tabs that do not fit scroll inside the bar instead of drawing over its neighbours.
        clip: true
        model: control.contentModel
        currentIndex: control.currentIndex
        spacing: control.spacing
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.AutoFlickIfNeeded
        snapMode: ListView.SnapToItem
        highlightMoveDuration: 0
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: 40
        preferredHighlightEnd: width - 40
    }

    background: Rectangle {
        color: control.recipe.background

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: control.recipe.border
        }
    }
}
