// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// The user's message (`.user-bubble`); it draws faifo::userMessageRecipe, as faifo::UserMessage
// does: an accent bubble at the trailing edge, at most the recipe's share of the width.
Item {
    id: message

    property string text
    readonly property var recipe: FaifoTheme.userMessageRecipe(FaifoTheme.dark, FaifoTheme.zoom)
    readonly property alias bubble: bubble

    implicitWidth: FaifoTheme.px(FaifoTheme.t.space16 * 8, FaifoTheme.zoom)
    implicitHeight: bubble.height + recipe.spacingAfter
    Accessible.role: Accessible.StaticText
    Accessible.name: text

    Rectangle {
        id: bubble
        anchors.right: parent.right
        width: label.width + 2 * message.recipe.paddingInline
        height: label.height + 2 * message.recipe.paddingBlock
        radius: message.recipe.radius
        color: message.recipe.background

        // Text.FixedHeight puts the glyphs at the top of each line box; CSS and faifo::Paragraph
        // centre them, so shift the label by half the leading.
        FontMetrics {
            id: metrics
            font: label.font
        }

        Text {
            id: label
            x: message.recipe.paddingInline
            y: message.recipe.paddingBlock + Math.max(0, (label.lineHeight - metrics.height) / 2)
            width: Math.min(implicitWidth + 1,
                            message.width * message.recipe.maxWidth - 2 * message.recipe.paddingInline)
            text: message.text
            textFormat: Text.PlainText
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            color: message.recipe.text
            font.family: FaifoTheme.fontFamily
            font.pixelSize: message.recipe.fontPixels
            // A CSS line box, as in FaifoReadingText.
            lineHeightMode: Text.FixedHeight
            lineHeight: Math.floor(message.recipe.fontPixels * message.recipe.lineHeight)
        }
    }
}
