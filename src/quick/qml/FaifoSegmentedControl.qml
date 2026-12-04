// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Segmented control (`.pill-tabs`); it draws faifo::segmentedRecipe and faifo::segmentRecipe,
// as faifo::SegmentedControl does. Arrow keys, Home and End move the selection. `icons` gives
// segments a leading Porto Faifo Symbols icon; with `iconOnly` they show the icon alone, and their text
// becomes the tooltip and stays the accessible name.
Basic.Control {
    id: control

    property var options: []
    // Porto Faifo Symbols codes, one per option in the same order; "" leaves that segment without one.
    property var icons: []
    property bool iconOnly: false
    readonly property bool hasIcons: icons.some(code => !!code)
    property int currentIndex: 0
    property bool expanding: false
    property int previewHovered: -1
    readonly property var recipe: FaifoTheme.segmentedRecipe(FaifoTheme.dark, FaifoTheme.zoom)

    signal activated(int index)

    function select(index) {
        if (index < 0 || index >= options.length || index === currentIndex)
            return
        currentIndex = index
        activated(index)
    }

    padding: recipe.padding
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true
    opacity: enabled ? 1 : FaifoTheme.segmentRecipe(FaifoTheme.dark, FaifoTheme.zoom, false, false,
                                                  false, false).opacity
    Accessible.role: Accessible.PageTabList

    Keys.onLeftPressed: select(Math.max(0, currentIndex - 1))
    Keys.onRightPressed: select(Math.min(options.length - 1, currentIndex + 1))
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) { select(0); event.accepted = true }
        else if (event.key === Qt.Key_End) { select(options.length - 1); event.accepted = true }
    }

    contentItem: Row {
        spacing: control.recipe.spacing

        Repeater {
            model: control.options

            Item {
                id: segment
                required property int index
                required property string modelData
                readonly property bool selected: index === control.currentIndex
                readonly property var recipe: FaifoTheme.segmentRecipe(
                    FaifoTheme.dark, FaifoTheme.zoom, selected,
                    area.containsMouse || control.previewHovered === index, control.enabled,
                    control.visualFocus && selected)
                readonly property string iconName: control.icons[index] || ""
                readonly property bool showText: !control.iconOnly || iconName === ""
                readonly property real natural: (iconName !== "" ? recipe.iconSize : 0)
                    + (iconName !== "" && showText ? recipe.iconGap : 0)
                    + (showText ? label.implicitWidth : 0) + 2 * recipe.paddingInline

                implicitWidth: natural
                // An icon never makes a segment shorter than a text one beside it.
                implicitHeight: Math.max(label.implicitHeight, control.hasIcons ? recipe.iconSize : 0)
                                + 2 * recipe.paddingBlock
                width: control.expanding && control.options.length > 0
                       ? (control.availableWidth - (control.options.length - 1) * control.recipe.spacing)
                         / control.options.length
                       : natural
                height: implicitHeight
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData
                Accessible.selected: selected

                FaifoShadow {
                    anchors.fill: parent
                    visible: segment.selected
                    radius: segment.recipe.radius
                    shadowX: segment.recipe.shadowX
                    shadowY: segment.recipe.shadowY
                    shadowBlur: segment.recipe.shadowBlur
                    shadowSpread: segment.recipe.shadowSpread
                    shadowColor: segment.recipe.shadowColor
                }

                Rectangle {
                    anchors.fill: parent
                    radius: segment.recipe.radius
                    color: segment.recipe.background
                    border.width: segment.recipe.focusRing.a > 0 ? 2 : 0
                    border.color: segment.recipe.focusRing
                }

                Row {
                    anchors.centerIn: parent
                    spacing: segment.recipe.iconGap

                    FaifoIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: segment.iconName !== ""
                        name: segment.iconName
                        box: segment.recipe.iconSize
                        color: segment.recipe.text
                    }

                    Text {
                        id: label
                        anchors.verticalCenter: parent.verticalCenter
                        visible: segment.showText
                        text: segment.modelData
                        color: segment.recipe.text
                        font.family: FaifoTheme.fontFamily
                        font.pixelSize: segment.recipe.fontPixels
                    }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: { control.forceActiveFocus(Qt.MouseFocusReason); control.select(segment.index) }
                }

                FaifoToolTip {
                    visible: !segment.showText && area.containsMouse
                    text: segment.modelData
                }
            }
        }
    }

    background: Rectangle {
        radius: control.recipe.radius
        color: control.recipe.background
        border.width: 1
        border.color: control.recipe.border
    }
}
