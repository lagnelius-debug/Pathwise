local addonName, Pathwise = ...

-- Classic Era dungeons for the dungeon guide (Core/DungeonGuide.lua), in
-- level order.
--   id         the dungeon's area ID (what QuestieDB tags its quests with,
--              as zoneOrSort), or a name when that's in `area` (a wing) or
--              not known
--   area       the area ID when `id` isn't it
--   wing       a wing's own name (Scarlet Monastery), for /pw dungeon
--   quests     quest IDs that belong to it, besides the ones QuestieDB tags
--              with its area (a wing: only these and the area's unlisted)
--   notQuests  quest IDs tagged with its area that aren't its own
--   alt        more area IDs its quests may be tagged with
--   min, max   the usual level range
--   faction    only listed for that faction (it's in their capital)
--   entrances  { areaId, x, y } with x, y 0-100 on that zone
--   instance   the instance ID inside (GetInstanceInfo's 8th value)
--   bosses     { name, where } in the usual order through the dungeon;
--              the guide inside names the quest bosses with their place
--              in this order (names as in QuestieDB, English client)
-- Area IDs, alternative IDs and entrances are from QuestieDB's dungeon
-- table (support/Zones/dungeons.lua, GPL-3.0), instance IDs from its
-- instanceIdToAreaId; level ranges and the boss order are the usual ones
-- from leveling guides (every boss name checked against QuestieDB's NPCs).

Pathwise.Data.Dungeons = {
  {
    id = 2437, name = "Ragefire Chasm", min = 13, max = 18, faction = "Horde", instance = 389,
    entrances = { { 1637, 52.6, 49 } },
    bosses = {
      { "Oggleflint", "troggs at the start" },
      { "Taragaman the Hungerer", "the big lava cave to the south" },
      { "Jergosh the Invoker", "the cave to the west" },
      { "Bazzalan", "the end, up the slope" },
    },
  },
  {
    id = 718, name = "Wailing Caverns", min = 17, max = 24, instance = 43,
    entrances = { { 17, 46, 36.5 } },
    bosses = {
      { "Lady Anacondra", "the first big cave, to the left" },
      { "Lord Cobrahn", "the ramp up to the north" },
      { "Kresh", "the turtle in the water" },
      { "Lord Pythas", "above the waterfall" },
      { "Skum", "the underwater cave" },
      { "Lord Serpentis", "up the ramp past Skum" },
      { "Verdan the Everliving", "the far end" },
      { "Mutanus the Devourer", "after the Disciple of Naralex's escort, back at the start" },
    },
  },
  {
    id = 1581, name = "The Deadmines", alt = { 10029 }, min = 17, max = 26, instance = 36,
    entrances = { { 40, 42.5, 71.7 } },
    bosses = {
      { "Rhahk'Zor", "the first mine tunnel" },
      { "Sneed's Shredder", "the lumber room" },
      { "Sneed", "the lumber room, after the Shredder" },
      { "Gilnid", "the foundry" },
      { "Mr. Smite", "the cave before the ship" },
      { "Captain Greenskin", "on the ship" },
      { "Edwin VanCleef", "the top deck of the ship" },
      { "Cookie", "the ship's kitchen" },
    },
  },
  {
    id = 209, name = "Shadowfang Keep", alt = { 10014, 10015, 10016, 10017, 10018, 10019 }, min = 22, max = 30, instance = 33,
    entrances = { { 130, 44.8, 67.8 } },
    bosses = {
      { "Rethilgore", "the courtyard cell" },
      { "Razorclaw the Butcher", "the kitchen" },
      { "Baron Silverlaine", "the dining hall" },
      { "Commander Springvale", "the chapel" },
      { "Odo the Blindwatcher", "the stairs past the chapel" },
      { "Fenrus the Devourer", "the wall walk" },
      { "Wolf Master Nandos", "the courtyard before the tower" },
      { "Archmage Arugal", "the top of the tower" },
    },
  },
  {
    id = 719, name = "Blackfathom Deeps", alt = { 10020, 10021 }, min = 24, max = 32, instance = 48,
    entrances = { { 331, 14.5, 14.2 } },
    bosses = {
      { "Ghamoo-ra", "the turtle in the first pool" },
      { "Lady Sarevess", "the naga room" },
      { "Gelihast", "the murloc cave" },
      { "Lorgus Jett", "the cultists' hall" },
      { "Baron Aquanis", "at the Fathom Stone (with Strange Water Globe)" },
      { "Twilight Lord Kelris", "the moonwell room, before the braziers" },
      { "Old Serra'kis", "the pool below" },
      { "Aku'mai", "the end, after the four braziers" },
    },
  },
  {
    id = 717, name = "The Stockade", min = 24, max = 32, faction = "Alliance", instance = 34,
    entrances = { { 1519, 42.3, 58.9 } },
    bosses = {
      { "Targorr the Dread", "the cells on the right" },
      { "Kam Deepfury", "the cells on the left" },
      { "Hamhock", "the cells further in" },
      { "Bazil Thredd", "the far end" },
      { "Dextren Ward", "the last cells" },
    },
  },
  -- Scarlet Monastery: four wings, each a dungeon of its own (own door,
  -- levels, bosses and quests), sharing the area ID QuestieDB tags all
  -- their quests with - so each lists its quests by ID. (Reported: Down the
  -- Scarlet Path, the start of the Cathedral quest's chain in Desolace,
  -- suggested for the whole monastery.) Quests of the area not listed here
  -- count for every wing. Levels: the usual ranges of leveling guides.
  {
    id = "SMGraveyard", area = 796, alt = { 6109, 6386, 10008, 10009, 10010 }, wing = "Graveyard",
    name = "Scarlet Monastery: Graveyard", min = 26, max = 36, instance = 189,
    entrances = { { 85, 82.6, 33.8 } },
    quests = {
      1051, -- Vorrel's Revenge (Vorrel Sengutz, Graveyard)
      1113, -- Hearts of Zeal (Scarlet mobs; the Graveyard's are the easiest)
    },
    bosses = {
      { "Interrogator Vishas", "the crypt halfway" },
      { "Bloodmage Thalnos", "the end" },
    },
  },
  {
    id = 721, name = "Gnomeregan", alt = { 133, 10030, 10031, 10032 }, min = 29, max = 38, instance = 90,
    entrances = { { 1, 24.3, 39.8 } },
    bosses = {
      { "Grubbis", "the cave outside the entrance" },
      { "Viscous Fallout", "the tunnels below" },
      { "Electrocutioner 6000", "the Engineering Labs" },
      { "Crowd Pummeler 9-60", "the Launch Bay" },
      { "Mekgineer Thermaplugg", "the end, the Control Room" },
    },
  },
  {
    id = 491, name = "Razorfen Kraul", alt = { 1717 }, min = 29, max = 38, instance = 47,
    entrances = { { 17, 42.9, 90.2 } },
    bosses = {
      { "Roogug", "early, in the first caves" },
      { "Aggem Thorncurse", "the shaman's den" },
      { "Death Speaker Jargba", "the bramble path" },
      { "Overlord Ramtusk", "the big hut" },
      { "Agathelos the Raging", "the boar pen" },
      { "Charlga Razorflank", "the end, at the top" },
    },
  },
  {
    id = "SMLibrary", area = 796, alt = { 6109, 6386, 10008, 10009, 10010 }, wing = "Library",
    name = "Scarlet Monastery: Library", min = 29, max = 39, instance = 189,
    entrances = { { 85, 82.6, 33.8 } },
    quests = {
      1049, -- Compendium of the Fallen (Horde)
      1050, -- Mythology of the Titans (Alliance)
      1160, -- Test of Lore (Horde)
      96800, -- Past Due (WoW Forever: a book "from the Scarlet Monastery")
    },
    bosses = {
      { "Houndmaster Loksey", "the gallery halfway" },
      { "Arcanist Doan", "the end" },
    },
  },
  {
    id = "SMArmory", area = 796, alt = { 6109, 6386, 10008, 10009, 10010 }, wing = "Armory",
    name = "Scarlet Monastery: Armory", min = 32, max = 42, instance = 189,
    entrances = { { 85, 82.6, 33.8 } },
    quests = {},
    bosses = {
      { "Herod", "the end" },
    },
  },
  {
    id = "SMCathedral", area = 796, alt = { 6109, 6386, 10008, 10009, 10010 }, wing = "Cathedral",
    name = "Scarlet Monastery: Cathedral", min = 35, max = 45, instance = 189,
    entrances = { { 85, 82.6, 33.8 } },
    quests = {
      1048, -- Into The Scarlet Monastery (Horde; Loksey and Herod in the other wings too)
      1053, -- In the Name of the Light (Alliance; the same)
    },
    bosses = {
      { "High Inquisitor Fairbanks", "under the altar" },
      { "Scarlet Commander Mograine", "the end" },
      { "High Inquisitor Whitemane", "after Mograine" },
    },
  },
  {
    id = 722, name = "Razorfen Downs", min = 37, max = 46, instance = 129,
    entrances = { { 17, 49, 93.9 } },
    bosses = {
      { "Tuten'kash", "the gong at the web room" },
      { "Mordresh Fire Eye", "the spiral up" },
      { "Glutton", "the room after Mordresh" },
      { "Amnennar the Coldbringer", "the end" },
    },
  },
  {
    id = 1337, name = "Uldaman", alt = { 1517, 10033 }, min = 41, max = 51, instance = 70,
    entrances = { { 3, 44.6, 12.1 }, { 3, 65.2, 43.5 } },
    bosses = {
      { "Revelosh", "the first cave" },
      { "Ironaya", "the vault (needs the Staff of Prehistoria)" },
      { "Obsidian Sentinel", "past Ironaya" },
      { "Ancient Stone Keeper", "the temple hall" },
      { "Galgann Firehammer", "the dwarf camp" },
      { "Grimlok", "the trogg cave" },
      { "Archaedas", "the end, the Chamber of Khaz'mul" },
    },
  },
  {
    id = 1176, name = "Zul'Farrak", alt = { 978 }, min = 44, max = 54, instance = 209,
    entrances = { { 440, 38.7, 20.1 } },
    bosses = {
      { "Antu'sul", "the basin with the basilisks" },
      { "Theka the Martyr", "the graveyard" },
      { "Witch Doctor Zum'rah", "the graveyard, near Theka" },
      { "Nekrum Gutchewer", "the pyramid, after the prisoners" },
      { "Shadowpriest Sezz'ziz", "the pyramid, after the prisoners" },
      { "Sergeant Bly", "the top of the pyramid stairs (the prisoners' event)" },
      { "Hydromancer Velratha", "the pool" },
      { "Gahz'rilla", "the pool, summoned with the gong mallet" },
      { "Chief Ukorz Sandscalp", "the end, the top of the temple" },
    },
  },
  {
    id = 2100, name = "Maraudon", alt = { 10000 }, min = 46, max = 55, instance = 349,
    entrances = { { 405, 29.1, 62.5 } },
    bosses = {
      { "Noxxion", "Purple wing (the orange crystals side)" },
      { "Razorlash", "Purple wing" },
      { "Lord Vyletongue", "Purple wing, the end" },
      { "Celebras the Cursed", "Inner Maraudon" },
      { "Landslide", "Inner Maraudon, past Celebras" },
      { "Tinkerer Gizlock", "Orange wing" },
      { "Rotgrip", "the waterfall" },
      { "Princess Theradras", "the end, the Earth Song Gorge" },
    },
  },
  {
    id = 1477, name = "The Temple of Atal'Hakkar", alt = { 1417 }, min = 50, max = 56, instance = 109,
    entrances = { { 8, 69.9, 53.5 } },
    bosses = {
      { "Atal'alarion", "the bottom floor, after the six statues" },
      { "Dreamscythe", "the upper ring" },
      { "Weaver", "the upper ring" },
      { "Jammal'an the Prophet", "the upper ring, the centre" },
      { "Ogom the Wretched", "with Jammal'an" },
      { "Morphaz", "the lower ring" },
      { "Hazzas", "the lower ring" },
      { "Shade of Eranikus", "the end, the dragon room" },
      { "Avatar of Hakkar", "the central chamber, the event" },
    },
  },
  {
    id = 1584, name = "Blackrock Depths", alt = { 1585 }, min = 52, max = 60, instance = 230,
    entrances = { { 51, 34.8, 85.3 }, { 46, 29.4, 38.3 } },
    bosses = {
      { "Lord Roccor", "the Ring of Law entrance" },
      { "High Interrogator Gerstahn", "the Detention Block" },
      { "Houndmaster Grebmar", "the Ring of Law path" },
      { "Bael'Gar", "the lava cave" },
      { "Lord Incendius", "the Black Anvil" },
      { "Fineous Darkvire", "the Hall of Crafting" },
      { "General Angerforge", "the West Garrison" },
      { "Golem Lord Argelmach", "the Manufactory" },
      { "Hurley Blackbreath", "the Grim Guzzler" },
      { "Phalanx", "outside the Grim Guzzler" },
      { "Plugger Spazzring", "the Grim Guzzler" },
      { "Ambassador Flamelash", "the Chamber of Enchantment" },
      { "Magmus", "the Imperial Seat doors" },
      { "Emperor Dagran Thaurissan", "the end, the Imperial Seat" },
    },
  },
  {
    id = 2557, name = "Dire Maul", min = 55, max = 60, instance = 429,
    entrances = { { 357, 59.2, 45.1 } },
    bosses = {
      { "Pusillin", "East: the chase from the entrance" },
      { "Zevrim Thornhoof", "East: the pit" },
      { "Hydrospawn", "East: the pool" },
      { "Lethtendris", "East: the ledge" },
      { "Alzzin the Wildshaper", "East: the end" },
      { "Tendris Warpwood", "West: the courtyard" },
      { "Illyanna Ravenoak", "West" },
      { "Magister Kalendris", "West" },
      { "Immol'thar", "West: the pylon room" },
      { "Prince Tortheldrin", "West: the end" },
      { "Guard Mol'dar", "North" },
      { "Stomper Kreeg", "North" },
      { "Guard Fengus", "North" },
      { "Guard Slip'kik", "North" },
      { "Captain Kromcrush", "North" },
      { "King Gordok", "North: the end" },
    },
  },
  {
    id = 1583, name = "Blackrock Spire", alt = { 10003, 10004, 10005, 10006, 10007 }, min = 55, max = 60, instance = 229,
    entrances = { { 51, 34.8, 85.3 }, { 46, 29.4, 38.3 } },
    bosses = {
      { "Highlord Omokk", "Lower Spire" },
      { "Shadow Hunter Vosh'gajin", "Lower Spire" },
      { "War Master Voone", "Lower Spire" },
      { "Mother Smolderweb", "Lower Spire, the spider den" },
      { "Urok Doomhowl", "Lower Spire (summoned)" },
      { "Quartermaster Zigris", "Lower Spire" },
      { "Halycon", "Lower Spire, the worg den" },
      { "Overlord Wyrmthalak", "Lower Spire, the end" },
      { "Pyroguard Emberseer", "Upper Spire" },
      { "Warchief Rend Blackhand", "Upper Spire, the arena" },
      { "The Beast", "Upper Spire" },
      { "General Drakkisath", "Upper Spire, the end" },
    },
  },
  {
    id = 2057, name = "Scholomance", alt = { 10011, 10012, 10013 }, min = 58, max = 60, instance = 289,
    entrances = { { 28, 69.7, 73.2 } },
    bosses = {
      { "Kirtonos the Herald", "the balcony (Blood of Innocents)" },
      { "Jandice Barov", "the hall downstairs" },
      { "Rattlegore", "the Reliquary" },
      { "Ras Frostwhisper", "the Headmaster's Study" },
      { "Instructor Malicia", "the side rooms" },
      { "Doctor Theolen Krastinov", "the side rooms" },
      { "Lorekeeper Polkelt", "the side rooms" },
      { "The Ravenian", "the side rooms" },
      { "Lord Alexei Barov", "the side rooms" },
      { "Lady Illucia Barov", "the side rooms" },
      { "Darkmaster Gandling", "the end, after the side rooms" },
    },
  },
  {
    id = 2017, name = "Stratholme", min = 58, max = 60, instance = 329,
    entrances = { { 139, 31.3, 15.7 }, { 139, 47.9, 23.9 } },
    bosses = {
      { "Timmy the Cruel", "Live: the square" },
      { "Malor the Zealous", "Live: the Crusaders' Square" },
      { "Cannon Master Willey", "Live: the Market Row" },
      { "Archivist Galford", "Live: the library" },
      { "Balnazzar", "Live: the end, the chapel" },
      { "Magistrate Barthilas", "Undead: the gate" },
      { "Baroness Anastari", "Undead: a ziggurat" },
      { "Nerub'enkan", "Undead: a ziggurat" },
      { "Maleki the Pallid", "Undead: a ziggurat" },
      { "Ramstein the Gorger", "Undead: the slaughterhouse" },
      { "Baron Rivendare", "Undead: the end" },
    },
  },
}

-- WoW Forever's new dungeons, added to the list there (in level order).
-- Area IDs, entrances and instance IDs are from QuestieDB's Forever data
-- (support/Forever/Zones/dungeons.lua, instanceIdToAreaId); the bosses are
-- the ones its Forever quests name - unless a dungeon's comment names
-- another source for these or its levels. bossOrder = false: the order
-- isn't known (listed without "Boss 2 of 5" and where). Where no source is
-- named, the level range is
-- estimated from the quests' levels.
if Pathwise.Platform.flavor == "Forever" then
  local forever = {
    -- The Hall of Thanes, beneath Old Ironforge: the four bosses in order
    -- with their places from Warcraft Tavern's guide (the Warcraft Wiki lists
    -- the same four in the same order, Durgen Dirgehammer the end boss).
    -- Faldrim Anvilmar is likely "the spirit of Anvilmar" of The Restless
    -- Dead (no quest in QuestieDB names him, so the guide inside has no step
    -- for him yet). Levels 13-18 from the wiki (Warcraft Tavern: 13-20). The
    -- entrance is QuestieDB's spot, by the Hall's own quest givers (Thom
    -- Filch, "just outside the dungeon"); the way down starts at the stairs
    -- by Deliana, off the Great Forge by the High Seat (the wiki: [44.0,
    -- 51.8]; Warcraft Tavern: 43.5, 52.0). Listed for the Alliance only: a
    -- Horde character could get in, but both sources call it hard to reach
    -- in the middle of Ironforge, and all its quests are the Alliance's.
    {
      id = 16919, name = "The Hall of Thanes", min = 13, max = 18, faction = "Alliance", instance = 3065,
      entrances = { { 1537, 27.63, 47.83 } },
      bosses = {
        { "Faldrim Anvilmar", "circling the tomb in Anvilmar's Rest" },
        { "Magmatus", "a natural cavern down the tunnel from Anvilmar's Rest's south-east corridor, with a Dark Iron Summoner" },
        { "Plunder", "a stone golem patrolling the hallway to the last room" },
        { "Durgen Dirgehammer", "the end; patrolling the middle of the Reliquary of Kings with two Lesser Stone Golems" },
      },
    },
    -- Ruins of Lordaeron: the six bosses in the order of Warcraft Tavern's
    -- walkthrough, with its places (the Warcraft Wiki lists the same, with
    -- Rath'mael the end boss, and the rare Lordaeron Captain, left out
    -- here). Viktor the Vile and The Abandoned are optional encounters,
    -- started at a fireplace and a statue after waves of undead. Edward
    -- Heartweaver isn't a boss: his body is found in the graveyard after
    -- Rath'mael (A Frightened Request). Levels 15-22 from both. The
    -- entrance is up the stairs left of the Undercity's front gate (QuestieDB's
    -- spot; Warcraft Tavern: 72.4, 11.6). Its quests: those QuestieDB tags
    -- with 16611 and its subzones (King's Alley, Lordaeron Graveyard,
    -- Lordamere Overlook, Market Street: QuestieDB's subZoneToParentZone),
    -- but the parts of the Unending Torment chain after the first that it
    -- tags with 16611 (97289, 97291, 97292; 97290 is tagged Undercity):
    -- done in the Undercity for Master Apothecary Faranell, who hands over
    -- the Head of the Baron for the second.
    {
      id = 16611, name = "Ruins of Lordaeron", min = 15, max = 22, instance = 2999,
      alt = { 16612, 16614, 16615, 16617 },
      notQuests = { 97289, 97291, 97292 },
      entrances = { { 1497, 72.48, 11.33 } },
      bosses = {
        { "Witherfang", "patrolling the spider area: down the stairs to the east, through the window on the right" },
        { "The Baron", "an arena to the west, off the way south along the left wall" },
        { "Viktor the Vile", "a burned-down house past the graveyard; its fireplace starts waves of undead (optional)" },
        { "The Abandoned", "a statue with glowing eyes in the courtyard past the graveyard; waves of undead first (optional)" },
        { "Bjork", "up a narrow staircase, then right and through a large window" },
        { "Rath'mael", "the end; a fenced-off summoning circle in the graveyard" },
      },
    },
    -- Excavation Site: Wetlands: the bosses in order with their places from
    -- Warcraft Tavern's guide (the Warcraft Wiki lists the same, with the
    -- Relic Guardian the end boss). The Highland Horror is optional, for the
    -- Alliance quest Horrors in the Highland. The entrance is up a winding
    -- path that starts by the meeting stone near Thelgen Rock (53.9, 65.4).
    {
      id = 16732, name = "Excavation Site: Wetlands", min = 26, max = 33, instance = 2998,
      entrances = { { 11, 47.79, 56.16 } },
      bosses = {
        { "Saltspine", "patrolling the Lost Marsh, down the slope past the entrance" },
        { "Shadetooth", "patrolling Stalker's Thicket, with two Thicket Hunters" },
        { "Highland Horror", "north of the Lost Dig Site (optional)" },
        { "Relic Guardian", "the Site of the Guardian, the end - wake it at the Archival Panel" },
      },
    },
    -- Not in QuestieDB's dungeon list (no area ID, its quests have no
    -- zone): its quests are listed here by ID. Levels, entrance and bosses
    -- from the Warcraft Wiki ("The Drowned City") and Warcraft Tavern's
    -- guide: the six bosses in the guide's order with its places (Zul'Alai
    -- first, Min'loth the Serpent the level 40 end boss). Not listed: its
    -- three rare bosses (Umbra, Gill, "Pyromancer" Braxton), which aren't
    -- always there. Its instance ID isn't known yet. (Reported: its Booty
    -- Bay quests were taken outside dungeon mode.)
    {
      id = "TheDrownedCity", name = "The Drowned City", min = 35, max = 42,
      entrances = { { 33, 21.4, 27.9 } },
      quests = { 95775, 95776, 95787, 95788, 95789, 95791, 96774, 97130 },
      bosses = {
        { "Zul'Alai", "the top of the hill past the entrance cavern" },
        { "Var'Taka", "up the stairs by the central pool, with two priestesses" },
        { "Captain Dreadrise", "patrolling the north side of the central pool" },
        { "Deathless Marrow", "the altar in the western area" },
        { "Primeval Elemental", "underwater, down the pool in the south" },
        { "Min'loth the Serpent", "the far west side, the end" },
      },
    },
    -- The Shaper's Terrace, Un'Goro Crater: not in QuestieDB's dungeon list
    -- and no instance ID known yet. QuestieDB tags its quests with its area
    -- (16985). Entrance, levels (58-60 intended; 55-60 can enter) and
    -- encounters from the Warcraft Wiki ("Shaper's Terrace (instance)"):
    -- five required bosses, Nanaya the end boss, then the optional ones
    -- (Venomridge is one of Panic at the Digsite's targets). The wiki gives
    -- no order or places.
    {
      id = 16985, name = "The Shaper's Terrace", min = 58, max = 60,
      entrances = { { 490, 56, 12 } },
      bossOrder = false,
      bosses = {
        { "Cinder" },
        { "Snowtalon" },
        { "Bolt" },
        { "Vitrix" },
        { "Nanaya" },
        { "Titanosaur" },
        { "Tor'Rel" },
        { "Venomridge" },
        { "Thunderhoof" },
        { "Direhorn Matriarch" },
      },
    },
    -- City of Dalaran: the eight bosses in the intended path of Warcraft
    -- Tavern's guide, with its places (the Warcraft Wiki lists the same
    -- eight; names as in QuestieDB: "Unstable Sentinel", not the guide's
    -- "Sentry"). The guide: any order, as long as the Shade of the Archmage
    -- in the Violet Citadel is last; Lyn the Ignored is secret, summoned
    -- with a Tome of Dalaran. Levels 28-34 from the wiki (the end boss is
    -- 31, its quests 33). The entrance is the sewer grate on Dalaran's west
    -- wall (the wiki: [8, 61] in Alterac Mountains; QuestieDB's spot); the
    -- Image of Archmage Modera in Silverpine Forest gives the key. Its
    -- quests: the eight QuestieDB tags with 16544 (levels 33); its subzones
    -- Dalaran and Fel Grove (16558, 16559: QuestieDB's subZoneToParentZone)
    -- count too. Dalaran's city quests for levels 44-60 (Unstable Magic for
    -- Archmage Celindra, A Taste of Home ...) are tagged 16560 there, which
    -- isn't the dungeon's; notQuests keeps them ordinary quests should
    -- QuestieDB tag them with 16544.
    {
      id = 16544, name = "City of Dalaran", min = 28, max = 34, instance = 2959,
      alt = { 16558, 16559 },
      quests = { 92456, 92457, 92458, 92489, 96984, 96986, 96987, 96988 },
      notQuests = { 96602, 96603, 96609, 96812 },
      entrances = { { 36, 8.46, 59.21 } },
      bosses = {
        { "Atrexis the Grave Knight", "the Underbelly: the arena past three large pipes on the right after the bridge" },
        { "Lyn the Ignored", "a side room off the Underbelly with a summoning circle (optional, secret: summoned with a Tome of Dalaran)" },
        { "Mana Devourer", "the Violet Hold, left from the sewer exit" },
        { "Arcane Anomaly", "where Krasus' Landing was, right of the Violet Hold" },
        { "Fel Ancient", "Runeweaver Square, from the east; Magus Fansy Goodbringer lowers the barrier" },
        { "Arcanic Enigma", "the Path of Renewal, counter-clockwise from Runeweaver Square, with two Mana Phantoms" },
        { "Unstable Sentinel", "a nook by the Magus Commerce Exchange, to the west" },
        { "Shade of the Archmage", "the end; Archmage Modera on the Violet Citadel's steps opens a portal to it" },
      },
    },
  }
  local list = Pathwise.Data.Dungeons
  for _, dungeon in ipairs(forever) do
    local at = #list + 1
    for i, other in ipairs(list) do
      if other.min > dungeon.min then
        at = i
        break
      end
    end
    table.insert(list, at, dungeon)
  end
end
