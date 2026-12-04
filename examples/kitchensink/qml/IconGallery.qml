// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Layouts
import Faifo

// FaifoIcon in every box size and weight, or (`all`) every symbol code at 17 px;
// ComponentPages.cpp draws the Widgets twin.
Item {
    id: gallery

    property bool all: false
    readonly property var sizes: [14, 16, 17, 20, 24]
    readonly property var weights: [
        { label: "Light", value: FaifoTheme.IconWeight.Light },
        { label: "Regular", value: FaifoTheme.IconWeight.Regular }
    ]

    implicitWidth: all ? everyIcon.implicitWidth : sizeGrid.implicitWidth
    implicitHeight: all ? everyIcon.implicitHeight : sizeGrid.implicitHeight

    GridLayout {
        id: sizeGrid
        visible: !gallery.all
        columns: gallery.sizes.length + 1
        rowSpacing: FaifoTheme.px(FaifoTheme.t.space2, FaifoTheme.zoom)
        columnSpacing: FaifoTheme.px(FaifoTheme.t.space6, FaifoTheme.zoom)

        Item { implicitWidth: 1; implicitHeight: 1 }
        Repeater {
            model: gallery.sizes
            Caption { text: modelData + " px" }
        }
        Repeater {
            model: gallery.weights
            delegate: Caption {
                required property var modelData
                required property int index
                text: modelData.label
                Layout.row: index + 1
                Layout.column: 0
            }
        }
        Repeater {
            model: gallery.weights.length * gallery.sizes.length
            delegate: FaifoIcon {
                required property int index
                Layout.row: Math.floor(index / gallery.sizes.length) + 1
                Layout.column: index % gallery.sizes.length + 1
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                name: "settings"
                size: gallery.sizes[index % gallery.sizes.length]
                weight: gallery.weights[Math.floor(index / gallery.sizes.length)].value
            }
        }
    }

    GridLayout {
        id: everyIcon
        visible: gallery.all
        columns: 6
        rowSpacing: FaifoTheme.px(FaifoTheme.t.space2, FaifoTheme.zoom)
        columnSpacing: FaifoTheme.px(FaifoTheme.t.space4, FaifoTheme.zoom)

        Repeater {
            model: gallery.all ? FaifoTheme.iconCodes : []
            delegate: Row {
                required property string modelData
                spacing: FaifoTheme.px(FaifoTheme.t.space2, FaifoTheme.zoom)

                FaifoIcon { name: modelData; size: 17 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: FaifoTheme.t.textSecondary
                    font.family: FaifoTheme.fontFamily
                    font.pixelSize: FaifoTheme.px(FaifoTheme.t.textXs, FaifoTheme.zoom)
                }
            }
        }
    }

    component Caption: Text {
        color: FaifoTheme.t.textMuted
        font.family: FaifoTheme.fontFamily
        font.pixelSize: FaifoTheme.px(FaifoTheme.t.textXs, FaifoTheme.zoom)
        font.weight: 500
        Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
    }
}
