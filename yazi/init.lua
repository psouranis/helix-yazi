-- Official yazi-rs smart-enter option (from its README): with several files
-- selected, Enter opens them all in Helix instead of only the hovered one.
require("smart-enter"):setup { open_multi = true }

-- Official yazi-rs full-border plugin: rounded border around the whole UI.
require("full-border"):setup { set = "rounded" }

-- Official yazi-rs git plugin: show git status signs in the file list.
require("git"):setup { order = 1500 }

-- Official yazi-rs toggle-pane plugin: start without the parent folder on the
-- left, so that opening a folder just fills the same list. C-l shows it.
require("toggle-pane"):entry("min-parent")

-- Local plugin: caches and the like count as hidden files (`.` shows them).
-- Lua patterns; the `ignore` file has the same list for Helix, fd and rg.
require("hide-junk"):setup { "^__pycache__$", "%.py[co]$", "%.egg%-info$", "^node_modules$" }

-- Local plugin: remembers the Git projects you enter (R lists them).
require("recent"):setup()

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
	return ui.Line { size, self._file.is_hovered and date or ui.Span(date):style(th.status.perm_sep) }
end

-- The path at the top left, with the open folder's name standing out.
function Header:cwd()
	local max = self._area.w - self._right_width
	if max <= 0 then
		return ""
	end
	local path = ya.readable_path(tostring(self._current.cwd)) .. self:flags()
	path = ui.truncate(path, { max = max, rtl = true })
	local parents, name = path:match("^(.*/)(.+)$")
	return ui.Line {
		ui.Span(parents or ""):style(th.status.perm_sep),
		ui.Span(name or path):style(th.mgr.cwd),
	}
end

-- Key hints at the top right. A narrow window shows fewer: the first ones stay.
local HINTS = {
	{ "F4", "keys" },
	{ "F2", "open file" },
	{ "S", "find text" },
	{ "R", "projects" },
	{ "F3", "themes" },
	{ "g l", "lazygit" },
	{ "!", "terminal" },
}
if ya.target_os() == "linux" then -- like the key itself (keymap.toml)
	table.insert(HINTS, 2, { "e", "Helix window" })
end
Header:children_add(function(self)
	local spans, room = {}, self._area.w * 0.6
	for _, hint in ipairs(HINTS) do
		local key, text = " " .. hint[1] .. " ", " " .. hint[2] .. "  "
		room = room - #key - #text
		if room < 0 then
			break
		end
		spans[#spans + 1] = ui.Span(key):style(th.mode.normal_alt):bold()
		spans[#spans + 1] = ui.Span(text):style(th.status.perm_sep)
	end
	return ui.Line(spans)
end, 500, Header.RIGHT)

-- In the window of its own (linux/yazi.desktop), the edges get the theme's
-- background, by the terminal's own code for it (OSC 11). Not in other
-- terminals: there the colour would stay after Yazi quits.
if os.getenv("YAZI_WINDOW") then
	local current
	Header:children_add(function()
		local bg = th.app.overall:raw().bg
		if bg and bg ~= current then
			current = bg
			local tty = io.open("/dev/tty", "w")
			if tty then
				tty:write("\27]11;" .. bg .. "\27\\")
				tty:close()
			end
		end
		return ""
	end, 500, Header.LEFT)
end
