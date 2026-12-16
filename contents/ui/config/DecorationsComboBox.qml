/*
*  SPDX-FileCopyrightText: 2026 https://github.com/Hanamichi27
*
*  This file is part of applet-window-buttons
*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQml.Models
import QtQuick
import QtQuick.Controls as QQC2

QQC2.ComboBox {
    id: combobox

    model: sortedDecorations
    textRole: "display"
    valueRole: "plugin"
    popup: ListPopup { comboBox: combobox }

    onActivated: (index) => {
        var entry = entries.objectAt(index);
        root.useCurrent = false;
        root.selectedPlugin = entry.plugin;
        root.selectedTheme = entry.theme;
    }

    // reads the model roles by name, their numbers depend on the library build
    Instantiator {
        id: entries
        model: sortedDecorations
        delegate: QtObject {
            required property string plugin
            required property string theme
        }
        onObjectAdded: combobox.syncIndex()
    }

    function syncIndex() {
        for (var i = 0; i < entries.count; ++i) {
            var entry = entries.objectAt(i);
            // plugins without themes have an empty theme in the model
            if (entry && entry.plugin === root.currentPlugin && (!entry.theme || entry.theme === root.currentTheme)) {
                combobox.currentIndex = i;
                return;
            }
        }
    }

    Component.onCompleted: syncIndex()

    Connections {
        target: root
        function onCurrentPluginChanged() { combobox.syncIndex(); }
        function onCurrentThemeChanged() { combobox.syncIndex(); }
    }

    delegate: QQC2.ItemDelegate {
        width: ListView.view ? ListView.view.width : combobox.width
        text: model.display
        highlighted: combobox.highlightedIndex === index
    }
}
