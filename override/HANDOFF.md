# OVERRIDE handoff

A 15.6-second hacker cutscene ability for Roblox, written in Luau.
Everything is in this folder on GitHub: ItsKaitoDev/AI, branch claude/eloquent-babbage-2g7zoa, folder override.

## Finished

- Pass 1: config, V key and pill, master clock, camera, cleanup. Tested in real Studio, works.
- Pass 2: room, circuit floor, code rain, lighting. Tested in real Studio, works.
- Pass 3: terminals, typing, energy lines, takeover effect.
- Pass 4: tendrils, collapse, skull, explosion.
- Character list: the cutscene takes 1 to 5 character models, R6 or R15, mixed is fine.
- Pass 5: animation, army, TV shutoff, sound player, frame rate report.
- Pass 6: real players as targets. The server picks, freezes and kills them.
- Pass 7: visual polish of every effect. Numbers are in Config.VFX. The white flash moved from 10.9 to 11.0, so the inward pull (10.9 to 11.0) shows. Checked in a simulator, not yet in real Studio.

Passes 3 to 6 pass simulated tests, but nobody has reported on them in real Studio yet.

## Installing

`install.luau` holds every script. In Studio: click Stop, paste the whole file into the Command Bar, Run, then Play and V.
Running it again replaces the scripts, including any edits made to Config in Studio. Copy your sound IDs out first,
or put them in `src/Override/Config.luau` and run `python3 build.py`.

## Every script

Paths on the left are inside `override/src`. On the right is where the installer puts them in Studio.

| File | In Studio | Job |
| --- | --- | --- |
| Server/OverrideServer.server.luau | ServerScriptService/OverrideServer | Checks activation and cooldown, picks, freezes and kills targets, always lets everyone go |
| Client/OverrideClient.client.luau | StarterPlayer/StarterPlayerScripts/OverrideClient | Pill, V key, starts the scene |
| Override/Config.luau | ReplicatedStorage/Override/Config | Every number and asset ID |
| Override/Director.luau | ReplicatedStorage/Override/Director | Master clock, start, stop, restore |
| Override/Stage.luau | ReplicatedStorage/Override/Stage | The set, who is in it, where they stand |
| Override/Actor.luau | ReplicatedStorage/Override/Actor | Copies any R6 or R15 character, adds the hacked look |
| Override/Pose.luau | ReplicatedStorage/Override/Pose | One pose format for both rig types |
| Override/TestTargets.luau | ReplicatedStorage/Override/TestTargets | Stand-in targets for testing alone in Studio |
| Override/Shots.luau | ReplicatedStorage/Override/Shots | Camera keyframes and shake |
| Override/Overlay.luau | ReplicatedStorage/Override/Overlay | Black, flashes, screen glitches, TV shutoff, test readout |
| Override/TargetScreen.luau | ReplicatedStorage/Override/TargetScreen | The message targets see while held |
| Override/Snapshot.luau | ReplicatedStorage/Override/Snapshot | Remembers and restores settings |
| Override/Strokes.luau | ReplicatedStorage/Override/Strokes | Key press times for hands and clicks |
| Override/FrameRate.luau | ReplicatedStorage/Override/FrameRate | Prints FPS after each run |
| Override/Ease, Make, Draw, Flare, Glow, Ring, Glitch, Bolt (.luau) | ReplicatedStorage/Override | Small helpers: easing, parts, screen drawing, flares, glitch bars, lightning |
| Override/Tracks/World.luau | ReplicatedStorage/Override/Tracks/World | Room, floor, lights, bloom |
| Override/Tracks/CodeRain.luau | same folder/CodeRain | Falling characters |
| Override/Tracks/Motes.luau | same folder/Motes | Specks close to the camera |
| Override/Tracks/Terminals.luau | same folder/Terminals | Keyboard, screens, typing |
| Override/Tracks/Traces.luau | same folder/Traces | Energy lines, sparks, speed lines |
| Override/Tracks/Rigs.luau | same folder/Rigs | Targets: takeover, lift, collapse, army |
| Override/Tracks/Tendrils.luau | same folder/Tendrils | Hand glow and tendrils |
| Override/Tracks/Collapse.luau | same folder/Collapse | Crossing light streaks |
| Override/Tracks/Skull.luau | same folder/Skull | Giant character skull |
| Override/Tracks/Explosion.luau | same folder/Explosion | Burst, dome, ring, debris |
| Override/Tracks/Hero.luau | same folder/Hero | Your animation, grin and finger snap |
| Override/Tracks/Sound.luau | same folder/Sound | Plays the sounds |

HANDOFF.md is also installed as ServerStorage/OVERRIDE_Handoff.
Nothing goes in ServerStorage that the game needs: that module can be deleted.

## How the master clock works

- Director.play saves the time once. Every frame it works out `t`, the seconds since then.
- Each track has `update(ctx, t)` and draws the scene for that exact `t`. Nothing waits on anything else, so a slow frame never pushes things out of step.
- Tracks can also have `prepare(low)` (build parts once, when you join), `open(ctx)` and `close()`.
- `ctx` holds folder, hero, rigs (the 1 to 5 targets), headY, heroWalk, low and camera.
- Everything the scene changes goes on an undo list. Finishing, dying, resetting or an error all run that list.
- To add an effect: make a module in Tracks, add it to the list in Director and to the list in build.py.

## How targeting and killing works

- The server does all of it (OverrideServer). The client is only told which players were picked, and copies their avatars.
- It picks the nearest living players in front of you: up to 5, within 60 studs, in a 120 degree cone. See Config.Targeting.
- Skipped: seated players, players with a ForceField (just spawned) and players already in a scene.
- Targets are anchored and their tools are put away until the explosion (10.9), then they die.
- While held, targets see Config.TargetMessage ("YOU ARE BEING OVERRIDDEN . . .").
- If you die, reset, leave or the scene breaks before the explosion, the targets are let go unharmed.
- With nobody to hit, the pill says "No target" and no cooldown is used.
- In Studio only, with nobody to hit, the scene plays on stand-ins (Config.Debug.TestAlone, TestTargets).

## How Config works

- Targeting: range, angle and the moment of the kill.
- Beats: when each part of the scene starts. TraceLaunch, TakeoverLength, ArmyFirst, ArmyLength and SnapAt fine-tune it. Shots.luau has its own times, so change both.
- Look: colors, light, glow. Quality: "Auto", "High" or "Low".
- Targets, Skull, SetOrigin: where things stand.
- Typing, Impacts, Flashes, ScreenGlitches: the smaller timed effects.
- VFX: sizes, brightness and speed of each effect, grouped by effect.
- Sounds and Images: asset IDs. Cues: when each sound plays and how loud.
- Debug: ShowReadout, TimeScale (0.25 is slow motion), StartAt (8.4 jumps to the skull), TestAlone, TestTargets. TimeScale and StartAt also move the kill, so set them back to 1 and 0 before publishing.

## Giving it real characters

    Director.play({ characterA, characterB }, function(reason) end)

- Takes any list of character models. It copies them and never changes the originals.
- Models without a HumanoidRootPart, Head or Humanoid are skipped, and so is anything after the fifth.
- Returns false if nobody usable is left. The callback runs once, after everything is restored.
- OverrideClient passes the avatars of the players the server picked, or TestTargets.get() when testing alone.
- Config.Debug.TestTargets takes "Dummy" or "Me" (a copy of your avatar).

## Asset IDs

None supplied yet, so every slot is blank and the scene is silent. No IDs were invented.

| Slot in Config | Needed for | Time |
| --- | --- | --- |
| Sounds.Hum | low looping hum | 0.0 |
| Sounds.KeyClick | one key press | 0.0 to 2.4 |
| Sounds.DiveHit | big hit | 2.7 |
| Sounds.Glitch | glitch noise | 4.4 and 6.6 |
| Sounds.SkullHit | big hit | 8.5 |
| Sounds.Snap | finger snap (extra) | 10.76 |
| Sounds.Explosion | big hit | 11.0 |
| Sounds.PoseHit | big hit | 13.7 |
| Sounds.PowerDown | old TV switching off | 15.3 |
| Images.SoftGlow | optional 256x256 soft round dot, white on transparent | all scene |
| Images.SoftStreak | optional 256x64 soft line, white on transparent | beams |
| Images.GrinFace | grinning face, only for classic heads | 10.4 |

No textures, meshes or animations are needed: they are all made in code.

## Known bugs and limits

- No known crashes. Real frame rate is unknown. After each full run the Output window prints average and slowest FPS.
- Classic (not dynamic) heads only grin if Images.GrinFace is filled in.
- Big hair, masks or helmets can cover the glowing eyes, and bulky jackets can cover the chest skull.
- Copying detailed avatars happens when V is pressed, so there may be a short hitch at the start.
- The simulator used for testing is not in this repo. It was made in the chat session and is lost when that ends.
- Only the player who pressed V sees the scene. To everyone else that player stands still.
- Teams are ignored, so teammates can be hit. Kills are not credited to anyone on a leaderboard.

## Left to do

1. Test in real Studio: "Dummy" targets, then "Me", then a list of just one.
2. Send the FPS line from Output. If it is low, reduce part counts (search for "if low then" in the Tracks).
3. Fill in the sound IDs.
4. Test with 2 or more players in Studio (Test tab, local server with 2 players).
5. Set Debug.ShowReadout to false before publishing.
