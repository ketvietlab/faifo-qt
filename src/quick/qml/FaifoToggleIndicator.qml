// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// The checkbox or radio indicator of faifo::toggleRecipe; shared by FaifoCheckbox, FaifoRadio
// and FaifoChoice.
Rectangle {
    id: indicator

    required property var recipe
    property int kind: FaifoTheme.ToggleKind.Checkbox

    implicitWidth: recipe.size
    implicitHeight: recipe.size
    radius: recipe.radius
    color: recipe.background
    border.width: 1
    border.color: recipe.border

    FaifoIcon {
        anchors.centerIn: parent
        visible: indicator.kind === FaifoTheme.ToggleKind.Checkbox && indicator.recipe.mark.a > 0
        name: "check"
        weight: FaifoTheme.IconWeight.Regular
        box: indicator.recipe.size
        color: indicator.recipe.mark
    }

    Rectangle {
        anchors.centerIn: parent
        visible: indicator.kind === FaifoTheme.ToggleKind.Radio && indicator.recipe.mark.a > 0
        width: indicator.width * 0.375
        height: width
        radius: width / 2
        color: indicator.recipe.mark
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -2
        visible: indicator.recipe.focusRing.a > 0
        radius: indicator.radius + 2
        color: "transparent"
        border.width: 2
        border.color: indicator.recipe.focusRing
    }
}
