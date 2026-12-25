#!/bin/sh
# Open files in Helix in a new Ghostty window: `e` in Yazi, which stays open.

if [ "$(uname -s)" = Darwin ]; then
    # Ghostty's AppleScript (1.3 or newer) opens it in the Ghostty that is
    # running. The command is typed into a shell, which knows where Helix is;
    # given as `command`, the window would stay after Helix quits.
    exec osascript - "$PWD" "$@" <<'END'
on run argv
    set typed to " exec hx"
    repeat with i from 2 to count of argv
        set typed to typed & " " & quoted form of (item i of argv)
    end repeat
    set startFolder to item 1 of argv
    tell application "Ghostty"
        set cfg to new surface configuration
        set initial working directory of cfg to startFolder
        set initial input of cfg to typed & linefeed
        new window with configuration cfg
    end tell
end run
END
fi

# YAZI_WINDOW is only for Yazi's own window (init.lua).
unset YAZI_WINDOW
exec ghostty --window-width=140 --window-height=50 -e hx "$@"
