--[[
	UniversalSynSaveInstance — Enhanced Loader (v2.0.0)
	https://github.com/sasahussein01/UniversalSynSaveInstance

	Loads the enhanced `saveinstance.luau` from the repository (with mirror
	fallback, retry/backoff and a rotating local cache), then starts a save.

	Usage:
		Paste this whole file into your executor and run it.
		To customise, edit the `Options` table near the bottom.

	Credit (required by the license):
		UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw
]]

local Config = {
	-- Canonical source (Enhanced Edition)
	RepoURL = "https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/",
	-- Tried in order when the canonical source fails
	Mirrors = {
		"https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/",
		"https://cdn.jsdelivr.net/gh/sasahussein01/UniversalSynSaveInstance@main/",
		"https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/",
	},
	Target = "saveinstance",
	Extension = ".luau",
	CacheFolder = "ussi_cache/",
	CacheKeep = 3,
	Attempts = 3,
	Backoff = 0.6,
	Notify = true,
}

local CachePath = Config.CacheFolder .. Config.Target .. Config.Extension
local ArchiveFolder = Config.CacheFolder .. "archive/"

local function log(...)
	print("[USSI-Loader]", ...)
end

local function notify(title, text)
	if not Config.Notify then
		return
	end
	pcall(function()
		local StarterGui = game:GetService("StarterGui")
		StarterGui:SetCore("SendNotification", {
			Title = title,
			Text = text,
			Duration = 6,
			Icon = "rbxassetid://9072920609",
		})
	end)
end

local function joinURL(base, name)
	base = tostring(base)
	if string.sub(base, -1) ~= "/" then
		base ..= "/"
	end
	return base .. name
end

-- FNV-1a 32-bit: stable fingerprint for archive names / change detection.
local function fingerprint(src)
	local hash = 2166136261
	for i = 1, #src do
		hash = bit32.bxor(hash, string.byte(src, i))
		hash = bit32.band(hash * 16777619, 0xFFFFFFFF)
	end
	return string.format("%08x", hash)
end

local function compile(src)
	if not src or src == "" then
		return nil, "empty response"
	end
	local fn, err = loadstring(src, Config.Target)
	if not fn then
		return nil, "compile error: " .. tostring(err)
	end
	return fn
end

local function httpGet(url)
	local ok, body = pcall(game.HttpGet, game, url, true)
	if not ok then
		return nil, tostring(body)
	end
	return body
end

local function readFile(path)
	local ok, data = pcall(readfile, path)
	if ok then
		return data
	end
	return nil
end

local function writeFile(path, data)
	local ok, err = pcall(writefile, path, data)
	return ok, err
end

local function fileTime(path)
	if getfilemtime then
		local ok, t = pcall(getfilemtime, path)
		if ok and type(t) == "number" then
			return t
		end
	end
	return nil
end

local function rotateArchive(src)
	if not (writefile and makefolder and listfiles and delfile) then
		return
	end
	pcall(makefolder, ArchiveFolder)
	local archivePath = ArchiveFolder .. fingerprint(src) .. Config.Extension
	if readFile(archivePath) == src then
		return
	end
	writeFile(archivePath, src)

	local ok, files = pcall(listfiles, ArchiveFolder)
	if not ok or type(files) ~= "table" or #files <= Config.CacheKeep then
		return
	end

	local entries = {}
	for _, path in ipairs(files) do
		if path ~= archivePath then
			entries[#entries + 1] = { path = path, time = fileTime(path) or 0 }
		end
	end
	table.sort(entries, function(a, b)
		if a.time == b.time then
			return a.path < b.path
		end
		return a.time < b.time
	end)

	local excess = #files - Config.CacheKeep
	for i = 1, math.min(excess, #entries) do
		pcall(delfile, entries[i].path)
	end
end

local function saveCache(src)
	if not writefile then
		return
	end
	pcall(makefolder, Config.CacheFolder)
	writeFile(CachePath, src)
	rotateArchive(src)
end

local function describeAttempts(attempts)
	local lines = {}
	for i, message in ipairs(attempts) do
		lines[i] = (" %d) %s"):format(i, message)
	end
	return table.concat(lines, "\n")
end

local function resolveSource()
	local attempts = {}
	local mirrors, seen = {}, {}
	for _, base in ipairs(Config.Mirrors) do
		if base and not seen[base] then
			seen[base] = true
			mirrors[#mirrors + 1] = base
		end
	end
	if not seen[Config.RepoURL] then
		table.insert(mirrors, 1, Config.RepoURL)
	end

	for mirrorIndex, base in ipairs(mirrors) do
		local url = joinURL(base, Config.Target .. Config.Extension)
		for attempt = 1, Config.Attempts do
			local body, httpErr = httpGet(url)
			if body then
				local fn, compileErr = compile(body)
				if fn then
					log(("loaded %s (mirror %d, attempt %d, %d bytes)"):format(url, mirrorIndex, attempt, #body))
					saveCache(body)
					return fn, url
				end
				table.insert(attempts, url .. " -> " .. tostring(compileErr))
			else
				table.insert(attempts, url .. " -> " .. tostring(httpErr))
			end
			if attempt < Config.Attempts then
				task.wait(Config.Backoff * attempt)
			end
		end
	end

	-- Offline fallback: last successful cache.
	local cached = readFile(CachePath)
	if cached then
		local fn, compileErr = compile(cached)
		if fn then
			log("network failed, using cached build")
			notify("USSI", "Network failed - using cached build")
			return fn, "cache"
		end
		table.insert(attempts, "cache -> " .. tostring(compileErr))
	end

	return nil, describeAttempts(attempts)
end

local fn, originOrError = resolveSource()
if not fn then
	local text = "Failed to load UniversalSynSaveInstance\n" .. tostring(originOrError)
	warn(text)
	notify("SAVEINSTANCE ERROR", "Failed to load - check F9 console")
	error(text, 0)
end

local synsaveinstance = fn()

-- Public helper: presets and option builder, available after the loader runs.
local Presets = {
	minimal = {
		Binary = true,
		Decompile = false,
		SaveBytecode = false,
		ReadMe = false,
	},
	scripts = {
		mode = "scripts",
		Decompile = true,
		IsolatePlayers = true,
	},
	full = {
		NilInstances = true,
		SaveNotCreatable = true,
		IsolatePlayers = true,
		IsolateStarterPlayer = true,
		SavePlayerCharacters = true,
		Decompile = true,
		Manifest = true,
	},
	ultra = {
		NilInstances = true,
		SaveNotCreatable = true,
		IsolatePlayers = true,
		IsolateStarterPlayer = true,
		SavePlayerCharacters = true,
		DeepScan = true,
		IgnoreDefaultProperties = false,
		IgnoreSpecialProperties = false,
		SaveBytecode = true,
		Manifest = true,
		Decompile = true,
	},
	compatible = {
		-- Official XML output: opens in Studio and in third-party readers.
		Binary = false,
		CompressionMode = false,
		NilInstances = true,
		SaveNotCreatable = true,
		IsolatePlayers = true,
		IsolateStarterPlayer = true,
		SavePlayerCharacters = true,
		DeepScan = true,
		IgnoreDefaultProperties = false,
		IgnoreSpecialProperties = false,
		SaveBytecode = true,
		Manifest = true,
		Decompile = true,
	},
}

local function buildOptions(preset, overrides)
	local result = {}
	local base = Presets[preset or "full"]
	if base then
		for key, value in pairs(base) do
			result[key] = value
		end
	end
	if overrides then
		for key, value in pairs(overrides) do
			result[key] = value
		end
	end
	return result
end

local LoaderAPI = {
	version = "2.0.1-ultra",
	origin = originOrError,
	presets = Presets,
	buildOptions = buildOptions,
	run = function(options)
		return synsaveinstance(options or buildOptions("compatible"))
	end,
}

local env = (getgenv and getgenv()) or _G
env.USSI_Loader = LoaderAPI

-- ---------------------------------------------------------------------------
-- Save settings (Enhanced Edition defaults)
-- ---------------------------------------------------------------------------
-- `compatible` = official XML, maximum fidelity. Use "ultra" for smaller
-- binary output when you only open the file in official Roblox Studio.
local Options = buildOptions("compatible", {
	-- Output
	Binary = false, -- XML opens everywhere (Rustudio, Rojo, ...); set true with Preset="ultra" for rbxl
	CompressionMode = false, -- XML is not compressed; ignored for XML
	CompressionLevel = 9,
	FilePath = false, -- set e.g. "MyPlace.rbxlx" to force a name
	Manifest = true, -- writes <file>.manifest.json beside the save

	-- Scripts
	Decompile = true,
	DecompileTimeout = 15,
	SaveBytecode = true,

	-- Experience
	ShowStatus = true,
	ReadMe = true,
	AntiIdle = true,

	-- Reliability
	SafeMode = false, -- true = disconnects you from the game (best stability)
	VerboseLog = false, -- true -> ussi_cache/saveinstance_last.log
	VerifyOutput = true, -- size check after writing (needs getfilesize)

	-- Safety valve: abort cleanly instead of OOM-ing on huge places.
	MaxInstances = false,

	-- Live progress events, e.g.:
	-- OnProgress = function(info) print(info.stage, info.fraction, info.rate, info.eta) end,
})

log(("starting save (preset=compatible, origin=%s)"):format(tostring(originOrError)))
synsaveinstance(Options)
