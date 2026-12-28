// SPDX-FileCopyrightText: 2026 Carlos Ribeiro <187809201+carlosribeiro-linux@users.noreply.github.com>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick

pragma Singleton

/**
 * Lets another surface of the shell, such as the home screen, pull down the quick settings.
 *
 * A quick swipe from the edge of the screen is often first noticed below the top panel, so the
 * panel never gets it. The surface that did get it passes the finger's movement on here, and the
 * top panel moves the drawer with it.
 */
QtObject {
    signal started(point position)
    signal moved(real deltaY)
    signal ended()
}
