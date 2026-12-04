// SPDX-License-Identifier: MPL-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Basic
import Faifo

// The sidebar tree; `mode` is "tree" or "states" and is set before loading.
// SidebarTreePages.cpp draws the Widgets twin.
Item {
    id: page

    property string mode: "tree"
    readonly property real inset: FaifoTheme.px(FaifoTheme.t.space2, FaifoTheme.zoom)

    implicitWidth: FaifoTheme.px(FaifoTheme.t.sidebarWidth, FaifoTheme.zoom) + 2 * inset
    implicitHeight: loader.implicitHeight + 2 * inset

    Rectangle {
        anchors.fill: parent
        color: FaifoTheme.t.sidebarBg
        border.width: 1
        border.color: FaifoTheme.t.sidebarBorder
    }

    Loader {
        id: loader
        x: page.inset
        y: page.inset
        width: page.width - 2 * page.inset
        sourceComponent: page.mode === "states" ? stateSamples : treeSample
    }

    Basic.ButtonGroup { id: rows }

    Component {
        id: treeSample
        Column {
            FaifoSidebarRepositoryHeader {
                id: repository
                width: parent.width
                name: "ketplus"
                conversationCount: 6
                selected: true
            }
            FaifoSidebarTreeGuide {
                width: parent.width
                visible: repository.expanded
                FaifoSidebarSectionLabel { text: "Conversations"; count: 2 }
                FaifoSidebarRow {
                    text: "Fix the transcript anchors"; number: "2035"; checked: true
                    status: FaifoTheme.ConversationStatus.Working
                    worktree: "fix/transcript-anchors"; Basic.ButtonGroup.group: rows
                }
                FaifoSidebarRow {
                    text: "Release notes for 1.4"; number: "2110"
                    status: FaifoTheme.ConversationStatus.NeedsInput
                    statusDetail: "Allow git push?"; Basic.ButtonGroup.group: rows
                }
                FaifoSidebarTeamBranch {
                    id: team
                    name: "Mobile Refactor"; memberCount: 5; decisionCount: 1
                }
                FaifoSidebarTreeGuide {
                    level: 1
                    visible: team.expanded
                    FaifoSidebarRow {
                        level: 1; text: "Lead Mobile Refactor"; number: "9692"; role: "Leader"
                        status: FaifoTheme.ConversationStatus.AwaitingReply
                        Basic.ButtonGroup.group: rows
                    }
                    FaifoSidebarRow {
                        level: 1; text: "ADR and contract for teams"; number: "3651"
                        status: FaifoTheme.ConversationStatus.Completed; unread: true
                        role: "Developer"; worktree: "team/3/t-3"; Basic.ButtonGroup.group: rows
                    }
                    FaifoSidebarRow {
                        level: 1; text: "Reviewer"; number: "6913"; role: "Reviewer"
                        status: FaifoTheme.ConversationStatus.Error; Basic.ButtonGroup.group: rows
                    }
                    FaifoSidebarRow {
                        level: 1; text: "Large library check"; number: "8213"; role: "Developer"
                        status: FaifoTheme.ConversationStatus.WaitingOnTask
                        statusDetail: "Large library check · running 3m 14s"
                        Basic.ButtonGroup.group: rows
                    }
                    FaifoSidebarRow {
                        level: 1; text: "Offline smoke test"; number: "8215"; role: "Developer"
                        status: FaifoTheme.ConversationStatus.TaskNeedsAttention
                        statusDetail: "Cleanup unverified"; Basic.ButtonGroup.group: rows
                    }
                }
            }
            FaifoSidebarRepositoryHeader {
                width: parent.width
                name: "ket-qt"
                divided: true
                conversationCount: 2
                waitingCount: 1
                checked: false
            }
        }
    }

    Component {
        id: stateSamples
        Column {
            FaifoSidebarRepositoryHeader {
                width: parent.width; name: "Hovered"; conversationCount: 1
                previewState: ({ hovered: true })
            }
            FaifoSidebarRepositoryHeader {
                width: parent.width; name: "Focused"; conversationCount: 1
                previewState: ({ focused: true })
            }
            FaifoSidebarTeamBranch {
                width: parent.width; name: "Team, hovered"; memberCount: 2
                previewState: ({ hovered: true })
            }
            FaifoSidebarTeamBranch {
                width: parent.width; name: "Team, focused"; memberCount: 2
                previewState: ({ focused: true })
            }
            FaifoSidebarTeamBranch {
                width: parent.width; name: "Team, selected"; memberCount: 2; selected: true
            }
            FaifoSidebarRow { width: parent.width; text: "Not started"; number: "1024" }
            FaifoSidebarRow {
                width: parent.width; text: "Hovered"; number: "1024"
                status: FaifoTheme.ConversationStatus.Stopped; previewState: ({ hovered: true })
            }
            FaifoSidebarRow {
                width: parent.width; text: "Focused"; number: "1024"
                status: FaifoTheme.ConversationStatus.Working; previewState: ({ focused: true })
            }
            FaifoSidebarRow {
                width: parent.width; text: "Selected"; number: "1024"; checked: true
                status: FaifoTheme.ConversationStatus.Completed
            }
            FaifoSidebarRow {
                width: parent.width; text: "Finished, unread"; number: "1024"; unread: true
                status: FaifoTheme.ConversationStatus.Completed
            }
            FaifoSidebarRow {
                width: parent.width; text: "Disabled"; number: "1024"; enabled: false
            }
        }
    }
}
