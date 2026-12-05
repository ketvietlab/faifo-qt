// SPDX-License-Identifier: MPL-2.0
import QtQuick
import QtQuick.Controls.Basic as Basic
import QtQuick.Layouts
import Faifo

// Feedback and overlays; `mode` is "banners", "previews" or "live" and is set before
// loading. OverlayPages.cpp draws the Widgets twin.
Item {
    id: page

    property string mode: "banners"
    readonly property real gap: FaifoTheme.px(FaifoTheme.t.space4, FaifoTheme.zoom)

    implicitWidth: loader.implicitWidth
    implicitHeight: loader.implicitHeight

    Loader {
        id: loader
        sourceComponent: page.mode === "previews" ? previews
                       : page.mode === "live" ? live : banners
    }

    component SampleMenu: FaifoMenu {
        FaifoMenuItem { text: "Open in Finder"; iconName: "folder-open" }
        FaifoMenuItem { text: "Rename"; iconName: "edit"; shortcut: "F2" }
        FaifoMenuItem {
            text: "Pin to sidebar"
            checkable: true
            checked: true
            description: "Keep it above recent conversations."
        }
        FaifoMenuItem { text: "Archive"; enabled: false }
        FaifoMenuSection { text: "Mode" }
        FaifoMenuItem {
            text: "Full access"
            iconName: "shield"
            warning: true
            description: "Skip permission prompts"
        }
        FaifoMenuSeparator {}
        FaifoMenuItem { text: "Delete"; iconName: "trash"; danger: true }
    }

    component RenameDialog: FaifoDialog {
        title: "Rename conversation"

        FaifoFieldRow {
            Layout.fillWidth: true
            label: "Name"
            help: "Shown in the sidebar and the window title."

            FaifoTextField { text: "Release checklist" }
        }

        actions: [
            FaifoButton { text: "Cancel"; onClicked: self.reject() },
            FaifoButton {
                text: "Rename"
                variant: FaifoTheme.ButtonVariant.Primary
                onClicked: self.accept()
            }
        ]
        id: self
    }

    Component {
        id: banners
        Column {
            width: FaifoTheme.px(520, FaifoTheme.zoom)
            spacing: FaifoTheme.px(FaifoTheme.t.space3, FaifoTheme.zoom)

            FaifoBanner {
                width: parent.width
                tone: FaifoTheme.BannerTone.Info
                title: "Update ready"
                message: "KetPlus 2.4 installs when you restart."
            }
            FaifoBanner {
                width: parent.width
                tone: FaifoTheme.BannerTone.Warning
                title: "Router unavailable"
                message: "Requests use the direct connection until it returns."
            }
            FaifoBanner {
                width: parent.width
                tone: FaifoTheme.BannerTone.Danger
                title: "Sync failed"
                message: "Check your connection and try again."
                actionText: "Retry"
                actionIcon: "refresh"
            }
        }
    }

    // Overlays opened in place; each sits in its own fixed stage.
    Component {
        id: previews
        Column {
            spacing: page.gap

            Row {
                spacing: FaifoTheme.px(FaifoTheme.t.space6, FaifoTheme.zoom)

                Item {
                    id: menuStage
                    implicitWidth: menu.width
                    implicitHeight: menu.height

                    SampleMenu {
                        id: menu
                        parent: menuStage
                        closePolicy: Basic.Popup.NoAutoClose
                        Component.onCompleted: { popup(0, 0); currentIndex = 1 }
                    }
                }

                Item {
                    id: tipStage
                    implicitWidth: tip.width
                    implicitHeight: tip.height

                    FaifoToolTip {
                        id: tip
                        parent: tipStage
                        x: 0
                        y: 0
                        text: "Copy link"
                        delay: 0
                        timeout: -1
                        visible: true
                        closePolicy: Basic.Popup.NoAutoClose
                    }
                }
            }

            Item {
                id: hoverStage
                implicitWidth: FaifoTheme.px(620, FaifoTheme.zoom)
                implicitHeight: FaifoTheme.px(260, FaifoTheme.zoom)

                FaifoHoverCard {
                    id: hoverCard
                    parent: hoverStage
                    code: "function greet(name: string): string"
                    language: "typescript"
                    markdown: "Greets someone by name.\n\n*@param* `name` — who to greet"
                    footer: "Indexed at 1a2b3c4; the file changed since."
                    closePolicy: Basic.Popup.NoAutoClose
                    Component.onCompleted: showFor(hoverStage, Qt.rect(0, 0, 40, 0))
                }
            }

            Item {
                id: dialogStage
                implicitWidth: FaifoTheme.px(620, FaifoTheme.zoom)
                implicitHeight: FaifoTheme.px(400, FaifoTheme.zoom)
                clip: true

                RenameDialog {
                    parent: dialogStage
                    closePolicy: Basic.Popup.NoAutoClose
                    modal: false
                    Component.onCompleted: open()
                }

                Rectangle {
                    anchors.fill: parent
                    z: -1
                    color: FaifoTheme.dialogRecipe(FaifoTheme.dark, FaifoTheme.zoom).backdrop
                }
            }

            Item {
                id: toastStage
                implicitWidth: FaifoTheme.px(420, FaifoTheme.zoom)
                implicitHeight: FaifoTheme.px(96, FaifoTheme.zoom)

                FaifoToast {
                    parent: toastStage
                    text: "Settings saved"
                    Component.onCompleted: open()
                }
            }
        }
    }

    Component {
        id: live
        Item {
            implicitWidth: FaifoTheme.px(640, FaifoTheme.zoom)
            implicitHeight: FaifoTheme.px(420, FaifoTheme.zoom)

            Row {
                spacing: FaifoTheme.px(FaifoTheme.t.space2, FaifoTheme.zoom)

                FaifoButton { text: "Show toast"; onClicked: toast.show("Settings saved") }
                FaifoButton { text: "Open dialog"; onClicked: liveDialog.open() }
                FaifoButton {
                    id: menuButton
                    text: "Context menu"
                    onClicked: liveMenu.popup(menuButton, 0, menuButton.height + 4)
                }
                FaifoButton {
                    id: tipButton
                    text: "Hover for tooltip"
                    variant: FaifoTheme.ButtonVariant.Ghost

                    FaifoToolTip {
                        visible: tipButton.hovered
                        text: "Tooltips use the accent background."
                    }
                }
            }

            FaifoToast { id: toast }
            RenameDialog { id: liveDialog }
            SampleMenu { id: liveMenu }
        }
    }
}
