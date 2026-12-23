# OVERRIDE

A 15.6-second cutscene ability for Roblox. Built in five passes; passes 1 and 2 are done (timing, camera, cleanup, set, floor, code rain, lighting).

Install: open `install.luau`, copy everything, paste it into the Studio Command Bar and press Enter.
Running it again replaces the previous version, including any edits you made to `Config` in Studio.
After changing anything in `src`, run `python3 build.py` to rebuild `install.luau`.

| Folder here | Goes in Studio |
| --- | --- |
| `src/Override` | `ReplicatedStorage/Override` (ModuleScripts) |
| `src/Server` | `ServerScriptService/OverrideServer` (Script) |
| `src/Client` | `StarterPlayer/StarterPlayerScripts/OverrideClient` (LocalScript) |

- `Config`: timings, positions, colors, brightness, quality, asset IDs and test settings
- `Shots`: camera keyframes
- `Director`: master clock, start, and cleanup
- `Snapshot`: remembers and restores everything the scene changes
- `Stage`: your avatar's copy and the dummies
- `Tracks/World`: black room, circuit floor, lights, bloom
- `Tracks/CodeRain`: falling characters
- `Tracks/Blocking`: gray stand-ins, replaced by real effects in later passes

The scene plays only on the screen of the player who activates it.
