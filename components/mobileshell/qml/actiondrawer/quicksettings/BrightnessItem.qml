/*
 *   SPDX-FileCopyrightText: 2012-2013 Daniel Nicoletti <dantti12@gmail.com>
 *   SPDX-FileCopyrightText: 2013, 2015 Kai Uwe Broulik <kde@privat.broulik.de>
 *   SPDX-FileCopyrightText: 2021 Devin Lin <devin@kde.org>
 *
 *   SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick 2.15
import QtQuick.Layouts 1.1
import org.kde.kirigami 2.20 as Kirigami

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components 3.0 as PC3
import org.kde.plasma.private.mobileshell.screenbrightnessplugin as ScreenBrightness

Item {
    id: root
    implicitHeight: Kirigami.Units.gridUnit * 2.5
    visible: screenBrightness.brightnessAvailable

    property double brightnessPressedValue: 1
    Behavior on brightnessPressedValue {
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.OutQuad
        }
    }

    ScreenBrightness.ScreenBrightnessUtil {
        id: screenBrightness
    }

    PC3.Slider {
        id: brightnessSlider
        anchors.fill: parent
        padding: 0

        // one thick bar, with the symbol inside its filled part
        background: Rectangle {
            radius: height / 2
            color: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.09)

            Rectangle {
                width: parent.height + brightnessSlider.visualPosition * (parent.width - parent.height)
                height: parent.height
                radius: height / 2
                color: Kirigami.Theme.highlightColor

                Kirigami.Icon {
                    anchors.right: parent.right
                    anchors.rightMargin: (parent.height - width) / 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: Kirigami.Units.iconSizes.smallMedium
                    height: width
                    source: "high-brightness"
                    isMask: true
                    color: Kirigami.Theme.highlightedTextColor
                }
            }
        }
        handle: Item {
            x: brightnessSlider.visualPosition * (brightnessSlider.width - width)
            width: brightnessSlider.height
            height: width
        }

        from: 1
        to: screenBrightness.maxBrightness
        value: screenBrightness.brightness
        onMoved: screenBrightness.brightness = value;

        onPressedChanged: {
            if (pressed) {
                brightnessPressedTimer.restart();
            } else{
                brightnessPressedTimer.stop();
                brightnessPressedValue = 1;
            }
        }

        Timer {
            id: brightnessPressedTimer
            interval: 200
            repeat: false
            onTriggered: {
                if (brightnessSlider.pressed) {
                    brightnessPressedValue = 0;
                }
            }
        }

        // HACK: for some reason, the slider initial value doesn't set without being done after the component completes loading
        Timer {
            interval: 0
            running: true
            repeat: false
            onTriggered: brightnessSlider.value = Qt.binding(() => screenBrightness.brightness)
        }
    }
}
