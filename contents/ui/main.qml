/*
*  SPDX-FileCopyrightText: 2026 https://github.com/Hanamichi27
*
*  This file is part of applet-window-buttons
*
*  SPDX-License-Identifier: GPL-2.0-or-later
*/

import "../code/tools.js" as ModelTools
import QtQuick
import QtQuick.Layouts
import org.kde.appletdecoration as AppletDecoration
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property int animatedMinimumWidth: minimumWidth
    property int animatedMinimumHeight: minimumHeight
    property int screen: Plasmoid.containment ? Plasmoid.containment.screen : -1
    readonly property bool maximizedWindowVisibility: visibility === AppletDecoration.Types.ActiveMaximizedWindow || visibility === 4
    readonly property bool inEditMode: Plasmoid.userConfiguring || (Plasmoid.containment && Plasmoid.containment.corona ? Plasmoid.containment.corona.editMode : false)
    readonly property bool mustHide: {
        if (visibility === AppletDecoration.Types.AlwaysVisible || inEditMode)
            return false;

        if (visibility === AppletDecoration.Types.ActiveWindow && !existsWindowActive)
            return true;

        if (maximizedWindowVisibility && !existsMaximizedWindow)
            return true;

        if (visibility === AppletDecoration.Types.ShownWindowExists && !existsWindowShown)
            return true;

        return false;
    }
    readonly property bool selectedDecorationExists: decorations.decorationExists(Plasmoid.configuration.selectedPlugin, Plasmoid.configuration.selectedTheme)
    readonly property bool slideAnimationEnabled: ((visibility !== AppletDecoration.Types.AlwaysVisible) && (Plasmoid.configuration.hiddenState === AppletDecoration.Types.SlideOut))
    readonly property int slideAnimationDuration: Plasmoid.configuration.customSlideAnimation ? Plasmoid.configuration.slideAnimationDuration : 250
    readonly property int slideAnimationAcceleration: Plasmoid.configuration.customSlideAnimation ? Plasmoid.configuration.slideAnimationAcceleration : 2
    readonly property bool isEmptySpaceEnabled: Plasmoid.configuration.hiddenState === AppletDecoration.Types.EmptySpace
    readonly property int visibility: Plasmoid.configuration.visibility
    readonly property bool perScreenActive: Plasmoid.configuration.perScreenActive
    readonly property int minimumWidth: {
        if (Plasmoid.formFactor === PlasmaCore.Types.Horizontal) {
            if (mustHide && !isEmptySpaceEnabled && slideAnimationEnabled && !Plasmoid.userConfiguring)
                return 0;
        }
        return Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? buttonsArea.width + titleSpace : -1;
    }
    readonly property int minimumHeight: {
        if (Plasmoid.formFactor === PlasmaCore.Types.Vertical) {
            if (mustHide && !isEmptySpaceEnabled && slideAnimationEnabled && !Plasmoid.userConfiguring)
                return 0;
        }
        return Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? -1 : buttonsArea.height;
    }
    readonly property string buttonsStr: Plasmoid.configuration.buttons
    // title of the window the buttons act on
    readonly property string windowTitle: Plasmoid.configuration.showWindowTitle && Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        && lastActiveTaskItem && existsWindowShown && !lastActiveTaskItem.isMinimized ? lastActiveTaskItem.title : ""
    readonly property int titleMargin: 6
    readonly property int titleSpace: windowTitle ? Math.ceil(titleLabel.width) + 2 * titleMargin : 0

    // START visual properties
    property bool inactiveStateEnabled: inEditMode ? false : Plasmoid.configuration.inactiveStateEnabled
    property int thickPadding: {
        if (auroraeThemeEngine.isEnabled && Plasmoid.configuration.useDecorationMetrics)
            return Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? ((root.height - auroraeThemeEngine.buttonHeight) / 2) - 1 : ((root.width - auroraeThemeEngine.buttonHeight) / 2) - 1;

        if (Plasmoid.formFactor === PlasmaCore.Types.Horizontal)
            return (root.height - (root.height * (Plasmoid.configuration.buttonSizePercentage / 100))) / 2;
        else
            return (root.width - (root.width * (Plasmoid.configuration.buttonSizePercentage / 100))) / 2;
    }
    property int lengthFirstMargin: Plasmoid.configuration.lengthFirstMargin
    property int lengthLastMargin: Plasmoid.configuration.lengthLastMargin
    property int lengthFirstPadding: Math.min(lengthFirstMargin, lengthMidPadding)
    property int lengthMidPadding: spacing / 2
    property int lengthLastPadding: Math.min(lengthLastMargin, lengthMidPadding)
    property int spacing: {
        if (auroraeThemeEngine.isEnabled && Plasmoid.configuration.useDecorationMetrics)
            return auroraeThemeEngine.buttonSpacing;

        return Plasmoid.configuration.spacing;
    }

    readonly property bool existsWindowActive: Boolean(windowInfoLoader.item && windowInfoLoader.item.existsWindowActive)
    readonly property bool existsWindowShown: Boolean(windowInfoLoader.item && windowInfoLoader.item.existsWindowShown)
    readonly property bool existsMaximizedWindow: Boolean(windowInfoLoader.item && windowInfoLoader.item.existsMaximizedWindow)
    readonly property bool blocksInactiveWindowActions: Boolean(inactiveStateEnabled && windowInfoLoader.item && windowInfoLoader.item.focusOutsideTaskModel)
    readonly property bool dimsInactiveWindowActions: Boolean(inactiveStateEnabled && windowInfoLoader.item && (windowInfoLoader.item.targetObscuredByTrackedWindow || windowInfoLoader.item.activeFloatingWithoutMaximizedTarget))
    readonly property real inactiveDimOpacity: 0.62
    readonly property bool isLastActiveWindowPinned: Boolean(lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.isOnAllDesktops)
    readonly property bool isLastActiveWindowMaximized: Boolean(lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.isMaximized)
    readonly property bool isLastActiveWindowActive: Boolean(windowInfoLoader.item && windowInfoLoader.item.targetWindowIsActive)
    readonly property bool isLastActiveWindowKeepAbove: Boolean(lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.isKeepAbove)
    readonly property bool isLastActiveWindowClosable: Boolean(lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.isClosable)
    readonly property bool isLastActiveWindowMaximizable: Boolean(lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.isMaximizable)
    readonly property bool isLastActiveWindowMinimizable: Boolean(lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.isMinimizable)
    readonly property bool isLastActiveWindowVirtualDesktopsChangeable: Boolean(lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.isVirtualDesktopsChangeable)
    property bool hasDesktopsButton: false
    property bool hasMaximizedButton: false
    property bool hasKeepAboveButton: false
    readonly property Item lastActiveTaskItem: windowInfoLoader.item ? windowInfoLoader.item.lastActiveTaskItem : null

    // START decoration properties
    property string currentPlugin: Plasmoid.configuration.useCurrentDecoration || !selectedDecorationExists ? decorations.currentPlugin : Plasmoid.configuration.selectedPlugin
    property string currentTheme: Plasmoid.configuration.useCurrentDecoration || !selectedDecorationExists ? decorations.currentTheme : Plasmoid.configuration.selectedTheme
    property string currentScheme: {
        if (plasmaThemeExtended.isActive)
            return plasmaThemeExtended.colors.schemeFile;

        return Plasmoid.configuration.selectedScheme === "kdeglobals" ? colorsModel.defaultSchemeFile() : Plasmoid.configuration.selectedScheme;
    }
    property var tasksPreparedArray: []

    function initButtons() {
        if (!buttonsRecreator.running)
            buttonsRecreator.start();
    }

    function initializeControlButtonsModel() {
        sharedDecorationItem.createDecoration();
        var buttonsList = buttonsStr.split('|');
        ModelTools.initializeControlButtonsModel(buttonsList, tasksPreparedArray, controlButtonsModel, true);
    }

    function discoverButtons() {
        var hasMax = false;
        var hasPin = false;
        var hasKeepAbove = false;
        for (var i = 0; i < tasksPreparedArray.length; ++i) {
            if (tasksPreparedArray[i].buttonType === AppletDecoration.Types.Maximize)
                hasMax = true;
            else if (tasksPreparedArray[i].buttonType === AppletDecoration.Types.OnAllDesktops)
                hasPin = true;
            else if (tasksPreparedArray[i].buttonType === AppletDecoration.Types.KeepAbove)
                hasKeepAbove = true;
        }
        hasMaximizedButton = hasMax;
        hasDesktopsButton = hasPin;
        hasKeepAboveButton = hasKeepAbove;
    }

    function performActiveWindowAction(windowOperation) {
        if (blocksInactiveWindowActions || !windowInfoLoader.item)
            return;

        if (windowOperation === AppletDecoration.Types.ActionClose)
            windowInfoLoader.item.toggleClose();
        else if (windowOperation === AppletDecoration.Types.ToggleMaximize)
            windowInfoLoader.item.toggleMaximized();
        else if (windowOperation === AppletDecoration.Types.ToggleMinimize)
            windowInfoLoader.item.toggleMinimized();
        else if (windowOperation === AppletDecoration.Types.TogglePinToAllDesktops)
            windowInfoLoader.item.togglePinToAllDesktops();
        else if (windowOperation === AppletDecoration.Types.ToggleKeepAbove)
            windowInfoLoader.item.toggleKeepAbove();
    }

    function maximizeOneWay(vertical) {
        if (blocksInactiveWindowActions || !windowInfoLoader.item || !maximizeLoader.item)
            return;

        windowInfoLoader.item.withActiveTarget(function() {
            maximizeLoader.item.invoke(vertical);
        });
    }

    function toolTipText(type) {
        if (type === AppletDecoration.Types.Close)
            return i18n("Close");
        if (type === AppletDecoration.Types.Minimize)
            return i18n("Minimize");
        if (type === AppletDecoration.Types.Maximize)
            return isLastActiveWindowMaximized ? i18n("Restore") : i18n("Maximize");
        if (type === AppletDecoration.Types.OnAllDesktops)
            return isLastActiveWindowPinned ? i18n("Only on this desktop") : i18n("On all desktops");
        if (type === AppletDecoration.Types.KeepAbove)
            return isLastActiveWindowKeepAbove ? i18n("Do not keep above others") : i18n("Keep above others");
        return "";
    }

    function toolTipDetails(type) {
        var lines = [];
        if (lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.title)
            lines.push(lastActiveTaskItem.title);
        if (type === AppletDecoration.Types.Maximize && Plasmoid.configuration.maximizeExtraClicks)
            lines.push(i18n("Middle click: vertically. Right click: horizontally."));
        return lines.join("\n");
    }

    function slideAnimationEasingType() {
        if (slideAnimationAcceleration <= 0)
            return Easing.Linear;
        if (slideAnimationAcceleration === 1)
            return Easing.OutQuad;
        if (slideAnimationAcceleration === 2)
            return Easing.OutCubic;
        if (slideAnimationAcceleration === 3)
            return Easing.OutQuart;

        return Easing.OutExpo;
    }
    clip: true
    Layout.fillHeight: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
    Layout.fillWidth: Plasmoid.formFactor !== PlasmaCore.Types.Horizontal
    Layout.minimumWidth: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? animatedMinimumWidth : -1
    Layout.minimumHeight: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? -1 : animatedMinimumHeight
    Layout.preferredHeight: Layout.minimumHeight
    Layout.preferredWidth: Layout.minimumWidth
    Layout.maximumHeight: Layout.minimumHeight
    Layout.maximumWidth: Layout.minimumWidth
    preferredRepresentation: fullRepresentation

    Plasmoid.onFormFactorChanged: Plasmoid.configuration.formFactor = Plasmoid.formFactor
    Plasmoid.status: {
        if (mustHide && !isEmptySpaceEnabled) {
            if ((Plasmoid.formFactor === PlasmaCore.Types.Horizontal && animatedMinimumWidth === 0) || (Plasmoid.formFactor === PlasmaCore.Types.Vertical && animatedMinimumHeight === 0))
                return PlasmaCore.Types.HiddenStatus;
        }
        return PlasmaCore.Types.ActiveStatus;
    }

    onButtonsStrChanged: initButtons()
    onLastActiveTaskItemChanged: initButtons()

    Component.onCompleted: {
        if (Plasmoid.configuration.buttons.indexOf("9") === -1)
            Plasmoid.configuration.buttons = Plasmoid.configuration.buttons.concat("|9");

        initButtons();
    }

    Connections {
        target: bridgeItem
        function onPluginChanged() {
            initButtons();
        }
        function onThemeChanged() {
            initButtons();
        }
    }

    Connections {
        target: buttonsRepeater
        function onCountChanged() {
            discoverButtons();
        }
    }

    ListModel {
        id: controlButtonsModel
    }

    Loader {
        id: windowInfoLoader
        sourceComponent: plasmaTasksModel

        Component {
            id: plasmaTasksModel
            PlasmaTasksModel {
                filterByScreen: Plasmoid.configuration.filterByScreen
            }
        }
    }

    Loader {
        id: kwinLoader
        source: "KWinBorderless.qml"
    }

    Connections {
        target: kwinLoader.item
        function onTurnedOn() {
            remaximizeLoader.source = "Remaximize.qml";
            remaximizeTimer.restart();
        }
    }

    Loader {
        id: remaximizeLoader
    }

    // leaves KWin the time to reload its configuration
    Timer {
        id: remaximizeTimer
        interval: 600
        onTriggered: {
            if (remaximizeLoader.item)
                remaximizeLoader.item.run();
        }
    }

    // written from here and not from the settings page, which may close right away
    Connections {
        target: Plasmoid.configuration
        function onBorderlessMaximizedWindowsChanged() {
            if (kwinLoader.item)
                kwinLoader.item.write(Plasmoid.configuration.borderlessMaximizedWindows);
        }
    }

    Loader {
        id: maximizeLoader
        source: "KWinMaximize.qml"
    }

    AppletDecoration.Bridge {
        id: bridgeItem
        plugin: currentPlugin
        theme: currentTheme
    }

    AppletDecoration.Settings {
        id: settingsItem
        bridge: bridgeItem.bridge
        borderSizesIndex: 0
    }

    AppletDecoration.SharedDecoration {
        id: sharedDecorationItem
        bridge: bridgeItem.bridge
        settings: settingsItem
    }

    AppletDecoration.DecorationsModel {
        id: decorations
    }

    AppletDecoration.ColorsModel {
        id: colorsModel
    }

    AppletDecoration.PlasmaThemeExtended {
        id: plasmaThemeExtended
        readonly property bool isActive: Plasmoid.configuration.selectedScheme === "_plasmatheme_"
    }

    AppletDecoration.AuroraeTheme {
        id: auroraeThemeEngine
        readonly property bool isEnabled: decorations.isAurorae(currentPlugin, currentTheme)
        theme: isEnabled ? currentTheme : ""
    }

    Grid {
        id: buttonsArea
        anchors.left: parent.left
        readonly property int buttonThickness: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? root.height - 2 * thickPadding : root.width - 2 * thickPadding

        rowSpacing: 0
        columnSpacing: 0
        rows: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? 1 : 0
        columns: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? 0 : 1
        opacity: mustHide && !inEditMode && (!root.slideAnimationEnabled || (root.slideAnimationEnabled && Plasmoid.status === PlasmaCore.Types.HiddenStatus)) ? 0 : 1
        visible: opacity > 0

        Repeater {
            id: buttonsRepeater
            model: controlButtonsModel
            delegate: auroraeThemeEngine.isEnabled ? auroraeButton : pluginButton
        }
    }

    PlasmaComponents.Label {
        id: titleLabel
        // anchors follow right to left languages
        anchors.left: buttonsArea.right
        anchors.leftMargin: root.titleMargin
        height: root.height
        width: Math.min(implicitWidth, Plasmoid.configuration.titleMaximumWidth)
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        maximumLineCount: 1
        // titles come from other applications, never read them as markup
        textFormat: Text.PlainText
        text: root.windowTitle
        visible: root.windowTitle !== "" && buttonsArea.visible
        opacity: root.dimsInactiveWindowActions || root.blocksInactiveWindowActions ? root.inactiveDimOpacity : 1
    }

    Component {
        id: pluginButton

        AppletDecoration.Button {
            id: cButton

            readonly property bool isVisible: {
                if (visibility === AppletDecoration.Types.AlwaysVisible || inEditMode)
                    return true;

                if (type === AppletDecoration.Types.Close)
                    return root.isLastActiveWindowClosable;
                else if (type === AppletDecoration.Types.Maximize)
                    return root.isLastActiveWindowMaximizable;
                else if (type === AppletDecoration.Types.Minimize)
                    return root.isLastActiveWindowMinimizable;
                else if (type === AppletDecoration.Types.OnAllDesktops)
                    return root.isLastActiveWindowVirtualDesktopsChangeable;
                return true;
            }
            readonly property int firstPadding: index === 0 ? lengthFirstMargin : lengthMidPadding
            readonly property int lastPadding: (index >= 0 && index === buttonsRepeater.count - 1) ? lengthLastMargin : lengthMidPadding

            width: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? buttonsArea.buttonThickness + padding.left + padding.right : buttonsArea.buttonThickness + 2 * thickPadding
            height: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? buttonsArea.buttonThickness + 2 * thickPadding : buttonsArea.buttonThickness + padding.top + padding.bottom
            bridge: bridgeItem.bridge
            sharedDecoration: sharedDecorationItem
            scheme: root.currentScheme
            type: model.buttonType
            isActive: {
                if (root.blocksInactiveWindowActions || (root.inactiveStateEnabled && root.existsWindowShown && !root.isLastActiveWindowActive && !root.dimsInactiveWindowActions))
                    return false;

                return true;
            }
            isOnAllDesktops: root.isLastActiveWindowPinned
            isMaximized: root.isLastActiveWindowMaximized
            isKeepAbove: root.isLastActiveWindowKeepAbove
            localX: x
            localY: y
            enabled: !root.blocksInactiveWindowActions
            opacity: isVisible ? (root.dimsInactiveWindowActions ? root.inactiveDimOpacity : 1) : 0
            visible: (isVisible && !root.isEmptySpaceEnabled) || root.isEmptySpaceEnabled
            onClicked: {
                root.performActiveWindowAction(model.windowOperation);
            }

            padding {
                left: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? firstPadding : thickPadding
                right: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? lastPadding : thickPadding
                top: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? thickPadding : firstPadding
                bottom: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? thickPadding : lastPadding
            }

            ButtonBackground {
                leftPadding: cButton.padding.left
                rightPadding: cButton.padding.right
                topPadding: cButton.padding.top
                bottomPadding: cButton.padding.bottom
            }

            ButtonExtras {
                active: Plasmoid.configuration.showToolTips && !root.inEditMode && parent.opacity > 0
                mainText: root.toolTipText(model.buttonType)
                subText: root.toolTipDetails(model.buttonType)
                extraClicks: model.buttonType === AppletDecoration.Types.Maximize && Plasmoid.configuration.maximizeExtraClicks
                    && parent.enabled && parent.opacity > 0
                onMiddleClicked: root.maximizeOneWay(true)
                onRightClicked: root.maximizeOneWay(false)
            }
        }
    }

    Component {
        id: auroraeButton

        AppletDecoration.AuroraeButton {
            id: aButton

            readonly property int firstPadding: index === 0 ? lengthFirstMargin : lengthMidPadding
            readonly property int lastPadding: (index >= 0 && index === buttonsRepeater.count - 1) ? lengthLastMargin : lengthMidPadding
            readonly property bool isVisible: {
                if (visibility === AppletDecoration.Types.AlwaysVisible || inEditMode)
                    return true;

                if (buttonType === AppletDecoration.Types.Close)
                    return root.isLastActiveWindowClosable;
                else if (buttonType === AppletDecoration.Types.Maximize)
                    return root.isLastActiveWindowMaximizable;
                else if (buttonType === AppletDecoration.Types.Minimize)
                    return root.isLastActiveWindowMinimizable;
                else if (buttonType === AppletDecoration.Types.OnAllDesktops)
                    return root.isLastActiveWindowVirtualDesktopsChangeable;
                return true;
            }

            width: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? auroraeTheme.buttonRatio * buttonsArea.buttonThickness + leftPadding + rightPadding : buttonsArea.buttonThickness + 2 * thickPadding
            height: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? buttonsArea.buttonThickness + 2 * thickPadding : buttonsArea.buttonThickness + topPadding + bottomPadding
            leftPadding: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? firstPadding : thickPadding
            rightPadding: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? lastPadding : thickPadding
            topPadding: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? thickPadding : firstPadding
            bottomPadding: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? thickPadding : lastPadding

            ButtonBackground {
                leftPadding: aButton.leftPadding
                rightPadding: aButton.rightPadding
                topPadding: aButton.topPadding
                bottomPadding: aButton.bottomPadding
            }

            isActive: {
                if (root.blocksInactiveWindowActions || (root.inactiveStateEnabled && root.existsWindowShown && !root.isLastActiveWindowActive && !root.dimsInactiveWindowActions))
                    return false;

                return true;
            }
            isOnAllDesktops: root.isLastActiveWindowPinned
            isMaximized: root.isLastActiveWindowMaximized
            isKeepAbove: root.isLastActiveWindowKeepAbove
            buttonType: model.buttonType
            auroraeTheme: auroraeThemeEngine
            monochromeIconsEnabled: auroraeThemeEngine.hasMonochromeIcons
            monochromeIconsColor: "transparent"
            enabled: !root.blocksInactiveWindowActions
            opacity: isVisible ? (root.dimsInactiveWindowActions ? root.inactiveDimOpacity : 1) : 0
            visible: (isVisible && !root.isEmptySpaceEnabled) || root.isEmptySpaceEnabled
            onClicked: {
                root.performActiveWindowAction(model.windowOperation);
            }

            ButtonExtras {
                active: Plasmoid.configuration.showToolTips && !root.inEditMode && parent.opacity > 0
                mainText: root.toolTipText(model.buttonType)
                subText: root.toolTipDetails(model.buttonType)
                extraClicks: model.buttonType === AppletDecoration.Types.Maximize && Plasmoid.configuration.maximizeExtraClicks
                    && parent.enabled && parent.opacity > 0
                onMiddleClicked: root.maximizeOneWay(true)
                onRightClicked: root.maximizeOneWay(false)
            }
        }
    }

    Timer {
        id: buttonsRecreator
        interval: 200
        onTriggered: {
            initializeControlButtonsModel();
        }
    }

    Behavior on animatedMinimumWidth {
        enabled: slideAnimationEnabled && Plasmoid.formFactor === PlasmaCore.Types.Horizontal

        NumberAnimation {
            duration: root.slideAnimationDuration
            easing.type: root.slideAnimationEasingType()
        }
    }

    Behavior on animatedMinimumHeight {
        enabled: slideAnimationEnabled && Plasmoid.formFactor === PlasmaCore.Types.Vertical

        NumberAnimation {
            duration: root.slideAnimationDuration
            easing.type: root.slideAnimationEasingType()
        }
    }
}
