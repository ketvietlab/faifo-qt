// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// `.settings-divider` in a FaifoPopover body: a hairline with the recipe's spacing around it.
Item {
    readonly property var recipe: FaifoTheme.popoverRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    width: parent ? parent.width : 0
    implicitHeight: 2 * Math.round(recipe.dividerSpacing) + 1

    Rectangle {
        y: Math.round(parent.recipe.dividerSpacing)
        width: parent.width
        height: 1
        color: parent.recipe.divider
    }
}
