-- Save to memory via Callback and inspect the manifest data yourself.

local REPO = "https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/"
local synsaveinstance = assert(loadstring(game:HttpGet(REPO .. "saveinstance.luau", true), "saveinstance"))()

local events = {}

synsaveinstance({
	Preset = "full",
	Manifest = false, -- no file, so no manifest sidecar
	ShowStatus = false,
	ReadMe = false,
	OnProgress = function(info)
		events[#events + 1] = info.stage
	end,
	Callback = function(data, chunks)
		print(("callback: %d bytes across %d chunks"):format(#data, #chunks))
		-- writefile("custom_name.rbxl", data) if you want to persist it yourself
	end,
})

print("stages seen:", table.concat(events, " -> "))
