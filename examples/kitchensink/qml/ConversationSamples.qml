// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import QtQuick.Layouts
import Faifo

// Conversation blocks; `mode` is "rows", "composer" or "transcript" and is set before
// loading. ConversationPages.cpp draws the Widgets twin.
Item {
    id: page

    property string mode: "rows"
    // The mock's tag palette (conversation-tags.css).
    readonly property var tagColors: FaifoTheme.dark
        ? ["#7aa7ff", "#5fcf95", "#b39dff", "#f0b45a"]
        : ["#2f6fde", "#23875a", "#7a55d6", "#b7791f"]

    implicitWidth: loader.implicitWidth
    implicitHeight: loader.implicitHeight

    Loader {
        id: loader
        sourceComponent: page.mode === "composer" ? composer
                       : page.mode === "transcript" ? transcript : rows
    }

    component Pane: Rectangle {
        property string surface: "panelBg"
        color: FaifoTheme.t[surface]
        border.width: 1
        border.color: FaifoTheme.t.panelBorder
    }

    component SampleComposer: FaifoComposer {
        id: sample
        width: FaifoTheme.px(620, FaifoTheme.zoom)
        leadingTools: [
            FaifoIconButton {
                text: "Add images or text files"; iconName: "plus"
                iconWeight: FaifoTheme.IconWeight.Regular
                glyphSize: sample.recipe.attachIconSize
            },
            FaifoButton {
                text: "Ask before edits"; iconName: "shield"
                variant: FaifoTheme.ButtonVariant.Ghost; controlSize: FaifoTheme.ControlSize.Small
            }
        ]
        trailingTools: [
            FaifoButton {
                text: "Claude · Opus"
                variant: FaifoTheme.ButtonVariant.Ghost; controlSize: FaifoTheme.ControlSize.Small
            }
        ]
    }

    Component {
        id: rows
        Pane {
            surface: "sidebarBg"
            implicitWidth: FaifoTheme.px(300, FaifoTheme.zoom)
            implicitHeight: FaifoTheme.px(340, FaifoTheme.zoom)

            Basic.ButtonGroup { id: group }

            Column {
                anchors.fill: parent
                anchors.margins: FaifoTheme.px(10, FaifoTheme.zoom)
                spacing: FaifoTheme.px(2, FaifoTheme.zoom)

                FaifoConversationRow {
                    width: parent.width; text: "Navigation rail polish"; number: "4821"
                    status: FaifoTheme.ConversationStatus.Working
                    tags: [{ label: "ui", color: page.tagColors[0] }]
                    Basic.ButtonGroup.group: group
                }
                FaifoConversationRow {
                    width: parent.width; text: "Startup time regression"; number: "1307"
                    status: FaifoTheme.ConversationStatus.Completed; checked: true
                    tags: [{ label: "perf", color: page.tagColors[3] },
                           { label: "review", color: page.tagColors[1] },
                           { label: "account", color: page.tagColors[2] },
                           { label: "ui", color: page.tagColors[0] }]
                    Basic.ButtonGroup.group: group
                }
                FaifoConversationRow {
                    width: parent.width; text: "Atlas bundle validation"; number: "5590"
                    status: FaifoTheme.ConversationStatus.NeedsInput
                    Basic.ButtonGroup.group: group
                }
                FaifoConversationRow {
                    width: parent.width; text: "Sync conflict on resume"; number: "7142"
                    status: FaifoTheme.ConversationStatus.Error
                    Basic.ButtonGroup.group: group
                }
                FaifoConversationRow {
                    width: parent.width; text: "Release checklist"; number: "2208"
                    status: FaifoTheme.ConversationStatus.Stopped
                    previewState: ({ hovered: true }); Basic.ButtonGroup.group: group
                }
                FaifoConversationRow {
                    width: parent.width; text: "Draft a new conversation"; number: "9031"
                    status: FaifoTheme.ConversationStatus.NotStarted
                    Basic.ButtonGroup.group: group
                }
            }
        }
    }

    Component {
        id: composer
        Column {
            spacing: FaifoTheme.px(FaifoTheme.t.space4, FaifoTheme.zoom)
            SampleComposer {}
            SampleComposer { busy: true; text: "Also keep the +N chip when tags overflow." }
            SampleComposer { busy: true }
        }
    }

    Component {
        id: transcript
        Pane {
            implicitWidth: FaifoTheme.px(720, FaifoTheme.zoom)
            implicitHeight: column.implicitHeight + FaifoTheme.px(32, FaifoTheme.zoom)

            Column {
                id: column
                x: FaifoTheme.px(20, FaifoTheme.zoom)
                y: FaifoTheme.px(16, FaifoTheme.zoom)
                width: parent.width - 2 * x

                FaifoDayDivider { width: parent.width; text: "Today" }
                FaifoUserMessage {
                    width: parent.width
                    text: "Make the sidebar rows two lines: the title, then the number and the "
                        + "tags. Hide whole tags that do not fit and count them in +N."
                }
                FaifoAssistantMessage {
                    width: parent.width
                    name: "Claude"
                    time: "10:42"

                    FaifoActivityRow {
                        Layout.fillWidth: true; text: "Read 3 files"; iconName: "file"
                        detail: "ConversationRow.qml, conversation-tags.css"
                    }
                    FaifoActivityRow {
                        Layout.fillWidth: true; text: "Edited ConversationRow.qml"; iconName: "edit"
                        expandable: true; previewState: ({ hovered: true })
                    }
                    FaifoActivityRow {
                        Layout.fillWidth: true; text: "Ran ctest"; iconName: "terminal"
                        detail: "7 passed"
                    }
                    Item { implicitHeight: FaifoTheme.px(8, FaifoTheme.zoom) }
                    FaifoReadingText {
                        Layout.fillWidth: true
                        text: "Rows now show the number and as many whole tags as fit, with +N "
                            + "for the rest. Without tags the meta line shows the status."
                    }
                }
            }
        }
    }
}
