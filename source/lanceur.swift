import AppKit
import CoreGraphics

// Bouton Téléchargements pour le Dock.
// Fenêtre fermée, cachée derrière, réduite : le clic l'amène au premier plan.
// Fenêtre déjà tout devant : le clic la ferme.
//
// Pour réagir vite, l'application reste ouverte, invisible, après le premier clic :
// le Dock la prévient des clics suivants (applicationShouldHandleReopen) au lieu
// de la relancer. AppleScript ne sert qu'à fermer ; il est compilé une seule fois.

let dossier = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]

func code(_ s: String) -> FourCharCode { s.utf8.reduce(0) { $0 << 8 + FourCharCode($1) } }

// Numéro de la fenêtre tout devant à l'écran si elle appartient au Finder.
func fenetreFinderDevant() -> Int? {
    let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
    let liste = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []
    for f in liste {
        guard (f[kCGWindowLayer as String] as? Int) == 0,
              (f[kCGWindowAlpha as String] as? Double ?? 1) > 0,
              let b = f[kCGWindowBounds as String] as? [String: Double],
              (b["Width"] ?? 0) > 100, (b["Height"] ?? 0) > 100 else { continue }
        guard let pid = f[kCGWindowOwnerPID as String] as? pid_t,
              NSRunningApplication(processIdentifier: pid)?.bundleIdentifier == "com.apple.finder"
        else { return nil }
        return f[kCGWindowNumber as String] as? Int
    }
    return nil
}

final class Bouton: NSObject, NSApplicationDelegate {
    var derniereOuverture = Date.distantPast
    var veille: NSObjectProtocol?

    // Ferme la fenêtre numéro n si elle affiche Téléchargements. Renvoie 1 si c'est fait.
    lazy var script: NSAppleScript? = {
        let s = NSAppleScript(source: """
        on fermer(n)
            tell application "Finder"
                try
                    if ((target of Finder window id n) as alias as text) is ((path to downloads folder) as text) then
                        close Finder window id n
                        return 1
                    end if
                end try
                return 0
            end tell
        end fermer
        """)
        s?.compileAndReturnError(nil)
        return s
    }()

    func fermer(_ n: Int) -> Bool {
        let ev = NSAppleEventDescriptor(eventClass: code("ascr"), eventID: code("psbr"),
                                        targetDescriptor: nil, returnID: -1, transactionID: 0)
        let args = NSAppleEventDescriptor.list()
        args.insert(NSAppleEventDescriptor(int32: Int32(n)), at: 1)
        ev.setDescriptor(NSAppleEventDescriptor(string: "fermer"), forKeyword: code("snam"))
        ev.setDescriptor(args, forKeyword: code("----"))
        var err: NSDictionary?
        let r = script?.executeAppleEvent(ev, error: &err)
        return err == nil && r?.int32Value == 1
    }

    func clic() {
        // Double-clic par réflexe : le second clic ne doit pas refermer la fenêtre.
        if Date().timeIntervalSince(derniereOuverture) < 0.8 { return }
        if let n = fenetreFinderDevant(), fermer(n) {
            NSApp.hide(nil)   // rend la main à l'application précédente
            return
        }
        // Ouvre le dossier, ou ramène devant sa fenêtre cachée ou réduite.
        NSWorkspace.shared.open(dossier)
        derniereOuverture = Date()
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        veille = ProcessInfo.processInfo.beginActivity(
            options: .userInitiatedAllowingIdleSystemSleep, reason: "Répondre vite aux clics du Dock")
        clic()
        _ = script   // prêt pour la première fermeture
    }

    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows f: Bool) -> Bool {
        clic()
        return false
    }
}

let bouton = Bouton()
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.delegate = bouton
NSApplication.shared.run()
