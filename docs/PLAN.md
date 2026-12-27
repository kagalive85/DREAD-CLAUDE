# DREAD: Master Plan

> *"The DREAD is knocking. Time to let it in."*

This file is **spoiler-free**. The full story, the twist and the ending are in
[`STORY_SPOILERS.md`](STORY_SPOILERS.md). Don't open it before you finish the game.

## 1. Direction (from the player interview)

| Decision | Choice |
|---|---|
| Feel | Mostly FEAR: slow, tactical, lethal gunfights against smart enemies, wrapped in heavy psychological horror |
| Structure | Handcrafted campaign + sanctuary hub (research, crafting, characters) that darkens with the story |
| Opening | A drowned monastery |
| Art | Evolves: photoreal ruin -> infernal gothic epic -> biomechanical surrealism |
| Hero | A grieving father, voiced |
| Combat | Slow motion (**the Hush**) + dark powers + a lantern that reveals and burns |
| Arsenal | Real, heavy guns, reforged into hellish versions with alternate fire |
| Intensity | Extreme gore and dread; jump scares rare and earned |
| Fears | Being stalked, reality breaking, body horror, drowning |
| Scope | 7 levels + hub, 11 demon types + a stalker, 5 bosses, 8 weapons |
| Music | Sacred chant -> dark ambient -> industrial metal, one lullaby running through all of it |
| Ending | One authored, devastating ending |
| Difficulty | 4 levels; the default is tense but fair |

## 2. Premise

**Callum Reeve** is a salvage diver. Three years ago his daughter **Nell** went into the
water at **Skerrow Abbey**, a monastery swallowed by the North Sea flood of 1953. Tonight,
on a dead radio channel, she called him. He takes his line, his lamp and a pistol, and dives.

Beneath the nave there is a door. An order called **the Ostiaries**, the doorkeepers, guarded
it for nine hundred years with one rule carved everywhere in the stone:

> **THREE KNOCKS ARE GRIEF. DO NOT ANSWER.**

### World pillars
- **The Dread** is a substance: black water that rises through hell, made from the grief of the living.
- **The Low Door** opens only to someone who is mourning.
- **The Answerer** is the order's name for the Devil. He never lies. He only answers what is asked.
- **The Fathom** is a towering, dripping thing in a ruined diving suit, trailing a rope. It cannot be killed. It follows Callum all the way down.

## 3. The descent

| # | Level | Art phase | Fear | New | Boss |
|---|---|---|---|---|---|
| 0 | **The Drowned Abbey** | Photoreal | Drowning | Tutorial, pistol, lantern, the Hush | first sight of the Fathom |
| H | **The Lamp Room** (hub) | Warm sanctuary | none, at first | Brother Anselm, Sister Maud, research, forge | |
| 1 | **The Ossuary of the Unanswered** | Photoreal/gothic | Crypts, claustrophobia | Shotgun, carbine | **The Abbot** -> *the Tether* |
| 2 | **14 Tarn Road** | Photoreal, breaking | Reality breaking, being stalked | Harpoon gun | the Fathom (survive) |
| 3 | **The Black Cisterns** | Gothic/organic | Drowning, the deep | Revolver | **The Raft** -> *the Caul* |
| 4 | **The Cathedral of Ash** | Infernal gothic epic | Scale, fire | Censer launcher, the Vigil (flame) | **The Cantor** -> *the Keening* |
| 5 | **The Choirworks** | Biomechanical | Body horror | The Choir (organ gun) | **The Organist** |
| 6 | **The Low Door** | Surreal | All of it | | **The Answerer** (3 phases) |

## 4. Systems

**The Hush.** Slow motion drawn from a breath meter. Bullet trails, shockwaves, muffled world, heartbeat.

**Dread meter.** Dark powers, darkness and the Fathom raise Dread. High Dread makes powers stronger
and reality less reliable: whispers, false footsteps, apparitions, walls that breathe. Altars and
lamplight lower it. The game's horror director reads this meter.

**Lantern.** Lights the world, reveals hidden writing, doors and shades. Focused, it burns umbral flesh. Uses tallow.

**Powers.** *Tether* (soul chain: drag enemies, pull yourself to anchors), *Caul* (blood membrane that
absorbs and returns damage), *Keening* (a scream that staggers, shatters bone walls and opens secrets).

**Weapons (8) and their hellforged forms**

| Weapon | Hellforged | Alt fire |
|---|---|---|
| Service pistol | **Penitent** | Marks, then detonates every mark |
| Pump shotgun | **The Maw** | Vomits a cone of burning ichor |
| Carbine | **Litany** | Homing stigmata rounds |
| Harpoon gun | **Longinus** | Explosive spear; impales to walls |
| Revolver | **Judgement** | Ricocheting, piercing round |
| Censer launcher | **Immolator** | Lingering hellfire field |
| The Vigil (flamer) | **Paschal** | Fire wall |
| The Choir | **Requiem** | A black note that drags enemies in |

**Crafting.** Iron, Bone, Ichor, Reliquary shards. Craft ammo, tinctures, censer bombs and tallow anywhere
from the Kit; reforge weapons at Maud's forge.

**Research.** Killing and *studying* demons (hold the lantern on them) yields knowledge. Three branches:
**Flesh** (body), **Iron** (weapons), **Dark** (powers and lantern). 24 nodes. The bestiary fills in as you learn,
and revealed weaknesses do bonus damage.

**Secrets.** Lantern-only doors, Keening walls, Tether routes, drowned caches, **21 toys** hidden across hell, and
over 50 lore pieces (journals, inscriptions, tapes).

**Squad AI.** Armed demons use cover, flank, suppress, flush with grenades, call out what they see, and panic.

**Gore.** Dismemberment by limb, wounds, blood that spreads over surfaces, growing pools, impalement, gibs, ragdolls.

## 5. Bestiary

Drowned - Shriven (squad riflemen) - Suppliant (inverted crawler) - Gorger (spitter) - Shade (seen only by lantern) -
Flagellant (chain berserker) - Congregation (fused brute) - Thurible (floating censer, wards others) -
Lamprey (waits in black water) - Doorbearer (carries an iron door) - Seraph (burning flier) - **The Fathom**.

## 6. Technology

- **Godot 4.7.2**, Forward+ / Vulkan. GPU: RTX 3060 Ti, target 30-60 fps with an automatic resolution governor (FSR2).
- Rendering: volumetric fog, SSAO/SSIL, screen-space reflections, optional SDFGI, reflection probes, ACES/AgX tonemapping, TAA.
- Custom shaders: architecture uber-shader (wetness, blood, *living corruption* that turns stone to flesh), skin with
  subsurface and wounds, black water, lava, umbral bodies, volumetric fire, soul fire, screen-space lens stack
  (grain, halation, chromatic aberration, dread distortion, Hush radial blur, wet lens, heat haze), per-level grading.
- **Blender forge** (`tools/blender`): demons sculpted by script from CC0 human anatomy, voxel fused, detailed, baked and
  rigged to one shared skeleton; architecture kit; weapons and arms.
- **Audio forge** (`tools/audio`): neural voice acting with per-character DSP; layered SFX from CC0/CC-BY Freesound
  recordings; a score composed in code from real orchestral, organ and choir samples, delivered as adaptive stems.
- Levels are authored in code with a level kit, so geometry, lighting, scripting and story sit together.

## 7. Delivery

- `build/windows/` holds the ready-to-run game (split packs, each under GitHub's 100 MB limit); clone and double-click.
- A zip of the same folder.
- `docs/CREDITS.md` records the source and licence of every third-party asset.
