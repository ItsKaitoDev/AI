# OVERRIDE

A 15.6-second cutscene ability for Roblox. All six passes are built. See `HANDOFF.md` for status, known problems and what is left.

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
- `Stage`: the set, the actors and where they stand
- `Actor`: copies any R6 or R15 character, and gives it the hacked look
- `Pose`: bends R6 and R15 joints from the same pose
- `TestTargets`: stand-in targets for testing
- `Strokes`: key press times, shared by the hands and the click sounds
- `TargetScreen`: the message targets see while held
- `FrameRate`: prints the frame rate after each run
- `Tracks/World`: black room, circuit floor, lights, bloom
- `Tracks/CodeRain`: falling characters
- `Tracks/Motes`: small specks close to the camera
- `Tracks/Terminals`: keyboard, screens, typing
- `Tracks/Traces`: energy lines, sparks, speed lines
- `Tracks/Rigs`: the targets and the takeover effect
- `Bolt`, `Draw`, `Flare`, `Glitch`, `Glow`, `Make`, `Ring`: shared effect helpers
- `Tracks/Tendrils`, `Tracks/Collapse`, `Tracks/Skull`, `Tracks/Explosion`: the big middle section
- `Tracks/Hero`: your avatar's animation
- `Tracks/Sound`: plays the sounds

The scene plays only on the screen of the player who activates it.
The server picks up to five players in front of the activator, freezes them, and kills them at the explosion.
