#!/bin/sh
# Repli utilisé quand swiftc n'est pas disponible : même logique, via osascript.
# Ferme la fenêtre seulement si le Finder est devant et qu'elle est sa première fenêtre.
n=$(/usr/bin/osascript <<'AS' 2>/dev/null
tell application "Finder"
    if (count of Finder windows) is 0 then return 0
    if not frontmost then return 0
    if ((target of Finder window 1) as alias as text) is ((path to downloads folder) as text) then
        close Finder window 1
        return 1
    end if
    return 0
end tell
AS
)
[ "${n:-0}" = "0" ] && exec /usr/bin/open "$HOME/Downloads"
exit 0
