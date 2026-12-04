// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Drop-down select (`select`); the closed control draws faifo::fieldRecipe, as faifo::Select does.
Basic.ComboBox {
    id: control

    property var previewState: null
    readonly property var recipe: previewState
        ? FaifoTheme.fieldRecipe(FaifoTheme.dark, FaifoTheme.zoom, !!previewState.hovered,
                               !!previewState.focused, previewState.enabled !== false, false)
        : FaifoTheme.fieldRecipe(FaifoTheme.dark, FaifoTheme.zoom, hovered, visualFocus, enabled, false)

    implicitHeight: recipe.height
    leftPadding: recipe.paddingInline
    rightPadding: recipe.paddingInline + recipe.iconSize + recipe.spacing
    hoverEnabled: true
    opacity: recipe.opacity
    font.family: FaifoTheme.fontFamily
    font.pixelSize: recipe.fontPixels

    contentItem: Text {
        text: control.displayText
        font: control.font
        color: control.recipe.text
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: FaifoIcon {
        x: control.width - control.recipe.paddingInline - width
        anchors.verticalCenter: parent.verticalCenter
        name: "chevron-down"
        box: control.recipe.iconSize
        color: control.recipe.icon
    }

    background: Rectangle {
        radius: control.recipe.radius
        color: control.recipe.background
        border.width: control.recipe.borderWidth
        border.color: control.recipe.border
    }

    // The open list is a menu (`.desktop-context-menu`), as faifo::Style draws QComboBox's.
    readonly property var menuRecipe: FaifoTheme.menuRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    delegate: FaifoMenuItem {
        required property var model
        required property int index
        width: ListView.view ? ListView.view.width : implicitWidth
        text: model[control.textRole] !== undefined ? model[control.textRole] : modelData
        property var modelData: model.modelData
        checkable: true
        checked: control.currentIndex === index
        highlighted: control.highlightedIndex === index
    }

    popup: Basic.Popup {
        y: control.height + FaifoTheme.px(4, FaifoTheme.zoom)
        width: Math.max(control.width, control.menuRecipe.minWidth)
        implicitHeight: Math.min(contentItem.implicitHeight + 2 * padding,
                                 control.Window.height - control.menuRecipe.padding * 4)
        padding: control.menuRecipe.padding
        enter: null
        exit: null

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
            boundsBehavior: Flickable.StopAtBounds
        }

        background: Item {
            FaifoShadow {
                anchors.fill: parent
                radius: control.menuRecipe.radius
                shadowX: control.menuRecipe.shadowX
                shadowY: control.menuRecipe.shadowY
                shadowBlur: control.menuRecipe.shadowBlur
                shadowSpread: control.menuRecipe.shadowSpread
                shadowColor: control.menuRecipe.shadowColor
            }

            Rectangle {
                anchors.fill: parent
                radius: control.menuRecipe.radius
                color: control.menuRecipe.background
                border.width: 1
                border.color: control.menuRecipe.border
            }
        }
    }
}
