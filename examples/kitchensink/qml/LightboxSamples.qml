// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// The image viewer; `mode` is "thumbs", "buttons", "viewer" or "live" and is set before
// loading. LightboxPages.cpp draws the Widgets twin.
Item {
    id: page

    property string mode: "thumbs"
    readonly property real gap: FaifoTheme.px(FaifoTheme.t.space2, FaifoTheme.zoom)
    readonly property int allTools: FaifoTheme.LightboxTool.ZoomOut | FaifoTheme.LightboxTool.ZoomLevel
        | FaifoTheme.LightboxTool.ZoomIn | FaifoTheme.LightboxTool.Rotate | FaifoTheme.LightboxTool.Copy
        | FaifoTheme.LightboxTool.Download | FaifoTheme.LightboxTool.Print
        | FaifoTheme.LightboxTool.Fullscreen
    readonly property var screenshots: ["sidebar", "editor", "settings", "dialog", "terminal"]
        .map(name => ({ source: "qrc:/kitchensink/images/screenshot-" + name + ".png",
                        caption: name + ".png" }))

    implicitWidth: loader.implicitWidth
    implicitHeight: loader.implicitHeight

    Loader {
        id: loader
        sourceComponent: page.mode === "buttons" ? buttons
                       : page.mode === "viewer" ? viewer
                       : page.mode === "live" ? live : thumbs
    }

    Component {
        id: thumbs

        Row {
            spacing: page.gap

            Repeater {
                model: [FaifoTheme.LightboxThumbSize.Small, FaifoTheme.LightboxThumbSize.Medium,
                        FaifoTheme.LightboxThumbSize.Large]

                FaifoLightboxThumb {
                    required property int modelData
                    thumbSize: modelData
                    source: page.screenshots[1].source
                    description: "editor.png"
                }
            }
            FaifoLightboxThumb {
                source: page.screenshots[1].source
                description: "editor.png"
                previewState: ({ focused: true })
            }
            FaifoLightboxThumb { text: "No images" }
        }
    }

    Component {
        id: buttons

        Rectangle {
            readonly property real padding: FaifoTheme.px(FaifoTheme.t.space3, FaifoTheme.zoom)
            implicitWidth: row.implicitWidth + 2 * padding
            implicitHeight: row.implicitHeight + 2 * padding
            radius: FaifoTheme.px(FaifoTheme.t.radiusMd, FaifoTheme.zoom)
            color: FaifoTheme.lightboxRecipe(FaifoTheme.dark, FaifoTheme.zoom).backdrop

            Row {
                id: row
                anchors.centerIn: parent
                spacing: page.gap

                Repeater {
                    model: [{ label: "Default", state: ({}) },
                            { label: "Hover", state: ({ hovered: true }) },
                            { label: "Focus", state: ({ focused: true }) },
                            { label: "Disabled", state: ({ enabled: false }) }]

                    FaifoLightboxButton {
                        required property var modelData
                        code: "zoom-in"
                        label: modelData.label
                        previewState: modelData.state
                        enabled: modelData.state.enabled !== false
                    }
                }
                FaifoLightboxButton { code: "restore"; label: "Rotate"; flipped: true }
                FaifoLightboxButton { label: "Fit or actual size"; text: "100%" }
            }
        }
    }

    Component {
        id: viewer

        Item {
            id: stage
            implicitWidth: 720
            implicitHeight: 460
            clip: true

            FaifoLightbox {
                parent: stage
                modal: false
                closePolicy: Basic.Popup.NoAutoClose
                tools: page.allTools
                items: page.screenshots
                currentIndex: 1
                Component.onCompleted: open()
            }
        }
    }

    Component {
        id: live

        Row {
            spacing: page.gap

            Repeater {
                model: page.screenshots

                FaifoLightboxThumb {
                    required property var modelData
                    required property int index
                    source: modelData.source
                    description: modelData.caption
                    onClicked: {
                        viewerWindow.show()
                        liveViewer.openAt(index)
                    }
                }
            }

            // Its own window: the page's view is only as tall as the thumbnails.
            Window {
                id: viewerWindow
                width: 960
                height: 640
                title: "Image viewer"
                color: "transparent"

                FaifoLightbox {
                    id: liveViewer
                    tools: page.allTools
                    items: page.screenshots
                    onClosed: viewerWindow.close()
                    onToolTriggered: tool => {
                        if (tool === FaifoTheme.LightboxTool.Print && item)
                            KitchenSinkHost.printImage(item.source, rotationAngle, item.caption)
                    }
                }
            }
        }
    }
}
