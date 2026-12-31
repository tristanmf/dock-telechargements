# Bouton Téléchargements pour le Dock

![macOS 12+](https://img.shields.io/badge/macOS-12%2B%20(test%C3%A9%2026)-111111?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-natif-F05138?logo=swift&logoColor=white)
![Installation en une commande](https://img.shields.io/badge/installation-une%20commande-2EA043)
![Construit avec Claude](https://img.shields.io/badge/construit%20avec-Claude-8A5CF6)
![Licence MIT](https://img.shields.io/badge/licence-MIT-0A7BBB)

Un vrai bouton « Téléchargements » dans le Dock de macOS : **un clic ouvre le dossier dans une fenêtre du Finder, toujours au premier plan ; un second clic la referme.** Fini la « pile » qui se déploie en grille, où l'on ne peut que cliquer sur un fichier sans pouvoir le sélectionner, le déplacer ou le renommer.

![Démo : la pile qui se déploie, puis le bouton qui ouvre et referme la fenêtre](demo/demo.gif)

*Avant : la pile se déploie en éventail. Après : un clic ouvre la fenêtre, un clic la referme.*

Trois icônes au choix : ![bleue](icones/apercu-bleu.png) ![sombre](icones/apercu-sombre.png) ![nuage](icones/apercu-nuage.png)

Créé par **[Tristan Mendès France](https://tristan.pro)**, qui en avait assez de la pile du Dock, et publié en open source. **Point important : je ne suis pas développeur.** Je n'ai pas écrit ce code à la main : j'ai **décrit mon agacement à une IA** ([Claude Code](https://claude.com/claude-code)) un soir, et elle a écrit, testé et corrigé l'outil au fil de mes retours, pièges de macOS 26 compris. Ce dépôt est autant un outil qu'une petite démonstration : on peut se fabriquer ce qui manque en le racontant.

---

## Le problème

Quand on glisse le dossier Téléchargements dans le Dock, macOS en fait une *pile* (stack). Un clic dessus n'ouvre pas le dossier : il déploie un aperçu (éventail, grille ou liste) dans lequel on ne peut que lancer un élément. Pour sélectionner plusieurs fichiers, les glisser ailleurs ou les renommer, il faut passer par le Finder de toute façon. Et il n'existe aucun réglage pour qu'un clic simple ouvre directement la fenêtre.

## La solution

Une minuscule application macOS, sans interface, qui se met dans le Dock à la place de la pile :

- **1er clic** : ouvre `~/Downloads` dans une fenêtre du Finder, au premier plan.
- **Fenêtre cachée derrière une autre, ou réduite** : le clic la ramène devant.
- **Fenêtre déjà tout devant** : le clic la ferme. Un double-clic par réflexe ne la referme pas.
- Pas de rebond de l'icône, pas de fenêtre parasite. Après le premier clic, l'application reste ouverte, invisible (environ 30 Mo de mémoire), pour répondre plus vite aux suivants.
- Trois icônes au choix : bleue (style système), sombre, nuage.

Mesuré sur un Mac mini (macOS 27) : fenêtre devant en 0,35 s environ, fermée en 0,45 s environ, animation du Finder comprise.

## Installation

Testé sur macOS 26 (Tahoe), Apple Silicon. Devrait fonctionner à partir de macOS 12.

```bash
git clone https://github.com/tristanmf/dock-telechargements.git
cd dock-telechargements
./installer.sh
```

Pour une autre icône : `./installer.sh sombre` ou `./installer.sh nuage`.

Le script :

1. construit l'application dans `~/Applications/Téléchargements.app` ;
2. la compile en binaire natif si les outils en ligne de commande d'Apple sont présents (`xcode-select --install`), sinon installe une variante en script, un peu plus lente mais équivalente ;
3. l'ajoute au Dock et redémarre le Dock.

Il reste deux gestes à faire soi-même :

- **Au premier clic**, macOS demande « Téléchargements souhaite contrôler le Finder » : répondre **Autoriser**. C'est ce qui permet de savoir si la fenêtre est déjà ouverte et de la fermer. En cas de refus, le bouton ouvre toujours le dossier, mais ne le referme plus.
- **Retirer l'ancienne pile** : clic droit dessus → Options → Supprimer du Dock. Puis glisser la nouvelle icône où l'on veut (à droite près de la Corbeille, par exemple).

## Désinstallation

```bash
./installer.sh --desinstaller
```

Supprime l'application et son entrée dans le Dock. L'autorisation accordée dans Réglages Système → Confidentialité et sécurité → Automatisation peut être retirée à la main.

## Comment ça marche

- `source/lanceur.swift` : le programme. Il regarde quelle fenêtre est tout devant à l'écran ; si c'est celle du dossier Téléchargements, il la ferme par AppleScript. Sinon il l'ouvre, ou la ramène devant, par `NSWorkspace`, bien plus rapide qu'un `open` AppleScript.
- `source/lanceur.sh` : la même logique en script shell + `osascript`, utilisée quand `swiftc` n'est pas disponible.
- `icones/` : les trois icônes en SVG (source) et en `.icns` (installées). Elles remplissent tout le cadre et n'ont pas d'ombre, sinon macOS 26 les pose sur une tuile blanche.
- `installer.sh` : construit le bundle, écrit son `Info.plist` (`LSUIElement` pour ne pas apparaître dans le Dock ni rebondir), le signe en local, et modifie la liste `persistent-apps` du Dock.

Quelques pièges rencontrés en chemin, pour qui voudrait adapter :

- Une applet créée avec `osacompile` embarque un catalogue `Assets.car` qui impose l'icône par défaut sur macOS 26 ; un bundle écrit à la main avec `CFBundleIconFile` évite le problème.
- Dans un programme compilé, la boucle AppleScript `repeat with w in (every Finder window)` ne trouve rien ; il faut récupérer la liste d'abord et itérer par index.
- Changer le `CFBundleIdentifier` fait redemander l'autorisation Automatisation.

## Adapter à un autre dossier

Dans `source/lanceur.swift` et `source/lanceur.sh`, remplacer `downloadsDirectory` / `path to downloads folder` / `$HOME/Downloads` par le dossier voulu, puis relancer `./installer.sh`.

## Licence

MIT. Fait par Tristan Mendès France avec Claude Code. Les retours et améliorations sont bienvenus dans les issues.

---

### In English

A tiny macOS app that replaces the Downloads *stack* in the Dock with a real button: one click opens the folder in a Finder window (or brings it back to the front), a second click closes it. No bounce, no leftover window. Clone, run `./installer.sh` (optionally `sombre` or `nuage` for another icon), allow the app to control Finder when asked, remove the old stack from the Dock. `./installer.sh --desinstaller` removes everything. MIT licensed.
