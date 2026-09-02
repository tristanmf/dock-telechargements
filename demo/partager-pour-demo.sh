#!/bin/bash
# À lancer depuis le compte principal : copie l'outil dans le dossier partagé
# du Mac pour qu'un compte « Démo » puisse l'installer sans rien télécharger.
set -e
ICI="$(cd "$(dirname "$0")/.." && pwd)"
D=/Users/Shared/demo-dock
rm -rf "$D"; mkdir -p "$D"
cp -R "$ICI" "$D/dock-telechargements"
chmod -R a+rX "$D"
echo "✓ Copié dans $D"
echo "  Dans le compte Démo, lancer :"
echo "  bash /Users/Shared/demo-dock/dock-telechargements/demo/preparer-demo.sh"
