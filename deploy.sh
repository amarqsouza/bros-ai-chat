#!/bin/sh
# =============================================================================
#  deploy-bros-ai-chat.sh
#
#  Instala o plasmoide "Br OS AI Chat" e o seu ícone no sistema.
#
#  Feito para rodar no MODO INTERATIVO (chroot) do live-build, onde você está
#  como root e o sistema-alvo é "/". Também pode ser usado em qualquer sistema.
#
#  Uso:
#     ./deploy-bros-ai-chat.sh            # instala em / (padrão, chroot/live-build)
#     ./deploy-bros-ai-chat.sh /caminho   # instala numa raiz alternativa (DESTDIR)
#     DESTDIR=/mnt ./deploy-bros-ai-chat.sh
# =============================================================================

set -eu

# ---- Localiza a pasta deste script (onde está a árvore usr/) -----------------
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SRC="$SCRIPT_DIR/usr"

# ---- Raiz de destino ---------------------------------------------------------
# Prioridade: 1º argumento  >  variável DESTDIR  >  "/"
DEST="${1:-${DESTDIR:-/}}"
DEST=${DEST%/}            # remove barra final
[ -z "$DEST" ] && DEST=""   # caso DEST seja "/" -> vira "" para concatenar certo

echo ">> Br OS AI Chat — deploy"
echo "   Origem : $SRC"
echo "   Destino: ${DEST:-/}"

# ---- Verificações ------------------------------------------------------------
if [ ! -d "$SRC/share/plasma/plasmoids/com.bros.aichat" ]; then
    echo "ERRO: não encontrei a árvore 'usr/' ao lado do script."
    echo "      Rode o script de dentro da pasta do projeto."
    exit 1
fi

# Em / normalmente é preciso ser root.
if [ "$DEST" = "" ] && [ "$(id -u)" -ne 0 ]; then
    echo "ERRO: instalar em / exige root. Use sudo (ou rode no chroot do live-build)."
    exit 1
fi

# ---- Cópia dos arquivos ------------------------------------------------------
# Garante os diretórios de destino e copia preservando a estrutura.
mkdir -p "$DEST/usr/share/plasma/plasmoids" \
         "$DEST/usr/share/icons/hicolor/512x512/apps" \
         "$DEST/usr/share/icons/hicolor/scalable/apps"

cp -a "$SRC/share/plasma/plasmoids/com.bros.aichat" \
      "$DEST/usr/share/plasma/plasmoids/"

cp -a "$SRC/share/icons/hicolor/512x512/apps/bros-ai-chat.png" \
      "$DEST/usr/share/icons/hicolor/512x512/apps/"
cp -a "$SRC/share/icons/hicolor/scalable/apps/bros-ai-chat.svg" \
      "$DEST/usr/share/icons/hicolor/scalable/apps/"

echo "   Arquivos copiados."

# ---- Atualiza caches (best-effort; não falha se a ferramenta não existir) ----
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$DEST/usr/share/icons/hicolor" >/dev/null 2>&1 || true
    echo "   Cache de ícones atualizado."
fi

# kbuildsycoca6 reconstrói o cache de serviços do KDE (relevante fora do chroot;
# dentro do live-build o cache é refeito no primeiro login do usuário).
if command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 >/dev/null 2>&1 || true
    echo "   Cache de serviços do KDE atualizado."
fi

echo ">> Concluído."
echo "   Adicione o widget: clique direito no painel > Adicionar widgets > 'Br OS AI Chat'."
