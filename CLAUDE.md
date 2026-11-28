# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A [Quickshell](https://quickshell.org) (QtQuick/QML) status bar config — pure QML + JS, no package manager, no build step, no test suite. It is one of two Quickshell shells managed from the parent NixOS config (the other is `quickshell/triggerkey`, a sibling directory, not part of this project).

In deployment, this whole directory is copied verbatim (via home-manager, see `../../quickshell.nix`) to `~/.config/quickshell-bar` and run as the systemd user service `quickshell-bar` with `quickshell -p shell.qml`, started `After=graphical-session.target`. Editing files here does not affect the running bar until the home-manager generation is rebuilt/switched and the service restarts (or you run quickshell directly against this directory, see below).

## Commands

- Enter the dev shell (provides `quickshell` and Qt6 QML, and sets `QML_IMPORT_PATH`, defined in `devenv.nix`): `devenv shell`, or automatically through direnv after `direnv allow`
- Run the bar directly against this source tree for iteration: `quickshell -p shell.qml` (from inside the dev shell, run from this directory)
- Restart the deployed instance after a NixOS/home-manager rebuild: `systemctl --user restart quickshell-bar`
- There is no linter, formatter, or test runner in this repo — validate changes by running quickshell and watching stdout/stderr for QML warnings (bad bindings, missing properties) and by exercising the widget/popup in question.

## Architecture

`shell.qml` is the entry point (`ShellRoot`). It wires three kinds of QML components together, each imported via its directory's `qmldir`:

- **`services/`** — headless `Item`s that own **all** data access: CLI tools run through `Process` (`pactl`, `tlpctl`, `notmuch`, `cliphist`, …), sysfs/procfs files read through `FileView` (battery `uevent`, fan, RAPL — no `cat` processes), and `Quickshell.*` backend singletons wrapped behind plain properties/functions (`NetworkService` → `Quickshell.Networking`, `BluetoothService` → `Quickshell.Bluetooth`, `PlayerService` → `Mpris`, `WorkspaceService` → `Hyprland`, `ClockService` → `SystemClock`). Services are instantiated **once** in `shell.qml` and passed down to the modules/windows that need them via `required property <ServiceType>` — a module never creates its own service instance nor imports a `Quickshell.*` backend, so there is a single source of truth per data source. Battery data comes from sysfs (the values `tlp-stat -b` prints; `tlp-stat` itself needs root) and the power profile from `tlpctl` — UPower is not used.
- **`modules/`** — the small widgets actually placed in the bar row in `shell.qml` (battery %, clock, workspaces, mic/sound icons, email counts, etc). Thin presentational layer; `implicitWidth`/`implicitHeight` sized to content so the parent `Rectangle`/`Layout` in `shell.qml` can size around them.
- **`windows/`** — popups opened by clicking a module (battery details, audio mixer, network info, clipboard history, clock/calendar). Built on Quickshell's `PopupWindow`, anchored to the triggering module via `anchor.window` / `anchor.item` / `anchor.edges` / `anchor.gravity`, and exposing a `toggle()` method that the module's `MouseArea.onClicked` calls. Windows that need live data take the same service instance as a `required property`, so a window and its bar module always render the same backend state.
- **`components/`** — generic reusable leaf widgets (`IconButton`, `StyledText`) with no domain knowledge, used by modules/windows.
- **`constants/Executables.qml`** — a `pragma Singleton` declaring every external executable. Commands are always built from it (`[Executables.pactl, "subscribe"]`, or interpolated into `sh -c` strings), never from literal binary names.
- **`constants/Theme.qml`** — a `pragma Singleton` holding the Nord-derived color palette and the font family (`"JetBrainsMono Nerd Font"`, used everywhere for icon glyphs). Any new UI should pull colors from `Theme`, not hardcode hex values.
- **`utils.js`** — a `.pragma library` of small formatting helpers (duration/time formatting, string slicing), imported as `import "../utils.js" as Utils"`.

`shell.qml` itself lays out the bar per-screen with `Variants { model: Quickshell.screens; delegate: PanelWindow { ... } }`, so the same bar is replicated on every connected screen; screen-specific data (if ever needed) would come from the delegate's `modelData`.

### Adding a new bar widget

The established pattern, following e.g. battery (service `BatteryService.qml` + module `BatteryModule.qml` + popup `BatteryWindow.qml`):
1. Add a `services/XService.qml` `Item` exposing plain QML properties. If it polls, give it `property int refreshInterval: 1000` and a `Timer { id: refreshTimer; interval: root.refreshInterval }` driving `Process`/`StdioCollector` (or `SplitParser`) or `FileView.reload()`. Declare any new binary in `constants/Executables.qml`.
2. Register it in `services/qmldir`.
3. Build the bar-row widget in `modules/`, taking the service as `required property XService` if it needs one; register in `modules/qmldir`.
4. If it needs a popup, add it in `windows/` as a `PopupWindow` with a `toggle()` and `anchor.*` bindings set from the module's `MouseArea`; register in `windows/qmldir`.
5. Instantiate the service (if any) once and the module/window in `shell.qml`.

### Notes on current state

- `modules/SysTrayModule.qml` exists but is not imported/placed in `shell.qml` — it's not currently part of the live bar layout.
- Polling services expose `refreshInterval` (default 1000ms, `WeatherService` 5min) so the rate can be tuned from `shell.qml`. Prefer push-based sources when available (`pactl subscribe`, Quickshell backends, `SystemClock`) — those services have no timer, or keep one only as a resync fallback (`AudioService`). Pollers that only feed a popup run only while it is visible (`ClipboardService.watching`, `NetworkService.scanning`).
- Avoid polling expensive tools every second: `tlpctl` costs ~0.1s CPU per call, so `BatteryService` only re-reads the profile on start, after a switch, on charger plug/unplug and every `profileRefreshInterval` (30s).
