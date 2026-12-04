// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// Keyboard shortcut label (`kbd`); it draws faifo::kbdRecipe, as faifo::Kbd does.
Text {
    readonly property var recipe: FaifoTheme.kbdRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    color: recipe.text
    font.family: FaifoTheme.fontFamily
    font.pixelSize: recipe.fontPixels
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
}
