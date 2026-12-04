// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Context menu (`.desktop-context-menu`); it draws faifo::menuRecipe, as faifo::Style does
// for QMenu. Fill it with FaifoMenuItem and FaifoMenuSeparator.
Basic.Menu {
    id: menu

    readonly property var recipe: FaifoTheme.menuRecipe(FaifoTheme.dark, FaifoTheme.zoom)
    // Reserve the check column when any item is checkable, as QMenu does.
    readonly property bool hasCheckableItems: {
        for (let i = 0; i < count; ++i) {
            const item = itemAt(i)
            if (item && item.checkable)
                return true
        }
        return false
    }

    // The widest item's natural width; the list view does not report one.
    readonly property real itemsWidth: {
        let width = 0
        for (let i = 0; i < count; ++i) {
            const item = itemAt(i)
            if (item)
                width = Math.max(width, item.implicitWidth)
        }
        return width
    }

    padding: recipe.padding
    implicitWidth: Math.max(recipe.minWidth,
                            Math.min(recipe.maxWidth, itemsWidth + leftPadding + rightPadding))
    overlap: recipe.padding
    enter: null
    exit: null
    delegate: FaifoMenuItem {}

    background: Item {
        implicitWidth: menu.recipe.minWidth

        FaifoShadow {
            anchors.fill: parent
            radius: menu.recipe.radius
            shadowX: menu.recipe.shadowX
            shadowY: menu.recipe.shadowY
            shadowBlur: menu.recipe.shadowBlur
            shadowSpread: menu.recipe.shadowSpread
            shadowColor: menu.recipe.shadowColor
        }

        Rectangle {
            anchors.fill: parent
            radius: menu.recipe.radius
            color: menu.recipe.background
            border.width: 1
            border.color: menu.recipe.border
        }
    }
}
