-- UniversalSynSaveInstance - Executor Script (paste & run)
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

local function fetch(url)
	local ok, src = pcall(game.HttpGet, game, url .. Params.USSI .. Params.Extension, true)
	if ok and src and src ~= "" then
		local fn = loadstring(src, Params.USSI)
		if fn then
			return fn, src, url
		end
	end
end

local fn, src, origin
for _, url in ipairs({ Params.RepoURL, Params.BackupURL, Params.FallbackURL }) do
	fn, src, origin = fetch(url)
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
	if ok and cached and cached ~= "" then
		fn = loadstring(cached, Params.USSI)
		origin = "cache"
	end
end

if not fn then
	notify("SAVEINSTANCE ERROR", "Failed to load - check F9 console")
	error("Failed to load " .. Params.USSI, 0)
end

print("[USSI] core loaded from " .. tostring(origin))
local synsaveinstance = fn()

local Options = {
	-- نسخة الماب الأصلية الجاهزة للنشر: كل اللعبة، XML رسمي، كل سورس السكربتات
	-- محفوظ (معطّل حتى لا يعلق النشر)، تُستعاد سكربتات الأصول عند الإمكان،
	-- تُستبعد أشياء اللاعبين وآثارهم، وشاشة البداية تبقى لكن مخفية.
	Preset = "map", -- "map" (جاهز للنشر) | "archive" (سكربتات شغّالة، للاستوديو فقط) | "ultra" (rbxl أصغر) | "compatible" | "full" | "scripts" | "minimal"
	Manifest = true, -- يكتب <الملف>.manifest.json بجانب الحفظ

	-- الإخراج (XML رسمي غير مضغوط = أعلى توافق)
	Binary = false,
	CompressionMode = false,

	-- السكربتات: جلب الكل بدون استثناء، بمهل أطول
	Decompile = true,
	DecompileIgnore = {},
	DecompileTimeout = 60,
	BytecodeTimeout = 10,
	SaveBytecode = true,

	-- نسخ الماب الأساسي: بدون أشياء/آثار لاعبين، وشاشة البداية تبقى مخفية
	RemovePlayerOwnedObjects = true,
	GuiCopyMode = "startergui", -- "startergui" (نسخة نظيفة تظهر عند النشر) | "localplayer" (زي الأصل) | "both" (الاتنين)
	KeepGuiScriptsEnabled = true, -- يخلي سكربتات الواجهة (LocalScripts جوه الـ GUI) شغالة فالأزرار تشتغل
	DisableLoadingGuis = true,
	RemoveLoadingGuis = false,
	RecoverScriptsFromAssets = true,
	SaveCompilationErrors = true,
	SaveAsAttributes = true,
	SavePropsAsAttributesForNotCreatableFixes = true,
	CaptureAnimations = true, -- يحفظ أنيميشنات اللعبة كـ KeyframeSequence داخل الملف
	CaptureAnimationsLimit = 150,

	-- منع تعليق الـloading بعد النشر: تعطيل تشغيل السكربتات مع إبقاء السورس
	DisableScripts = true,

	-- اللاعبون: لا شخصيات ولا كائنات لاعبين مطلقاً
	RemovePlayerCharacters = true,
	IsolatePlayers = false,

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

notify("USSI", "Saving full map (publish-ready)...")
synsaveinstance(Options)
