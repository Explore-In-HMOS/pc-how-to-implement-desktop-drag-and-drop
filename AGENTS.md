# How To Implement Desktop Drag And Drop

HarmonyOS PC codelab: a drop zone accepts files and plain text from other apps, shows each file name and size, offers a document picker as a fallback, and lets every collected row be dragged out as text with a custom preview. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | HarmonyOS PC, `deviceTypes: ["2in1"]` |
| Language | ArkTS with ArkUI, Stage model |
| SDK | HarmonyOS 6.1.1(24), target and compatible (`build-profile.json5`) |
| Kits | ArkUI (drag events), ArkData (`unifiedDataChannel`, `uniformTypeDescriptor`), Core File Kit (`fileIo`, `fileUri`, `picker`), Ability Kit, Basic Services Kit |
| Permissions | None |
| Tested on | HUAWEI MateBook Pro S and other HarmonyOS PC (2in1) devices |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | Drop zone, collected rows, drag-out handlers, status text; `ACCEPTED_TYPES` |
| `entry/src/main/ets/services/DropReader.ets` | Turns `UnifiedRecord` entries and URIs into items; `DocumentViewPicker` fallback (up to 5 files) |
| `entry/src/main/ets/model/DroppedItem.ets` | `DroppedItem`, `ItemKind`, `formatSize`, `dragText` |
| `entry/src/main/ets/common/Logger.ets` | `hilog` wrapper |

## How drag and drop works

- In: `allowDrop(ACCEPTED_TYPES)` filters by FILE, IMAGE and PLAIN_TEXT; `onDrop` reads `event.getData().getRecords()` and must call `event.setResult` with success or failure.
- A new accepted type needs both an `ACCEPTED_TYPES` entry and a branch in `DropReader.fromRecords`.
- Files are opened read-only through their URI only to read the size, and always closed. If access is refused, the row shows the error code.
- Out: `onDragStart` sets a `PlainText` record and returns the preview builder; `onDragEnd` reports the result. Files are dragged out as text (name and size), not as files.

## Build and run

1. Open the repository root in DevEco Studio 6.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a HarmonyOS PC or the 2in1 emulator; drag a file from the file manager and drag a row into a text editor.

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
