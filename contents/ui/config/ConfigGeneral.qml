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
import org.kde.kquickcontrols as KQControls
import org.kde.kitemmodels
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.appletdecoration as AppletDecoration

KCM.SimpleKCM {
    id: root

    property alias cfg_useCurrentDecoration: useCurrentChk.checked
    property alias cfg_selectedPlugin: root.selectedPlugin
    property alias cfg_selectedScheme: root.selectedScheme
    property alias cfg_selectedTheme: root.selectedTheme
    property alias cfg_buttons: root.currentButtons

    property alias cfg_buttonSizePercentage: buttonSizeSpn.value
    property alias cfg_useDecorationMetrics: decorationMetricsChk.checked
    property alias cfg_spacing: spacingSpn.value
    property alias cfg_showWindowTitle: showTitleChk.checked
    property alias cfg_titleMaximumWidth: titleWidthSpn.value
    property alias cfg_showButtonBackground: backgroundChk.checked
    property alias cfg_buttonBackgroundColor: backgroundColorBtn.color
    property alias cfg_buttonBackgroundSize: backgroundSizeSpn.value
    property alias cfg_lengthFirstMargin: lengthFirstSpn.value
    property alias cfg_lengthLastMargin: lengthLastSpn.value
    property alias cfg_lengthMarginsLock: lockItem.locked

    property bool useCurrent: useCurrentChk.checked
    property string selectedPlugin
    property string selectedScheme
    property string selectedTheme
    property string currentButtons

    readonly property bool selectedDecorationExists: decorations.decorationExists(root.selectedPlugin, root.selectedTheme)
    readonly property real centerFactor: 0.3
    readonly property int minimumWidth: 220
    property string currentPlugin: useCurrentChk.checked || !selectedDecorationExists ? decorations.currentPlugin : root.selectedPlugin
    property string currentTheme: useCurrentChk.checked || !selectedDecorationExists ? decorations.currentTheme : root.selectedTheme

    onUseCurrentChanged: {
        useCurrentChk.checked = useCurrent;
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

    AppletDecoration.AuroraeTheme {
        id: auroraeThemeEngine
        readonly property bool isEnabled: decorations.isAurorae(root.currentPlugin, root.currentTheme)
        theme: isEnabled ? currentTheme : ""
    }

    AppletDecoration.DecorationsModel {
        id: decorations
    }

    AppletDecoration.ColorsModel {
        id: colorsModel
    }

    AppletDecoration.PlasmaThemeExtended {
        id: plasmaThemeExtended
        readonly property bool isActive: selectedScheme === "_plasmatheme_"
    }

    SystemPalette {
        id: palette
    }

    KSortFilterProxyModel {
        id: sortedDecorations
        sourceModel: decorations
        sortRoleName: 'display'
        sortOrder: Qt.AscendingOrder
    }

    ColumnLayout {
        id: mainColumn
        spacing: Kirigami.Units.largeSpacing
        Layout.fillWidth: true

        RowLayout {
            QQC2.Label {
                Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                Layout.alignment: Qt.AlignTop
                Layout.topMargin: 4
                text: i18n("Decoration:")
                horizontalAlignment: Text.AlignRight
            }

            ColumnLayout {
                spacing: Kirigami.Units.smallSpacing

                QQC2.CheckBox {
                    id: useCurrentChk
                    text: i18n("Use the system window decoration")
                    onClicked: root.useCurrent = checked
                }

                DecorationsComboBox {
                    id: decorationCmb
                    enabled: !useCurrentChk.checked
                    Layout.minimumWidth: 250
                    Layout.preferredWidth: 0.3 * root.width
                    Layout.maximumWidth: 380
                }
            }
        }

        RowLayout {
            visible: !auroraeThemeEngine.isEnabled

            QQC2.Label {
                Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                text: i18n("Colors:")
                horizontalAlignment: Text.AlignRight
            }

            ColorsComboBox {
                id: colorsCmbBox
                Layout.minimumWidth: 250
                Layout.preferredWidth: 0.3 * root.width
                Layout.maximumWidth: 380
                model: colorsModel
                textRole: "display"
                Component.onCompleted: {
                    currentIndex = colorsModel.indexOf(Plasmoid.configuration.selectedScheme);
                }
            }
        }

        GridLayout {
            rowSpacing: Kirigami.Units.largeSpacing
            columnSpacing: Kirigami.Units.largeSpacing
            columns: 2

            QQC2.Label {
                Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                text: i18n("Buttons:")
                horizontalAlignment: Text.AlignRight
            }

            OrderableListView {
                id: activeButtons
                readonly property color schemesBackgroundColor: plasmaThemeExtended.isActive ? plasmaThemeExtended.colors.backgroundColor : colorsModel.backgroundOf(colorsCmbBox.currentIndex)

                itemWidth: 38
                itemHeight: 38
                buttonsStr: root.currentButtons
                orientation: ListView.Horizontal
                color: !auroraeThemeEngine.isEnabled ? schemesBackgroundColor : auroraeThemeEngine.titleBackgroundColor
                buttonSize: buttonSizeSpn.value
                buttonsFirstMargin: lengthFirstSpn.value
                buttonsLastMargin: lengthLastSpn.value
                buttonsSpacing: spacingSpn.value
            }
        }
        ColumnLayout {
            id: visualSettings

            GridLayout {
                id: visualSettingsGroup1
                columns: 2

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: i18n("Metrics:")
                    horizontalAlignment: Text.AlignRight
                    visible: auroraeThemeEngine.isEnabled
                }

                QQC2.CheckBox {
                    id: decorationMetricsChk
                    text: i18n("Use the decoration metrics when available")
                    visible: auroraeThemeEngine.isEnabled
                }

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: i18n("Size:")
                    horizontalAlignment: Text.AlignRight
                    enabled: !(auroraeThemeEngine.isEnabled && decorationMetricsChk.checked)
                }

                QQC2.SpinBox {
                    id: buttonSizeSpn
                    from: 40
                    to: 100
                    enabled: !(auroraeThemeEngine.isEnabled && decorationMetricsChk.checked)
                }

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: i18n("Spacing:")
                    horizontalAlignment: Text.AlignRight
                    enabled: !(auroraeThemeEngine.isEnabled && decorationMetricsChk.checked)
                }

                QQC2.SpinBox {
                    id: spacingSpn
                    from: 0
                    to: 24
                    enabled: !(auroraeThemeEngine.isEnabled && decorationMetricsChk.checked)
                }

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: i18n("Title:")
                    horizontalAlignment: Text.AlignRight
                    enabled: showTitleChk.enabled
                }

                QQC2.CheckBox {
                    id: showTitleChk
                    text: i18n("Show the window title")
                    enabled: Plasmoid.configuration.formFactor === PlasmaCore.Types.Horizontal
                }

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: i18n("Maximum width:")
                    horizontalAlignment: Text.AlignRight
                    enabled: titleWidthSpn.enabled
                }

                QQC2.SpinBox {
                    id: titleWidthSpn
                    from: 80
                    to: 1000
                    stepSize: 20
                    enabled: showTitleChk.enabled && showTitleChk.checked
                    textFromValue: function(value) { return value + " px"; }
                    valueFromText: function(text) { return parseInt(text); }
                }

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: i18n("Background:")
                    horizontalAlignment: Text.AlignRight
                }

                QQC2.CheckBox {
                    id: backgroundChk
                    text: i18n("Draw a circle behind the buttons")
                }

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: i18n("Circle color:")
                    horizontalAlignment: Text.AlignRight
                    enabled: backgroundChk.checked
                }

                KQControls.ColorButton {
                    id: backgroundColorBtn
                    showAlphaChannel: true
                    enabled: backgroundChk.checked
                }

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: i18n("Circle size:")
                    horizontalAlignment: Text.AlignRight
                    enabled: backgroundChk.checked
                }

                QQC2.SpinBox {
                    id: backgroundSizeSpn
                    from: 50
                    to: 130
                    stepSize: 5
                    enabled: backgroundChk.checked
                    textFromValue: function(value) { return value + " %"; }
                    valueFromText: function(text) { return parseInt(text); }
                }
            }

            GridLayout {
                id: visualSettingsGroup2
                property int lockerHeight: firstLengthLbl.height + rowSpacing / 2

                columns: 3
                rows: 2
                flow: GridLayout.TopToBottom
                columnSpacing: visualSettingsGroup1.columnSpacing
                rowSpacing: visualSettingsGroup1.rowSpacing

                QQC2.Label {
                    id: firstLengthLbl
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: Plasmoid.configuration.formFactor === PlasmaCore.Types.Horizontal ? i18n("Left margin:") : i18n("Top margin:")
                    horizontalAlignment: Text.AlignRight
                }

                QQC2.Label {
                    Layout.minimumWidth: Math.max(centerFactor * root.width, minimumWidth)
                    text: Plasmoid.configuration.formFactor === PlasmaCore.Types.Horizontal ? i18n("Right margin:") : i18n("Bottom margin:")
                    horizontalAlignment: Text.AlignRight
                    enabled: !lockItem.locked
                }

                QQC2.SpinBox {
                    id: lengthFirstSpn
                    property int lastValue: -1

                    from: 0
                    to: 24
                    onValueChanged: {
                        if (lockItem.locked && lastValue !== -1) {
                            var diff = value - lastValue;
                            lengthLastSpn.value = Math.max(0, Math.min(24, lengthLastSpn.value + diff));
                        }
                        lastValue = value;
                    }
                    Component.onCompleted: {
                        lastValue = Plasmoid.configuration.lengthFirstMargin;
                    }
                }

                QQC2.SpinBox {
                    id: lengthLastSpn
                    from: 0
                    to: 24
                    enabled: !lockItem.locked
                }

                LockItem {
                    id: lockItem
                    Layout.minimumWidth: 40
                    Layout.maximumWidth: 40
                    Layout.alignment: Qt.AlignTop | Qt.AlignLeft
                    Layout.minimumHeight: visualSettingsGroup2.lockerHeight
                    Layout.maximumHeight: Layout.minimumHeight
                    Layout.topMargin: firstLengthLbl.height / 2
                    Layout.rowSpan: 2
                }
            }
        }
    }
}
