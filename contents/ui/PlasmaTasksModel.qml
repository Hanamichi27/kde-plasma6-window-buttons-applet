/*
*  SPDX-FileCopyrightText: 2026 https://github.com/Hanamichi27
*
*  This file is part of applet-window-buttons
*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQml.Models
import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

Item {
    id: plasmaTasksItem

    property bool filterByScreen: true
    readonly property bool existsWindowActive: Boolean(activeTaskItem && tasksRepeater.count > 0 && (root.perScreenActive ? !activeTaskItem.isMinimized : activeTaskItem.isActive))
    readonly property bool existsWindowShown: Boolean(shownTaskItem && tasksRepeater.count > 0)
    readonly property bool hasTrackedWindow: tasksRepeater.count > 0
    property bool existsMaximizedWindow: false
    readonly property bool targetWindowIsActive: Boolean(targetTaskItem && existsWindowShown && targetTaskItem.isActive)
    readonly property bool hasActiveTask: Boolean(activeTaskItem && activeTaskItem.isActive)
    readonly property bool focusOutsideTaskModel: Boolean(hasTrackedWindow && !hasActiveTask)
    readonly property bool targetObscuredByTrackedWindow: Boolean(targetTaskItem && existsWindowShown && !targetWindowIsActive && hasActiveTask && activeTaskItem !== targetTaskItem)
    readonly property bool activeFloatingWithoutMaximizedTarget: Boolean(targetTaskItem && existsWindowShown && !existsMaximizedWindow && targetWindowIsActive)
    readonly property Item lastActiveTaskItem: targetTaskItem
    property Item activeTaskItem: null
    property Item lastMaximizedTaskItem: null
    property Item shownTaskItem: null
    property Item targetTaskItem: null

    function bestShownTaskItem() {
        var bestTask = null;

        for (var i = 0; i < tasksRepeater.count; ++i) {
            var task = tasksRepeater.itemAt(i);

            if (!task || task.isMinimized)
                continue;

            if (!bestTask || task.lastActivated > bestTask.lastActivated || (task.lastActivated === bestTask.lastActivated && task.stackingOrder > bestTask.stackingOrder))
                bestTask = task;
        }

        return bestTask;
    }

    function maximizedTaskItem() {
        var bestTask = null;

        for (var i = 0; i < tasksRepeater.count; ++i) {
            var task = tasksRepeater.itemAt(i);

            if (!task || !task.isMaximized || task.isMinimized)
                continue;

            if (!bestTask || task.lastActivated > bestTask.lastActivated || (task.lastActivated === bestTask.lastActivated && task.stackingOrder > bestTask.stackingOrder))
                bestTask = task;
        }

        return bestTask;
    }

    function updateWindowState() {
        shownTaskItem = bestShownTaskItem();
        lastMaximizedTaskItem = maximizedTaskItem();
        existsMaximizedWindow = lastMaximizedTaskItem !== null;

        if (activeTaskItem && activeTaskItem.isMaximized && !activeTaskItem.isMinimized) {
            targetTaskItem = activeTaskItem;
            return;
        }

        targetTaskItem = lastMaximizedTaskItem || activeTaskItem || shownTaskItem;
    }

    function activeTask() {
        for (var i = 0; i < tasksRepeater.count; ++i) {
            var task = tasksRepeater.itemAt(i);

            if (task && task.isActive)
                return task;
        }

        return null;
    }

    function actionTargetTaskItem() {
        updateWindowState();
        return targetTaskItem;
    }

    function toggleMaximized() {
        var task = actionTargetTaskItem();
        if (task)
            task.toggleMaximized();
    }

    // activates the target and calls back only once it really is the active window
    function withActiveTarget(callback) {
        var task = actionTargetTaskItem();
        if (!task || !task.isMaximizable)
            return;

        pendingTask = task;
        pendingCallback = callback;
        task.activate();
        activationTimer.attempts = 0;
        activationTimer.restart();
    }

    property Item pendingTask: null
    property var pendingCallback: null

    Timer {
        id: activationTimer
        property int attempts: 0
        interval: 50
        repeat: true
        onTriggered: {
            var task = plasmaTasksItem.pendingTask;
            if (task && task.isActive)
                plasmaTasksItem.pendingCallback();
            else if (task && ++attempts < 10)
                return;

            stop();
            plasmaTasksItem.pendingTask = null;
        }
    }

    function toggleMinimized() {
        var task = actionTargetTaskItem();
        if (task)
            task.toggleMinimized();
    }

    function toggleClose() {
        var task = actionTargetTaskItem();
        if (task)
            task.toggleClose();
    }

    function togglePinToAllDesktops() {
        var task = actionTargetTaskItem();
        if (task)
            task.togglePinToAllDesktops();
    }

    function toggleKeepAbove() {
        var task = actionTargetTaskItem();
        if (task)
            task.toggleKeepAbove();
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.TasksModel {
        id: tasksModel

        sortMode: TaskManager.TasksModel.SortVirtualDesktop
        groupMode: TaskManager.TasksModel.GroupDisabled
        screenGeometry: Plasmoid.containment ? Plasmoid.containment.screenGeometry : Qt.rect(0, 0, 0, 0)
        activity: activityInfo.currentActivity
        virtualDesktop: virtualDesktopInfo.currentDesktop
        filterByScreen: plasmaTasksItem.filterByScreen
        filterByVirtualDesktop: true
        filterByActivity: true
    }
    Repeater {
        id: tasksRepeater

        model: DelegateModel {
            model: tasksModel

            delegate: Item {
                id: task

                readonly property string title: model.display || ""
                readonly property bool isMinimized: model.IsMinimized === true
                readonly property bool isMaximized: model.IsMaximized === true
                readonly property bool isActive: model.IsActive === true
                readonly property bool isOnAllDesktops: model.IsOnAllVirtualDesktops === true
                readonly property bool isKeepAbove: model.IsKeepAbove === true
                readonly property bool isClosable: model.IsClosable === true
                readonly property bool isMinimizable: model.IsMinimizable === true
                readonly property bool isMaximizable: model.IsMaximizable === true
                readonly property bool isVirtualDesktopsChangeable: model.IsVirtualDesktopsChangeable === true
                readonly property double lastActivated: model.LastActivated ? model.LastActivated : 0
                readonly property int stackingOrder: model.StackingOrder ? model.StackingOrder : 0

                function modelIndex() {
                    return tasksModel.makeModelIndex(index);
                }

                function activate() {
                    tasksModel.requestActivate(modelIndex());
                }

                function toggleMaximized() {
                    tasksModel.requestToggleMaximized(modelIndex());
                }

                function toggleMinimized() {
                    tasksModel.requestToggleMinimized(modelIndex());
                }

                function toggleClose() {
                    tasksModel.requestClose(modelIndex());
                }

                function togglePinToAllDesktops() {
                    tasksModel.requestVirtualDesktops(modelIndex(), isOnAllDesktops ? [virtualDesktopInfo.currentDesktop] : []);
                }

                function toggleKeepAbove() {
                    tasksModel.requestToggleKeepAbove(modelIndex());
                }

                onIsActiveChanged: {
                    // with a per screen active window, the last one is remembered when focus leaves this screen
                    var current = isActive ? task : plasmaTasksItem.activeTask();
                    if (current || !root.perScreenActive)
                        plasmaTasksItem.activeTaskItem = current;

                    plasmaTasksItem.updateWindowState();
                }
                onIsMinimizedChanged: plasmaTasksItem.updateWindowState()
                onIsMaximizedChanged: plasmaTasksItem.updateWindowState()
                onLastActivatedChanged: plasmaTasksItem.updateWindowState()
                onStackingOrderChanged: plasmaTasksItem.updateWindowState()

                Component.onCompleted: {
                    if (isActive)
                        plasmaTasksItem.activeTaskItem = task;

                    plasmaTasksItem.updateWindowState();
                }

                Component.onDestruction: {
                    if (plasmaTasksItem.activeTaskItem === task)
                        plasmaTasksItem.activeTaskItem = null;

                    if (plasmaTasksItem.lastMaximizedTaskItem === task)
                        plasmaTasksItem.lastMaximizedTaskItem = null;

                    if (plasmaTasksItem.shownTaskItem === task)
                        plasmaTasksItem.shownTaskItem = null;

                    if (plasmaTasksItem.targetTaskItem === task)
                        plasmaTasksItem.targetTaskItem = null;

                    Qt.callLater(function() {
                        if (plasmaTasksItem)
                            plasmaTasksItem.updateWindowState();
                    });
                }
            }
        }
    }
}
