# UniversalSynSaveInstance — Enhanced Edition

<p align="center">
  <b>High-fidelity Roblox instance capture for executors.</b><br>
  One-command loader, capture presets, progress events, JSON manifests and hardened file writing.
</p>

<p align="center">
  <code>v2.0.1-ultra</code> · based on <a href="https://github.com/luau/UniversalSynSaveInstance">luau/UniversalSynSaveInstance</a> (AGPL-3.0)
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
4. starts a **`compatible` (official XML)** preset save bundled with a JSON manifest.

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

notify("USSI", "Saving... (compatible preset)")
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
| Capture presets | `Preset` | `minimal` · `scripts` · `full` · `ultra`. Aliases: `max`/`maximum`/`everything` = `ultra`, `balanced`/`default` = `full`. Explicit options always override the preset. |
| Deep scan | `DeepScan` | Enables `NilInstances`, `SaveNotCreatable`, `IsolateStarterPlayer` and stops skipping hidden properties. |
| JSON manifest | `Manifest` | Writes `<file>.manifest.json` with size, timing, place/job info, script recovery counts and the effective capture options. |
| Live progress | `OnProgress` | Callback receiving `{stage, fraction, bytes, detail, elapsed}` events: `start`, `serializing`, `writing`, `manifest`, `done`, `error`. Always invoked through `pcall`. |
| Run log | `VerboseLog`, `LogFolder` | Timestamped log written to `ussi_cache/saveinstance_last.log`. |
| Memory guard | `MaxInstances` | Aborts with a clear error instead of running out of memory on huge places. |
| Output verify | `VerifyOutput` | Post-write size check via `getfilesize` — catches silent `appendfile` corruption. Default on. |
| Progress ETA | `OnProgress` | Events also carry `rate` (bytes/s) and `eta` (seconds). |
| Aliases | — | `Quality`/`CaptureMode` → `Preset`, `ProgressCallback` → `OnProgress`, `WriteManifest` → `Manifest`, `Log` → `VerboseLog`, `InstanceLimit` → `MaxInstances`, plus inverse `NoManifest`/`NoLog`. |

Everything from the original API keeps working: modes, decompilation, bytecode embedding, nil instances, not-creatable fixes, player isolation, clipboard/callback targets, XML/binary output, compression and every legacy alias.

## Presets

| Preset | What it does |
| --- | --- |
| `minimal` | Binary, no decompile, no README. Fast structural dump. |
| `scripts` | Scripts-only traversal with player isolation — ideal for source archives. |
| `full` | Practical full capture: nil instances, not-creatable classes, players, characters, starter player isolation, decompile + manifest. |
| `ultra` | Maximum-fidelity **binary**: everything in `full` plus deep scan, hidden properties kept, bytecode embedding. |
| `compatible` | Maximum-fidelity **official XML** (`.rbxlx`): opens in Roblox Studio **and** third-party readers (Rustudio, Rojo, rbx-dom). Larger files, zero format risk. |

> `ultra` on a large place can be memory-hungry. Set `MaxInstances` as a safety valve, or drop to `full`.
> Opening in a third-party editor (e.g. **Rustudio**)? Use `compatible`. The loader does by default.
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
  "version": "2.0.0-ultra",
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

Original project: <https://github.com/luau/UniversalSynSaveInstance> ·
Mirror: <https://codeberg.org/phoriah/UniversalSynSaveInstance> ·
Documentation: <https://luau.github.io/UniversalSynSaveInstance/>

## Disclaimer

Provided for development, debugging, archival and research within the Roblox
platform. You are responsible for complying with Roblox's Terms of Use and all
applicable rules. The maintainers do not condone misuse.
