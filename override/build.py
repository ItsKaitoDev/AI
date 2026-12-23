"""Packs src/ into install.luau, one file to paste into the Studio Command Bar."""
from pathlib import Path

here = Path(__file__).parent
modules = ["Config", "Ease", "Snapshot", "Make", "Draw", "Flare", "Glow", "Ring", "Glitch", "Bolt", "Pose", "Actor", "TestTargets", "Strokes", "FrameRate", "Shots", "Stage", "Overlay", "TargetScreen", "Director"]
items = [("ModuleScript", m, "package", f"Override/{m}.luau") for m in modules]
items += [
    *[("ModuleScript", t, "tracks", f"Override/Tracks/{t}.luau") for t in ("World", "CodeRain", "Motes", "Terminals", "Traces", "Rigs", "Collapse", "Skull", "Explosion", "Hero", "Sound", "Tendrils")],
    ("Script", "OverrideServer", "nil", "Server/OverrideServer.server.luau"),
    ("LocalScript", "OverrideClient", "nil", "Client/OverrideClient.client.luau"),
]

out = ["""-- OVERRIDE installer. Paste all of this into the Studio Command Bar and press Enter.
local function make(class, name, parent, source)
	local item = Instance.new(class)
	item.Name = name
	if source then item.Source = source end
	item.Parent = parent
	return item
end
local function put(item, parent)
	local old = parent:FindFirstChild(item.Name)
	if old then old:Destroy() end
	item.Parent = parent
end
local package = make("Folder", "Override", nil)
local tracks = make("Folder", "Tracks", package)
local made = {}
"""]
for kind, name, parent, path in items:
    source = (here / "src" / path).read_text()
    assert "]==]" not in source
    out.append(f'made.{name} = make("{kind}", "{name}", {parent}, [==[\n{source}]==])\n')
out.append("""put(package, game:GetService("ReplicatedStorage"))
put(make("ModuleScript", "OVERRIDE_Handoff", nil, HANDOFF), game:GetService("ServerStorage"))
put(made.OverrideServer, game:GetService("ServerScriptService"))
put(made.OverrideClient, game:GetService("StarterPlayer").StarterPlayerScripts)
print("OVERRIDE pass 7 installed. Press Play, then V.")
""")
# The notes go into ServerStorage too, as a module that returns them as text.
handoff = (here / "HANDOFF.md").read_text()
assert "]=]" not in handoff and "]==]" not in handoff
out.insert(1, f"local HANDOFF = [==[\n-- Project notes. The same text is in HANDOFF.md.\nreturn [=[\n{handoff}]=]\n]==]\n")
(here / "install.luau").write_text("".join(out))
