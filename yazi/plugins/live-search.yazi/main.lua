-- Live search in Yazi's normal "Search via fd:" panel: results update in
-- Yazi's own search view as you type, with ordered-subsequence (fzf-style)
-- matching. Enter opens the hovered result in Helix (plain path, so it works
-- with Helix's C-y chooser too); Esc cancels and returns to the start folder.

local start_cwd = ya.sync(function()
	local cwd = tostring(cx.active.current.cwd)
	return cwd:match("^search://.-//(.*)$") or cwd
end)

local result = ya.sync(function()
	local h = cx.active.current.hovered
	if not h then
		return nil
	end
	local url = tostring(h.url)
	if not url:match("^search://") then
		return nil
	end
	return tostring(h.url.path), h.cha and h.cha.is_dir or false
end)

local function fuzzy(query)
	local parts = {}
	for _, c in utf8.codes(query) do
		local ch = utf8.char(c)
		if ch ~= " " then
			if ch:match("[%^%$%(%)%%%.%[%]%*%+%-%?%{%}|%\\]") then
				ch = "\\" .. ch
			end
			parts[#parts + 1] = ch
		end
	end
	return table.concat(parts, ".*")
end

local function entry()
	local cwd = start_cwd()
	local input = ya.input {
		title = "Search via fd:",
		pos = { "top-center", y = 2, w = 50 },
		realtime = true,
		debounce = 0.1,
	}

	while true do
		local value, event = input:recv()
		if event == 2 then
			ya.emit("escape", { search = true })
			break
		elseif event == 1 then
			if value ~= "" then
				ya.emit("search_do", { fuzzy(value), via = "fd", ["in"] = cwd })
			end
			local path, is_dir = result()
			if path and not is_dir then
				ya.emit("open", { path })
			end
			break
		elseif event == 3 then
			if value == "" then
				ya.emit("escape", { search = true })
			else
				ya.emit("search_do", { fuzzy(value), via = "fd", ["in"] = cwd })
			end
		end
	end
end

return { entry = entry }
