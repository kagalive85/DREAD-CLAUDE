# DREAD

*Three knocks are grief. Do not answer.*

A first-person horror shooter about a salvage diver, a drowned monastery, and a door that should have stayed shut.
Seven descents and a sanctuary that darkens between them, eleven kinds of demon, five bosses, eight weapons that can be
reforged into something worse, three powers, a lantern that burns, slow motion measured in breath, a research tree,
crafting, 53 pages of lore, 21 lost toys, full voice acting and an adaptive score. One ending.

This page is spoiler-free. `docs/STORY_SPOILERS.md` is not: leave it until you have finished.

## Play it (Windows 11, nothing to install)

1. Get the repository:

   ```
   git clone --depth 1 -b claude/beautiful-hopper-1zyaki https://github.com/kagalive85/DREAD-CLAUDE.git
   ```

2. Open `DREAD-CLAUDE\build\windows` and double-click **`MAKE-DREAD.bat`**.
   It joins the parts into `DREAD-Windows.zip`, checks the result, unpacks it to `DREAD\` and starts the game.
   GitHub does not accept files over 100 MB, which is the only reason the zip comes in parts.

3. After that, start it from `build\windows\DREAD\DREAD.exe`. Keep `DREAD.exe` and `DREAD.pck` in the same folder.
   The folder can be moved anywhere; the rest of the clone can be deleted.

**Updating:** new versions only replace `DREAD.exe` (about 37 MB); `DREAD.pck` stays as it is, and so do your saves.
Close the game, run `git pull` in the clone and double-click `MAKE-DREAD.bat` again. Or unpack
`build\windows\DREAD-UPDATE.zip` yourself and put its `DREAD.exe` over the old one.

Windows SmartScreen may say the app is from an unknown publisher, because it is not signed: *More info*, then *Run anyway*.

**Wear headphones. Turn the lights off.**

## Controls

| | Keyboard and mouse | Controller |
|---|---|---|
| Move / look | WASD / mouse | sticks |
| Fire / aim | left / right mouse | RT / LT |
| Alternate fire (hellforged) | middle mouse or B | hold RB |
| Reload / use | R / E | X |
| Knife / censer bomb | F / G | R3 / tap RB |
| The Hush (slow motion) | Q | LB |
| Lantern: tap to light or put out, hold to burn | V or side mouse button | d-pad up |
| Heal | T | d-pad down |
| Tether / Caul / Keening | C / X / Z | d-pad left: tap / hold, d-pad right |
| Sprint, jump, crouch, slide | Shift, Space, Ctrl, Ctrl while sprinting | L3, A, B |
| Weapons | wheel or 1 to 8 | Y |
| Bag: craft, arsenal, research, bestiary, codex | Tab | Back |
| Screenshot | F12 | |

## If it runs slowly

The game aims for 45 frames per second and lowers its internal resolution by itself to hold that (*Settings, Automatic
resolution* and *Target frame rate*). On an RTX 3060 Ti leave *Quality* on High; *Global illumination* is the
expensive extra. The first minutes on a new PC are the least smooth, while the graphics driver builds its shader cache.

Saves and settings live in `%APPDATA%\DREAD`.

## Build it yourself

`game/` is a Godot 4.7.2 project with no plug-ins. Open `game/project.godot`, or:

```
godot --headless --path game --export-release Windows ../build/out/DREAD.exe
```

`tools/pack_update.py` turns such an export into the single-file update: the changed files travel inside the exe and are
laid over the released `DREAD.pck` at start-up (`game/scripts/boot.gd`).

`tools/` also holds the Blender, audio and texture scripts that made the creatures, weapons, voices, effects and music.
Credits and licences: [`docs/CREDITS.md`](docs/CREDITS.md). Design: [`docs/PLAN.md`](docs/PLAN.md).
