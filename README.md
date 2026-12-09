# UniversalSynSaveInstance — Clean Map Edition

<p align="center">
  <b>Literal, clean map capture for executors.</b><br>
  Whole game + decompiled client scripts.<br>
  Your inventory, Backpack and PlayerGui are never copied.
</p>

<p align="center">
  <code>v3.0.0</code> · based on the <a href="https://github.com/rbxlx/UniversalSynSaveInstance">rbxlx/UniversalSynSaveInstance</a> snapshot of
  <a href="https://github.com/luau/UniversalSynSaveInstance">luau/UniversalSynSaveInstance</a> (AGPL-3.0)
</p>

> [!IMPORTANT]
> Independent, unofficial project. Not affiliated with, endorsed by, or connected to Roblox Corporation.
> **Credit required by the license:** `UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw`

---

## Quick start (one line)

Paste this into your executor and run it inside the experience you want to copy:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/run.luau"))()
```

It downloads the engine, runs a **`map` clean capture**, and writes a `.rbxlx` (official XML)
file to your executor workspace plus a `.manifest.json` next to it.

Prefer to skip the runner? Load the engine directly and choose your options:

```lua
local synsaveinstance = assert(loadstring(game:HttpGet(
  "https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/saveinstance.luau", true
), "saveinstance"))()

local file = synsaveinstance({
  Preset = "map",  -- clean literal map (default behavior of run.luau)
})
print("saved:", file)
```

## Why "clean map"?

A literal map copy must not contain live player state. If you buy a tool, open a
shop page or equip something and then save, an old-style capture that mirrors
`PlayerGui`/`LocalPlayer` into the file leaks **your** Backpack, GUIs and bought
items into the map.

This build copies like the original rbxlx snapshot:

| Never saved | Always saved from the map itself |
| --- | --- |
| `Player` objects and characters | `Workspace`, `Lighting`, `ReplicatedStorage`, `ServerStorage`, `ServerScriptService`, `StarterGui`, `StarterPack`, `StarterPlayer`, ... |
| Runtime `PlayerGui` (your screens) | `StarterGui` templates authored by the developer |
| `Backpack`, `StarterGear`, equipped Tools | Map tools, models, meshes, sounds, animations, GUIs placed in the game |
| `PlayerScripts` container and player-owned state | Live client scripts, archived separately under `PlayerScripts (runtime)` for decompilation |

So: no bought items, no personal GUIs, no player traces — but you still get the
game's own client scripts. Server-only scripts are impossible to copy from a
client executor; everything the client can see is recovered as source, with a
bytecode fallback.

## Decompilation ("فك التشفير")

- Decompiles every `LuaSourceContainer` in the captured tree (executor decompiler).
- Per-script timeout (60 s in `map`) so one bad script cannot stall the save.
- Compiled bytecode is embedded as Base64 when `getscriptbytecode` is available.
- `RecoverScriptsFromAssets` restores original source for published assets.
- Compilation errors are written as readable text instead of an empty script.
- Blank decompiler output is treated as failure, never as an empty `Source`.
- Engine default player modules are skipped (`IgnoreDefaultPlayerScripts`) to
  keep the archive fast and avoid executor crashes.

## Output

- Default: **official XML** (`.rbxlx`) — opens in Roblox Studio and third-party
  readers (Rustudio, Rojo, rbx-dom).
- `Binary = true` writes `.rbxl`/`.rbxm` (smaller, official Studio only).
- `CompressionMode` / `SharedBinaryStrings` are available but off by default
  (`SharedBinaryStrings` is a non-official encoding; third-party readers reject it).
- `Manifest = true` writes `<file>.manifest.json` (size, timing, place info,
  recovered script count, effective options).
- `VerifyOutput = true` checks the written file size to catch silent
  `appendfile` corruption.

## Presets

| Preset | Behavior |
| --- | --- |
| `map` **(default)** | Clean literal copy: whole game, official XML, all client scripts decompiled with long timeouts, no players/inventory/GUI, manifest + verify. Scripts stay enabled (literal copy, like rbxlx). Aliases: `exact`, `literal`, `clone`, `base`, `clean`, `default`, `raw`, `original`, `archive`. |
| `publish` | Same clean copy, but `DisableScripts = true` (source kept, execution disabled) and real loading/splash GUIs saved `Enabled = false`, so a published file cannot hang on server-dependent loading. Aliases: `publishable`, `static`, `showcase`, `playable`. |
| `full` | Practical whole-game capture including local-player isolation (advanced; this does include live PlayerGui/Backpack inside an inert `LocalPlayer` folder). |
| `ultra` | Maximum-fidelity binary capture. Memory-hungry on large places. |
| `compatible` | Maximum-fidelity official XML, deep scan. |
| `scripts` | Scripts-only traversal with player isolation. |
| `minimal` | Fast structural dump, no decompile. |

Explicit options always override a preset. Unknown `GuiCopyMode` values fall back
to `"off"` (never leak player GUI). `GuiCopyMode = "startergui"` / `"both"` still
exist as explicit opt-ins to the old runtime-GUI mirroring behavior.

## Useful options

```lua
synsaveinstance({
  Preset = "map",
  FilePath = "MyMap",              -- output name (no extension needed)
  Binary = true,                   -- .rbxl instead of .rbxlx
  CaptureAnimations = true,        -- embed accessible animations as KeyframeSequences
  CaptureAnimationsLimit = 150,
  DeepScan = true,                 -- NilInstances + not-creatable classes
  DisableScripts = true,           -- keep source but disable execution (publish safe)
  RemovePlayerOwnedObjects = true, -- drop player-named/owner-tagged map objects
  OnProgress = function(info) print(info.stage, info.fraction, info.rate, info.eta) end,
})
```

Full option reference lives in the type annotations at the top of
[`saveinstance.luau`](saveinstance.luau) (moonwave renders them).

## Repository layout

```
saveinstance.luau  Canonical engine (self-contained, runs on its own)
saveinstance.lua   Lua-syntax build of the same engine
run.luau           One-line runner (downloads + runs the engine, Preset = "map")
README.md
LICENSE            AGPL-3.0 (preserved from upstream)
moonwave.toml      Docs configuration
Tools/             Upstream API-dump research tools (Python/Luau)
TODO/              Upstream notes and references
```

## Credits and license

Derived from **UniversalSynSaveInstance** by luau/phoriah and contributors,
preserved here through the [rbxlx fork](https://github.com/rbxlx/UniversalSynSaveInstance),
licensed under **AGPL-3.0**. The full `LICENSE` is included. You must keep the
credit string `UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw`, must not
claim authorship of the original source, and must keep the license with any
redistribution.

Ideas/options ported from [Devraj2010isme/BetterSaveinstance](https://github.com/Devraj2010isme/BetterSaveinstance)
(AGPL-3.0), itself a USSI fork.

Original project: <https://github.com/luau/UniversalSynSaveInstance> ·
rbxlx snapshot: <https://github.com/rbxlx/UniversalSynSaveInstance>

## Disclaimer

Provided for development, debugging, archival and research within the Roblox
platform. You are responsible for complying with Roblox's Terms of Use and all
applicable rules. The maintainers do not condone misuse.

---

## بالعربي — باختصار

- شغّل سطر واحد داخل الماب:
  `loadstring(game:HttpGet("https://raw.githubusercontent.com/sasahussein01/UniversalSynSaveInstance/main/run.luau"))()`
- بينسخ **الماب الحقيقي كامل** + يفك تشفير كل السكربتات اللي العميل يشوفها.
- **لا** بينسخ `PlayerGui` ولا `Backpack` ولا الأدوات/الواجهات اللي اشتريتها — النسخة تطلع نضيفة من غير حاجتك الشخصية.
- إعدادات الماب الأصلية (`StarterGui`, `StarterPack`, `StarterPlayer`, `Workspace`, ...) كلها بتتنسخ عادي.
- تقدر تغيّر الوضع: `Preset = "publish"` لو عايز سكربتات معطّلة وشاشة التحميل مخفية عشان الملف ميهنجش بعد النشر.
- سكربتات السيرفر مستحيل تتنسخ من العميل؛ اللي العميل شايفه بيتحفظ سورس (مع Bytecode كاحتياطي).
