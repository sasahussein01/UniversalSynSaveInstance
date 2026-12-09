-- UniversalSynSaveInstance - Enhanced paste installer
-- Repo: https://github.com/sasahussein01/UniversalSynSaveInstance
-- Credit (license): UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw

local Params = {
	RepoURL = "https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/",
	BackupURL = "https://cdn.jsdelivr.net/gh/sasahussein01/UniversalSynSaveInstance@main/",
	FallbackURL = "https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/",
	USSI = "saveinstance",
	Extension = ".luau",
	USSI_FOLDER = "ussi_cache/",
}
local Cache = Params.USSI_FOLDER .. Params.USSI .. Params.Extension

local function fetch(url)
	local ok, src = pcall(game.HttpGet, game, url .. Params.USSI .. Params.Extension, true)
	if ok and src and src ~= "" then
		local fn = loadstring(src, Params.USSI)
		if fn then
			return fn, src
		end
	end
end

local fn, src
for _, url in ipairs({ Params.RepoURL, Params.BackupURL, Params.FallbackURL }) do
	fn, src = fetch(url)
	if fn then
		break
	end
end

if fn then
	task.spawn(function()
		pcall(makefolder, Params.USSI_FOLDER)
		pcall(writefile, Cache, src)
	end)
else
	local ok, cached = pcall(readfile, Cache)
	fn = ok and cached and cached ~= "" and loadstring(cached, Params.USSI)
end

local synsaveinstance = assert(fn, "Failed to load " .. Params.USSI)()

local Options = {
	-- نسخة كاملة ومتوافقة: XML رسمي يفتح في Studio وRustudio وكل قارئ
	Preset = "compatible", -- "compatible" | "ultra" (rbxl أصغر، لـ Studio الرسمي) | "full" | "scripts" | "minimal"
	Manifest = true, -- يكتب <الملف>.manifest.json بجانب الحفظ

	-- الإخراج (XML رسمي غير مضغوط = أعلى توافق)
	Binary = false,
	CompressionMode = false,

	-- السكربتات
	Decompile = true,
	DecompileTimeout = 15,
	SaveBytecode = true,

	-- الواجهة والثبات
	ShowStatus = true,
	ReadMe = true,
	SafeMode = false, -- true = يقطع اتصالك باللعبة أثناء الحفظ (أعلى ثبات)
	VerboseLog = false, -- true = سجل في ussi_cache/saveinstance_last.log
	VerifyOutput = true, -- فحص حجم الملف بعد الكتابة (يكشف تلف appendfile الصامت)

	-- صمام أمان ضد نفاد الذاكرة (ارفع الرقم أو احذفه للأماكن الضخمة)
	-- MaxInstances = 250000,

	-- تابع التقدم لحظياً:
	-- OnProgress = function(info) print(info.stage, info.fraction, info.rate, info.eta) end,
}
synsaveinstance(Options)
