// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// Read-only Markdown prose styled by faifo::markdownRecipe, as faifo::MarkdownText is. Links are
// reported through linkActivated(); selection and copying work as in any TextEdit.
TextEdit {
    id: prose

    property string markdown

    function restyle() {
        text = markdown
        FaifoTheme.styleMarkdown(textDocument, FaifoTheme.dark, FaifoTheme.zoom)
    }

    readOnly: true
    selectByMouse: true
    wrapMode: TextEdit.Wrap
    textFormat: TextEdit.MarkdownText
    font.family: FaifoTheme.fontFamily
    color: FaifoTheme.markdownRecipe(FaifoTheme.dark, FaifoTheme.zoom).text
    selectionColor: FaifoTheme.t.accentSubtle
    selectedTextColor: FaifoTheme.t.accentText
    onMarkdownChanged: restyle()
    Component.onCompleted: restyle()

    Connections {
        target: FaifoTheme
        function onThemeChanged() { prose.restyle() }
        function onZoomChanged() { prose.restyle() }
    }

    HoverHandler {
        cursorShape: prose.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.IBeamCursor
    }
}
