-- Recent projects, like "Open Recent" in VS Code: a Git project you enter goes
-- to the top of a list. `R` picks one, and the window from the app menu opens
-- the latest (linux/yazi.desktop). Yazi has no such list: its `Z` knows folders,
-- by how often you go there.

local STATE = (os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state") .. "/yazi"
local FILE = STATE .. "/recent-projects"
local MAX = 30

local function read()
	local list, file = {}, io.open(FILE)
	if file then
		for line in file:lines() do
			list[#list + 1] = line
		end
		file:close()
	end
	return list
end

local function lines(command, args)
	local output = Command(command):arg(args):output()
	local list = {}
	for line in (output and output.status.success and output.stdout or ""):gmatch("[^\n]+") do
		list[#list + 1] = line
	end
	return list
end

local function record(folder)
	local project = lines("git", { "-C", folder, "rev-parse", "--show-toplevel" })[1]
	local list = read()
	if not project or project == list[1] then
		return
	end
	local new = { project }
	for _, old in ipairs(list) do
		if old ~= project and #new < MAX then
			new[#new + 1] = old
		end
	end
	Command("mkdir"):arg({ "-p", STATE }):status()
	local file = io.open(FILE .. ".new", "w")
	if file then
		file:write(table.concat(new, "\n") .. "\n")
		file:close()
		os.rename(FILE .. ".new", FILE)
	end
end

local here = ya.sync(function() return tostring(cx.active.current.cwd) .. "/" end)

-- The recent ones first, then the other Git projects that zoxide knows from the
-- shell. As "name, folder it is in, full path", without those that are gone and
-- the one that is open.
local function projects()
	local list, home, cwd = {}, os.getenv("HOME"), here()
	local paths, seen = read(), {}
	for _, path in ipairs(lines("zoxide", { "query", "-l" })) do
		if not path:find("/.", 1, true) then
			paths[#paths + 1] = path
		end
	end
	for _, path in ipairs(paths) do
		if not seen[path] then
			seen[path] = true
			if cwd:sub(1, #path + 1) ~= path .. "/" and fs.cha(Url(path .. "/.git")) then
				local parent, name = path:match("^(.*)/([^/]+)$")
				if parent:sub(1, #home) == home then
					parent = "~" .. parent:sub(#home + 1)
				end
				list[#list + 1] = string.format("%-28s\t%s\t%s", name, parent, path)
			end
		end
	end
	return list
end

local function setup()
	ps.sub("cd", function()
		local folder = tostring(cx.active.current.cwd)
		if folder:sub(1, 1) == "/" then
			ya.async(function() record(folder) end)
		end
	end)
end

local function entry()
	local list = projects()
	if #list == 0 then
		return ya.notify { title = "Recent projects", content = "None yet: open a Git project first.", timeout = 4 }
	end

	local permit = ui.hide()
	local child = Command("fzf")
		:arg({
			"--delimiter=\t",
			"--with-nth=1,2",
			"--no-sort",
			"--layout=reverse",
			"--border",
			"--border-label= Recent projects ",
			"--info=inline",
			"--preview=git -C {3} -c color.ui=always log --oneline -8; echo; ls -Cp {3}",
			"--preview-window=down,45%",
		})
		:stdin(Command.PIPED)
		:stdout(Command.PIPED)
		:spawn()
	local output
	if child then
		child:write_all(table.concat(list, "\n"))
		child:flush()
		output = child:wait_with_output()
	end
	permit:drop()

	local path = output and output.stdout:match("\t([^\t\n]+)\n?$")
	if path then
		ya.emit("cd", { path, raw = true })
	end
end

return { setup = setup, entry = entry }
