-- Quick: minimal structural dump of the current place.
-- Works standalone; no loader needed.

local REPO = "https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/"
local synsaveinstance = assert(loadstring(game:HttpGet(REPO .. "saveinstance.luau", true), "saveinstance"))()

print("saved:", synsaveinstance({
	Preset = "minimal",
	Binary = true,
	ShowStatus = true,
}))
