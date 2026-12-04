// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// Plain wrapped reading text with the transcript's line height, as faifo::ReadingText draws.
Text {
    readonly property var recipe: FaifoTheme.assistantMessageRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    wrapMode: Text.Wrap
    textFormat: Text.PlainText
    color: recipe.body
    font.family: FaifoTheme.fontFamily
    font.pixelSize: recipe.bodyPixels
    // A CSS line box: font size × line height (Text's proportional mode scales the font's
    // line spacing instead), as faifo::ReadingText lays it out.
    lineHeightMode: Text.FixedHeight
    lineHeight: Math.floor(recipe.bodyPixels * recipe.lineHeight)
}
