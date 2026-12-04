// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Controls and chrome; `mode` is "sliders", "avatars", "sidebar", "tabs" or "chrome" and is
// set before loading. ControlPages.cpp draws the Widgets twin.
Item {
    id: page

    property string mode: "sliders"

    implicitWidth: loader.implicitWidth
    implicitHeight: loader.implicitHeight

    Loader {
        id: loader
        sourceComponent: ({ sliders: sliders, avatars: avatars, sidebar: sidebar, tabs: tabs,
                            chrome: chrome })[page.mode]
    }

    component Surface: Rectangle {
        property string surface: "panelBg"
        color: FaifoTheme.t[surface]
        border.width: 1
        border.color: FaifoTheme.t.panelBorder
    }

    Component {
        id: sliders
        Column {
            width: FaifoTheme.px(420, FaifoTheme.zoom)
            spacing: FaifoTheme.px(20, FaifoTheme.zoom)
            // The notched step slider in each state, as ControlPages.cpp shows it.
            Repeater {
                model: [
                    { label: "Reasoning effort", index: 2, state: null },
                    { label: "Hovered", index: 2, state: { hovered: true } },
                    { label: "Pressed", index: 2, state: { hovered: true, pressed: true } },
                    { label: "Focused", index: 1, state: { focused: true } },
                    { label: "First step", index: 0, state: null }
                ]
                FaifoStepSlider {
                    required property var modelData
                    width: parent.width
                    label: modelData.label
                    steps: ["low", "medium", "high", "xhigh"]
                    currentIndex: modelData.index
                    previewState: modelData.state
                }
            }
            FaifoStepSlider {
                width: parent.width
                label: "One step (disabled)"
                steps: ["default"]
            }
            Row {
                spacing: FaifoTheme.px(24, FaifoTheme.zoom)
                FaifoSlider { width: (parent.parent.width - parent.spacing) / 2; from: 0; to: 100; value: 30 }
                FaifoSlider { width: (parent.parent.width - parent.spacing) / 2; from: 0; to: 100; value: 70; enabled: false }
            }
        }
    }

    Component {
        id: avatars
        Row {
            spacing: FaifoTheme.px(12, FaifoTheme.zoom)
            FaifoAvatar { anchors.verticalCenter: parent.verticalCenter; name: "Kieu Duy" }
            FaifoAvatar { anchors.verticalCenter: parent.verticalCenter; name: "Jay" }
            FaifoAvatar { anchors.verticalCenter: parent.verticalCenter; name: "Linh Tran" }
            FaifoAvatar { anchors.verticalCenter: parent.verticalCenter; name: "Kieu Duy"; diameter: 40 }
            FaifoAvatar {
                anchors.verticalCenter: parent.verticalCenter
                name: "Sidebar"; source: "qrc:/kitchensink/images/screenshot-sidebar.png"
            }
        }
    }

    Component {
        id: sidebar
        Surface {
            surface: "sidebarBg"
            implicitWidth: FaifoTheme.px(300, FaifoTheme.zoom)
            implicitHeight: FaifoTheme.px(330, FaifoTheme.zoom)

            Basic.ButtonGroup { id: trees }

            Column {
                anchors.fill: parent
                anchors.margins: FaifoTheme.px(10, FaifoTheme.zoom)
                spacing: FaifoTheme.px(3, FaifoTheme.zoom)

                FaifoGroupHeader { width: parent.width; name: "ketplus"; selected: true }
                FaifoTreeItem {
                    width: parent.width; text: "develop"; iconName: "branch"
                    detail: "~/dev/ketplus"; count: "3"; checked: true
                    Basic.ButtonGroup.group: trees
                }
                FaifoTreeItem {
                    width: parent.width; text: "feat/new-organization"; iconName: "branch"
                    activity: "working"; activityText: "Working · 2 conversations"
                    Basic.ButtonGroup.group: trees
                }
                FaifoTreeItem {
                    width: parent.width; text: "fix/sync-resume"; iconName: "branch"
                    activity: "waiting"; activityText: "Waiting for input"
                    Basic.ButtonGroup.group: trees
                }
                FaifoTreeItem {
                    width: parent.width; text: "release/1.4"; iconName: "branch"
                    previewState: ({ hovered: true })
                    Basic.ButtonGroup.group: trees
                }
                Item { width: 1; height: FaifoTheme.px(7, FaifoTheme.zoom) }
                FaifoGroupHeader {
                    width: parent.width; name: "ket-viewer · studio-mac"
                    iconName: "display"; expanded: false
                }
                Item { width: 1; height: FaifoTheme.px(7, FaifoTheme.zoom) }
                // Activatable: the icon folds, the name opens the group's page.
                FaifoGroupHeader {
                    width: parent.width; name: "Checkout"; iconName: "users"
                    activatable: true
                }
            }
        }
    }

    Component {
        id: tabs
        FaifoRouteTabs {
            width: FaifoTheme.px(520, FaifoTheme.zoom)
            tabs: ["General", "Providers", "Appearance", "Updates"]
            currentIndex: 1
        }
    }

    Component {
        id: chrome
        Surface {
            implicitWidth: FaifoTheme.px(620, FaifoTheme.zoom)
            implicitHeight: FaifoTheme.px(180, FaifoTheme.zoom)

            Column {
                width: parent.width
                FaifoPaneHeader {
                    width: parent.width; title: "ConversationRow.qml"; iconName: "file-code"
                    FaifoIconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        controlSize: FaifoTheme.ControlSize.Small; iconName: "close"; text: "Close pane"
                    }
                }
                FaifoBreadcrumb {
                    width: parent.width
                    path: ["modules", "ai", "src", "agent", "qml", "ConversationRow.qml"]
                    FaifoButton {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "View diff"; iconName: "compare"
                        variant: FaifoTheme.ButtonVariant.Ghost; controlSize: FaifoTheme.ControlSize.Small
                    }
                }
            }

            FaifoStatusBar {
                anchors.bottom: parent.bottom
                width: parent.width
                trailing: [
                    FaifoStatusItem { anchors.verticalCenter: parent.verticalCenter; text: "UTF-8" },
                    FaifoStatusItem { anchors.verticalCenter: parent.verticalCenter; text: "LF" },
                    FaifoStatusItem { anchors.verticalCenter: parent.verticalCenter; text: "KétPlus Pro" },
                    FaifoStatusItem { anchors.verticalCenter: parent.verticalCenter; iconName: "keyboard" }
                ]
                FaifoStatusItem {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Local workspace"; iconName: "success"
                }
            }
        }
    }
}
