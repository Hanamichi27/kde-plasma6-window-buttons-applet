/*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.core as PlasmaCore

// Tooltip of a button and, on the maximize one, middle and right click. It is
// placed over the button and leaves the left click to it.
PlasmaCore.ToolTipArea {
    id: extras

    property bool extraClicks: false

    signal middleClicked()
    signal rightClicked()

    anchors.fill: parent
    textFormat: Text.PlainText

    MouseArea {
        anchors.fill: parent
        enabled: extras.extraClicks
        acceptedButtons: Qt.MiddleButton | Qt.RightButton
        onClicked: (mouse) => {
            extras.hideImmediately();
            if (mouse.button === Qt.MiddleButton)
                extras.middleClicked();
            else
                extras.rightClicked();
        }
    }
}
