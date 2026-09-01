#!/bin/sh
# Repli utilisé quand swiftc n'est pas disponible : même logique, via osascript.
n=$(/usr/bin/osascript <<'AS' 2>/dev/null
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
AS
)
[ "${n:-0}" = "0" ] && exec /usr/bin/open "$HOME/Downloads"
exit 0
