class_name Data
## Everything written down: weapons, research, recipes, bestiary, lore.

const ORDER := ["pistol", "shotgun", "carbine", "harpoon", "revolver", "censer", "vigil", "choir"]
const W := {
	"pistol": {name = "Service Pistol", hell = "PENITENT", desc = "Your father's sidearm. It has never once jammed, and never once helped.", hdesc = "It remembers every name you give it. ALT: each hit marks a sinner. Fire the alt to call all marks due.", dmg = 26.0, mag = 12, max = 96, rate = .16, auto = false, spread = .55, kick = 1.5, reload = 1.55, range = 90.0, force = 3.0, ammo = "9 mm", cost = {iron = 30, bone = 20, ichor = 15, relic = 1}, loud = 1.0, limb = .6, zoom = .82},
	"shotgun": {name = "Pump Shotgun", hell = "THE MAW", desc = "Twelve bore. An argument that is over before it is heard.", hdesc = "It has grown teeth, and an appetite. ALT: vomits a cone of burning ichor.", dmg = 15.0, pellets = 9, mag = 6, max = 42, rate = .86, auto = false, spread = 4.2, kick = 6.5, reload = .56, shell = true, range = 34.0, force = 9.0, ammo = "12 bore", cost = {iron = 45, bone = 35, ichor = 25, relic = 1}, loud = 1.6, limb = 2.2, zoom = .9},
	"carbine": {name = "Sterling Carbine", hell = "LITANY", desc = "The Engineers left forty of these on the stairs. None of them were empty.", hdesc = "Every round is a word of the same prayer. ALT: three stigmata that find their own way in.", dmg = 19.0, mag = 34, max = 204, rate = .105, auto = true, spread = 1.25, kick = 1.15, reload = 2.0, range = 80.0, force = 3.5, ammo = "9 mm long", cost = {iron = 60, bone = 30, ichor = 30, relic = 1}, loud = 1.1, limb = .7, zoom = .78},
	"harpoon": {name = "Harpoon Gun", hell = "LONGINUS", desc = "Yours. Pneumatic, four hundred feet of line, and enough spring to nail a man to a church.", hdesc = "The spear that went into His side. ALT: the head detonates on your word.", dmg = 185.0, mag = 1, max = 18, rate = .5, auto = false, spread = .05, kick = 5.0, reload = 1.35, range = 120.0, force = 26.0, ammo = "spears", proj = true, cost = {iron = 60, bone = 50, ichor = 35, relic = 2}, loud = .7, limb = 3.0, zoom = .55},
	"revolver": {name = "Harbourmaster's Revolver", hell = "JUDGEMENT", desc = "He shot himself with it in 1968. It went on firing for some time.", hdesc = "It does not miss. It only chooses. ALT: a verdict that passes through everyone, and turns corners.", dmg = 118.0, mag = 6, max = 42, rate = .52, auto = false, spread = .15, kick = 7.0, reload = 2.3, range = 140.0, force = 12.0, ammo = ".455", cost = {iron = 70, bone = 45, ichor = 45, relic = 2}, loud = 1.8, limb = 2.0, pierce = 1, zoom = .62},
	"censer": {name = "Censer Launcher", hell = "IMMOLATOR", desc = "Maud's work. It throws blessed charcoal and a quarter-pound of cordite. The blessing is the part that does the damage.", hdesc = "The smoke has learned to stay. ALT: a lingering field of hellfire.", dmg = 150.0, mag = 4, max = 20, rate = .8, auto = false, spread = .4, kick = 5.0, reload = 2.5, range = 80.0, force = 18.0, ammo = "censers", proj = true, cost = {iron = 90, bone = 50, ichor = 60, relic = 2}, loud = 1.5, limb = 3.0, zoom = .9},
	"vigil": {name = "The Vigil", hell = "PASCHAL", desc = "An Easter candle, eleven feet long, rendered down into something you can carry. It has not gone out since 1105.", hdesc = "He is risen. So is everything else. ALT: draws a wall of standing fire.", dmg = 9.5, mag = 100, max = 300, rate = .06, auto = true, spread = 5.0, kick = .12, reload = 2.4, range = 9.5, force = .6, ammo = "tallow oil", flame = true, cost = {iron = 80, bone = 60, ichor = 80, relic = 3}, loud = .6, limb = .3, zoom = .95},
	"choir": {name = "The Choir", hell = "REQUIEM", desc = "Five pipes torn from the Great Organ. They still have singers in them.", hdesc = "One note, held until the world leans in to listen. ALT: a black note that drags everything towards it.", dmg = 46.0, mag = 20, max = 80, rate = .34, auto = true, spread = 1.0, kick = 2.6, reload = 2.8, range = 100.0, force = 9.0, ammo = "breath", beam = true, cost = {iron = 110, bone = 90, ichor = 110, relic = 3}, loud = 1.4, limb = 1.4, zoom = .8},
}

## Research. br 0 Flesh, 1 Iron, 2 Dark. pre = needed node. Costs are Insight.
const R := {
	"f1": {br = 0, name = "Diver's Heart", desc = "+25 maximum health.", cost = 2}, "f2": {br = 0, name = "Cold Blood", desc = "Wounds you ignore for five seconds close to the next quarter.", cost = 3, pre = "f1"},
	"f3": {br = 0, name = "Second Wind", desc = "Melee kills restore 12 health.", cost = 3, pre = "f1"}, "f4": {br = 0, name = "Sea Legs", desc = "Sprint and slide a fifth faster. Falls no longer hurt.", cost = 4, pre = "f2"},
	"f5": {br = 0, name = "Bitter Medicine", desc = "Tinctures restore everything, and calm the Dread by half.", cost = 4, pre = "f3"}, "f6": {br = 0, name = "Dead Weight", desc = "Your blows break bones: double melee damage, and brutes stagger.", cost = 5, pre = "f3"},
	"f7": {br = 0, name = "Not Today", desc = "Once per checkpoint, a killing blow leaves you at one breath of life, with the Hush falling.", cost = 7, pre = "f4"}, "f8": {br = 0, name = "Drowned Man's Peace", desc = "+50 maximum health. Black water no longer burns.", cost = 9, pre = "f7"},
	"i1": {br = 1, name = "Quick Hands", desc = "Reload a quarter faster.", cost = 2}, "i2": {br = 1, name = "Deep Pockets", desc = "Carry half as much ammunition again.", cost = 3, pre = "i1"},
	"i3": {br = 1, name = "Steady Breath", desc = "Half recoil and spread while aiming.", cost = 3, pre = "i1"}, "i4": {br = 1, name = "Anatomy", desc = "+40% damage to heads and revealed weaknesses.", cost = 4, pre = "i3"},
	"i5": {br = 1, name = "Scavenger", desc = "Demons drop half as much material again.", cost = 4, pre = "i2"}, "i6": {br = 1, name = "Butcher", desc = "Severing a limb showers its neighbours in burning ichor.", cost = 6, pre = "i4"},
	"i7": {br = 1, name = "Second Censer", desc = "Censer bombs burst twice.", cost = 6, pre = "i5"}, "i8": {br = 1, name = "Hellsmith", desc = "Hellforged weapons deal a quarter more, and alternate fire costs half.", cost = 9, pre = "i6"},
	"d1": {br = 2, name = "Long Breath", desc = "The Hush lasts half as long again.", cost = 2}, "d2": {br = 2, name = "Trimmed Wick", desc = "The lantern burns half the tallow, and reaches further.", cost = 3, pre = "d1"},
	"d3": {br = 2, name = "Reaper's Quiet", desc = "Every kill gives back a piece of the Hush.", cost = 4, pre = "d1"}, "d4": {br = 2, name = "Burning Gaze", desc = "The focused lantern sears twice as hot and blinds what it touches.", cost = 4, pre = "d2"},
	"d5": {br = 2, name = "Long Rope", desc = "The Tether reaches half as far again, and tears what it drags.", cost = 5, pre = "d3"}, "d6": {br = 2, name = "Red Mirror", desc = "The Caul returns double what it drinks.", cost = 6, pre = "d5"},
	"d7": {br = 2, name = "Full Voice", desc = "The Keening kills the weak outright.", cost = 7, pre = "d6"}, "d8": {br = 2, name = "Communion", desc = "At high Dread, your powers cost nothing. The Dread rises all the same.", cost = 9, pre = "d4"},
}
const BRANCH := ["FLESH", "IRON", "DARK"]

const CRAFT := [
	{id = "am_pistol", name = "9 mm rounds", n = 24, need = "pistol", iron = 4, bone = 0, ichor = 1}, {id = "am_shotgun", name = "12 bore shells", n = 8, need = "shotgun", iron = 6, bone = 2, ichor = 1},
	{id = "am_carbine", name = "Carbine magazine", n = 34, need = "carbine", iron = 7, bone = 0, ichor = 1}, {id = "am_harpoon", name = "Spears", n = 3, need = "harpoon", iron = 8, bone = 6, ichor = 0},
	{id = "am_revolver", name = ".455 rounds", n = 6, need = "revolver", iron = 8, bone = 2, ichor = 2}, {id = "am_censer", name = "Censer rounds", n = 3, need = "censer", iron = 9, bone = 3, ichor = 5},
	{id = "am_vigil", name = "Tallow oil", n = 60, need = "vigil", iron = 0, bone = 8, ichor = 6}, {id = "am_choir", name = "Bottled breath", n = 14, need = "choir", iron = 4, bone = 6, ichor = 8},
	{id = "tincture", name = "Tincture of Wormwood", n = 1, need = "", iron = 0, bone = 4, ichor = 8, desc = "Heals 60. Bitter as anything."}, {id = "bomb", name = "Censer Bomb", n = 1, need = "", iron = 7, bone = 2, ichor = 5, desc = "Blessed charcoal and cordite."}, {id = "tallow", name = "Tallow", n = 1, need = "", iron = 0, bone = 6, ichor = 2, desc = "Refills the lantern. Don't ask whose."},
]

const B := {
	"drowned": {name = "The Drowned", weak = "Fire. The head.", text = "They came down for warmth and could not get warm. A drowned man walks with his lungs still full, which is why they do not speak. When they open their mouths it is only the sea coming out.\n\nThey feel nothing below the neck. Take the legs and they will come on their hands."},
	"suppliant": {name = "Suppliant", weak = "Shotgun. Kick it off you.", text = "One who begged so long that the knees set. Hell, which wastes nothing, turned the joints about and gave it a use for them. It hunts along ceilings. You will hear the fingernails first."},
	"gorger": {name = "Gorger", weak = "The belly. Stand well back.", text = "It eats grief, and cannot keep it down. The bile strips paint. Shoot the sac and it does your work for you, and for anyone standing near it."},
	"shriven": {name = "The Shriven", weak = "Flank them. They fear the Hush.", text = "Forty Royal Engineers, sent below in 1971 to find out what the noise was. They have been confessing to each other ever since. They still fight like soldiers: they talk, they cover, they go round.\n\nThey remember being afraid. Use that."},
	"flagellant": {name = "Flagellant", weak = "Legs. Never let it close.", text = "He whips himself for a sin he has forgotten, and whips you because you might remember it. The chain reaches further than you think. When he screams, move."},
	"shade": {name = "Shade", weak = "Lantern light. Nothing else.", text = "What is left when a person is grieved for longer than they lived. It has no face, because nobody can recall it exactly. It exists only where the lamp says it does. Hold the beam on it and it remembers it is dead."},
	"congregation": {name = "Congregation", weak = "The faces in its back. Fire.", text = "Seven parishioners who agreed to be together always. The one in the middle regrets it. It hits like a falling wall, and walls do not stop it."},
	"thurible": {name = "Thurible", weak = "Shoot it first.", text = "A saint's skull, hung in smoke. While it swings, those beneath it cannot be hurt. The monks made these. The monks thought they were helping."},
	"lamprey": {name = "Lamprey", weak = "Stay out of the black water.", text = "The Dread is deep, and things have had nine hundred years to grow in it. It finds you by your heartbeat, which ought to have told you something."},
	"doorbearer": {name = "Doorbearer", weak = "Go round. Or go through, with a spear.", text = "Every Ostiary who opened his door was given it to carry. He will not put it down. He will not let you by. Behind the iron he is only an old man."},
	"seraph": {name = "Seraph", weak = "The harpoon. The Tether.", text = "They burn because they are looking at something. Whatever it is, it is behind you."},
	"fathom": {name = "The Fathom", weak = "None known. Run.", text = "Nine feet tall in a dead man's diving suit, dragging a rope. Bullets annoy it. It has followed us from the first stair.\n\nBrother Anselm says it is not one of his. Captain Hale's men emptied nine magazines into it, and it only looked at them, and held out its hand."},
	"abbot": {name = "Abbot Aldous", weak = "The bell, when it swings.", text = "He carved the rule himself. Then one night the knocking had his brother's laugh. They sewed the bell over his head so he would never hear anything else."},
	"raft": {name = "The Raft", weak = "The hands that hold it together.", text = "The first of them grabbed hold of the second. That was in 1349. No one has let go since."},
	"cantor": {name = "The Cantor", weak = "The open mouth, mid-note.", text = "It sings every prayer that was ever granted, all at once, in the voices of those who wished they had never asked."},
	"organist": {name = "The Organist", weak = "His pipes, one by one.", text = "He takes the thing you cannot carry, and stretches it, and dries it, and draws it into a pipe. Then he plays it back to you. He believes this is kindness."},
	"answerer": {name = "The Answerer", weak = "Ask it nothing.", text = "We never wrote its name. We wrote what it does.\n\nIt answers."},
}

const LEVELS := [
	{id = "abbey", name = "THE DROWNED ABBEY", sub = "Skerrow, forty feet down", script = "res://scripts/levels/abbey.gd"},
	{id = "hub", name = "THE LAMP ROOM", sub = "The last lit place", script = "res://scripts/levels/hub.gd"},
	{id = "ossuary", name = "THE OSSUARY OF THE UNANSWERED", sub = "First stair", script = "res://scripts/levels/ossuary.gd"},
	{id = "house", name = "14 TARN ROAD", sub = "Home", script = "res://scripts/levels/house.gd"},
	{id = "cisterns", name = "THE BLACK CISTERNS", sub = "Third stair", script = "res://scripts/levels/cisterns.gd"},
	{id = "cathedral", name = "THE CATHEDRAL OF ASH", sub = "Fourth stair", script = "res://scripts/levels/cathedral.gd"},
	{id = "choirworks", name = "THE CHOIRWORKS", sub = "Fifth stair", script = "res://scripts/levels/choirworks.gd"},
	{id = "door", name = "THE LOW DOOR", sub = "", script = "res://scripts/levels/door.gd"},
]
## the order you walk them in; the hub sits between descents
const PATH := ["abbey", "hub", "ossuary", "hub", "house", "hub", "cisterns", "hub", "cathedral", "hub", "choirworks", "hub", "door"]

const TIPS := ["Three knocks are grief. Do not answer.", "The lantern shows what the dark is ashamed of.", "The Shriven were soldiers. They will go round. So should you.", "Below the neck, the Drowned feel nothing.", "The Hush is borrowed. It is taken back at the worst moment.", "Study a demon with the lamp. Knowing its name is worth a magazine.", "Dread makes you stronger. That is how it gets in.", "If you can hear it dragging the rope, you have time. If you cannot, you do not.", "Stand near a candle for a moment. Nobody will mind.", "The walls are only stone. Mostly.", "Some doors only exist in lamplight.", "He never lies.", "Aim for the thing they are proud of.", "Nobody down here is short of breath.", "Maud sleeps with a shotgun. So should you.", "Count the stairs."]

## Lore: id -> [title, author, body]
const L := {
	"ab_rule": ["The Rule", "carved above the west door", "THREE KNOCKS ARE GRIEF.\nDO NOT ANSWER.\n\nBeneath it, scratched much later and much lower, at the height of a child: hello"],
	"ab_ferry": ["Ferry timetable, 1953", "Skerrow Pier Co.", "Last sailing 31 January, cancelled on account of weather.\n\nIn pencil: They rang the bell all night. We thought it was for help. Father Dunne says it was to cover the sound of the other thing."],
	"ab_log": ["Dive log, C. Reeve", "your own hand", "Vis 2 m. Silt. Nave roof sound. West door shut from the inside.\n\nYou have no memory of writing this. The date has run."],
	"ab_sac": ["The sacristan's note", "unsigned", "The sea did not break in. I want that written somewhere. The sea was asked. The brothers opened the sluices themselves, from below, and stood with their hands on the wheel until it was over their heads. Water is heavy. They wanted something heavy on top of it."],
	"ab_photo": ["School photograph, 1994", "Skerrow Primary, Year 3", "Twenty-two children squinting into the sun. One face has been worn away, by a thumb, over a very long time."],
	"ab_list": ["Shopping list", "in crayon", "bred\nmilk\nNEW BATRY FOR THE RADYO\nsomthing for dad he is sad"],
	"hu_wick": ["On the trimming of the wick", "Anselm of Skerrow", "Cut square. Never let it gutter. If it gutters, do not look at the door. If you look at the door, do not look at the gap beneath it. If you have looked at the gap, trim the wick, and pray, and do not tell the others what you saw standing there."],
	"hu_maud": ["Maud's bench book", "M. Harkin", "Item: one diver. Walks well for his condition. Eats nothing and has not noticed. Asked him was he tired and he had to think about it. I have seen that before.\n\nItem: more iron."],
	"hu_roll": ["Roll of the Ostiaries", "vellum, 1105 to 1953", "Four hundred and eleven names. Beside each, a year, and beside each year, one of two words. HELD. ANSWERED.\n\nThe last name is Anselm. There is no word beside it. The ink pot is still wet."],
	"hu_letter": ["A letter, never sent", "Brother Anselm", "To whoever is next. I am sorry. I would like to say I looked for someone wicked. I looked for someone who would not leave."],
	"hu_song": ["The Lamp Song", "hummed, then written down", "Low, low, the water low,\ndown where all the lanterns go.\nCount to three and close the door.\nI won't knock here any more.\n\nMaud says every child on the coast knew it. She says nobody ever taught it to them."],
	"hu_shell": ["Limpet shell", "found in your boot", "There is a barnacle growing on the sole. It is the size of a coin. It would take years."],
	"os_cuth": ["The case of Brother Cuthwin", "chapter minutes, 1211", "He heard his wife at the door, and he answered. We walled him in on the Tuesday. On the Wednesday he knocked from the inside. We agreed that it was not him. On the Friday it stopped, and we agreed that it had been."],
	"os_tally": ["Bone tally", "the charnel keeper", "Skulls, 11,604. Left hands, 11,604. Right hands, 9,020.\n\nI have counted three times. The door takes the hand that opens it."],
	"os_ald1": ["Abbot Aldous, first letter", "to the Bishop of Durham", "It is quite safe. It is only a noise. I have had the rule carved above every arch, so that no man may say he did not know."],
	"os_ald2": ["Abbot Aldous, last letter", "to no one", "It had his laugh. You would have to have known him. He laughed before the joke, always, because he could not wait for you to get there. It laughed, and I thought, let it be a devil. Let it be anything. I only want to be in the room."],
	"os_hale": ["Requisition", "Capt. J. Hale, R.E.", "Respirators, 40. Reason: morale.\nChaplain, 1. Reason: the men have asked.\nChaplain, 1. Reason: see above."],
	"os_wall": ["Scratched in the plaster", "small, neat letters", "It is not dark if you shut your eyes first. Then it is your dark."],
	"os_lowe": ["Private Lowe's paybook", "bloodstained twice", "Cause of discharge: deceased.\nCause of discharge: deceased.\nRemarks: soldier was polite about it."],
	"os_beads": ["Rosary of finger bones", "worn smooth", "Fifty-nine beads. A tag in Latin: one for each time I nearly did."],
	"ho_paper": ["The Skerrow Gazette", "10 November 1994", "FATHER, 38, LOST AT SKERROW\n\nA local salvage diver is missing, presumed dro-\n\nThe rest is burnt. Your thumb fits the edge of the burn exactly."],
	"ho_report": ["School report", "Skerrow Primary", "Nell is a bright, brave child who does not always think before she acts. She tells wonderful stories about the abbey. We would gently suggest that somebody ask where she hears them."],
	"ho_note": ["Note on the fridge", "Ellen", "Gone to Mum's. Dinner in oven. TALK TO HER, Cal. Not about the boat. Just talk."],
	"ho_wall": ["Behind the wallpaper", "not your handwriting", "is this right? is this what the hall was like? he said yellow. he did not say which yellow. I have tried all the yellows"],
	"ho_diary": ["Nell's diary, 8 November", "purple ink", "The bell rang again. Dad says there isn't a bell. I told the radio about it and the radio said come and see."],
	"ho_phone": ["Telephone bill", "October 1994", "9 Nov, 16.04. Ten minutes. It is the only call on the page. The number is the coastguard's. The coastguard's line was closed in 1978."],
	"ho_growth": ["Pencil marks on a door frame", "", "Nell 4. Nell 5. Nell 6. Nell 7. Nell 8.\n\nAbove them, in fresher pencil, higher and higher up the frame, past your own head: 12. 19. 27. 35."],
	"ho_box": ["The empty box", "undertaker's receipt", "One casket, oak, adult.\n\nYou read the last word again. It has to be a mistake."],
	"ci_rose": ["Logbook of the Margaret Rose", "lost 1968", "Skipper says there is a man in the nets, and he is alive, and he is asking what year it is. Skipper says throw him back."],
	"ci_line": ["A cut line", "8 mm braided, your knots", "The end is clean. Not frayed, not bitten. Someone put a blade to it. The knife on your belt has rope fibre in the serrations."],
	"ci_plague": ["Ship's manifest, 1349", "", "Cargo: the sick of Whitby, 212 souls, to be put ashore at Skerrow for the brothers' care. Not landed. The brothers would not open their door."],
	"ci_keeper": ["The cistern keeper", "", "I skim it every morning. You would be surprised what floats. Wedding rings, mostly. People let go of the rest, but they always bring the ring."],
	"ci_hand": ["Mortuary slip", "Skerrow Cottage Hospital, 9.11.94", "Female child, 8 yrs. Hypothermia. DISCHARGED, 12.11.94.\n\nThe ink swims when you hold the lamp on it. It must be another child."],
	"ci_tide": ["Tide table", "revised by hand", "High water: 0414.\nHigh water: 0414.\nHigh water: 0414."],
	"ci_bottle": ["Message in a bottle", "", "Whoever finds this, I am all right. It is quite warm. There are lots of us. Please tell my mum it wasn't the boat's fault. T. Hargreave, 11."],
	"ca_rain": ["The Prayer for Rain", "wall painting", "Forty kneeling figures, and rain. Forty kneeling figures, and rain to the waist. Forty hands. Rain."],
	"ca_ledger": ["Ledger of the Granted", "vol. 9,114", "Asked: that my son come home.\nGranted. (See: in what condition.)\nAsked: that it stop.\nGranted."],
	"ca_mother": ["Ex-voto tablet", "tin, painted", "IN THANKS. She asked that her baby never leave her. The painter has been careful with the stitches."],
	"ca_bell": ["Founder's mark, the great bell", "", "I was cast from the rings of widows. I am in tune with them."],
	"ca_nail": ["Pilgrim badge", "", "On the front, a door. On the back, in tiny letters: it was so good to hear him."],
	"ca_saint": ["Saint Ostia, legend of", "Golden Legend, margin", "She was asked at the gate what she carried, and said, my daughter, and they looked, and it was only a wet dress. They let her in. That was the first mistake."],
	"ca_child": ["Prayer, in crayon", "still warm", "dear god please send my dad back up\nlove nell\nps he is a good swimer"],
	"wo_spec": ["Pipe specification", "The Choirworks", "Stop 7: Vox Humana. Scale: one adult. Voicing: remove hope last, it carries the upper partials."],
	"wo_foreman": ["Shift notes", "the foreman", "Pressure up on the 1994 line. Been up for years. Whoever that one is, somebody up there will not let him go. Lovely tone. Do not cut."],
	"wo_still": ["The still", "brass plate", "GRIEF, raw: 400 parts. Yields DREAD, fine: 1 part.\nMind the drips. They know their own names."],
	"wo_inv": ["Inventory", "", "Lullabies, 1. Do not lend out."],
	"wo_hale": ["Capt. Hale's last order", "R.E., undated", "Cease fire on the tall one. That is an order. I walked up to it tonight. It put the rope in my hand and pointed up. God help me, I had the men to think of. I gave it back."],
	"wo_ans": ["Anselm's confession", "folded very small", "I knew when he came in. You learn the step. The living come down those stairs as if the stairs might hurt them."],
	"wo_belly": ["Tag, tied to a pipe", "", "REEVE, C.\nPitch: E flat, falling.\nPlayed: nightly."],
	"wo_apology": ["Written on the inside of a lung", "", "sorry sorry sorry sorry sorry sorry sorry I thought it was my wife"],
	"do_table": ["Place setting", "", "Three plates. One small. The small one is clean and dry. The big one is full of sea."],
	"do_book": ["The Answerer's book", "blank, but for one page", "Q. Is she alive?\n\nNobody has ever asked me that. They always ask me where."],
	"do_last": ["The last rule", "carved on the inside of the door", "THREE KNOCKS ARE LOVE.\nDO NOT ANSWER."],
}
const TOYS := ["Rubber duck", "Wooden elephant", "Tin whistle", "One red mitten", "Marble, cat's eye", "Paper boat", "Spinning top", "Yo-yo, no string", "Glass horse", "Wind-up fish", "Button eye", "Skipping rope", "Pocket torch", "Jigsaw piece, sky", "Plastic tiara", "Shell necklace", "Lead diver", "Bell from a cat", "Music box key", "Left shoe", "Crayon drawing: DAD"]
const TOYNOTE := "Nell's. | You put it in your pocket, next to the others."
