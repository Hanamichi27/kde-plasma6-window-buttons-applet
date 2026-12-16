/*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasmoid

// Circle drawn behind a button, to keep its symbol readable on panels whose
// color is close to the one of the decoration.
Rectangle {
    property int leftPadding: 0
    property int rightPadding: 0
    property int topPadding: 0
    property int bottomPadding: 0

    readonly property real contentWidth: parent.width - leftPadding - rightPadding
    readonly property real contentHeight: parent.height - topPadding - bottomPadding

    z: -1
    visible: Plasmoid.configuration.showButtonBackground
    color: Plasmoid.configuration.buttonBackgroundColor
    width: Math.round(Math.min(contentWidth, contentHeight) * Plasmoid.configuration.buttonBackgroundSize / 100)
    height: width
    radius: width / 2
    antialiasing: true
    x: leftPadding + (contentWidth - width) / 2
    y: topPadding + (contentHeight - height) / 2
}
