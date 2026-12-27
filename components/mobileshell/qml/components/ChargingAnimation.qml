// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.components 3.0 as PC3
import org.kde.plasma.private.mobileshell as MobileShell

/**
 * Battery that fills up to the current charge, shown for a moment when a charger is connected.
 * It only draws while it is shown, and doesn't take any touch input.
 */
Rectangle {
    id: root

    signal finished()

    function start() {
        animation.restart();
    }

    readonly property int percent: MobileShell.BatteryInfo.percent
    property real shownFill: 0

    implicitWidth: Kirigami.Units.gridUnit * 10
    implicitHeight: Kirigami.Units.gridUnit * 13
    radius: Kirigami.Units.gridUnit * 1.5
    color: Qt.rgba(0.08, 0.09, 0.1, 0.92)
    opacity: 0
    visible: opacity > 0

    SequentialAnimation {
        id: animation

        PropertyAction { target: root; property: "shownFill"; value: 0 }
        ParallelAnimation {
            NumberAnimation { target: root; property: "opacity"; to: 1; duration: 200; easing.type: Easing.OutCubic }
            NumberAnimation { target: root; property: "scale"; from: 0.9; to: 1; duration: 300; easing.type: Easing.OutCubic }
            NumberAnimation { target: root; property: "shownFill"; to: 1; duration: 1100; easing.type: Easing.OutCubic }
        }
        PauseAnimation { duration: 1300 }
        NumberAnimation { target: root; property: "opacity"; to: 0; duration: 250; easing.type: Easing.InCubic }
        ScriptAction { script: root.finished() }
    }

    Column {
        anchors.centerIn: parent
        spacing: Kirigami.Units.gridUnit * 0.75

        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Kirigami.Units.gridUnit * 4
            height: Kirigami.Units.gridUnit * 7

            // battery cap
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width * 0.4
                height: Kirigami.Units.gridUnit * 0.4
                radius: height / 3
                color: "white"
            }

            Rectangle {
                id: body
                anchors.fill: parent
                anchors.topMargin: Kirigami.Units.gridUnit * 0.5
                radius: Kirigami.Units.gridUnit * 0.75
                color: "transparent"
                border.color: "white"
                border.width: 3

                Rectangle {
                    readonly property real space: parent.height - 12

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 6
                    height: Math.max(radius * 2, space * root.percent / 100 * root.shownFill)
                    radius: Kirigami.Units.gridUnit * 0.4
                    color: "#3ddc84"
                }

                // drawn here, since not every font has a lightning symbol
                Canvas {
                    anchors.centerIn: parent
                    width: Kirigami.Units.gridUnit * 1.5
                    height: Kirigami.Units.gridUnit * 2.5
                    onPaint: {
                        const context = getContext("2d");
                        context.reset();
                        context.fillStyle = "white";
                        context.beginPath();
                        const points = [[0.62, 0], [0.05, 0.58], [0.45, 0.58], [0.36, 1], [0.95, 0.4], [0.54, 0.4]];
                        points.forEach(p => context.lineTo(p[0] * width, p[1] * height));
                        context.closePath();
                        context.fill();
                    }
                }
            }
        }

        PC3.Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: i18n("%1%", root.percent)
            color: "white"
            font.pixelSize: Kirigami.Units.gridUnit * 1.6
            font.weight: Font.Light
        }
    }
}
