// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import QtQuick.Layouts
import Faifo

// Navigation and status; `mode` is "nav", "tabs" or "status" and is set before loading.
// NavigationPages.cpp draws the Widgets twin.
Item {
    id: page

    property string mode: "nav"
    readonly property real gap: FaifoTheme.px(FaifoTheme.t.space4, FaifoTheme.zoom)

    implicitWidth: loader.implicitWidth
    implicitHeight: loader.implicitHeight

    Loader {
        id: loader
        sourceComponent: page.mode === "tabs" ? tabs : page.mode === "status" ? status : nav
    }

    component Caption: Text {
        color: FaifoTheme.t.textMuted
        font.family: FaifoTheme.fontFamily
        font.pixelSize: FaifoTheme.px(FaifoTheme.t.textXs, FaifoTheme.zoom)
        font.weight: 500
    }

    component Pane: Rectangle {
        property string surface: "panelBg"
        color: FaifoTheme.t[surface]
        border.width: 1
        border.color: FaifoTheme.t.panelBorder
    }

    Component {
        id: nav
        Pane {
            surface: "sidebarBg"
            implicitWidth: FaifoTheme.px(260, FaifoTheme.zoom)
            implicitHeight: FaifoTheme.px(260, FaifoTheme.zoom)

            Basic.ButtonGroup { id: group }

            Column {
                anchors.fill: parent
                anchors.margins: FaifoTheme.px(10, FaifoTheme.zoom)
                spacing: FaifoTheme.px(4, FaifoTheme.zoom)

                FaifoNavItem {
                    width: parent.width; text: "New conversation"; iconName: "compose"
                    shortcut: "⌘N"; Basic.ButtonGroup.group: group
                }
                FaifoNavItem {
                    width: parent.width; text: "Search"; iconName: "search"; shortcut: "⌘K"
                    Basic.ButtonGroup.group: group
                }
                FaifoNavItem {
                    width: parent.width; text: "Conversations"; iconName: "chat"; checked: true
                    Basic.ButtonGroup.group: group
                }
                FaifoNavItem {
                    width: parent.width; text: "Worktrees"; iconName: "folder"; count: 4
                    Basic.ButtonGroup.group: group
                }
                FaifoNavItem {
                    width: parent.width; text: "Atlas"; iconName: "map"
                    previewState: ({ hovered: true }); Basic.ButtonGroup.group: group
                }
                FaifoNavItem {
                    width: parent.width; text: "Archived"; iconName: "archive"; enabled: false
                    Basic.ButtonGroup.group: group
                }
            }
        }
    }

    Component {
        id: tabs
        Column {
            spacing: page.gap

            Row {
                spacing: page.gap
                FaifoSegmentedControl { options: ["Claude", "Codex", "Cursor"]; previewHovered: 2 }
                FaifoSegmentedControl { options: ["Map", "List"]; currentIndex: 1 }
                FaifoSegmentedControl { options: ["On", "Off"]; enabled: false }
            }

            // Icons before the labels, and icons alone (the text is the tooltip): resting,
            // hovered and disabled.
            Row {
                spacing: page.gap
                FaifoSegmentedControl { options: ["Files", "Changes"]; icons: ["folder", "branch"] }
                FaifoSegmentedControl {
                    options: ["Agent Workspace", "Connections"]; icons: ["chats", "network"]
                    iconOnly: true
                }
                FaifoSegmentedControl {
                    options: ["Agent Workspace", "Connections"]; icons: ["chats", "network"]
                    iconOnly: true; previewHovered: 1
                }
                FaifoSegmentedControl {
                    options: ["Agent Workspace", "Connections"]; icons: ["chats", "network"]
                    iconOnly: true; enabled: false
                }
            }

            FaifoSegmentedControl {
                width: FaifoTheme.px(460, FaifoTheme.zoom)
                expanding: true
                options: ["Claude", "Codex", "Cursor", "Gemini"]
            }

            Pane {
                surface: "panelBgSubtle"
                width: FaifoTheme.px(620, FaifoTheme.zoom)
                height: strip.implicitHeight

                FaifoTabBar {
                    id: strip
                    FaifoTabButton { text: "NavigationRail.qml"; iconName: "file-code"; closable: true }
                    FaifoTabButton { text: "README.md"; iconName: "file"; closable: true }
                    FaifoTabButton { text: "ThemeManager.cpp"; iconName: "file-code"; closable: true }
                }
            }
        }
    }

    Component {
        id: status
        GridLayout {
            columns: 2
            rowSpacing: FaifoTheme.px(FaifoTheme.t.space3, FaifoTheme.zoom)
            columnSpacing: page.gap

            Caption { text: "0%" }
            FaifoProgressBar { Layout.preferredWidth: FaifoTheme.px(320, FaifoTheme.zoom); value: 0 }
            Caption { text: "40%" }
            FaifoProgressBar { Layout.preferredWidth: FaifoTheme.px(320, FaifoTheme.zoom); value: 0.4 }
            Caption { text: "100%" }
            FaifoProgressBar { Layout.preferredWidth: FaifoTheme.px(320, FaifoTheme.zoom); value: 1 }
            Caption { text: "Busy" }
            FaifoProgressBar { Layout.preferredWidth: FaifoTheme.px(320, FaifoTheme.zoom); indeterminate: true }
            Caption { text: "Disabled" }
            FaifoProgressBar {
                Layout.preferredWidth: FaifoTheme.px(320, FaifoTheme.zoom); value: 0.6; enabled: false
            }
            Caption { text: "Working" }
            Row {
                spacing: page.gap
                FaifoActivityIndicator {}
                FaifoActivityIndicator { previewTime: 400 }
                FaifoActivityIndicator { color: FaifoTheme.t.accent }
            }

            Pane {
                Layout.columnSpan: 2
                Layout.preferredWidth: FaifoTheme.px(560, FaifoTheme.zoom)
                Layout.preferredHeight: FaifoTheme.px(300, FaifoTheme.zoom)

                FaifoEmptyState {
                    anchors.fill: parent
                    iconName: "success"
                    title: "Your worktree is clean."
                    message: "There are no uncommitted changes in this snapshot."
                    actionText: "Back to editor"
                    actionIcon: "arrow-left"
                }
            }
        }
    }
}
