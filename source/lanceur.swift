import AppKit
import Foundation

// Bouton Téléchargements pour le Dock.
// 1er clic : ouvre le dossier Téléchargements dans une fenêtre du Finder.
// 2e clic  : ferme la ou les fenêtres du Finder qui affichent ce dossier.
//
// La vérification et la fermeture passent par AppleScript (Apple Events vers
// le Finder). L'ouverture passe par NSWorkspace, nettement plus rapide.

let dossier = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]

let script = """
tell application "Finder"
    if (count of Finder windows) is 0 then return 0
    set cible to (path to downloads folder) as text
    set cibles to target of every Finder window
    set fermees to 0
    repeat with i from (count of cibles) to 1 by -1
        try
            if ((item i of cibles) as alias as text) is cible then
                close Finder window i
                set fermees to fermees + 1
            end if
        end try
    end repeat
    return fermees
end tell
"""

var err: NSDictionary?
let resultat = NSAppleScript(source: script)?.executeAndReturnError(&err)
let fermees = (err == nil) ? (resultat?.int32Value ?? 0) : 0
// Aucune fenêtre fermée (ou Apple Events refusés) : on ouvre le dossier.
if fermees == 0 {
    NSWorkspace.shared.open(dossier)
}
