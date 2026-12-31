#!/bin/bash
# Bouton Téléchargements pour le Dock — installation / désinstallation.
#
#   ./installer.sh              installe avec l'icône bleue
#   ./installer.sh sombre       installe avec l'icône sombre (ou : nuage)
#   ./installer.sh --desinstaller
#
# Construit l'application dans ~/Applications, l'ajoute au Dock, redémarre le Dock.
set -euo pipefail

ICI="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/Applications/Téléchargements.app"
URL_APP="file://$(printf '%s' "$APP" | sed 's/é/%C3%A9/g')/"
ICONE="${1:-bleu}"

retirer_du_dock() {
  local tmp="/tmp/dock-telechargements-$$.plist" i=0 url
  defaults export com.apple.dock "$tmp"
  while /usr/libexec/PlistBuddy -c "Print :persistent-apps:$i" "$tmp" >/dev/null 2>&1; do i=$((i+1)); done
  local n=$i; local modif=0
  for ((i=n-1; i>=0; i--)); do
    url=$(/usr/libexec/PlistBuddy -c "Print :persistent-apps:$i:tile-data:file-data:_CFURLString" "$tmp" 2>/dev/null || true)
    case "$url" in *chargements.app*) /usr/libexec/PlistBuddy -c "Delete :persistent-apps:$i" "$tmp"; modif=1;; esac
  done
  [ "$modif" = 1 ] && defaults import com.apple.dock "$tmp"
  rm -f "$tmp"
}

# L'application reste ouverte en arrière-plan : la quitter avant de la remplacer ou de la retirer.
quitter() { pkill -u "$(id -u)" -x Telechargements 2>/dev/null || true; }

if [ "$ICONE" = "--desinstaller" ]; then
  quitter
  retirer_du_dock
  rm -rf "$APP"
  killall Dock 2>/dev/null || true
  echo "Désinstallé : application supprimée et retirée du Dock."
  exit 0
fi

case "$ICONE" in bleu|sombre|nuage) ;; *) echo "Icône inconnue : $ICONE (choix : bleu, sombre, nuage)"; exit 1;; esac

echo "→ Construction de l'application…"
quitter
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$ICI/icones/$ICONE.icns" "$APP/Contents/Resources/applet.icns"
cp "$ICI/icones/"*.icns "$APP/Contents/Resources/"
cp "$ICI/source/lanceur.swift" "$APP/Contents/Resources/"

if command -v swiftc >/dev/null 2>&1 && swiftc -O -o "$APP/Contents/MacOS/Telechargements" "$ICI/source/lanceur.swift" 2>/dev/null; then
  echo "   binaire natif compilé (swiftc)"
else
  cp "$ICI/source/lanceur.sh" "$APP/Contents/MacOS/Telechargements"
  chmod +x "$APP/Contents/MacOS/Telechargements"
  echo "   swiftc absent : variante script installée (un peu plus lente ; pour la version rapide : xcode-select --install)"
fi

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
 <key>CFBundleName</key><string>Téléchargements</string>
 <key>CFBundleDisplayName</key><string>Téléchargements</string>
 <key>CFBundleIdentifier</key><string>fr.tmf.ouvrir-telechargements</string>
 <key>CFBundleVersion</key><string>1</string>
 <key>CFBundleShortVersionString</key><string>1.0</string>
 <key>CFBundlePackageType</key><string>APPL</string>
 <key>CFBundleExecutable</key><string>Telechargements</string>
 <key>CFBundleIconFile</key><string>applet</string>
 <key>LSUIElement</key><true/>
 <key>LSMinimumSystemVersion</key><string>12.0</string>
 <key>NSAppleEventsUsageDescription</key><string>Pour ouvrir ou fermer la fenêtre du dossier Téléchargements dans le Finder.</string>
</dict></plist>
PLIST

codesign --force --sign - "$APP" >/dev/null 2>&1 || true
touch "$APP"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP" >/dev/null 2>&1 || true

echo "→ Ajout au Dock…"
retirer_du_dock
defaults write com.apple.dock persistent-apps -array-add "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$URL_APP</string><key>_CFURLStringType</key><integer>15</integer></dict></dict><key>tile-type</key><string>file-tile</string></dict>"
killall Dock 2>/dev/null || true

echo "✓ Installé : $APP"
echo "  Un clic ouvre le dossier Téléchargements, un second clic le referme."
echo "  Au premier clic, macOS demandera l'autorisation de contrôler le Finder : répondre Autoriser."
echo "  Pour retirer l'ancienne pile Téléchargements : clic droit dessus → Options → Supprimer du Dock."
