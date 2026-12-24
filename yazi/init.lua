-- Official yazi-rs smart-enter option (from its README): with several files
-- selected, Enter opens them all in Helix instead of only the hovered one.
require("smart-enter"):setup { open_multi = true }

-- Official yazi-rs full-border plugin: rounded border around the whole UI.
require("full-border"):setup { set = "rounded" }

-- Official yazi-rs git plugin: show git status signs in the file list.
require("git"):setup { order = 1500 }

-- Local plugin: caches and the like count as hidden files (`.` shows them).
-- Lua patterns; the `ignore` file has the same list for Helix, fd and rg.
require("hide-junk"):setup { "^__pycache__$", "%.py[co]$", "%.egg%-info$", "^node_modules$" }

-- Official yazi-rs mime-ext plugin: faster MIME detection by extension.
require("mime-ext"):setup()
