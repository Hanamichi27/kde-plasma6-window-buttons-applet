/*
 *  SPDX-FileCopyrightText: 2026 https://github.com/Hanamichi27
 *
 *  This file is part of applet-window-buttons
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.appletdecoration as AppletDecoration
import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: root

    property int cfg_visibility: Plasmoid.configuration.visibility
    property int cfg_hiddenState: Plasmoid.configuration.hiddenState
    property alias cfg_perScreenActive: perScreenActiveChk.checked
    property alias cfg_filterByScreen: filterByScreenChk.checked
    property alias cfg_inactiveStateEnabled: inactiveChk.checked
    property alias cfg_showToolTips: toolTipsChk.checked
    property alias cfg_maximizeExtraClicks: extraClicksChk.checked
    property alias cfg_customSlideAnimation: customSlideAnimationChk.checked
    property alias cfg_slideAnimationDuration: slideAnimationDurationSpin.value
    property alias cfg_slideAnimationAcceleration: slideAnimationAccelerationSpin.value
    property alias cfg_borderlessMaximizedWindows: borderlessMaximizedWindowsChk.checked

    property bool kwinStateKnown: false
    readonly property bool isAlwaysVisible: cfg_visibility === AppletDecoration.Types.AlwaysVisible
    readonly property bool isSlideOut: cfg_hiddenState === AppletDecoration.Types.SlideOut
    readonly property bool customSlideControlsEnabled: customSlideAnimationChk.checked && isSlideOut && !isAlwaysVisible

    Component.onCompleted: {
        cfg_visibility = Plasmoid.configuration.visibility;
        cfg_hiddenState = Plasmoid.configuration.hiddenState;
    }

    // hidden if the module needed to talk to KWin is not installed
    Loader {
        id: kwinLoader
        source: "../KWinBorderless.qml"
        onLoaded: item.read()
    }

    Connections {
        target: kwinLoader.item
        function onLoaded(enabled) {
            // show what KWin is really doing, without marking the page as changed
            Plasmoid.configuration.borderlessMaximizedWindows = enabled;
            borderlessMaximizedWindowsChk.checked = enabled;
            root.kwinStateKnown = true;
        }
    }

    QQC2.ButtonGroup {
        id: visibilityBtnGroup
    }

    QQC2.ButtonGroup {
        id: hiddenStateBtnGroup
    }

    Kirigami.FormLayout {
        id: form

        QQC2.RadioButton {
            id: alwaysVisibleBtn
            Kirigami.FormData.label: i18n("Show:")
            QQC2.ButtonGroup.group: visibilityBtnGroup
            text: i18n("Always visible")
            checked: root.cfg_visibility === AppletDecoration.Types.AlwaysVisible
            onToggled: if (checked) root.cfg_visibility = AppletDecoration.Types.AlwaysVisible
        }

        QQC2.RadioButton {
            id: activeWindowBtn
            QQC2.ButtonGroup.group: visibilityBtnGroup
            text: i18n("There is an active window")
            checked: root.cfg_visibility === AppletDecoration.Types.ActiveWindow
            onToggled: if (checked) root.cfg_visibility = AppletDecoration.Types.ActiveWindow
        }

        QQC2.RadioButton {
            id: maximizedWindowBtn
            QQC2.ButtonGroup.group: visibilityBtnGroup
            text: i18n("A maximized window is visible")
            // 4 is a legacy value, not every build of the library names it
            checked: root.cfg_visibility === AppletDecoration.Types.ActiveMaximizedWindow || root.cfg_visibility === 4
            onToggled: if (checked) root.cfg_visibility = AppletDecoration.Types.ActiveMaximizedWindow
        }

        QQC2.RadioButton {
            id: shownWindowBtn
            QQC2.ButtonGroup.group: visibilityBtnGroup
            text: i18n("At least one window is visible")
            checked: root.cfg_visibility === AppletDecoration.Types.ShownWindowExists
            onToggled: if (checked) root.cfg_visibility = AppletDecoration.Types.ShownWindowExists
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        QQC2.RadioButton {
            id: slideOutBtn
            Kirigami.FormData.label: i18n("When hidden:")
            QQC2.ButtonGroup.group: hiddenStateBtnGroup
            text: i18n("Slide animation")
            checked: root.cfg_hiddenState === AppletDecoration.Types.SlideOut
            enabled: !root.isAlwaysVisible
            onToggled: if (checked) root.cfg_hiddenState = AppletDecoration.Types.SlideOut
        }

        QQC2.RadioButton {
            id: emptySpaceBtn
            QQC2.ButtonGroup.group: hiddenStateBtnGroup
            text: i18n("Keep empty space")
            checked: root.cfg_hiddenState === AppletDecoration.Types.EmptySpace
            enabled: !root.isAlwaysVisible
            onToggled: if (checked) root.cfg_hiddenState = AppletDecoration.Types.EmptySpace
        }

        QQC2.CheckBox {
            id: customSlideAnimationChk
            Kirigami.FormData.label: i18n("Animation:")
            text: i18n("Use a custom duration")
            enabled: root.isSlideOut && !root.isAlwaysVisible
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Duration:")
            enabled: root.customSlideControlsEnabled
            opacity: enabled ? 1 : 0.45

            QQC2.Slider {
                id: slideAnimationDurationSlider
                Layout.fillWidth: true
                from: 50
                to: 1000
                stepSize: 10
                snapMode: QQC2.Slider.SnapAlways
                value: slideAnimationDurationSpin.value
                onMoved: slideAnimationDurationSpin.value = Math.round(value / 10) * 10
            }

            QQC2.SpinBox {
                id: slideAnimationDurationSpin
                from: 50
                to: 1000
                stepSize: 10
                textFromValue: function(value) { return value + " ms"; }
                valueFromText: function(text) { return parseInt(text); }
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Acceleration:")
            enabled: root.customSlideControlsEnabled
            opacity: enabled ? 1 : 0.45

            QQC2.Slider {
                id: slideAnimationAccelerationSlider
                Layout.fillWidth: true
                from: 0
                to: 4
                stepSize: 1
                snapMode: QQC2.Slider.SnapAlways
                value: slideAnimationAccelerationSpin.value
                onMoved: slideAnimationAccelerationSpin.value = Math.round(value)
            }

            QQC2.SpinBox {
                id: slideAnimationAccelerationSpin
                from: 0
                to: 4
                textFromValue: function(value) {
                    if (value === 0) return i18n("None");
                    if (value === 1) return i18n("Light");
                    if (value === 2) return i18n("Default");
                    if (value === 3) return i18n("Fast");
                    return i18n("Aggressive");
                }
            }
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        QQC2.CheckBox {
            id: filterByScreenChk
            Kirigami.FormData.label: i18n("Filters:")
            text: i18n("Show only for windows on the current screen")
        }

        QQC2.CheckBox {
            id: perScreenActiveChk
            text: i18n("Active window per screen")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        QQC2.CheckBox {
            id: inactiveChk
            Kirigami.FormData.label: i18n("Appearance:")
            text: i18n("Show the buttons as inactive when appropriate")
        }

        QQC2.CheckBox {
            id: toolTipsChk
            text: i18n("Show tooltips on hover")
        }

        QQC2.CheckBox {
            id: extraClicksChk
            Kirigami.FormData.label: i18n("Maximize button:")
            text: i18n("Middle click vertically, right click horizontally")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        QQC2.CheckBox {
            id: borderlessMaximizedWindowsChk
            Kirigami.FormData.label: "KWin:"
            text: i18n("Hide the titlebar of maximized windows")
            visible: root.kwinStateKnown
        }
    }
}
