-- Full capture: maximum fidelity + manifest + live progress.

local REPO = "https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/"
local synsaveinstance = assert(loadstring(game:HttpGet(REPO .. "saveinstance.luau", true), "saveinstance"))()

local file = synsaveinstance({
	Preset = "ultra",
	Manifest = true,
	VerboseLog = true,
	ShowStatus = true,
	MaxInstances = 250000, -- safety valve; remove for unlimited
	OnProgress = function(info)
		if info.stage == "writing" and info.fraction then
			print(("writing %d%%"):format(info.fraction * 100))
		else
			print(("[%s] %s"):format(info.stage, info.detail or ""))
		end
	end,
})

print("saved:", file)
print("manifest:", tostring(file) .. ".manifest.json")
