<p align="center">
  <img src="usr/share/icons/hicolor/512x512/apps/bros-ai-chat.png" alt="Ícone do Br OS AI Chat" width="128">
</p>

<h1 align="center">Br OS AI Chat</h1>

<p align="center">
  Plasmoide (widget) para o <strong>KDE Plasma 6</strong> que coloca os principais chats de IA no seu painel,<br>
  com troca rápida de serviço por um menu hambúrguer.
</p>

<p align="center">
  <img alt="Plasma 6" src="https://img.shields.io/badge/KDE%20Plasma-6-1d99f3?logo=kde">
  <img alt="Licença GPL-2.0+" src="https://img.shields.io/badge/licen%C3%A7a-GPL--2.0%2B-blue">
  <img alt="Idioma pt-BR" src="https://img.shields.io/badge/idioma-pt--BR-009c3b">
</p>

---

O **Br OS AI Chat** abre os sites oficiais dos serviços de IA numa visão web embutida (QtWebEngine), num popup que sai do painel, como se fosse um aplicativo. Você faz login com a sua própria conta direto em cada site; o widget só exibe as páginas e não passa nenhuma credencial adiante.

Foi feito para o **Br OS**, mas funciona em qualquer distribuição com Plasma 6.

## Recursos

- **Seis serviços num só lugar**, alternados pelo menu hambúrguer no canto superior direito do popup. O serviço ativo aparece marcado.
- **Login persistente:** cada serviço continua logado depois que você reinicia o Plasma ou o computador.
- **Lembra o último serviço:** o widget reabre no serviço (e na página) em que você parou.
- **Zoom automático:** quando o popup fica estreito, o conteúdo é reduzido para caber. Se preferir, dá para usar uma escala fixa.
- **Menu de contexto em links:** clique com o botão direito num link para abri-lo no navegador padrão ou copiar o endereço.
- **Botões laterais do mouse** (Voltar/Avançar) navegam no histórico.
- **Ícone do painel personalizável.**

## Serviços disponíveis

| Serviço  | Endereço                                                         |
|----------|------------------------------------------------------------------|
| Gemini   | [gemini.google.com/app](https://gemini.google.com/app)           |
| ChatGPT  | [chatgpt.com](https://chatgpt.com/)                              |
| Claude   | [claude.com](https://claude.com/) *(padrão de fábrica)*          |
| LM Arena | [arena.ai/text/direct](https://arena.ai/text/direct)             |
| Grok     | [grok.com](https://grok.com/)                                    |
| Z.AI     | [chat.z.ai](https://chat.z.ai)                                   |

Quer outro serviço? Veja [Adicionar um serviço](#adicionar-um-serviço).

## Requisitos

- **KDE Plasma 6** (API 6.0 ou mais recente)
- **Qt 6 com QtWebEngine**, o módulo QML `QtWebEngine`. É a dependência que costuma faltar.
- Kirigami, Plasma Components 3, Plasma Extras, KIconThemes, KSvg e KCMUtils (módulos QML). Normalmente já vêm com o Plasma.

No Debian 13 e derivados (como o Br OS), os pacotes são:

```bash
sudo apt install qml6-module-qtwebengine qml6-module-org-kde-iconthemes qml6-module-org-kde-kcmutils qml6-module-org-kde-ksvg qml6-module-org-kde-kirigami
```

Em outras distribuições, procure o pacote do QtWebEngine para Qt 6 (por exemplo `qt6-webengine` no Arch ou `qt6-qtwebengine` no Fedora).

## Instalação

### Para todo o sistema (recomendado)

O script `deploy.sh` copia o plasmoide para `/usr/share/plasma/plasmoids/` e os ícones para `/usr/share/icons/hicolor/`, e depois atualiza os caches de ícones e de serviços do KDE.

```bash
git clone https://github.com/amarqsouza/NOME-DO-REPOSITORIO.git
cd NOME-DO-REPOSITORIO
sudo ./deploy.sh
```

Em seguida, adicione o widget ao painel:
**clique direito no painel → Adicionar widgets… → procure "Br OS AI Chat"** e arraste-o para o painel.

> Se o widget não aparecer na lista logo após instalar, encerre a sessão e entre de novo (ou reinicie o Plasma com `systemctl --user restart plasma-plasmashell`).

### Numa raiz alternativa (live-build, chroot, empacotamento)

O script aceita uma raiz de destino. A ordem de prioridade é: **1º argumento → variável `DESTDIR` → `/`**.

```bash
./deploy.sh /caminho/para/raiz
```

```bash
DESTDIR=/mnt ./deploy.sh
```

Ele foi feito para o **modo interativo (chroot) do live-build** do Br OS: lá você já é root e o sistema-alvo é `/`, então basta rodar `./deploy.sh` sem argumentos.

Sobre o script:

- Instalar em `/` exige root. Numa raiz alternativa, você precisa de permissão de escrita no destino.
- O script precisa estar ao lado da pasta `usr/` do repositório; ele se localiza sozinho, então pode ser chamado de qualquer diretório.
- `gtk-update-icon-cache` e `kbuildsycoca6` só rodam se existirem no sistema. Se faltarem, a instalação continua sem erro.

### Só para o seu usuário (sem root)

Se preferir não mexer em `/usr`, instale pelo `kpackagetool6` e copie o ícone para a sua pasta pessoal:

```bash
kpackagetool6 -t Plasma/Applet -i usr/share/plasma/plasmoids/com.bros.aichat
```

```bash
mkdir -p ~/.local/share/icons/hicolor/512x512/apps ~/.local/share/icons/hicolor/scalable/apps
cp usr/share/icons/hicolor/512x512/apps/bros-ai-chat.png ~/.local/share/icons/hicolor/512x512/apps/
cp usr/share/icons/hicolor/scalable/apps/bros-ai-chat.svg ~/.local/share/icons/hicolor/scalable/apps/
```

## Uso

1. Clique no ícone do widget no painel para abrir o popup.
2. Use o **menu hambúrguer** (☰) no canto superior direito, ou a dica **"Configurar →"** ao lado dele, para escolher o serviço de IA.
3. Faça login normalmente no site. A sessão fica salva para as próximas vezes.
4. Para redimensionar, arraste a borda do popup. Com a escala automática ligada, o conteúdo se ajusta à largura.

## Configuração

Clique direito no widget → **Configurar Br OS AI Chat…** → **Aparência**.

| Opção | O que faz | Padrão |
|---|---|---|
| **Ícone no painel** | *Escolher…* abre o seletor de ícones do sistema. *Restaurar ícone padrão* volta para `bros-ai-chat`. | `bros-ai-chat` |
| **Escala fixa** | Aplica sempre o mesmo zoom ao conteúdo, de 25% a 500%. | 100% |
| **Escala automática se a largura for menor que** | Reduz o zoom (até 25%) quando o popup fica mais estreito que a largura escolhida, de 320 px a 3840 px. | **Ativada**, 600 px |

As duas opções de escala são mutuamente exclusivas.

## Adicionar um serviço

Os serviços ficam na lista `aiServices`, no topo de [`contents/ui/main.qml`](usr/share/plasma/plasmoids/com.bros.aichat/contents/ui/main.qml). Para incluir um novo, acrescente um objeto `{ name, url }`:

```qml
readonly property var aiServices: [
    { name: "Gemini",   url: "https://gemini.google.com/app" },
    // ...
    { name: "Meu Chat", url: "https://meuchat.exemplo.com/" }
]
```

O menu é gerado automaticamente a partir dessa lista; não é preciso mexer em mais nada. Para trocar o serviço padrão de fábrica, altere a entrada `url` em [`contents/config/main.xml`](usr/share/plasma/plasmoids/com.bros.aichat/contents/config/main.xml).

## Testar sem instalar

Com o `plasmoidviewer` (pacote `plasma-sdk` no Debian), dá para abrir o widget direto da pasta do repositório:

```bash
plasmoidviewer -a usr/share/plasma/plasmoids/com.bros.aichat
```

## Atualizar e desinstalar

**Atualizar:** baixe a versão nova (`git pull`) e rode o `deploy.sh` de novo. Os arquivos são sobrescritos. Depois, reinicie o Plasma para carregar o QML novo:

```bash
systemctl --user restart plasma-plasmashell
```

**Desinstalar** (instalação para todo o sistema): primeiro remova o widget do painel, depois:

```bash
sudo rm -r /usr/share/plasma/plasmoids/com.bros.aichat
```

```bash
sudo rm /usr/share/icons/hicolor/512x512/apps/bros-ai-chat.png /usr/share/icons/hicolor/scalable/apps/bros-ai-chat.svg
```

**Desinstalar** (instalação só do usuário):

```bash
kpackagetool6 -t Plasma/Applet -r com.bros.aichat
```

**Apagar logins e dados de navegação** do widget:

```bash
rm -r ~/.local/share/plasmashell/QtWebEngine/bros-ai-chat ~/.cache/plasmashell/QtWebEngine/bros-ai-chat
```

## Privacidade

- O widget **não tem servidor próprio** e não coleta nada. Ele só carrega os sites oficiais de cada serviço, como um navegador faria.
- Logins, cookies e cache ficam num perfil do QtWebEngine chamado `bros-ai-chat`, separado do seu navegador, em `~/.local/share/plasmashell/QtWebEngine/bros-ai-chat`.
- O uso de cada serviço segue os termos e a política de privacidade do respectivo provedor.

## Estrutura do repositório

```
.
├── README.md
├── deploy.sh                                  # Script de instalação (POSIX sh)
└── usr/share/
    ├── icons/hicolor/
    │   ├── 512x512/apps/bros-ai-chat.png      # Ícone raster
    │   └── scalable/apps/bros-ai-chat.svg     # Ícone escalável (SVG com o PNG embutido)
    └── plasma/plasmoids/com.bros.aichat/
        ├── metadata.json                      # Metadados do pacote (KPackage)
        └── contents/
            ├── config/
            │   ├── config.qml                 # Categorias do diálogo de configuração
            │   └── main.xml                   # Opções e valores padrão (KConfig)
            └── ui/
                ├── main.qml                   # Interface principal do widget
                └── ConfigAppearance.qml       # Página de configuração "Aparência"
```

A árvore `usr/` espelha o sistema de arquivos de destino, por isso o `deploy.sh` só precisa copiá-la.

## Autor

**Anderson Marques**: [github.com/amarqsouza](https://github.com/amarqsouza) · amarqsouza@hotmail.com

Encontrou um problema ou tem uma sugestão? Abra uma *issue* no repositório.

## Créditos e licença

O Br OS AI Chat é baseado no widget **Web Browser** do KDE Plasma (`org.kde.plasma.webbrowser`), de Mikhail Ivchenko, Kai Uwe Broulik, Sora Steenvoort, Fushan Wen e demais colaboradores do KDE. No lugar da barra de navegação original entrou o seletor de serviços de IA.

Distribuído sob a **GNU General Public License, versão 2 ou posterior (GPL-2.0-or-later)**. Os arquivos herdados do widget original mantêm os cabeçalhos SPDX de copyright e licença de origem.

As marcas e nomes dos serviços de IA (Gemini, ChatGPT, Claude, LM Arena, Grok, Z.AI) pertencem aos respectivos donos. Este projeto não é afiliado a nenhum deles.
