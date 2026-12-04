// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// Chat extras; `mode` is "usage", "quota", "attachments", "suggestions", "question" or
// "activity" and is set before loading. ChatPages.cpp draws the Widgets twin.
Item {
    id: page

    property string mode: "usage"
    readonly property var screenshots: ["sidebar", "editor", "settings", "dialog", "terminal"]
        .map(name => ({ source: "qrc:/kitchensink/images/screenshot-" + name + ".png",
                        caption: name + ".png" }))

    implicitWidth: loader.implicitWidth
    implicitHeight: loader.implicitHeight

    Loader {
        id: loader
        sourceComponent: ({ usage: usage, quota: quota, attachments: attachments,
                            suggestions: suggestions, question: question,
                            activity: activity })[page.mode]
    }

    // The usage panel from the mock's K.usagePanel().
    component UsagePanel: FaifoPopover {
        title: "Context & limits"
        footer: [
            FaifoButton {
                text: "Compact session"; iconName: "layers"
                variant: FaifoTheme.ButtonVariant.Ghost
            }
        ]

        FaifoPopoverText { text: "Claude · Opus" }
        Item { width: 1; height: FaifoTheme.px(12, FaifoTheme.zoom) }
        FaifoMeter {
            width: parent.width
            label: "Current context window"; valueText: "24%"; fraction: 0.24
            caption: "32,768 of 136,533 tokens · sample provider snapshot"
        }
        FaifoPopoverDivider {}
        FaifoPopoverText { role: "heading"; text: "Account limits" }
        Item { width: 1; height: FaifoTheme.px(12, FaifoTheme.zoom) }
        FaifoMeter { width: parent.width; label: "5-hour usage"; valueText: "18%" }
        Item { width: 1; height: FaifoTheme.px(12, FaifoTheme.zoom) }
        FaifoMeter { width: parent.width; label: "Weekly usage"; valueText: "32%" }
        Item { width: 1; height: FaifoTheme.px(12, FaifoTheme.zoom) }
        FaifoPopoverText {
            text: "Account limits belong to the selected provider, not this conversation."
        }
    }

    Component {
        id: usage
        Item {
            implicitWidth: sample.width + FaifoTheme.px(32 + 220, FaifoTheme.zoom)
            implicitHeight: sample.height + 2 * sample.recipe.shadowBlur

            // A static panel, opened in place; the ring on the right opens a live one.
            Item {
                id: sampleHost
                x: sample.recipe.shadowBlur
                y: sample.recipe.shadowBlur
                UsagePanel {
                    id: sample
                    visible: true
                    closePolicy: Basic.Popup.NoAutoClose
                }
            }

            Column {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: FaifoTheme.px(4, FaifoTheme.zoom)

                Text {
                    text: "Click the ring"
                    color: FaifoTheme.t.textMuted
                    font.family: FaifoTheme.fontFamily
                    font.pixelSize: FaifoTheme.px(FaifoTheme.t.textSm, FaifoTheme.zoom)
                }
                FaifoUsageRing {
                    id: ring
                    anchors.right: parent.right
                    value: 0.24
                    onClicked: live.opened ? live.close() : live.openAbove(ring)
                }
            }

            UsagePanel { id: live }
        }
    }

    Component {
        id: quota
        Rectangle {
            implicitWidth: FaifoTheme.px(280, FaifoTheme.zoom)
            implicitHeight: quotaColumn.implicitHeight + FaifoTheme.px(24, FaifoTheme.zoom)
            color: FaifoTheme.t.sidebarBg

            Rectangle {
                anchors.right: parent.right
                width: 1; height: parent.height
                color: FaifoTheme.t.sidebarBorder
            }

            Column {
                id: quotaColumn
                x: FaifoTheme.px(19, FaifoTheme.zoom)
                y: FaifoTheme.px(12, FaifoTheme.zoom)
                width: parent.width - 2 * x
                spacing: FaifoTheme.px(16, FaifoTheme.zoom)

                Repeater {
                    model: [0.32, 0.86, 0.97]
                    FaifoMeter {
                        required property real modelData
                        width: parent.width
                        compact: true
                        label: "Weekly usage"
                        valueText: Math.round(modelData * 100) + "%"
                        fraction: modelData
                        caption: "Resets Monday 09:00"
                    }
                }
            }
        }
    }

    Component {
        id: attachments
        FaifoComposer {
            id: field
            property int next: 1
            width: FaifoTheme.px(620, FaifoTheme.zoom)
            attachments: [{ name: "design-notes.md" },
                          { name: "sidebar-two-lines.png", icon: "image" },
                          { name: "a-very-long-attachment-name-that-elides-in-the-middle.txt" }]
            leadingTools: [
                FaifoIconButton {
                    text: "Add images or text files"; iconName: "plus"
                    onClicked: field.attachments = field.attachments.concat(
                        [{ name: "notes-" + field.next++ + ".md" }])
                }
            ]
        }
    }

    Component {
        id: suggestions
        Column {
            width: FaifoTheme.px(490, FaifoTheme.zoom)
            spacing: FaifoTheme.px(8, FaifoTheme.zoom)
            FaifoSuggestion {
                width: parent.width; iconName: "branch"
                text: "Review the open pull request"; caption: "Summarise risky changes first"
            }
            FaifoSuggestion {
                width: parent.width; iconName: "search"
                text: "Find why startup is slow"; caption: "Profile the first 2 seconds"
                previewState: ({ hovered: true })
            }
            FaifoSuggestion {
                width: parent.width; iconName: "file"
                text: "Write release notes"; caption: "From the commits since the last tag"
            }
        }
    }

    Component {
        id: question
        FaifoQuestionCard {
            width: FaifoTheme.px(620, FaifoTheme.zoom)
            question: "How much detail should each status show?"
            step: "1 / 2"
            footer: [FaifoButton { text: "Next"; variant: FaifoTheme.ButtonVariant.Primary }]

            Basic.ButtonGroup { id: answers }
            FaifoChoice {
                width: parent.width; text: "Status and last update"; checked: true
                kind: FaifoTheme.ToggleKind.Radio; Basic.ButtonGroup.group: answers
            }
            FaifoChoice {
                width: parent.width; text: "Status only"
                kind: FaifoTheme.ToggleKind.Radio; Basic.ButtonGroup.group: answers
            }
            FaifoTextField { width: parent.width; placeholderText: "Or enter another answer…" }
        }
    }

    Component {
        id: activity
        Column {
            width: FaifoTheme.px(620, FaifoTheme.zoom)
            FaifoActivityGroup {
                width: parent.width
                text: "Explored 4 files, ran 2 commands"
                expanded: true
                FaifoActivityRow { width: parent.width; text: "Read ConversationRow.qml"; iconName: "file" }
                FaifoActivityRow {
                    width: parent.width; text: "Ran ctest"; iconName: "terminal"; detail: "8 passed"
                }
                FaifoActivityRow { width: parent.width; text: "Captured 5 screenshots"; iconName: "image" }
                FaifoGallery { width: parent.width; images: page.screenshots; maxVisible: 3 }
            }
            FaifoActivityGroup {
                width: parent.width
                text: "Edited 2 files"
                previewState: ({ hovered: true })
                FaifoActivityRow { width: parent.width; text: "Edited FaifoComposer.cpp"; iconName: "edit" }
            }
        }
    }
}
