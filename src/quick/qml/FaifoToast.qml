// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Transient confirmation (`.toast`) centred near the bottom of the window; it draws
// faifo::toastRecipe, as faifo::Toast does. Call show(text) to display it.
Basic.Popup {
    id: toast

    // Height reserved by the host's visible bottom input region, in overlay coordinates.
    // Bind to host geometry; zero preserves the ordinary bottom placement.
    property real bottomAvoidance: 0
    property string text
    readonly property var recipe: FaifoTheme.toastRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    function show(message) {
        if (message !== undefined)
            text = message
        open()
        timer.restart()
    }

    parent: Basic.Overlay.overlay
    x: parent ? Math.round((parent.width - width) / 2) : 0
    y: parent ? parent.height - Math.max(0, bottomAvoidance) - recipe.bottomOffset - height : 0
    closePolicy: Basic.Popup.NoAutoClose
    focus: false
    modal: false
    leftPadding: recipe.paddingInline
    rightPadding: recipe.paddingInline
    topPadding: recipe.paddingBlock
    bottomPadding: recipe.paddingBlock
    enter: null
    exit: null

    Timer {
        id: timer
        interval: toast.recipe.durationMs
        onTriggered: toast.close()
    }

    contentItem: Row {
        spacing: toast.recipe.spacing
        Accessible.role: Accessible.AlertMessage
        Accessible.name: toast.text

        FaifoIcon {
            anchors.verticalCenter: parent.verticalCenter
            name: "success"
            box: toast.recipe.iconSize
            color: toast.recipe.icon
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: toast.text
            textFormat: Text.PlainText
            color: toast.recipe.text
            font.family: FaifoTheme.fontFamily
            font.pixelSize: toast.recipe.fontPixels
        }
    }

    background: Item {
        FaifoShadow {
            anchors.fill: parent
            radius: toast.recipe.radius
            shadowX: toast.recipe.shadowX
            shadowY: toast.recipe.shadowY
            shadowBlur: toast.recipe.shadowBlur
            shadowSpread: toast.recipe.shadowSpread
            shadowColor: toast.recipe.shadowColor
        }

        Rectangle {
            anchors.fill: parent
            radius: toast.recipe.radius
            color: toast.recipe.background
            border.width: 1
            border.color: toast.recipe.border
        }
    }
}
