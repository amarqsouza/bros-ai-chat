/*
 *   Br OS AI Chat
 *   Baseado no widget Web Browser do KDE Plasma.
 *
 *   SPDX-FileCopyrightText: 2014, 2016 Mikhail Ivchenko <ematirov@gmail.com>
 *   SPDX-FileCopyrightText: 2018 Kai Uwe Broulik <kde@privat.broulik.de>
 *   SPDX-FileCopyrightText: 2020 Sora Steenvoort <sora@dillbox.me>
 *   SPDX-FileCopyrightText: 2026 Anderson Marques <amarqsouza@hotmail.com>
 *
 *   SPDX-License-Identifier: GPL-2.0-or-later
 */

import QtQuick
import QtWebEngine
import QtQuick.Layouts 1.1
import QtQuick.Controls 2.12 as QQC2
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.extras 2.0 as PlasmaExtras
import org.kde.kirigami 2.20 as Kirigami
import org.kde.plasma.plasmoid 2.0

PlasmoidItem {
    id: root

    switchWidth: Kirigami.Units.gridUnit * 16
    switchHeight: Kirigami.Units.gridUnit * 23

    // Lista de serviços de IA disponíveis no menu hambúrguer.
    // O padrão de fábrica (Claude) é definido em config/main.xml.
    readonly property var aiServices: [
        { name: "Gemini",   url: "https://gemini.google.com/app" },
        { name: "ChatGPT",  url: "https://chatgpt.com/" },
        { name: "Claude",   url: "https://claude.com/" },
        { name: "LM Arena", url: "https://arena.ai/text/direct" },
        { name: "Grok",     url: "https://grok.com/" },
        { name: "Z.AI",     url: "https://chat.z.ai" }
    ]

    // Ícone exibido no painel (representação compacta).
    compactRepresentation: Loader {
        id: iconLoader
        asynchronous: true
        sourceComponent: Kirigami.Icon {
            source: Plasmoid.configuration.icon || Plasmoid.icon || "bros-ai-chat"

            TapHandler {
                property bool wasExpanded: false
                acceptedButtons: Qt.LeftButton
                onPressedChanged: if (pressed) { wasExpanded = root.expanded; }
                onTapped: root.expanded = !wasExpanded
            }
        }
    }

    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: root.switchWidth
        Layout.minimumHeight: root.switchHeight
        spacing: 0

        // Barra superior: dica "Configurar →" e o menu hambúrguer no canto direito.
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            Layout.topMargin: Kirigami.Units.smallSpacing
            Layout.bottomMargin: Kirigami.Units.smallSpacing
            spacing: Kirigami.Units.smallSpacing

            // Empurra tudo para a direita.
            Item { Layout.fillWidth: true }

            // Dica discreta "Configurar" — também abre o menu ao ser clicada.
            PlasmaComponents3.Label {
                id: configureHint
                text: i18nc("@label dica para abrir o menu de LLMs", "Configurar")
                opacity: hintHover.hovered ? 1.0 : 0.6
                font.pointSize: Kirigami.Theme.smallFont.pointSize

                HoverHandler { id: hintHover }
                TapHandler { onTapped: aiMenu.openUnder(hamburger) }

                Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
            }

            // Seta discreta apontando para o menu hambúrguer (à direita).
            Kirigami.Icon {
                source: "arrow-right"
                opacity: 0.6
                implicitWidth: Kirigami.Units.iconSizes.small
                implicitHeight: Kirigami.Units.iconSizes.small
                Layout.alignment: Qt.AlignVCenter
            }

            // Menu hambúrguer.
            PlasmaComponents3.ToolButton {
                id: hamburger
                icon.name: "application-menu"
                display: PlasmaComponents3.AbstractButton.IconOnly
                text: i18nc("@action:button", "Escolher serviço de IA")
                onClicked: aiMenu.visible ? aiMenu.close() : aiMenu.openUnder(hamburger)

                PlasmaComponents3.ToolTip { text: hamburger.text }

                QQC2.Menu {
                    id: aiMenu

                    function openUnder(item) {
                        // Abre o dropdown alinhado à borda direita do botão.
                        popup(item, item.width - width, item.height);
                    }

                    Instantiator {
                        model: root.aiServices
                        delegate: QQC2.MenuItem {
                            // 'modelData' é exposto pelo Instantiator como propriedade
                            // de contexto. 'webview' está no mesmo escopo deste item,
                            // então podemos navegar diretamente aqui.
                            text: modelData.name
                            icon.name: webview.url.toString().indexOf(modelData.url) === 0
                                       ? "checkmark" : ""
                            onTriggered: webview.url = modelData.url
                        }
                        onObjectAdded: (index, object) => aiMenu.insertItem(index, object)
                        onObjectRemoved: (index, object) => aiMenu.removeItem(object)
                    }
                }
            }
        }

        // Área do conteúdo web.
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 36
            Layout.preferredHeight: Kirigami.Units.gridUnit * 18

            Timer {
                id: updateZoomTimer
                interval: 100

                readonly property int minViewWidth: plasmoid.configuration.minViewWidth
                readonly property bool useMinViewWidth: plasmoid.configuration.useMinViewWidth
                readonly property int constantZoomFactor: plasmoid.configuration.constantZoomFactor

                onTriggered: {
                    var newZoom = 1;
                    if (useMinViewWidth) {
                        newZoom = Math.min(1, webview.width / minViewWidth);
                        newZoom = Math.max(0.25, newZoom);
                    } else {
                        newZoom = constantZoomFactor / 100.0;
                    }
                    webview.zoomFactor = newZoom;
                    if (Math.round(1000 * webview.zoomFactor) != Math.round(1000 * newZoom)) {
                        updateZoomTimer.restart();
                    }
                }
            }

            PlasmaExtras.Menu {
                id: linkContextMenu
                visualParent: webview

                property string link

                PlasmaExtras.MenuItem {
                    text: i18nc("@action:inmenu", "Abrir Ligação no Navegador")
                    icon: "internet-web-browser-symbolic"
                    onClicked: Qt.openUrlExternally(linkContextMenu.link)
                }

                PlasmaExtras.MenuItem {
                    text: i18nc("@action:inmenu", "Copiar Endereço da Ligação")
                    icon: "edit-copy-symbolic"
                    onClicked: webview.triggerWebAction(WebEngineView.CopyLinkToClipboard)
                }
            }

            WebEngineView {
                id: webview
                anchors.fill: parent
                onUrlChanged: plasmoid.configuration.url = url;
                Component.onCompleted: url = plasmoid.configuration.url;

                // Perfil persistente: definir storageName já torna o perfil
                // baseado em disco (mantém o login nos serviços entre sessões).
                profile: WebEngineProfile {
                    storageName: "bros-ai-chat"
                }

                readonly property bool useMinViewWidth: plasmoid.configuration.useMinViewWidth

                Connections {
                    target: plasmoid.configuration
                    function onMinViewWidthChanged() { updateZoomTimer.start() }
                    function onUseMinViewWidthChanged() { updateZoomTimer.start() }
                    function onConstantZoomFactorChanged() { updateZoomTimer.start() }
                }

                onLinkHovered: hoveredUrl => {
                    mouseArea.cursorShape = hoveredUrl.toString() !== ""
                        ? Qt.PointingHandCursor : Qt.ArrowCursor;
                }

                onWidthChanged: {
                    if (useMinViewWidth) {
                        updateZoomTimer.start()
                    }
                }

                onLoadingChanged: loadingInfo => {
                    if (loadingInfo.status === WebEngineLoadingInfo.LoadSucceededStatus && useMinViewWidth) {
                        updateZoomTimer.start();
                    }
                }

                onContextMenuRequested: request => {
                    if (request.mediaType === ContextMenuRequest.MediaTypeNone && request.linkUrl.toString() !== "") {
                        linkContextMenu.link = request.linkUrl;
                        linkContextMenu.open(request.position.x, request.position.y);
                        request.accepted = true;
                    }
                }
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                acceptedButtons: Qt.BackButton | Qt.ForwardButton
                onPressed: mouse => {
                    if (mouse.button === Qt.BackButton) {
                        webview.goBack();
                    } else if (mouse.button === Qt.ForwardButton) {
                        webview.goForward();
                    }
                }
            }
        }
    }
}
