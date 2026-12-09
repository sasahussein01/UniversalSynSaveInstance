# Option Reference

All option names are case-insensitive. Unknown names are ignored. Every option is
optional; defaults below match the Enhanced Edition.

## Enhanced options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `Preset` | string \| false | false | Applies a capture preset before explicit options. Values: `minimal`, `scripts`, `full`, `ultra` (max-fidelity binary), `compatible` (max-fidelity official XML, opens in third-party readers), `map` (literal, publish-ready full-map clone from the base map: whole game, official XML, every script source kept but `Disabled`, loading GUI kept but hidden, player-owned objects/traces skipped, no avatars), `archive` (same as `map` but scripts stay enabled; Studio-only). Aliases: `max`/`maximum`/`everything` → `ultra`; `balanced`/`default` → `full`; `safe`/`xml` → `compatible`; `exact`/`literal`/`clone`/`publish`/`publishable`/`static`/`showcase`/`playable` → `map`; `raw`/`original` → `archive`. |
| `DisableScripts` | boolean | false | Save every `Script`/`LocalScript` with `Disabled = true` while keeping its recovered `Source`. Use on publish-ready copies so the game's own loading scripts cannot hang. Aliases: `StaticScripts`, `StripScripts`, `FreezeScripts`. |
| `RemoveLoadingGuis` | boolean | false | Skip `ScreenGui`s that look like loading/splash screens (name or child text contains `loading`, `splash`, `intro`, `please wait`, or Arabic loading words). Alias: `RemoveLoadingScreen`. |
| `DisableLoadingGuis` | boolean | false | Keep only real loading/splash `ScreenGui`s (name match, or a button-less static text overlay) but save them with `Enabled = false`, so they exist in the file yet cannot cover a published place. Menus/HUDs with buttons are never hidden. Aliases: `HideLoadingScreens`, `DisableLoadingScreens`. |
| `RemovePlayerOwnedObjects` | boolean | false | Copy the base map instead of live player state: skip `Model`/`Folder`/`Tool` whose name matches a player (also `Name_...`/`Name's ...` forms) or whose `Owner`/`Player`/`User` attribute matches a player name or UserId, together with their children. Aliases: `RemovePlayerData`, `RemovePlayerTraces`. |
| `SaveAsAttributes` | boolean | false | Store properties Studio cannot save/load (`CanSave`/`CanLoad = false`) as attributes prefixed `__NotSaveable_`. Aliases: `SaveAttributes`, `SaveAsAttrs`. |
| `GuiCopyMode` | string | `"startergui"` | How runtime GUI is saved. `"startergui"`: live `PlayerGui` screens go under the real `StarterGui` once (duplicate templates dropped), so the published map shows its menus. `"localplayer"`: upstream-style, stay under the isolated `LocalPlayer` folder only. `"both"`: keep the folder and add a cloned mirror under `StarterGui`. Aliases: `GuiMode`, `GuiCopy`, `PlayerGuiToStarterGui`, `CopyPlayerGuiToStarterGui`, `MovePlayerGuiToStarterGui`, `RuntimeGuiToStarterGui`. |
| `KeepGuiScriptsEnabled` | boolean | false | When `DisableScripts` is on, keep client scripts inside GUIs (`LocalScript`, or `Script` with `RunContext = Client`) enabled so menus/HUD buttons work. Everything else, including hidden loading overlays, stays disabled. Aliases: `EnableGuiScripts`, `GuiScriptsEnabled`, `KeepUiScriptsEnabled`. |
| `SavePropsAsAttributesForNotCreatableFixes` | boolean | false | Store original-class properties of `NotCreatableFixes` objects as `__NotCreatableFix_` attributes. Alias: `SaveNotCreatablePropsAsAttributes`. |
| `SaveCompilationErrors` | boolean | true | Save the compiler error text for scripts that failed to compile instead of a broken decompile. |
| `CaptureAnimations` | boolean | false | Embed accessible animations as `KeyframeSequence`s under a `Captured Animations` folder, each tagged with `USSI_AnimationId`. Alias: `SaveAnimations`. |
| `CaptureAnimationsLimit` | number | 100 | Maximum number of animations to fetch when `CaptureAnimations` is on (150 in `map`). |
| `DeepScan` | boolean | false | Enables `NilInstances`, `SaveNotCreatable`, `IsolateStarterPlayer` and keeps hidden properties (`IgnoreSpecialProperties = false`). |
| `Manifest` | boolean | false | Writes `<output>.manifest.json` next to the saved file (file saves only). |
| `VerifyOutput` | boolean | true | After writing, compares the file size with produced bytes via `getfilesize` and warns on mismatch. |
| `OnProgress` | function \| false | false | Receives `{tool, version, stage, fraction?, bytes, detail?, elapsed, rate?, eta?}`. Stages: `start`, `serializing`, `writing`, `verify`, `manifest`, `done`, `error`. Called inside `pcall`. |
| `VerboseLog` | boolean | false | Writes a timestamped log to `LogFolder .. "saveinstance_last.log"`. |
| `LogFolder` | string | `"ussi_cache/"` | Folder for the verbose log. |
| `MaxInstances` | number \| false | false | Hard cap on collected instances; the save aborts with a clear error when exceeded. |

Aliases: `Quality`, `CaptureMode` → `Preset`; `ProgressCallback` → `OnProgress`;
`WriteManifest` → `Manifest`; `Log` → `VerboseLog`; `InstanceLimit` → `MaxInstances`;
inverse aliases `NoManifest`, `NoLog` (setting them to `true` disables the target).

## Output

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `mode` | string | `"optimized"` | `optimized` (key services), `full` (everything under `game`), `scripts` (only trees containing scripts), anything else = only `ExtraInstances`/`Object`. |
| `Binary` | boolean | true | Save `.rbxl`/`.rbxm` instead of XML. `XML = true` forces XML. |
| `CompressionMode` | string \| boolean | `"zstd"` | `"zstd"`, `"lz4"`, or `false`. `DisableCompression = true` ⇒ `false`. |
| `CompressionLevel` | number | 9 | zstd level, -7..22. |
| `FilePath` | string \| false | false | Output name/folder. Extension auto-added when missing. |
| `Object` | Instance \| false | false | Save this instance as a model. Passing `game` saves the place with `mode = "full"`. |
| `IsModel` | boolean | false | Force model output (`.rbxm`/`.rbxmx`). |
| `ExtraInstances` | {Instance} | {} | Additional roots. When `mode` is invalid, only these (and `Object`) are saved. |
| `AvoidFileOverwrite` | boolean | true | Suffix `(1)`, `(2)`… instead of overwriting when `FilePath` is unset. |
| `UnderscoreFileNames` | boolean | false | Spaces → underscores in auto names. |
| `AlternativeWritefile` | boolean | true | Append in ~4 MB segments instead of one huge `writefile`; silent corruption probe included. |
| `SharedBinaryStrings` | boolean | false | De-duplicate identical binary payloads. **Non-official encoding:** some third-party readers (Rustudio) reject it (`should be SharedString`). Official Studio opens it. Prefer `Preset = "compatible"`. |

## Scripts

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `Decompile` | boolean | true | Replace script `Source` with decompiled code. |
| `DecompileTimeout` | number | 10 | Seconds per decompile; `-1` disables. Alias `timeout`. |
| `DecompileIgnore` | table | {TextChatService} | Skip decompiling matched instances/classes/names. |
| `DecompileJobless` | boolean | false | Only use cached decompiles. |
| `scriptcache` | boolean | true | Cache decompiled source between runs. |
| `SaveBytecode` | boolean | false | Embed `getscriptbytecode` output as a comment. |
| `BytecodeTimeout` | number | 3 | Seconds per bytecode fetch. |
| `SourceCache` | table \| false | false | Pre-seeded source per script. |
| `RecoverScriptsFromAssets` | boolean | true | Recover original published sources. |
| `IgnoreDefaultPlayerScripts` | boolean | false | Skip Roblox's default PlayerModule scripts. |

## Players & services

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `IsolatePlayers` | boolean | false | Put players under a top-level `Players` folder; enables `SaveNotCreatable`. |
| `IsolateLocalPlayer` | boolean | false | Save LocalPlayer as a `LocalPlayer` folder. |
| `IsolateLocalPlayerCharacter` | boolean | false | Save LocalPlayer.Character as `LocalPlayer Character`. |
| `IsolateStarterPlayer` | boolean | false | Children of StarterPlayer under a top-level folder. |
| `SavePlayerCharacters` | boolean | false | Include player characters; forces `IgnoreNotArchivable`. |
| `NilInstances` | boolean | false | Include parentless instances (needs `getnilinstances`). |
| `NilInstancesFixes` | table | built-in | Synthetic parents for Animator/AdPortal/Attachment/BaseWrap/PackageLink. |
| `SaveNotCreatable` | boolean | false | Keep not-creatable classes via `NotCreatableFixes`. |
| `NotCreatableFixes` | table | built-in | Class remapping for not-creatable instances. |

## Filters & structure

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `IgnoreList` | table | {CoreGui, CorePackages, Packages=false} | Skip instances/classes/names; `ClassName = false` keeps class, drops children. |
| `IgnoreProperties` | {string} | {} | Property names skipped everywhere. |
| `IgnoreDefaultProperties` | boolean | true | XML only: skip properties at class defaults. |
| `IgnorePropertiesOfNotScriptsOnScriptsMode` | boolean | false | In `scripts` mode, only serialize script properties. |
| `MaxDepth` | number | 1000 | Flatten deeper hierarchies. |
| `IgnoreNotArchivable` | boolean | true | Save `Archivable = false` objects too. |
| `IgnoreSpecialProperties` | boolean | false | Disable `gethiddenproperty` reads. |
| `RemovePackageLinks` | boolean | false | Drop PackageLinks. |
| `TreatUnionsAsParts` | boolean | false | Convert unions/intersections to Parts. |
| `RepairCameraType` | boolean | false | Reset camera type to Custom in exports. |

## Experience & runtime

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `ShowStatus` | boolean | true | On-screen status label. |
| `ReadMe` | boolean | true | Embed README script with save details. |
| `Callback` | function \| false | false | Receive `(data, chunks)` instead of writing a file. |
| `CopyToClipboard` | boolean | false | Copy result to clipboard (needs `setrbxclipboard`). |
| `SaveCacheInterval` | number | 0x1600*10 | In-memory batch size; also clamps script timeout when `KillAllScripts`. |
| `SafeMode` | boolean | false | Kick LocalPlayer + `KillAllScripts` + `BoostFPS` during save. |
| `KillAllScripts` | boolean | false | Stop other script threads before saving. |
| `BoostFPS` | boolean | false | Disable 3D rendering while saving. |
| `ShutdownWhenDone` | boolean | false | `game:Shutdown()` after success. |
| `AntiIdle` | boolean | true | Prevent idle kicks. |
| `Anonymous` | boolean \| table | false | Scrub LocalPlayer name/UserId from output. |
| `RiskyServicesDisabled` | table | {UGC=true} | Disable optional probing services. |
| `__DEBUG_MODE` | boolean \| function | false | Verbose warnings. |

## Removed / renamed

Legacy names still work as aliases: `IgnoreClasses`, `Blacklist`, `SaveNil`,
`SaveScripts`, `Decompiler`, `SaveModel`, `Path`, `FileName`, `Progress`,
`noscripts`, `XML`, `Overwrite`, and the rest of the original alias tables.
