/*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls as QQC2

// Scrollable popup for a ComboBox with a custom delegate. Since Plasma 6.8 the
// popup of the KDE desktop style is a Menu that does not scroll such delegates
// and draws the ones that do not fit on top of each other.
QQC2.Popup {
    id: listPopup

    required property QQC2.ComboBox comboBox

    y: comboBox.height
    width: comboBox.width
    // keep the popup inside the window, it gets moved up and shrunk as needed
    margins: 0
    height: Math.min(implicitHeight, comboBox.Window.height - topMargin - bottomMargin)
    padding: 1

    contentItem: ListView {
        clip: true
        implicitHeight: contentHeight
        model: listPopup.visible ? listPopup.comboBox.delegateModel : null
        currentIndex: listPopup.comboBox.highlightedIndex
        highlightMoveDuration: 0
        boundsBehavior: Flickable.StopAtBounds

        QQC2.ScrollBar.vertical: QQC2.ScrollBar {}
    }

    onOpened: contentItem.positionViewAtIndex(comboBox.currentIndex, ListView.Center)
}
