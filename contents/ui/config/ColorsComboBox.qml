/*
*  SPDX-FileCopyrightText: 2026 https://github.com/Hanamichi27
*
*  This file is part of applet-window-buttons
*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

QQC2.ComboBox {
    id: combobox

    textRole: "display"
    popup: ListPopup { comboBox: combobox }

    valueRole: "file"
    onActivated: root.selectedScheme = currentValue

    delegate: QQC2.ItemDelegate {
        width: ListView.view ? ListView.view.width : combobox.width
        highlighted: combobox.highlightedIndex === index

        contentItem: RowLayout {
            spacing: 8

            Item {
                width: 1.25 * label.height
                height: label.height
                visible: (model.file !== "kdeglobals") && (model.file !== "_plasmatheme_")

                Rectangle {
                    width: height
                    height: 0.75 * label.height
                    color: model.backgroundColor
                    border.width: 1
                    border.color: palette.text

                    Rectangle {
                        anchors.horizontalCenter: parent.right
                        anchors.verticalCenter: parent.bottom
                        width: parent.width
                        height: parent.height
                        color: model.textColor
                        border.width: parent.border.width
                        border.color: parent.border.color
                    }
                }
            }

            QQC2.Label {
                id: label
                Layout.fillWidth: true
                text: model.display
                elide: Text.ElideRight
            }
        }
    }
}
