-- In-executor smoke test. No Roblox Studio and no network needed.
--
-- 1. Place saveinstance.luau in your executor workspace (next to this file).
-- 2. Run this script. It performs an in-memory save of an empty Folder via
--    Callback and asserts the core contract: loader returns a function,
--    options parse, progress events fire, data is produced.

local ok, src = pcall(readfile, "saveinstance.luau")
assert(ok and src and src ~= "", "saveinstance.luau must exist in the workspace")

local synsaveinstance = assert(loadstring(src, "saveinstance"))()

local events = {}
local saved

synsaveinstance({
	Object = Instance.new("Folder"),
	Preset = "minimal",
	Manifest = true, -- accepted but skipped for Callback saves
	ShowStatus = false,
	ReadMe = false,
	Decompile = false,
	OnProgress = function(info)
		assert(type(info) == "table", "progress info must be a table")
		assert(type(info.stage) == "string", "progress stage must be a string")
		events[#events + 1] = info.stage
	end,
	Callback = function(data, chunks)
		saved = { data = data, chunks = chunks }
	end,
})

assert(saved ~= nil, "Callback did not run")
assert(type(saved.data) == "string" and #saved.data > 0, "empty output")
assert(type(saved.chunks) == "table" and #saved.chunks > 0, "no chunks produced")
assert(events[1] == "start", "first event must be 'start', got " .. tostring(events[1]))
assert(events[#events] == "done", "last event must be 'done', got " .. tostring(events[#events]))

print(("SMOKE PASS: %d bytes, %d chunks, events: %s"):format(
	#saved.data,
	#saved.chunks,
	table.concat(events, ",")
))
