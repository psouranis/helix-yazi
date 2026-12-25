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

-- Size and date in the file list (a "custom linemode" in Yazi's docs). A narrow
-- window shows only the size.
function Linemode:size_and_date()
	local size = self:size()
	if ui.area("current").w < 50 then
		return size
	end
	local time = math.floor(self._file.cha.mtime or 0)
	local format = os.date("%Y", time) == os.date("%Y") and "%d %b %H:%M" or "%d %b  %Y"
	local date = string.format("  %12s", time > 0 and os.date(format, time) or "")
	return ui.Line { size, ui.Span(date):fg(self._file.is_hovered and "#cdd6f4" or "#7f849c") }
end

-- Key hints at the top right. A narrow window shows fewer: the first ones stay.
local HINTS = {
	{ "F4", "keys" },
	{ "F2", "open file" },
	{ "S", "find text" },
	{ "Z", "projects" },
	{ "g l", "lazygit" },
	{ "!", "terminal" },
}
Header:children_add(function(self)
	local spans, room = {}, self._area.w * 0.6
	for _, hint in ipairs(HINTS) do
		local key, text = " " .. hint[1] .. " ", " " .. hint[2] .. "  "
		room = room - #key - #text
		if room < 0 then
			break
		end
		spans[#spans + 1] = ui.Span(key):fg("#cba6f7"):bg("#313244"):bold()
		spans[#spans + 1] = ui.Span(text):fg("#9399b2")
	end
	return ui.Line(spans)
end, 500, Header.RIGHT)
