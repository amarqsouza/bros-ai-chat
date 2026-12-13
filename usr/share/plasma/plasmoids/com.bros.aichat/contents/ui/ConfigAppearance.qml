/*
 *  SPDX-FileCopyrightText: 2023 Fushan Wen <qydwhotmail@gmail.com>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.iconthemes as KIconThemes
import org.kde.kirigami 2.20 as Kirigami
import org.kde.ksvg 1.0 as KSvg
import org.kde.kcmutils as KCM

import org.kde.plasma.core as PlasmaCore

KCM.SimpleKCM {
    property string cfg_icon: plasmoid.configuration.icon
    property alias cfg_useMinViewWidth: useMinViewWidth.checked
    property alias cfg_minViewWidth: minViewWidth.value
    property alias cfg_constantZoomFactor: constantZoomFactor.value

    Kirigami.FormLayout {

        RowLayout {
            spacing: Kirigami.Units.smallSpacing
            Kirigami.FormData.label: i18nc("@title:group", "Ícone no painel:")

            QQC2.Button {
                id: iconButton

                implicitWidth: previewFrame.width + Kirigami.Units.smallSpacing * 2
                implicitHeight: previewFrame.height + Kirigami.Units.smallSpacing * 2
                hoverEnabled: true

                Accessible.name: i18nc("@action:button", "Alterar o ícone do Br OS AI Chat")
                Accessible.role: Accessible.ButtonMenu

                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QQC2.ToolTip.text: i18nc("@info:tooltip", "Nome do ícone: \"%1\"", cfg_icon)
                QQC2.ToolTip.visible: iconButton.hovered && cfg_icon.length > 0

                onPressed: iconMenu.opened ? iconMenu.close() : iconMenu.open()

                KIconThemes.IconDialog {
                    id: iconDialog
                    onIconNameChanged: {
                        cfg_icon = iconName || "bros-ai-chat";
                    }
                }

                KSvg.FrameSvgItem {
                    id: previewFrame
                    anchors.centerIn: parent
                    imagePath: plasmoid.formFactor === PlasmaCore.Types.Vertical || plasmoid.formFactor === PlasmaCore.Types.Horizontal
                            ? "widgets/panel-background" : "widgets/background"
                    width: Kirigami.Units.iconSizes.large + fixedMargins.left + fixedMargins.right
                    height: Kirigami.Units.iconSizes.large + fixedMargins.top + fixedMargins.bottom

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: Kirigami.Units.iconSizes.large
                        height: width
                        source: cfg_icon || "bros-ai-chat"
                    }
                }

                QQC2.Menu {
                    id: iconMenu

                    // Appear below the button
                    y: +parent.height

                    QQC2.MenuItem {
                        text: i18nc("@item:inmenu Open icon chooser dialog", "Escolher…")
                        icon.name: "document-open-folder"
                        onClicked: iconDialog.open()
                    }
                    QQC2.MenuItem {
                        text: i18nc("@item:inmenu Reset icon to default", "Restaurar ícone padrão")
                        icon.name: "edit-clear"
                        enabled: cfg_icon !== "bros-ai-chat"
                        onClicked: cfg_icon = "bros-ai-chat"
                    }
                }
            }
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        QQC2.ButtonGroup { id: zoomGroup }

        RowLayout {
            Kirigami.FormData.label: i18nc("@title:group", "Escala do conteúdo:")

            QQC2.RadioButton {
                id: useConstantZoom
                text: i18nc("@option:radio", "Escala fixa:")
                checked: !cfg_useMinViewWidth

                QQC2.ButtonGroup.group: zoomGroup

                onClicked: constantZoomFactor.forceActiveFocus()
            }

            QQC2.SpinBox {
                id: constantZoomFactor
                editable: true
                enabled: useConstantZoom.checked

                textFromValue: function(value) { return value + "%"; }
                valueFromText: function(text) { return text.split(" ")[0].split("%")[0]; }

                from: 25
                to: 500
            }
        }

        RowLayout {
            QQC2.RadioButton {
                id: useMinViewWidth
                text: i18nc("@option:radio", "Escala automática se a largura for menor que")

                QQC2.ButtonGroup.group: zoomGroup

                onClicked: minViewWidth.forceActiveFocus()
            }

            QQC2.SpinBox {
                id: minViewWidth
                editable: true
                enabled: useMinViewWidth.checked

                textFromValue: function(value) { return value + "px"; }
                valueFromText: function(text) { return text.split(" ")[0].split("px")[0]; }

                from: 320
                to: 3840
            }
        }
    }
}
