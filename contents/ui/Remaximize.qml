/*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQml.Models
import QtQuick
import org.kde.taskmanager as TaskManager

// KWin removes the titlebar only when a window gets maximized, so the ones that
// already are maximized are restored and maximized again.
Item {
    id: remaximize

    function run() {
        for (var i = 0; i < windows.count; ++i) {
            var window = windows.objectAt(i);

            if (window && window.maximized && !window.minimized) {
                window.restoring = true;
                window.toggle();
            }
        }
    }

    // every window, on any screen, desktop and activity
    TaskManager.TasksModel {
        id: tasksModel

        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByScreen: false
        filterByVirtualDesktop: false
        filterByActivity: false
    }

    Instantiator {
        id: windows
        model: tasksModel

        delegate: QtObject {
            required property int index
            required property var model

            readonly property bool maximized: model.IsMaximized === true
            readonly property bool minimized: model.IsMinimized === true
            property bool restoring: false

            function toggle() {
                tasksModel.requestToggleMaximized(tasksModel.makeModelIndex(index));
            }

            onMaximizedChanged: {
                if (restoring && !maximized) {
                    restoring = false;
                    toggle();
                }
            }
        }
    }
}
