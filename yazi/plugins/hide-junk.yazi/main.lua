-- Treats caches and the like as dotfiles: out of sight until you press `.`.
-- Yazi has no ignore option, and no official plugin for one. Which names count
-- as junk is set in init.lua, as Lua patterns.

local HIDDEN = 2 -- Yazi's own flag for a file whose name starts with a dot

local function hide(file)
	local c = file.cha
	return File {
		url = file.url,
		link_to = file.link_to,
		cha = Cha {
			kind = HIDDEN,
			mode = c.mode,
			len = c.len,
			atime = c.atime,
			btime = c.btime,
			ctime = c.ctime,
			mtime = c.mtime,
			dev = c.dev,
			uid = c.uid,
			gid = c.gid,
			nlink = c.nlink,
		},
	}
end

local function sweep(folder, patterns)
	local found, any = {}, false
	for _, file in ipairs(folder.files) do
		if not file.cha.is_hidden then
			for _, pattern in ipairs(patterns) do
				if file.name:find(pattern) then
					-- Under a name of its own, so that Yazi drops the visible entry.
					found[Path.os("junk:" .. file.name)], any = hide(file), true
					break
				end
			end
		end
	end
	if any then
		ya.emit("update_files", { op = fs.op("upsert", { url = folder.cwd, files = found }) })
	end
end

local function setup(_, patterns)
	-- Sent whenever a folder in any of the three panes is read or changes.
	ps.sub("load", function(body)
		local tab = cx.active
		for _, folder in pairs { tab.current, tab.parent or false, tab.preview.folder or false } do
			if folder and folder.cwd == body.url then
				sweep(folder, patterns)
			end
		end
	end)
end

return { setup = setup }
