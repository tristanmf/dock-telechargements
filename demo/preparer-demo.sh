#!/bin/bash
# Prépare un compte utilisateur « Démo » pour filmer le bouton :
# installe le bouton dans le Dock de ce compte et remplit son dossier
# Téléchargements de faux fichiers aux noms crédibles (contenu aléatoire).
# À lancer DANS le compte Démo, depuis une copie lisible par tous les comptes
# (par ex. /Users/Shared/demo-dock/dock-telechargements/demo/preparer-demo.sh).
set -e
ICI="$(cd "$(dirname "$0")" && pwd)"
bash "$ICI/../installer.sh" bleu
cd "$HOME/Downloads"
faux() { head -c $(( $2 * 1024 )) /dev/urandom > "$1"; }   # nom, taille en Ko
faux "Rapport-annuel-2026.pdf" 840
faux "Capture d'écran 2026-09-02 à 10.14.32.png" 312
faux "IMG_4821.jpeg" 2200
faux "Facture-septembre.pdf" 96
faux "Présentation-projet.key" 5400
faux "budget-previsionnel.xlsx" 48
faux "archive-photos.zip" 9800
faux "Notes-reunion.docx" 30
faux "podcast-episode-12.mp3" 3100
faux "Installer-1.4.dmg" 7600
i=0; for f in *; do touch -t "202608$(printf '%02d' $((20 + i % 9)))1$((i % 6))00" "$f"; i=$((i+1)); done
echo
echo "✓ Bouton installé et dossier Téléchargements rempli de faux fichiers."
echo "  Prochaine étape : Cmd + Maj + 5 pour enregistrer (dossier de sortie : /Users/Shared/demo-dock)."
