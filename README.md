> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/pc-how-to-implement-desktop-drag-and-drop/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# How To Implement Desktop Drag And Drop

# Overview

This HarmonyOS PC sample demonstrates drag and drop between a desktop app and the rest of the system, built with ArkTS, ArkUI and the Unified Data Management Framework. A drop zone accepts files from the desktop or the file manager and plain text from other apps, reads each file's name and size through its URI, offers a document picker as the fallback, and lets every collected row be dragged out into another app as text with a custom drag preview.

# Preview

<div>
  <img src="screenshots/1.png" width="24%" />
  <img src="screenshots/2.png" width="24%" />
  <img src="screenshots/3.png" width="24%" />
  <img src="screenshots/4.png" width="24%" />
</div>

# Use Cases

- Accept files dropped from the desktop or the file manager with onDrop
- Accept plain text dragged from another app
- Restrict the accepted data types with allowDrop and highlight the zone with onDragEnter and onDragLeave
- Read the dropped UnifiedData records and open file URIs with fileIo
- Fall back to DocumentViewPicker when dragging is not possible
- Drag list rows out to other apps with onDragStart, a custom preview and onDragEnd

# Technology

## Stack

- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS Stage Model
- **Tools**: DevEco Studio, Hvigor
- **Libraries**:
    - `@kit.ArkUI`
    - `@kit.ArkData`
    - `@kit.CoreFileKit`
    - `@kit.AbilityKit`
    - `@kit.BasicServicesKit`
    - `@kit.PerformanceAnalysisKit`

## Required Permissions

- None

## Dependencies

- No third-party ohpm dependencies.

# Directory Structure

```
entry/
|   src/
|       main/
│   module.json5
│
├───ets
│   ├───common
│   │       Logger.ets
│   │
│   ├───entryability
│   │       EntryAbility.ets
│   │
│   ├───entrybackupability
│   │       EntryBackupAbility.ets
│   │
│   ├───model
│   │       DroppedItem.ets
│   │
│   ├───pages
│   │       Index.ets
│   │
│   └───services
│           DropReader.ets

```

# Constraints and Restrictions

## Supported Device

- HUAWEI MateBook Pro S (HarmonyOS PC, 2in1)
- HarmonyOS PC (2in1) devices

# License

**How To Implement Desktop Drag And Drop** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
