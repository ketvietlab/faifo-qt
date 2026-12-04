// SPDX-License-Identifier: MPL-2.0
import QtQuick
import Faifo

// Animated working indicator (`.working-bars`); it draws faifo::activityRecipe with the
// frames of faifo::activityBarFrame, as faifo::ActivityIndicator does.
Item {
    id: indicator

    property color color: "transparent" // transparent keeps the recipe's success colour
    property bool running: visible
    property real previewTime: -1 // >= 0 freezes the animation, for screenshots
    readonly property var recipe: FaifoTheme.activityRecipe(FaifoTheme.dark, FaifoTheme.zoom, color)
    readonly property real time: previewTime >= 0 ? previewTime : holdsClock ? FaifoTheme.animationClock : 0
    readonly property bool animates: running && previewTime < 0
    property bool holdsClock: false

    implicitWidth: recipe.bars * recipe.barWidth + (recipe.bars - 1) * recipe.spacing
    implicitHeight: recipe.barHeight
    Accessible.role: Accessible.Animation
    Accessible.name: qsTr("Working")

    // The bars follow FaifoTheme's stepped clock while running.
    function syncClock() {
        if (animates !== holdsClock) {
            holdsClock = animates
            FaifoTheme.holdAnimationClock(animates)
        }
    }
    onAnimatesChanged: syncClock()
    Component.onCompleted: syncClock()
    Component.onDestruction: if (holdsClock) FaifoTheme.holdAnimationClock(false)

    Row {
        anchors.centerIn: parent
        spacing: indicator.recipe.spacing

        Repeater {
            model: indicator.recipe.bars

            Rectangle {
                required property int index
                readonly property var frame: FaifoTheme.activityBarFrame(indicator.recipe, index,
                                                                       indicator.time)
                anchors.verticalCenter: parent.verticalCenter
                width: indicator.recipe.barWidth
                height: frame[0]
                radius: indicator.recipe.radius
                color: indicator.recipe.color
                opacity: frame[1]
            }
        }
    }
}
