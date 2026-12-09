# UniversalSynSaveInstance — Enhanced Edition

<p align="center">
  <b>High-fidelity Roblox instance capture for executors.</b><br>
  One-command loader, capture presets, progress events, JSON manifests and hardened file writing.
</p>

<p align="center">
  <code>v2.0.8-ultra</code> · based on <a href="https://github.com/luau/UniversalSynSaveInstance">luau/UniversalSynSaveInstance</a> (AGPL-3.0)
</p>

> [!IMPORTANT]
> Independent, unofficial project. Not affiliated with, endorsed by, or officially connected to Roblox Corporation. "Luau" is a trademark of Roblox Corporation.
> **Credit required by the license:** `UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw`

---

## Quick start

Paste this into your executor (or use [`loader.luau`](loader.luau)) and run it:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/loader.luau"))()
```

The loader:

1. fetches the latest `saveinstance.luau` from this repo (jsDelivr + original Codeberg mirrors as fallback),
2. retries with backoff and falls back to the last cached build when networking fails,
3. keeps a rotating archive of recent builds in `ussi_cache/archive/`,
4. starts a **`map` (literal, publish-ready full map, official XML)** preset save bundled with a JSON manifest.

## Executor script (copy & run)

Paste this whole block into your executor. GitHub renders a **Copy** button at the
top-right of the block; the same file lives at [`executor.luau`](executor.luau).

```lua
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
```

Or use `saveinstance.luau` directly with your own options — the API is unchanged and fully backward compatible.

```lua
local synsaveinstance = assert(loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/saveinstance.luau", true
), "saveinstance"))()

synsaveinstance({
	Preset = "ultra", -- new in Enhanced Edition
	Manifest = true,  -- writes <file>.manifest.json
	ShowStatus = true,
})
```

## What the Enhanced Edition adds

| Feature | Option | Description |
| --- | --- | --- |
| Capture presets | `Preset` | `minimal` · `scripts` · `full` · `ultra` · `compatible` · `map` · `archive`. Aliases: `max`/`maximum`/`everything` = `ultra`, `balanced`/`default` = `full`, `safe`/`xml` = `compatible`, `exact`/`literal`/`clone`/`publish`/`publishable`/`static`/`showcase`/`playable` = `map`, `raw`/`original` = `archive`. Explicit options always override the preset. |
| Deep scan | `DeepScan` | Enables `NilInstances`, `SaveNotCreatable`, `IsolateStarterPlayer` and stops skipping hidden properties. |
| JSON manifest | `Manifest` | Writes `<file>.manifest.json` with size, timing, place/job info, script recovery counts and the effective capture options. |
| Live progress | `OnProgress` | Callback receiving `{stage, fraction, bytes, detail, elapsed}` events: `start`, `serializing`, `writing`, `manifest`, `done`, `error`. Always invoked through `pcall`. |
| Run log | `VerboseLog`, `LogFolder` | Timestamped log written to `ussi_cache/saveinstance_last.log`. |
| Memory guard | `MaxInstances` | Aborts with a clear error instead of running out of memory on huge places. |
| Output verify | `VerifyOutput` | Post-write size check via `getfilesize` — catches silent `appendfile` corruption. Default on. |
| Publish-safe scripts | `DisableScripts` | Keeps every recovered `Source` but saves `Script`/`LocalScript` with `Disabled = true`, so a published copy cannot hang on missing server logic. Aliases: `StaticScripts`, `StripScripts`, `FreezeScripts`. |
| Loading GUI kept, hidden | `DisableLoadingGuis` | Only real loading/splash `ScreenGui`s (name match, or a button-less static text overlay) are saved with `Enabled = false`, so nothing is deleted and nothing can cover the published map. Menus/HUDs with buttons are never hidden. `RemoveLoadingGuis` still deletes them if you prefer. |
| Base-map state | `RemovePlayerOwnedObjects` | Skips player-owned map objects and traces: `Model`/`Folder`/`Tool` named after a player (or `Name_...`, `Name's ...`) or carrying an `Owner`/`Player`/`User` attribute that matches a player name or UserId. Avatars were already excluded. |
| GUI copy mode | `GuiCopyMode` | `"startergui"` (default): live `PlayerGui` screens are saved under the real `StarterGui` once, stale duplicate templates dropped — published map shows its menus. `"localplayer"`: upstream-style, screens stay under the isolated `LocalPlayer` folder only. `"both"`: keep that folder and add a cloned mirror under `StarterGui` for publishing. Aliases: `GuiMode`, `GuiCopy`, `PlayerGuiToStarterGui`/`CopyPlayerGuiToStarterGui`/`MovePlayerGuiToStarterGui`/`RuntimeGuiToStarterGui`. |
| Working GUI buttons | `KeepGuiScriptsEnabled` | With `DisableScripts` on, client scripts that live inside a GUI (`LocalScript`, or `Script` with `RunContext = Client`) stay enabled, so menus/HUD buttons work in the published copy. Everything else, including hidden loading overlays, stays `Disabled = true`. Aliases: `EnableGuiScripts`, `GuiScriptsEnabled`, `KeepUiScriptsEnabled`. |
| Non-savable properties | `SaveAsAttributes` | Properties Studio refuses to save/load (`CanSave`/`CanLoad = false`) are kept as `__NotSaveable_*` attributes instead of being dropped. Aliases: `SaveAttributes`, `SaveAsAttrs`. |
| NotCreatableFix properties | `SavePropsAsAttributesForNotCreatableFixes` | Original-class properties of remapped objects are kept as `__NotCreatableFix_*` attributes. |
| Compilation errors | `SaveCompilationErrors` | A script that failed to compile saves the compiler error text instead of a broken decompile. |
| Animation capture | `CaptureAnimations`, `CaptureAnimationsLimit` | Embeds the animations the client can access as full `KeyframeSequence`s under `Captured Animations` (tag: `USSI_AnimationId`), not just external IDs. Limit defaults to 100 (150 in `map`). |
| Manifest counter | `Manifest` | Adds `capturedAnimations` to the JSON manifest. |
| Publish-ready preset | `Preset = "map"` | Whole game + every script source + scripts disabled (GUI client scripts stay enabled so menus work) + loading GUIs kept but disabled + no players/characters. `archive` = same capture with scripts left enabled (Studio-only). |
| Progress ETA | `OnProgress` | Events also carry `rate` (bytes/s) and `eta` (seconds). |
| Aliases | — | `Quality`/`CaptureMode` → `Preset`, `ProgressCallback` → `OnProgress`, `WriteManifest` → `Manifest`, `Log` → `VerboseLog`, `InstanceLimit` → `MaxInstances`, plus inverse `NoManifest`/`NoLog`. |

Everything from the original API keeps working: modes, decompilation, bytecode embedding, nil instances, not-creatable fixes, player isolation, clipboard/callback targets, XML/binary output, compression and every legacy alias.

## Presets

| Preset | What it does |
| --- | --- |
| `minimal` | Binary, no decompile, no README. Fast structural dump. |
| `scripts` | Scripts-only traversal with player isolation — ideal for source archives. |
| `full` | Practical full capture: every service under `game`, nil instances, not-creatable classes, local-player scripts + GUI, starter player isolation, decompile + manifest. No player objects, no characters. |
| `ultra` | Maximum-fidelity **binary** (`.rbxl`): everything in `full` plus deep scan, hidden properties kept, bytecode embedding. Official Studio only. |
| `compatible` | Maximum-fidelity **official XML** (`.rbxlx`): opens in Roblox Studio **and** third-party readers (Rustudio, Rojo, rbx-dom). Larger files, zero format risk. |
| `map` | **Literal, publish-ready map clone from the base map** (default): `compatible` + `mode="full"`, source for every script (`DecompileIgnore = {}`, 60 s decompile / 10 s bytecode timeouts), bytecode fallback, asset source recovery, README + manifest + output verify. `DisableScripts` keeps every source but disables execution (nothing hangs on publish), `DisableLoadingGuis` hides only genuine loading overlays (never menus/HUDs with buttons), `RemovePlayerOwnedObjects` strips live player plots/pets/traces so you get the original empty-ish map, and `GuiCopyMode = "startergui"` mirrors the runtime UI into `StarterGui` (dropping stale templates that duplicate a runtime screen) so the published map shows its menus once, and `KeepGuiScriptsEnabled` leaves GUI client scripts running so the buttons work. `SaveAsAttributes`/`SavePropsAsAttributesForNotCreatableFixes` keep non-serializable properties, and `CaptureAnimations` embeds the actual keyframes of accessible animations (up to 150). No avatars or `Player` objects. Aliases: `exact`, `literal`, `clone`, `publish`, `publishable`, `static`, `showcase`, `playable`. |
| `archive` | Raw literal copy: same as `map` but scripts stay enabled. Use only to inspect/run logic in Studio — publishing it can hang on the game's own loading scripts. Aliases: `raw`, `original`. |

> `ultra` on a large place can be memory-hungry. Set `MaxInstances` as a safety valve, or drop to `full`.
> Third-party editor (e.g. **Rustudio**), or a publish-ready literal copy? Use `map`. The loader does by default.
> Player characters and `Player` objects are never captured by `map`/`compatible`/`full`/`ultra`
> (`SavePlayerCharacters = false`, `Player` ignored) while local-player scripts and PlayerGui are kept.
> Scripts that only ever exist on the server are impossible to copy from a client executor;
> every script the client can see is recovered as source, with bytecode fallback.
> Why "stuck on loading" after publishing: the place's loading logic waits for server
> data that cannot be copied from a client. `map` keeps every source but disables
> execution and hides the loading GUI, so the published copy opens straight into the
> map. `RemovePlayerOwnedObjects` gives you the base map: player-named plots/hives and
> owner-tagged pets/bees/trails are skipped, while the map's own objects, meshes,
> animations, sounds, GUIs and scripts are all captured. Anything the client can see
> is recovered as source, with bytecode fallback.
> Avoid `SharedBinaryStrings = true`: it is a non-official encoding and third-party readers reject it with
> `Type mismatch ... should be SharedString`. Official Studio opens it; `compatible` does not need it.

## Progress + manifest example

```lua
local synsaveinstance = assert(loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/saveinstance.luau", true
), "saveinstance"))()

local file = synsaveinstance({
	Preset = "full",
	Manifest = true,
	OnProgress = function(info)
		if info.stage == "writing" and info.fraction then
			print(("writing %d%% (%d bytes)"):format(info.fraction * 100, info.bytes))
		else
			print(info.stage, info.detail or "")
		end
	end,
})

print("saved:", file)
-- manifest: file .. ".manifest.json"
```

Sample manifest:

```json
{
  "tool": "UniversalSynSaveInstance",
  "version": "2.0.8-ultra",
  "file": "place MyGame.rbxl",
  "bytes": 41234567,
  "elapsedSeconds": 18.204,
  "binary": true,
  "compression": "zstd",
  "mode": "optimized",
  "preset": "ultra",
  "deepScan": true,
  "placeId": 123456789,
  "placeVersion": 42,
  "recoveredScripts": 17,
  "changesMade": 0,
  "options": { "NilInstances": true, "IgnoreDefaultProperties": false }
}
```

## Repository layout

```
saveinstance.luau   Enhanced core (canonical build)
saveinstance.lua    Lua-flavoured build of the same core
loader.luau         Hardened bootstrap/one-command entry point
executor.luau       Paste-ready executor script (copy from README)
docs/OPTIONS.md     Full option reference
examples/           Ready-to-run recipes
tests/smoke.luau    In-executor smoke test (no Roblox Studio required)
tools/check.sh      Syntax gate for CI/local use
```

## Self-test

Drop [`tests/smoke.luau`](tests/smoke.luau) next to a local copy of `saveinstance.luau`
in your executor workspace and run it. It performs a tiny in-memory save through
`Callback` and verifies presets, manifest plumbing and option parsing without
writing any Roblox file.

## License and credits

This project is a derivative of **UniversalSynSaveInstance** by luau/phoriah and
contributors, licensed under **AGPL-3.0**. The original `LICENSE` is preserved in
full. Per the license you **must** keep the credit string
`UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw`, must not claim authorship
of the original source, and must keep the license with any redistribution.

Ported ideas/options (`SaveAsAttributes`, `SavePropsAsAttributesForNotCreatableFixes`, `SaveCompilationErrors`) from [Devraj2010isme/BetterSaveinstance](https://github.com/Devraj2010isme/BetterSaveinstance), itself AGPL-3.0 and a USSI fork.

Original project: <https://github.com/luau/UniversalSynSaveInstance> ·
Mirror: <https://codeberg.org/phoriah/UniversalSynSaveInstance> ·
Documentation: <https://luau.github.io/UniversalSynSaveInstance/>

## Disclaimer

Provided for development, debugging, archival and research within the Roblox
platform. You are responsible for complying with Roblox's Terms of Use and all
applicable rules. The maintainers do not condone misuse.
