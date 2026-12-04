// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Single-line text field (`input`); it draws faifo::fieldRecipe, as faifo::TextField does.
// `leadingIcon: "search"` makes the search field.
Basic.TextField {
    id: control

    property string leadingIcon
    property bool invalid: false
    property var previewState: null
    readonly property var recipe: previewState
        ? FaifoTheme.fieldRecipe(FaifoTheme.dark, FaifoTheme.zoom, !!previewState.hovered,
                               !!previewState.focused, previewState.enabled !== false, invalid)
        : FaifoTheme.fieldRecipe(FaifoTheme.dark, FaifoTheme.zoom, hovered, activeFocus, enabled,
                               invalid)

    implicitHeight: recipe.height
    implicitWidth: 10 * recipe.height
    leftPadding: recipe.paddingInline + (leadingIcon !== "" ? recipe.iconSize + recipe.spacing : 0)
    rightPadding: recipe.paddingInline
    topPadding: 0
    bottomPadding: 0
    verticalAlignment: TextInput.AlignVCenter
    hoverEnabled: true
    opacity: recipe.opacity
    color: recipe.text
    placeholderTextColor: recipe.placeholder
    selectionColor: FaifoTheme.t.accentMuted
    selectedTextColor: recipe.text
    font.family: FaifoTheme.fontFamily
    font.pixelSize: recipe.fontPixels

    background: Rectangle {
        radius: control.recipe.radius
        color: control.recipe.background
        border.width: control.recipe.borderWidth
        border.color: control.recipe.border

        FaifoIcon {
            visible: control.leadingIcon !== ""
            x: control.recipe.paddingInline
            anchors.verticalCenter: parent.verticalCenter
            name: control.leadingIcon
            box: control.recipe.iconSize
            color: control.recipe.icon
        }
    }
}
