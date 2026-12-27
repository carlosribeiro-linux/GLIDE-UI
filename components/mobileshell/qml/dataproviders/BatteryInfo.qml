/*
 *  SPDX-FileCopyrightText: 2024 Sebastian Kügler <sebas@kde.org>
 *  SPDX-FileCopyrightText: 2021 Devin Lin <devin@kde.org>
 *  SPDX-FileCopyrightText: 2019 Marco Martin <mart@kde.org>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

pragma Singleton

import QtQuick

import org.kde.plasma.private.battery

Item {

    BatteryControlModel {
        id: batteryControl
    }

    property bool isVisible: batteryControl.hasInternalBatteries
    property int percent: batteryControl.percent
    property bool pluggedIn: batteryControl.pluggedIn
    property alias batteries: batteryControl

    // z3s: the fuel gauge decides between charging and discharging from its average current, which stays
    // negative for a while after plugging in. Count as charging until it had the time to catch up.
    property bool recentlyPluggedIn: false

    // emitted when a charger is connected, but not for one that was already there when this was loaded
    signal chargerConnected()

    onPluggedInChanged: {
        if (!pluggedIn) {
            recentlyPluggedIn = false;
        } else if (!startupTimer.running) {
            recentlyPluggedIn = true;
            catchUpTimer.restart();
            chargerConnected();
        }
    }

    Timer {
        id: startupTimer
        interval: 5000
        running: true
    }

    Timer {
        id: catchUpTimer
        interval: 70000
        onTriggered: recentlyPluggedIn = false
    }
}
