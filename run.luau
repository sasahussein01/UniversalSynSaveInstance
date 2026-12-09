-- UniversalSynSaveInstance - Clean Map Edition
-- One-line runner: paste & run inside any experience.
-- Credit (AGPL-3.0): UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw
--
-- What it does: saves a literal copy of the whole game into your executor
-- workspace with every visible client script decompiled. Player runtime state
-- is never captured: Player, PlayerGui, PlayerScripts, Backpack and StarterGear
-- are skipped, so tools/GUIs you bought in-game cannot leak into the copy.

local SOURCES = {
	"https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/saveinstance.luau",
	"https://cdn.jsdelivr.net/gh/sasahussein01/UniversalSynSaveInstance@main/saveinstance.luau",
}
local FOLDER = "ussi_cache/"
local CACHE = FOLDER .. "saveinstance.luau"

local function notify(title, text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = title,
			Text = text,
			Duration = 6,
			Icon = "rbxassetid://9072920609",
		})
	end)
end

local core, origin
for _, url in ipairs(SOURCES) do
	local ok, src = pcall(game.HttpGet, game, url, true)
	if ok and type(src) == "string" and src ~= "" then
		local fn = loadstring(src, "saveinstance")
		if fn then
			core, origin = src, url
			break
		end
	end
end

if not core then
	local ok, cached = pcall(readfile, CACHE)
	if ok and type(cached) == "string" and cached ~= "" then
		core, origin = cached, "cache"
	end
end

if not core then
	notify("SAVEINSTANCE ERROR", "Failed to load - check F9 console")
	error("[USSI] Failed to load saveinstance.luau", 0)
end

task.spawn(function()
	pcall(makefolder, FOLDER)
	pcall(writefile, CACHE, core)
end)

print("[USSI] engine loaded from " .. tostring(origin))
local synsaveinstance = assert(loadstring(core, "saveinstance"))()

local file = synsaveinstance({
	-- "map" = clean literal map: whole game, official XML, every script
	-- decompiled, no player inventory/GUI. Use "publish" instead to also
	-- disable scripts and loading GUIs so the file cannot hang when published.
	Preset = "map",
})

notify("USSI", "Saved: " .. tostring(file))
print("[USSI] saved: " .. tostring(file))
