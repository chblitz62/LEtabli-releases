#!/bin/bash
# ============================================================
#  L'Etabli — Script d'installation Linux (LMDE6 / Debian)
#
#  Télécharge la dernière AppImage depuis GitHub Releases,
#  l'installe dans ~/Applications/ et crée une entrée de menu.
#
#  Usage :
#    curl -L https://raw.githubusercontent.com/chblitz62/LEtabli-releases/main/install_linux.sh | bash
#  ou localement :
#    bash install_linux.sh
# ============================================================

set -e

REPO="chblitz62/LEtabli-releases"  # dépôt public
APPIMAGE_FILENAME="LEtabli_linux_x86_64.AppImage"
INSTALL_DIR="$HOME/Applications"
DESKTOP_DIR="$HOME/.local/share/applications"
ICON_DIR="$HOME/.local/share/icons"

RELEASE_URL="https://github.com/${REPO}/releases/latest/download/${APPIMAGE_FILENAME}"

echo ""
echo "============================================================"
echo "  Installation de L'Etabli — Linux"
echo "============================================================"
echo ""

# Créer les dossiers
mkdir -p "$INSTALL_DIR" "$DESKTOP_DIR" "$ICON_DIR"

# Télécharger l'AppImage
echo "-> Téléchargement de l'AppImage..."
if command -v curl &>/dev/null; then
    curl -L --progress-bar -o "$INSTALL_DIR/$APPIMAGE_FILENAME" "$RELEASE_URL"
elif command -v wget &>/dev/null; then
    wget -q --show-progress -O "$INSTALL_DIR/$APPIMAGE_FILENAME" "$RELEASE_URL"
else
    echo "ERREUR: curl ou wget est requis."
    exit 1
fi

chmod +x "$INSTALL_DIR/$APPIMAGE_FILENAME"
echo "   AppImage installée : $INSTALL_DIR/$APPIMAGE_FILENAME"

# Extraire l'icône depuis l'AppImage
echo "-> Extraction de l'icône..."
TMPDIR_EXTRACT=$(mktemp -d)
"$INSTALL_DIR/$APPIMAGE_FILENAME" --appimage-extract letabli.png > /dev/null 2>&1 && \
    cp squashfs-root/letabli.png "$ICON_DIR/letabli.png" && \
    rm -rf squashfs-root || true

# Icône de secours depuis GitHub
if [ ! -f "$ICON_DIR/letabli.png" ]; then
    curl -sL -o "$ICON_DIR/letabli.png" \
        "https://raw.githubusercontent.com/${REPO}/main/assets/icon.png" 2>/dev/null || true
fi
rm -rf "$TMPDIR_EXTRACT"

# Créer l'entrée de menu .desktop
echo "-> Création de l'entrée de menu..."
cat > "$DESKTOP_DIR/letabli.desktop" << DESKTOP
[Desktop Entry]
Version=1.0
Type=Application
Name=L'Etabli
GenericName=Gestion d'encadrement
Comment=Application de gestion pour artisan encadreur
Exec=$INSTALL_DIR/$APPIMAGE_FILENAME
Icon=$ICON_DIR/letabli.png
Terminal=false
Categories=Office;Finance;
Keywords=encadrement;devis;facture;atelier;
StartupNotify=true
StartupWMClass=L'Etabli
DESKTOP

chmod +x "$DESKTOP_DIR/letabli.desktop"

# Rafraîchir la base des applications (LMDE/Gnome/XFCE)
update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true

echo ""
echo "============================================================"
echo "  L'Etabli installé avec succès !"
echo "============================================================"
echo ""
echo "  Lancer depuis le terminal :"
echo "    $INSTALL_DIR/$APPIMAGE_FILENAME"
echo ""
echo "  Ou cherchez 'L'Etabli' dans le menu des applications."
echo ""
echo "  Mise à jour future : lancer L'Etabli → menu Mises à jour"
echo "  (la vérification est automatique au démarrage)"
echo ""
