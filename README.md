# Roblox Plugin Loader

A Rojo-based Roblox Studio plugin starter for installing trusted Roblox model
assets into the open place. The project includes an Aftman toolchain for Rojo,
Wally, StyLua, and Selene, plus a GitHub Actions build check.

## Requirements

- Roblox Studio
- [Aftman](https://github.com/LPGhatguy/aftman)

## Setup and build

```sh
aftman install
mkdir -p build
rojo build default.project.json --output build/RobloxPluginLoader.rbxm
```

In Roblox Studio, use **Plugins → Manage Plugins → Install from File** and
select `build/RobloxPluginLoader.rbxm`. For live development, run `rojo serve`
and connect Studio with the Rojo plugin.

## Use

Open **Package Loader** from the toolbar, enter a Roblox model asset ID, and
choose **Install**. The model is inserted under the currently selected
instance, or under `Workspace` when nothing is selected.

Only install asset IDs you trust. Loaded models can contain scripts and other
content; review them in Studio before publishing or running the place. Loading
an asset may also require the appropriate Studio permissions or asset access.

## Performance Advisor package

The **Performance Advisor** is bundled as a default package in the plugin. Click
**Analyze Workspace / Selection** to scan the current selection, or the full
`Workspace` when nothing is selected. It periodically yields during large scans
and reports local heuristics for parts, collisions, scripts, particles, and
lights. It does not modify the place or send data to an external AI service;
use Studio's MicroProfiler and Script Profiler to verify runtime bottlenecks.

## Toolchain

- **Rojo** builds the Studio plugin file.
- **Wally** is ready for managing Luau package dependencies.
- **StyLua** formats Luau source.
- **Selene** lints Luau source.

Run `wally install`, `stylua src`, and `selene src` as needed. Add dependencies
to `wally.toml`; generated `Packages/` is intentionally ignored by Git.
