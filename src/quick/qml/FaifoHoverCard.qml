// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// A card about the item under the pointer, as faifo::HoverCard draws it: a code block (`code`),
// Markdown prose (`markdown`) and a muted `footer`, each shown only when set. showFor(item, rect)
// places it below `rect` (in `item` coordinates), or above it when there is no room. Esc and a
// press outside close it; the owner closes it when the pointer leaves.
Basic.Popup {
    id: card

    property string code
    property string language
    property string markdown
    property string footer
    property Item anchorItem: null
    property rect target
    readonly property var recipe: FaifoTheme.hoverCardRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    signal linkActivated(string link)

    FontMetrics {
        id: monoMetrics
        font.family: FaifoTheme.monoFontFamily
        font.pixelSize: card.codeRecipe.fontPixels
    }
    TextMetrics {
        id: proseMetrics
        text: card.markdown
        font.family: FaifoTheme.fontFamily
        font.pixelSize: card.recipe.bodyPixels
    }
    TextMetrics {
        id: footerMetrics
        text: card.footer
        font.family: FaifoTheme.fontFamily
        font.pixelSize: card.recipe.footerPixels
    }

    function longestCodeLine() {
        let widest = 0
        for (const line of code.split("\n"))
            widest = Math.max(widest, monoMetrics.advanceWidth(line))
        return widest
    }

    function showFor(item, rect) {
        anchorItem = item
        target = rect
        place()
        open()
    }

    function place() {
        if (!anchorItem || !parent)
            return
        const top = parent.mapFromItem(anchorItem, target.x, target.y)
        const below = top.y + target.height + recipe.offset
        const above = top.y - recipe.offset - height
        if (parent.width <= 0) {
            x = top.x
            y = below
            return
        }
        x = Math.max(0, Math.min(top.x, parent.width - width))
        y = below + height <= parent.height || above < 0 ? below : above
    }

    // As wide as the content wants (the longest code line, or the prose on one line), up to the
    // recipe's limit, as faifo::HoverCard sizes itself.
    readonly property var codeRecipe: FaifoTheme.codeBlockRecipe(FaifoTheme.dark, FaifoTheme.zoom)
    readonly property real naturalWidth: Math.max(
        code !== "" ? card.longestCodeLine() + 2 * codeRecipe.padding + 2 * codeRecipe.margin + 2 : 0,
        markdown !== "" ? proseMetrics.advanceWidth + 2 : 0,
        footer !== "" ? footerMetrics.advanceWidth : 0)

    parent: Basic.Overlay.overlay
    width: Math.min(recipe.maxWidth, Math.max(recipe.maxWidth / 4, naturalWidth) + 2 * padding)
    height: Math.min(recipe.maxHeight, column.implicitHeight + 2 * padding)
    padding: recipe.padding + 1
    closePolicy: Basic.Popup.CloseOnEscape | Basic.Popup.CloseOnPressOutsideParent
    enter: null
    exit: null
    onHeightChanged: place()

    contentItem: Flickable {
        clip: true
        contentWidth: width
        contentHeight: column.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        Accessible.role: Accessible.ToolTip

        Column {
            id: column
            width: parent.width
            spacing: card.recipe.gap

            FaifoCodeBlock {
                width: parent.width
                visible: card.code !== ""
                code: card.code
                language: card.language
                copyable: false
            }

            FaifoMarkdownText {
                width: parent.width
                visible: card.markdown !== ""
                markdown: card.markdown
                onLinkActivated: link => card.linkActivated(link)
            }

            Text {
                width: parent.width
                visible: card.footer !== ""
                text: card.footer
                wrapMode: Text.Wrap
                color: card.recipe.muted
                font.family: FaifoTheme.fontFamily
                font.pixelSize: card.recipe.footerPixels
            }
        }
    }

    background: Item {
        FaifoShadow {
            anchors.fill: parent
            radius: card.recipe.radius
            shadowX: card.recipe.shadowX
            shadowY: card.recipe.shadowY
            shadowBlur: card.recipe.shadowBlur
            shadowSpread: card.recipe.shadowSpread
            shadowColor: card.recipe.shadowColor
        }

        Rectangle {
            anchors.fill: parent
            radius: card.recipe.radius
            color: card.recipe.background
            border.width: 1
            border.color: card.recipe.border
        }
    }
}
