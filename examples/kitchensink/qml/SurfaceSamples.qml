// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Surfaces; the mode is set before loading. Palette modes share the same sample,
// and SurfacePages.cpp draws the Widgets twin.
Item {
    id: page

    property string mode: "palette"

    implicitWidth: loader.implicitWidth
    implicitHeight: loader.implicitHeight

    Loader {
        id: loader
        sourceComponent: ({ palette: palette, paletteEmpty: palette, paletteDisabled: palette,
                            explorer: explorer, changes: changes, tasks: tasks,
                            updates: updates, appearance: appearance })[page.mode]
    }

    readonly property string sampleDiff: "diff --git a/src/NavigationRail.qml b/src/NavigationRail.qml\n"
        + "--- a/src/NavigationRail.qml\n+++ b/src/NavigationRail.qml\n"
        + "@@ -12,6 +12,7 @@ Item {\n     id: rail\n     property bool compact: false\n"
        + "-    width: compact ? 48 : 220\n+    width: compact ? FaifoTheme.px(48) : FaifoTheme.px(220)\n"
        + "+    clip: true\n \n     Column {\n         spacing: 4\n"
        + "@@ -40,3 +41,3 @@ Item {\n-        color: \"#f4f4f5\"\n"
        + "+        color: FaifoTheme.t.sidebarBg\n     }\n"

    Component {
        id: palette
        Item {
            id: stage
            implicitWidth: FaifoTheme.px(720, FaifoTheme.zoom)
            implicitHeight: FaifoTheme.px(460, FaifoTheme.zoom)
            clip: true

            Rectangle {
                anchors.fill: parent
                color: spotlight.recipe.backdrop
            }

            FaifoCommandPalette {
                id: spotlight
                parent: stage
                modal: false
                closePolicy: Basic.Popup.NoAutoClose
                groups: page.mode === "paletteEmpty" ? [] : [
                    { title: "Files", items: [
                        { id: "rail", title: "NavigationRail.qml",
                          detail: "src/components/NavigationRail.qml", iconName: "file-code" },
                        { id: "readme", title: "README.md", detail: "README.md",
                          iconName: "file" }] },
                    { title: "Commands", items: [
                        { id: "theme", title: "Toggle dark theme", detail: "Appearance",
                          iconName: "moon" },
                        { id: "terminal", title: "New terminal", detail: "Workspace · ⌃`",
                          iconName: "terminal" }] },
                    { title: "Conversations", items: [
                        { id: "chat", title: "Refine the sidebar spacing",
                          detail: "develop · 2 hours ago", iconName: "bot" }] }
                ]
                Binding {
                    target: spotlight.contentItem
                    property: "enabled"
                    value: page.mode !== "paletteDisabled"
                }

                onOpened: {
                    if (page.mode === "paletteEmpty")
                        query = "unmatched query"
                }
                Component.onCompleted: open()
            }
        }
    }

    Component {
        id: explorer
        Column {
            width: FaifoTheme.px(280, FaifoTheme.zoom)
            Repeater {
                model: [
                    { name: "WORKSPACE", folder: true, depth: 0, status: "", open: true,
                      noIcons: true },
                    { name: "src", folder: true, depth: 0, status: "", open: true },
                    { name: "components", folder: true, depth: 1, status: "", open: true },
                    { name: "NavigationRail.qml", folder: false, depth: 2, status: "M",
                      active: true },
                    { name: "Composer.qml", folder: false, depth: 2, status: "A" },
                    { name: "assets", folder: true, depth: 1, status: "", open: false },
                    { name: "README.md", folder: false, depth: 0, status: "" }
                ]
                FaifoFileRow {
                    required property var modelData
                    width: parent.width
                    text: modelData.name
                    folder: modelData.folder
                    depth: modelData.depth
                    status: modelData.status
                    checked: !!modelData.open
                    active: !!modelData.active
                    iconsVisible: !modelData.noIcons
                }
            }
        }
    }

    Component {
        id: changes
        Column {
            width: FaifoTheme.px(560, FaifoTheme.zoom)
            spacing: FaifoTheme.px(FaifoTheme.t.space4, FaifoTheme.zoom)
            FaifoChangedFiles {
                width: parent.width
                files: [
                    { name: "NavigationRail.qml", path: "src/components", added: 2, removed: 2 },
                    { name: "Composer.qml", path: "src/components", added: 48, removed: 0 },
                    { name: "README.md", path: "", added: 3, removed: 1 }
                ]
                note: "Not committed"
                footer: FaifoButton { text: "Review changes" }
            }
            FaifoDiffView {
                id: diff
                width: parent.width
                lines: parseUnified(page.sampleDiff)
                language: "qml"
            }
        }
    }

    Component {
        id: tasks
        FaifoTaskBar {
            id: bar
            width: FaifoTheme.px(560, FaifoTheme.zoom)
            tasks: [
                { title: "npm run dev", meta: "localhost:5173 · 2m 14s", current: true,
                  status: FaifoTheme.TaskStatus.Running },
                { title: "Review the diff", meta: "Completed in 48s", kindIcon: "bot",
                  status: FaifoTheme.TaskStatus.Completed },
                { title: "ctest --test-dir build", meta: "2 tests failed",
                  status: FaifoTheme.TaskStatus.Failed }
            ]
            onStopRequested: index => {
                const next = tasks.slice()
                next[index] = Object.assign({}, next[index],
                                            { status: FaifoTheme.TaskStatus.Stopped })
                tasks = next
            }
            onDismissRequested: index => tasks = tasks.filter((task, i) => i !== index)
        }
    }

    Component {
        id: updates
        Column {
            width: FaifoTheme.px(520, FaifoTheme.zoom)
            spacing: FaifoTheme.px(FaifoTheme.t.space3, FaifoTheme.zoom)
            FaifoUpdateCard {
                width: parent.width
                title: "KetPlus 1.8.0"
                badges: FaifoBadge { text: "Stable"; tone: FaifoTheme.BadgeTone.Accent }
                detail: "Downloading · 42 MB of 96 MB"
                progress: 44
            }
            FaifoUpdateCard {
                width: parent.width
                title: "KetPlus 1.8.0"
                ready: true
                badges: FaifoBadge { text: "Ready"; tone: FaifoTheme.BadgeTone.Success }
                detail: "Restart to finish installing."
                notes: ["Command palette searches conversations",
                        "Background tasks keep running after a restart"]
                actions: [
                    FaifoButton { text: "Restart now"; variant: FaifoTheme.ButtonVariant.Primary },
                    FaifoButton { text: "Later"; variant: FaifoTheme.ButtonVariant.Ghost }
                ]
            }
            FaifoUpdatePill {
                width: FaifoTheme.px(240, FaifoTheme.zoom)
                text: "Update available"
                detail: "KetPlus 1.8.0"
            }
        }
    }

    Component {
        id: appearance
        Column {
            width: FaifoTheme.px(520, FaifoTheme.zoom)
            spacing: FaifoTheme.px(FaifoTheme.t.space4, FaifoTheme.zoom)
            Basic.ButtonGroup { id: themes }
            Row {
                width: parent.width
                spacing: FaifoTheme.px(FaifoTheme.t.space3, FaifoTheme.zoom)
                FaifoThemeCard {
                    width: (parent.width - parent.spacing) / 2
                    text: "Light"
                    checked: true
                    Basic.ButtonGroup.group: themes
                }
                FaifoThemeCard {
                    width: (parent.width - parent.spacing) / 2
                    text: "Dark"
                    previewDark: true
                    Basic.ButtonGroup.group: themes
                }
            }
            Row {
                spacing: FaifoTheme.px(FaifoTheme.t.space25, FaifoTheme.zoom)
                FaifoAccentSwatch {}
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Indigo"
                    color: FaifoTheme.t.textMain
                    font.family: FaifoTheme.fontFamily
                    font.pixelSize: FaifoTheme.px(FaifoTheme.t.textMd, FaifoTheme.zoom)
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
