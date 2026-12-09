-- Scripts only: ideal for archiving source trees.

local REPO = "https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/"
local synsaveinstance = assert(loadstring(game:HttpGet(REPO .. "saveinstance.luau", true), "saveinstance"))()

print("saved:", synsaveinstance({
	Preset = "scripts",
	Decompile = true,
	DecompileTimeout = 20,
	SaveBytecode = true,
	Manifest = true,
}))
