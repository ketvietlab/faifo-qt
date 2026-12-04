// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.impl as Impl
import Faifo

// A Porto Faifo Symbols icon drawn as faifo::Icon draws it: the master for the box, at its own size,
// centred on whole device pixels and tinted with `color`.
Item {
    id: icon

    property string name // symbol code; FaifoTheme.iconForLucide() maps a Lucide name
    property real size: 16 // logical pixels at 100% zoom
    // The zoomed box; kit components set it from their recipe instead of `size`.
    property int weight: FaifoTheme.IconWeight.Light
    property color color: FaifoTheme.t.textMain
    property real box: FaifoTheme.px(size, FaifoTheme.zoom)
    readonly property real drawSize: FaifoTheme.iconDrawSize(box)
    readonly property real offset: FaifoTheme.iconOffset(box, Screen.devicePixelRatio)

    implicitWidth: box
    implicitHeight: box

    Impl.IconImage {
        x: icon.offset
        y: icon.offset
        width: icon.drawSize
        height: icon.drawSize
        sourceSize.width: icon.drawSize
        sourceSize.height: icon.drawSize
        source: FaifoTheme.iconSource(icon.name, icon.box, icon.weight)
        color: icon.color
    }
}
