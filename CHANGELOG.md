# Changelog

Newest first. The release workflow uses the section for the version it
publishes as the release notes.

## 0.62.1

- Pathwise now gets QuestieDB through GetLibQuestieDB, the way QuestieDB
  1.1.12 and newer hand out their library, instead of the LibQuestieDB
  global that QuestieDB is retiring. A later QuestieDB will name in chat
  each addon that still reads the global; Pathwise won't be one of them.
  Nothing changes in the game: quest arrows and pickups work as before,
  and with a QuestieDB older than 1.1.12 Pathwise still uses the global.
  Thanks to QuestieDB's maintainer for the report. (Prepared by the
  nightly agent, issue #15.)

## 0.62.0

- Timed quests: once one is in your quest log (its timer running), it's
  the first step in the To-do window, above everything else, marked
  "Hurry" - no quest work close by and no "on the way" detours first.
  Before, Scalding Mornbrew Delivery in Coldridge Valley (five minutes to
  Durnan Furcutter in Anvilmar) waited while there were troggs to kill
  around it, and the brew went cold.
- A timed quest to pick up comes after the steps around it, says how
  many minutes you'll have, and is never taken by auto-accept: you pick it
  up when you can go straight there. Pathwise knows the timed quests of
  Classic whose text gives the time, and learns any other one the first
  time a character on your account takes it.

## 0.61.1

- WoW Forever no longer warns "Binding header PATHWISE was attempted to be
  loaded more than once" at login. Bindings.xml named the Pathwise header
  on all three key bindings; it now names it only on the first, and the
  bindings stay under the same Pathwise heading in Key Bindings. Thanks to
  Luna on CurseForge for the report and the fix.

## 0.61.0

- Dungeon mode on WoW Forever, The Hall of Thanes: its four bosses in
  order, each with where it is - Faldrim Anvilmar circling the tomb in
  Anvilmar's Rest, Magmatus in the cavern beyond, the golem Plunder in the
  hallway, and Durgen Dirgehammer at the end in the Reliquary of Kings -
  from Warcraft Tavern and the Warcraft Wiki. Inside it, the guide now
  goes boss by boss. Levels 13-18 (an estimate of 12-18 before). The way
  in is down the stairs by the High Seat. (Prepared by the nightly agent,
  issue #8.)

## 0.60.0

- Dungeon mode on WoW Forever, Ruins of Lordaeron: its six bosses in the
  order of the walkthrough, each with where it is - Witherfang in the
  spider area (she was missing), The Baron's arena, the optional Viktor
  the Vile and The Abandoned (started at a fireplace and a statue past the
  graveyard), Bjork, and Rath'mael at the end in the graveyard - from
  Warcraft Tavern and the Warcraft Wiki. Inside it, the guide now goes
  boss by boss. Levels 15-22 (an estimate of 18-25 before).
- Ruins of Lordaeron: the later parts of Unending Torment, done in the
  Undercity for Master Apothecary Faranell, are ordinary quests now
  instead of waiting for dungeon mode; quests in its streets (King's
  Alley, Market Street ...) count as the dungeon's, also for City of
  Dalaran's. (Prepared by the nightly agent, issue #7.)

## 0.59.0

- Dungeon mode on WoW Forever, City of Dalaran: its eight bosses in the
  order of the intended path, each with where it is - Atrexis the Grave
  Knight in the Underbelly, the secret Lyn the Ignored (summoned with a
  Tome of Dalaran), Mana Devourer in the Violet Hold, Arcane Anomaly, the
  Fel Ancient in Runeweaver Square, Arcanic Enigma, the Unstable Sentinel
  and the Shade of the Archmage at the end, through Archmage Modera's
  portal - from Warcraft Tavern and the Warcraft Wiki. Inside it, the
  guide now goes boss by boss. Levels 28-34 (an estimate of 30-37 before).
- Dalaran's city quests (Unstable Magic, A Taste of Home ...) stay
  ordinary quests and never count as City of Dalaran's, even if QuestieDB
  tags them with the dungeon. (Prepared by the nightly agent, issue #6.)

## 0.58.5

- No change in the game: CLAUDE.md now points to the release skill
  (0.58.4), for every release and for merging an approved pull request
  from the nightly agent.

## 0.58.4

- No change in the game: a release skill for Claude Code in the repo
  (.claude/skills/pathwise-release) that does every step of a release -
  tests, simulations, the version in all four TOCs, the changelog, the push,
  and checking the GitHub release and the CurseForge upload - and merges an
  approved pull request from the nightly agent. The zip leaves the .claude
  folder out.

## 0.58.3

- Dungeon mode on WoW Forever, Excavation Site: Wetlands: its four bosses
  in order, each with where it is - Saltspine (the Lost Marsh), Shadetooth
  (Stalker's Thicket), the optional Highland Horror (for Horrors in the
  Highland) and the Relic Guardian at the end - from Warcraft Tavern and
  the Warcraft Wiki. Inside it, the guide now goes boss by boss.
  (Prepared by the nightly agent, issue #5.)

## 0.58.2

- Dungeon mode on WoW Forever, The Drowned City: its six bosses in the
  order you meet them, each with where it is (Zul'Alai at the top of the
  hill past the entrance, ... Min'loth the Serpent at the far west end),
  from the Warcraft Wiki and Warcraft Tavern. Deathless Marrow, Primeval
  Elemental and Min'loth the Serpent were missing, and Zin'aka isn't one of
  them. Levels 35-42. The instance ID isn't known yet, so the boss steps
  don't show inside until it is. (Prepared by the nightly agent, issue #4.)

## 0.58.1

- The Shaper's Terrace (0.58.0), corrected from the Warcraft Wiki: the
  entrance is by the northern pylon in Un'Goro Crater (56, 12), not above
  Marshal's Refuge, so the arrow points the right way now; Vitrix was
  missing among the required bosses (Cinder, Snowtalon, Bolt, Vitrix,
  Nanaya), and the optional ones are known too (Titanosaur, Tor'Rel,
  Venomridge, Thunderhoof, Direhorn Matriarch). The order isn't known yet.

## 0.58.0

- Dungeon mode on WoW Forever: The Shaper's Terrace (levels 58-60) in the
  dungeon list for both factions, with its six quests, the entrance above
  Marshal's Refuge in Un'Goro Crater and its bosses (Bolt, Cinder,
  Snowtalon, Nanaya; the order isn't known yet). Its instance ID isn't
  known yet either, so its boss steps don't show inside. From guides:
  tell us if the entrance or the bosses are off. (Prepared by the nightly
  agent, issue #3.)

## 0.57.2

- Development: pull requests run the offline tests and the real-data
  simulations on GitHub, and a nightly agent can work on issues labelled
  `agent`, proposing each change as a pull request for review. No change
  in game.

## 0.57.1

- Development: real-data simulations in the repository (`tests/sim`) -
  Pathwise with QuestieDB's WoW Forever data and the game's maps, in 140
  scenarios (every zone band for both factions, every dungeon and
  Scarlet Monastery wing, other languages) plus the reported cases, each
  with a time budget per plan, so slowdowns and regressions are caught
  before a release. Every release now runs them first. No change in game.

## 0.57.0

- New spell ranks onto the action bars: learning a higher rank (Frostbolt
  Rank 5) puts it on every action button that held the highest lower rank
  of that spell (Rank 4), and chat says so. A lower rank you keep on a
  button of its own as well (Rank 1, to slow) stays. In combat, or with
  something on the cursor, it waits until it can. Switch it off on the
  Features page.

## 0.56.0

- After dying: once you release, the arrow leads to your body so you can
  resurrect there - before every other step, and even with the To-do
  window closed. Straight there (no flight master serves a ghost). Where
  the body is comes from the game; else where you died; died inside a
  dungeon, its entrance. Next on the arrow leaves it until you die again
  (for the spirit healer). Switch it off on the Features page.
- Bug check: the spawns kept per quest (0.54.5) are let go when the quest
  leaves the log - an item many creatures drop keeps thousands.

## 0.55.0

- Update reminder: copies of Pathwise in your group and guild tell each
  other which version they are (a hidden addon message, as Questie does -
  addons can't go online). When one is newer than yours, chat says so:
  "A newer version of Pathwise is out (0.56.0) - you have 0.55.0. Update
  it on CurseForge." Once per session, and again at each login until
  you've updated. Players with an older one are told back, so the news
  spreads. Switch it off on the Features page.

## 0.54.5

- Smoother play (reported: small stutters while questing). The guide no
  longer re-plans when nothing changed:
  - QUEST_LOG_UPDATE fires much more often than the quest log changes;
    the guide now re-plans only when the log really changed (or the last
    plan is over 10 seconds old).
  - Every bag change (each loot) and skill change re-planned the whole
    guide through the class quests; now only when a class quest step
    changed. A quest log change no longer plans twice.
- And a plan costs much less: routes are worked out once per plan instead
  of up to three times, the spawns of a quest are kept until its progress
  changes, and their world positions and the "on the way" grid with them
  (Stranglethorn, Grom'gol: about 25 ms a plan before, 8 ms now).

## 0.54.4

- Target button and macro: with many kinds of mobs (a "Do together" step,
  or an item lots of creatures drop), the kinds whose spawns are nearest
  to you come first - the macro has room for about ten, and the ones
  around you were left out (reported: Sand Crawler right there not
  targeted, "Target: Twilight Worg +17").

## 0.54.3

- Questlines: while you're questing in an area (three or more quests there),
  a questline quest of that area is just one of its quests, on the route
  by distance - no longer first wherever it is (reported in Stranglethorn:
  turn in Water Elementals in Booty Bay, 2 km away, before quests 300 m
  away).

## 0.54.2

- Questlines: the "questing here" rule counts every quest of the area you're
  in - also the ones that are part of a questline themselves (a chain in
  this area), and ones whose place isn't known (reputation quests), by
  the zone the quest log lists them under. Only the questline elsewhere
  waits (reported: in Desolace, with Strange Alliance and Brutal Politics
  taken as follow-ups, the guide went back to the Sealed Folder in
  Hillsbrad).
- Dungeon mode plans its quests as one trip, without a questline first.
- /pw bug: each step's priority, and the questline (which quests, how
  many quests in your area, whether it waits).

## 0.54.1

- Questlines: they wait while you're questing somewhere else - with three
  or more quests to do or turn in in the area you're in, those come first,
  and the questline is first again once you move on (reported: the guide
  pulled away from Desolace's quests, taken on purpose, to the
  questline's hard Sealed Folder in Hillsbrad). Next on a questline step
  drops it for good.
- Flight timer: easier to read - white text with a black outline, on a
  darker fill (reported: hard to see on the gold bar).

## 0.54.0

- Questlines: after you turn a quest in, the quest that follows on from it
  is the next step - even when its giver is elsewhere, or your log is
  full - and once you've taken it, its steps come before quests that are
  merely close by, wherever they lead (reported: after travelling to turn
  a quest in, the guide led to the nearest quests instead of on with the
  chain). A follow-up counts as your questline when taken within 15
  minutes of the turn-in; turned in or abandoned, it no longer does.
- Faster: the nearest spawn of an item many creatures drop (Chapter I-IV
  in Stranglethorn: 3800 spawns) is found without measuring the way to
  every one - Grom'gol's plan went from about 80 ms to 30 ms.
- Flight timer: a /reload in the air keeps the countdown.
- Auto-accept: the follow-up of a quest is recognised as soon as its
  reward window opens (the game may offer it before saying the quest is
  turned in).
- Dungeon mode saved for the whole Scarlet Monastery is saved as the wing
  from then on.

## 0.53.0

- Dungeon mode: Scarlet Monastery is four dungeons in the list, one per
  wing - Graveyard (26-36), Library (29-39), Armory (32-42) and Cathedral
  (35-45) - each with its own quests and bosses. A wing's mode only leads
  to its own quests and their chains (reported: Down the Scarlet Path in
  Desolace, the start of the Cathedral quest In the Name of the Light,
  suggested for the Library). Monastery quests Pathwise doesn't place in
  a wing count for every wing. `/pw dungeon library` (or graveyard,
  armory, cathedral) picks a wing; a dungeon mode saved for the whole
  monastery moves to the wing for your level.

## 0.52.0

- Auto-accept: a quest giver with several quests to pick up leaves the
  choice to you - none is opened or accepted, not even the one you open
  yourself - except the follow-up of the quest you just turned in
  (reported: two Drowned City quests taken at once in Booty Bay). A
  giver with one quest works as before.
- Auto-accept: dungeon quests are only taken in dungeon mode for that
  dungeon (as the guide only suggests them there).
- WoW Forever: The Drowned City (levels 35-40) in the dungeon list, with
  its quests (QuestieDB doesn't link them to it, so they counted as
  ordinary quests), the entrance underwater west of the Vile Reef in
  Stranglethorn Vale (21.4, 27.9, from the guides) and its four bosses.
  Its quests now wait for dungeon mode like other dungeons' quests.

## 0.51.1

- Quest rewards: "Best to sell" compares every reward's vendor price,
  including a reward that would be a small upgrade at a later level - it
  was left out, so a cheaper reward could win (reported: Kurzen
  Headshrinker's Cinch, 18s, over Jailer's Discarded Chain, 22s 73c).
  When that reward sells for the most, chat says so ("...sells for the
  most, and would be a small upgrade later too") instead of "No upgrade
  among the rewards"; at the same price, the upgrade wins.

## 0.51.0

- Flight timer: the first flight on a route now counts down from a real
  recorded time - about 880 Classic routes for both factions (e.g.
  Stormwind to Booty Bay 4:05), from the flight times InFlight's players
  recorded (MIT License). A route through flight points that are only
  recorded in parts adds the parts up (shown with "~"). Routes with no
  record (WoW Forever's own flight points) are estimated as before, and
  every flight that lands still saves your own time, which wins next
  time (reported: the timer was still off).

## 0.50.1

- Flight timer: the first flight on a route is estimated from the route the
  flight map shows - through the flight points in between - not the
  straight line between start and end, which was far too short on long
  routes. An estimate that runs out says how long you've been flying
  ("Flying to Ironforge · 3:12 (longer than estimated)") instead of
  "Landing in Ironforge" (reported: "Landing in Ironforge" far from
  Ironforge). "Landing" is only said for a route's learned time.

## 0.50.0

- Flight timer: when you take a flight, a bar under the To-do window counts
  down to the landing ("Flying to Stormwind · 1:23") and goes away when
  you land. The first flight on a route is an estimate from the distance
  ("~1:23"); after that Pathwise knows the route's real time (saved for
  all your characters). It can be switched off on the Features page.

Bug check of 0.46.0-0.49.0:
- Fixed: dungeon mode could stop updating (a Lua error) when one of the
  dungeon's quests is turned in far from where it's picked up - The
  Deadmines, Blackfathom Deeps, Gnomeregan and others (since 0.47.0).
- Fixed: quests that need meat, fins, eggs or spider silk had lost their
  hunting spots since 0.47.1 (they're "trade goods" too). Only crafted ones
  found in loot containers, like Bolt of Woolen Cloth, say "make or buy".
- Starting areas only hold a character up to level 12 (a higher one passing
  through Northshire gets the usual suggestions).
- /pw find no longer changes Pathwise's saved quest giver spots.

## 0.49.0

- WoW Forever: spells that are talents in Classic but that Forever's
  trainers teach now show up in the training list at their level -
  Consecration and Blessing of Kings (20) and Holy Shock (40) for
  paladins, Aimed Shot (20) and Trueshot Aura (40) for hunters, Divine
  Spirit (30) and Lightwell (40) for priests, Conflagrate (40) for
  warlocks, Nature's Grasp (10) for druids (reported: Consecration and
  Blessing of Kings missing). They're the ones in none of Forever's talent
  trees; their cost isn't in the game's data, so it shows as "?". Holy
  Shock, Lightwell and Conflagrate are optional on the paths that don't use
  them.
- A spell that needs another one learned at the same visit is offered right
  away, not a level later (Create Healthstone (Minor) with Drain Soul at
  level 10).
- Classic Era: Greater Blessing of Kings needs Blessing of Kings (the
  talent) first.
- New test: every class levels from 1 to 60 on Classic Era and Forever, and
  every trainer spell must show up at the level it can be learned.

## 0.48.0

- `/pw find <quest or NPC name>` points the arrow at a quest's giver or at
  an NPC (e.g. `/pw find Kor'geld`, `/pw find Raptor Thieves`) - asked for
  in GitHub issue #2.
- A suggested quest you pass up waits until your next level: if you reach
  its giver and walk away without it, or press Next on it, it isn't
  suggested again at this level, and chat says so. For quests whose
  pre-quest QuestieDB doesn't know (GitHub issue #2: new WoW Forever
  quests in Orgrimmar sent a player around in circles; QuestieDB 1.0.15
  now knows those chains).

## 0.47.1

- Hiding the To-do window (minimap button, key binding, /pw) hides the
  arrow too; showing it brings the arrow back. A waypoint you set with
  /pw way still shows.
- No new quests to pick up while your log is busy: with 4 or more quests
  still to do, or 10 or more in the log at all (ready to hand in too), the
  guide doesn't suggest any - not even right next to you (reported: with
  19 quests in the log, a quest giver 23 m away).
- Trade goods a quest asks for (cloth, thread, bolts, ...) aren't hunted
  any more: their drops are rare and QuestieDB's "objects" for them are
  random loot containers. The guide points to who sells them, or says to
  make or buy them (reported: "On the way: Collect Bolt of Woolen Cloth").

## 0.47.0

- Starting areas are finished before the zone's next town: while you're in
  Coldridge Valley, Northshire Valley, Shadowglen, the Valley of Trials,
  Camp Narache or Deathknell, the guide suggests only that area's quests,
  not Kharanos's or another zone's.
- A quest that's turned in far from where it's picked up (more than 600
  yards, even in the same zone) waits until there's nothing else to do
  around here - reported: Supplies to Tannok (Coldridge Valley to Kharanos)
  suggested while Coldridge Valley's quests were still open. Its details
  say where it leads.
- WoW Forever: flight points the game keeps under an old name ("zzOLD...",
  e.g. "zzOLDRiverglades, Farholde Keep") are never used for flights -
  reported: "Fly from Stormwind to zzOLDRiverglades". Ones saved by earlier
  versions are dropped.

## 0.46.0

- Dungeon mode: grey quests that lead to one of the dungeon's own quests
  are steps too (e.g. the first part of The Defias Brotherhood for The
  Deadmines at level 40), however long the chain - not only mentioned in
  the "Missing" line. Grey quests that don't lead to the dungeon are still
  left out.

## 0.45.3

Bug check of 0.45.0-0.45.2 (296 simulated scenarios on the real quest
data, both factions; every trainer spell checked against Classic Era's and
WoW Forever's spell data).

- Dungeon mode's "Missing" step: a quest whose chain has earlier parts of
  the same name says "first the earlier parts of its chain" instead of
  "The Defias Brotherhood: first do The Defias Brotherhood".

## 0.45.2

- Fixed: with Pathwise on, Questie showed no available quests ("!") on the
  map. Pathwise asked Questie whether quests are available while Questie
  was still starting up, before it knew the player's race and class;
  Questie then remembered "wrong race" for every race-limited quest and
  hid them for the session. Pathwise now asks only once Questie has fully
  started.

## 0.45.1

- WoW Forever: the trainer list leaves out spells and ranks the game no
  longer has (it asks the game whether each spell exists), and a spell
  with one rank left is shown without "Rank 1" (reported: "Multi-Shot
  (Rank 2)" at the trainer - Forever has only one rank). In Forever's spell
  data 49 of Pathwise's 1281 trainer spells are gone, e.g. Multi-Shot and
  Scorpid Sting ranks 2-4, Fire Nova Totem, Curse of the Elements and
  Blessing of Sanctuary.

## 0.45.0

- Dungeon mode suggests all of the dungeon's own quests, grey ones too -
  they're done in the run anyway (reported: Knowledge in the Deeps in
  Ironforge was listed as missing for Blackfathom Deeps but never
  suggested, so the guide sent a player in Stormwind to Darnassus first).
  The pickups are walked as one route, nearest first (Stormwind, then
  Ironforge, then Darnassus, then the entrance). Grey quests that only
  lead to the dungeon are still left out unless they lead on to one worth
  doing.
- The "Missing" step's arrow goes to the nearest quest you can get now,
  not the first one in the list.

## 0.44.2

Bug check of the features since 0.41.0 (124 simulated scenarios on the real
quest data: both factions, 27 zones at levels 5-56, every dungeon in dungeon
mode, German, Spanish and French).

- Dungeon mode's "Missing" step:
  - later quests of the dungeon's own chains (e.g. Necklace Recovery, Take
    2 in Uldaman; Abandoned Hope in Blackrock Depths) no longer count as
    missing - they come with the chain, often during the run;
  - quests whose giver stands inside the dungeon (e.g. Kharan Mighthammer)
    or whose chain starts inside it are listed as "Picked up inside the
    dungeon", each name once;
  - a pre-quest an item starts says so (e.g. The Stockade Riots: first The
    Unsent Letter, an item starts it).
- A dungeon quest whose turn-in NPC stands only inside the dungeon is
  turned in at the entrance too, not back where it was picked up.
- `/pw why` in dungeon mode no longer calls the dungeon's quests "a
  dungeon quest".
- Languages: money amounts are written the language's way (e.g. 3G 36S
  10K, 3po 36pa 10pc), and the "tooltip line hit an error" message is
  translated.

## 0.44.1

- A dungeon quest QuestieDB knows no turn-in NPC for (WoW Forever's new
  dungeons) is turned in at the dungeon: the arrow goes to its entrance,
  not back to where you picked it up (reported: Songblade Search, picked
  up in Lakeshire, sent back there instead of to the Wetlands excavation
  site).
- Dungeon mode's "Missing" step only counts quests you can get before
  going in. Quests an item or someone inside the dungeon starts are listed
  as "Picked up inside the dungeon" (hover), and the dungeon list's tooltip
  says "picked up inside" for them instead of "?, ?". Quests you can't get
  now (Questie says so, another quest rules it out, ...) are mentioned in
  the hover text but no longer counted as missing (reported: The
  Excavation Site, where Forever's quest data is still incomplete).

## 0.44.0

- Normal mode no longer suggests dungeon quests to pick up (reported:
  Gyrodrillmatic Excavationators, and Gnomeregan's quests in Tinker Town).
  Dungeon mode suggests them; `/pw why` says "a dungeon quest".
- Quests under way first: with 4 or more quests in your log that still
  have something to do, the guide only suggests picking up new ones right
  where you stand (at most 2), instead of a list of quests "just because
  they're close by".
- Hearthstone tip: only quest work in the zone counts (a quest to pick up
  counts half, an errand turned in elsewhere or a turn-in not at all), so
  a city's quest givers alone no longer suggest setting your hearthstone
  there (reported: Stormwind, Ironforge).

## 0.43.0

- Dungeon mode: the "Missing ... quests" step is highlighted and tells you
  how to get each quest right under it (pick it up from whom and where,
  what has to come first, or the level it needs). The arrow leads to the
  first one you can get now, before the dungeon.
- Dungeon mode no longer suggests moving your hearthstone (reported: "set
  your hearthstone in Elwynn Forest" because The Stockade is in Stormwind).
- WoW Forever: Pathwise knows every flight point you've discovered, read
  from the game at any time - not only the ones it saw on an open flight
  map. Reported: in Arathi Highlands it sent you to Menethil Harbor's
  flight master although Refuge Pointe's was closer.

## 0.42.0

- Dungeon mode: a "Missing 2 of 6 quests: ..." step names the dungeon's
  quests you don't have yet; hover it for where each is picked up, what
  has to come first (e.g. The Fury Runs Deep: first do The Dark Iron War,
  Motley Garmason, Wetlands), the level it needs, or why the guide can't
  suggest it. The dungeon itself (its quests and the entrance) now comes
  after every pickup and pre-quest step: get all the quests, then go in.
- Quest guide: when nothing worth doing is left in your zone, it picks one
  area and leads you there - the one with the most to do for your level
  for the way there, where the quests you already have count most - instead
  of single quests and turn-ins scattered over the map. A line says where
  ("Quest in Redridge Mountains next: 9 quests for your level there"), and
  the pickups come from that area. Errands that are turned in elsewhere and
  dungeon quests count for little when choosing.
- Battleground quests (Warsong Gulch, Arathi Basin, Alterac Valley) are no
  longer suggested as pickups.

## 0.41.0

- Languages: Pathwise now speaks English, Deutsch, Español and Français.
  Pick one in the settings (Settings > Language, then "Reload to apply")
  or with `/pw language en`, `de`, `es`, `fr` or `auto`. Auto, the
  default, follows the game's language (English if Pathwise doesn't have
  it). Quest, NPC and item names come from the game or QuestieDB as
  before.

## 0.40.0

- Dungeons: hover a dungeon in the dungeon list to see its open quests,
  their level and where each is picked up (giver and zone), or that it's
  already in your quest log. Click it for dungeon mode, where the To-do
  list and the arrow lead to the givers.
- Dungeon mode no longer suggests grey quests that lead nowhere worth
  going (reported: "The Coast Isn't Clear" at level 25). A grey pre-quest
  is still suggested while its chain leads to a dungeon quest that's
  worth doing; quests above your level still count (dungeons are done in
  a group).
- The Camping 101 quests (WoW Forever) are left out of the guide.
- Grey turn-ins: whether a quest leads on to one still worth doing now
  looks further down its chain.

## 0.39.1

- `/pw why here`: lists the quests whose givers are near you (300 yards)
  that the guide doesn't suggest, with the reason for each (already done,
  a quest before it isn't done, the giver didn't offer it, Questie says
  it isn't available, ...). The bug report (/pw bug) includes the same
  list. For cases like Thelsamar, where the guide pointed 6.5 km away
  while quest givers stood nearby.

## 0.39.0

- Smoother routes through a zone: the farther quest steps were taken
  nearest-first, which often crossed back over the same ground. The order
  is now smoothed (any stretch that's shorter done the other way round is
  turned around), still finishing the zone before leaving it. Measured on
  the starting zones' real quests: up to 7% less walking (Elwynn Forest),
  most often the same when nearest-first was already right.

## 0.38.0

- WoW Forever: the pet ability guide is back. Forever's Beast Training is
  the trainer window in pet mode (training points instead of gold), not
  Classic's craft window; Pathwise now reads that one when you open it, so
  the guide knows which abilities your hunter has learned and says either
  "Teach Bite (Rank 3) to <pet> in Beast Training" or which beast to tame
  to learn a rank, with the arrow and the target button on it.

## 0.37.0

- WoW Forever: talent builds for every class, made for Forever's own
  talent trees. Forever reworked the trees (new talents, others moved or
  with fewer ranks), so Classic's builds only half fit. Each path now has a
  Forever build: Arms, Fury and Protection warriors; Holy, Protection and
  Retribution paladins; Fire, Frost and Arcane mages; Shadow and healing
  priests; Affliction, Demonology and Destruction warlocks; Balance, Feral
  and Restoration druids; Elemental, Enhancement and Restoration shamans;
  Assassination, Combat and Subtlety rogues; Marksmanship hunters (Beast
  Mastery: the build you picked). Each follows Pathwise's Classic build for
  that path, with Forever's talents where Classic's are gone, and was
  checked against Forever's talent data: rows open in time (5 points per
  row), prerequisites first, 51 points.
- The advisor recognizes each talent by its node in Forever's talent tree,
  so the right talent is highlighted even if a tree's grid reads
  differently.

## 0.36.0

- WoW Forever: Zephras Isle (the Skyborne's island) and its skycutter
  ships. The arrow now finds its way off the island and back: Alliance
  through the High Order's skycutter to Dalaran (Alterac Mountains), Horde
  through the Windshapers' skycutter to Skywatcher Plateau in Mulgore.
  Docks from where QuestieDB has the dockmasters and the NPCs meeting the
  ships.
- Travel across two seas: when there's no ship straight there, the arrow
  plans two crossings (e.g. Horde from Zephras Isle to the Undercity: the
  skycutter to Mulgore, then the zeppelin from Orgrimmar).

## 0.35.0

- The report button in the To-do window's corner is a red warning
  triangle with an exclamation mark.
- Grey quests that lead nowhere aren't worth a trip: a finished grey quest
  whose chain doesn't go on to a quest still worth doing shows as "Low XP:
  ... - turn it in when you pass by, or abandon it" at the bottom, without
  the arrow (reported: Elmore's Task). Close by, or when it leads on, it's
  still a normal turn-in.
- WoW Forever: the library's quests (Garion Wendell in Stormwind, Owen
  Thadd in the Undercity) are only suggested while you carry the book they
  take; "Friend of the Library" isn't suggested at all.

## 0.34.4

- WoW Forever: hunters get Forever's Beast Mastery build (Improved Aspect
  of the Hawk 5/5, Endurance Training 3/5, ...) by default - also on the
  Leveling path and Survival, not only when Beast Mastery is chosen. On
  the Leveling path the advisor still used Classic's build and asked for
  a 4th point in Endurance Training. Marksmanship keeps its own build.

## 0.34.3

- Fixed: a step you clicked in the To-do window kept the arrow on its old
  spot. Clicking a step pins the arrow to it; the pin kept pointing at the
  quest's mobs after the quest was complete (reported: "The Zoram Strand",
  Wrathtail Heads). The clicked step's arrow now follows the step - to the
  turn-in once it's complete - and lets go when the step is gone.
- The target macro only lists the mobs of the zone the arrow is in. Items
  many creatures drop (spider meat) put spiders from all over the world in
  it, crowding out the ones nearby.
- WoW Forever: quest progress also updates the guide on the modern
  client's own quest log event, in case the usual one comes too early.
- WoW Forever talents: the "Next talent point" chat reminder after a
  level-up (the point arrives a moment later there); the talent window's
  glow no longer restarts its pulse twice a second; a build whose talents
  aren't in the game's grid falls back to "Spend N talent points" instead
  of naming talents it can't find.
- A paladin spell (Blessing of Kings) had a typo in its data.

## 0.34.2

- WoW Forever's Beast Mastery build: Improved Aspect of the Hawk 5/5
  (levels 10-14), then Endurance Training 3/5 (15-17) - they were the
  other way round.

## 0.34.1

- WoW Forever: the boat between Auberdine and Stormwind Harbor. From
  Darkshore to Stormwind (or Elwynn and beyond), the arrow now says "Take
  the boat to Stormwind (Auberdine docks)" instead of sending you through
  Menethil Harbor, and the other way round. The dock spots are
  approximate until measured in game.

## 0.34.0

- WoW Forever: a Beast Mastery talent build made for Forever's trees
  (31/16/4), used when your path is Beast Mastery. It goes by where each
  talent sits in Forever's talent window, and the game supplies the
  names. Order: Improved Aspect of the Hawk 3, then the pet talents,
  Bestial Wrath at 40, then Marksmanship (Aimed Shot at 56) and 4 points
  in Survival. `/pw talents` lists the next points; `/pw talents check`
  shows the names the game has at each spot.

## 0.33.3

- Target macro back for quests where you use something on a creature or
  talk to someone (the hunter taming quests: "Rabid Thistle Bear
  captured"). 0.32.1 had left out every NPC of such objectives; now only
  invisible quest markers ("Credit") are left out.
- WoW Forever: quest objectives are read in Classic's order ("Rabid
  Thistle Bear captured: 0/1" - Forever writes "0/1 Rabid Thistle Bear
  captured"), so finished objectives are recognized again.
- WoW Forever: the talent advice after a level-up. The new point reaches
  the game a moment after the level-up, and Pathwise didn't notice it -
  no To-do step and no highlight until something else changed. Now it
  does.
- Talent window highlight easier to see: a stronger glow and a bobbing
  "Next point" tag above the talent, kept in place while the window is
  open.

## 0.33.2

- The To-do window has a small bug icon in its bottom-left corner: click
  it to report a problem (the same window as /pw bug).

## 0.33.1

- The bug report is easier to find: a "Report a problem..." button at the
  top of Pathwise's settings (right-click the minimap button), and
  Shift-click on the minimap button. /pw bug still works too.

## 0.33.0

- WoW Forever: the dungeon guide knows Forever's new dungeons - The Hall
  of Thanes (Alliance, beneath Ironforge), Ruins of Lordaeron, Excavation
  Site: Wetlands and City of Dalaran. They're in the dungeon list in level
  order, the arrow leads to their entrances, their quests count as dungeon
  quests, and inside, the guide lists the quest bosses (Rath'mael, The
  Baron, Durgen Dirgehammer, ...). Their level ranges are estimated from
  their quests, and the order of the bosses isn't known yet, so they're
  listed as "Boss: <name>" without "Boss 2 of 5".

## 0.32.2

- "Speak with" quests that QuestieDB marks as an event at a real NPC (the
  WoW Forever "Camping 101" profession quests: "Speak with Nadyia
  Maneweaver...") now say "Talk to Nadyia Maneweaver" when the quest log
  doesn't word it, instead of "Go to the marked spot" (0.32.1 already
  stopped calling them "Kill ...").

## 0.32.1

- Quests where you go somewhere or do something there (place an owl,
  explore a spot, talk to someone) no longer say "Kill <name>". Some quests
  count those spots with an invisible marker NPC - in "Eyes of the
  Sentinels" (WoW Forever) it's named "Credit", so the guide said "Kill
  Credit". Now the step uses the quest log's own words (or "Go to the
  marked spot" / "Talk to <name>"), the arrow points at the next spot not
  done yet, and there's no target macro for it.

## 0.32.0

- WoW Forever: talent advice works there now. Pathwise reads Forever's
  talent window (its new trait trees), so the To-do list shows
  "Spend 1 talent point: <talent>" again, the next talent glows in the
  talent window, and your path (Beast Mastery, Marksmanship, ...) follows
  your talents. Forever's rows and columns aren't Classic's, so the build's
  talents are found by name; talents Forever doesn't have are skipped. If
  your trees don't match the build well enough (or your game isn't in
  English), the To-do list just says "Spend 2 talent points".
  `/pw talents check` lists which build talents Forever doesn't have.

## 0.31.2

- Gear tooltips: an item that's only a little better now says "small
  upgrade" instead of "about the same" (and a little worse: "small
  downgrade"). A cloak with 4 more armor counts for under 1% of all your
  gear next to a weapon's damage, so it was called "about the same", though
  it's still better. "About the same" is now only for a real tie. The
  reward picker also counts such small upgrades.

## 0.31.1

- WoW Forever: no second "Sell price" line in item tooltips - Forever's
  tooltips show the sell price themselves.
- Tooltip lines can't flood errors any more: an open tooltip refreshes 5
  times a second, so an error in Pathwise's tooltip line came back 5 times
  a second (with the game's error popup). Now, after 3 errors, the line
  switches off until /reload, with one chat message, and the error shows
  in /pw bug.

## 0.31.0

- **/pw bug**: a bug report from the game. It opens a window with the
  GitHub link and a report - Pathwise and game version, Classic Era or
  Forever, your character, where you are, the mode, the arrow, your To-do
  steps and the last errors Pathwise caught. Addons can't go online, so:
  copy the link into your browser, describe what happened and paste the
  report (click it, Ctrl+C) into the form's "Report" field. The error
  message Pathwise prints in chat now points there too.
- GitHub has a bug report form for it (Issues > New issue > Bug report).

## 0.30.7

No changes in the game. On CurseForge, QuestieDB is now a required
dependency of Pathwise: the CurseForge app installs it together with
Pathwise, so the quest guide has its quest data from the start. (Questie
itself isn't needed.)

## 0.30.6

Fix from a bug check:

- WoW Forever: when the game has no ranged slot (its character sheet can
  hide it, like the modern game), the gear advice compares bows, guns,
  crossbows, wands and thrown weapons with your main-hand weapon, as
  two-handers. Before, it compared them with the missing ranged slot, so
  every one looked like an upgrade.

## 0.30.5

No changes in the game. CurseForge uploads are tagged with every game
version of the right number (1.15.9, 1.60.1), whichever kind of game
CurseForge files it under, and the upload reports which kinds those are.

## 0.30.4

- WoW Forever: the Training panel (spells to learn at your trainer now,
  with their cost, and the ones coming in the next levels) is back. It was
  docked to Classic Era's spellbook, which Forever doesn't have; now it
  docks to Forever's spellbook window too: the book tab on the window's
  right edge opens it beside the window.

## 0.30.3

- WoW Forever: pressing the target macro (or the target button) no longer
  ends in "ForceTaint_Strong has been blocked from an action only available
  to the Blizzard UI". Forever only lets Blizzard's own code set raid
  markers, and the macro's skull line was addon code (`/run
  SetRaidTarget(...)`). It now uses the game's `/tm [harm,nodead] !8`
  command instead - the same on Classic Era - which still only marks
  something you can attack that's alive, and leaves an existing skull on.
  The macro also has room for more mob names now.

## 0.30.2

Fixes from a check of the WoW Forever support:

- The fallback `Pathwise.toc` lists both game versions (Classic Era and
  Forever), and every TOC loads the Forever platform file, which stays out
  of the way on Classic Era. So Pathwise also loads on Forever if the
  client doesn't pick up `Pathwise_Forever.toc` or `Pathwise_Camelot.toc`
  (not confirmed yet, for any addon).
- Hunters: no "out of ammo" warning when Forever says ranged weapons don't
  need ammo (its character sheet then hides the ammo slot).
- Tooltips in combat: the gear verdict, sell price and skinning lines leave
  tooltip text and units alone that Forever keeps secret during combat,
  instead of erroring.

## 0.30.1

No changes in the game. Fixes the CurseForge upload of release notes
with a ";" in them (0.29.0 and 0.30.0 weren't uploaded because of it):
the upload tool cut them short.

## 0.30.0

- **WoW Forever**: Pathwise now loads on WoW Forever (1.60.1). Forever has
  Classic Era's world and quests on the modern client, so it gets its own
  TOC (`Pathwise_Forever.toc`, plus an identical `Pathwise_Camelot.toc`)
  and platform file that reads the quest log, skills, spells, items and
  the hunter pet through the modern API. The quest guide, arrow, pickups,
  auto-accept and turn-in, reward picker, target button and macro, dungeon
  guide and hearthstone tips work as on Classic Era. Four zone maps
  (Mulgore, Eastern Plaguelands, Redridge Mountains, Stormwind City) are
  framed differently on Forever; Pathwise's dungeon entrances there are
  converted (Stratholme, the Stockade).
- Not on Forever (yet): the talent advisor (Forever's talents are new
  trait trees) and the hunter pet ability guide (there's no Beast Training
  window). Trainer reminders use Classic Era's spell list: tell me where
  they don't match Forever.
- In combat on Forever, the game can hide a unit's name or level ("secret"
  values); Pathwise treats those as unknown instead of erroring.
- CurseForge uploads are tagged for both Classic Era (1.15.9) and Forever
  (1.60.1).
- This is built against Blizzard's Forever 1.60.1 UI source and passes the
  offline tests, but hasn't been tried in the game yet.

## 0.29.1

No changes in the game. The CurseForge upload reports why it failed (or
that it worked) on the release run's summary page.

## 0.29.0

No changes in the game. CurseForge uploads are marked **beta** while the
version is below 1.0 (still in development); from 1.0 on they're
releases.

## 0.28.9

No changes in the game. The CurseForge project ID (1767676) is in the
TOC, so new releases upload to CurseForge once the API token is set on
GitHub.

## 0.28.8

No changes in the game. The CurseForge upload can read the project ID from
the TOC (`## X-Curse-Project-ID:`), so only the API token has to be set
on GitHub (as the CURSEFORGE_API_TOKEN secret).

## 0.28.7

No changes in the game. New releases now also go to CurseForge by
themselves, tagged for Classic Era 1.15.9 (the version is read from the
TOC), so the CurseForge app finds a compatible file.

## 0.28.6

- Target button and macro: mobs whose names end the same ("Pygmy Tide
  Crawler", "Young Reef Crawler", "Reef Crawler", ...) now share one
  `/target Crawler` line, which takes the nearest of all of them. Before,
  "Reef Crawler" and "Tide Crawler" were separate lines and any Reef
  Crawler in range won, so the Pygmy Tide Crawler right in front of you
  (Buzzbox 827) couldn't be targeted. Shared endings under 4 letters don't
  count.

## 0.28.5

Fixes from a check of 0.28.3:

- A quest you hid in Questie stays out of "More quests here at level ..."
  too (0.28.3 stopped asking Questie about future levels, which also
  skipped its hidden list).
- `/pw why` shows a quest that scales with your level at your level, not
  as `[-1]`.

## 0.28.4

No changes in the game. Repository housekeeping:

- Added a security policy (SECURITY.md): supported versions, the official
  download sources, and how to report a security problem privately.
- Dependabot now checks the GitHub Actions in the release workflow for
  updates once a month.

## 0.28.3

- "More quests here at level 7" no longer asks Questie whether a quest is
  available for a level you haven't reached: older Questie versions check
  your current level there, which hid every quest that needs a higher one.
  (Pathwise checks pre-quests, chains and exclusive quests itself.)
- New `/pw why <quest name or ID>`: says why the guide does or doesn't
  suggest picking up a quest - at your level and the next two (needs a
  higher level, too hard, already done, a quest before it isn't done,
  ...), with its giver, the zone and the distance.

## 0.28.2

Fixes from a check of the new features:

- Target macro: names are only grouped into one `/target` line when one
  contains the other as whole words ("Crag Boar" in "Large Crag Boar"),
  never inside a word ("Rat" in "Pirate").
- "More quests here": quest givers outside your zone are passed over
  before any distance is worked out (less work while you're grinding).

## 0.28.1

- "More quests here at level 7" now also counts quests you may already
  take but that are still far too hard (red) at your level - like
  Protecting the Herd and The Public Servant in Dun Morogh at level 6 -
  not only quests that need a higher level. It also only looks at quest
  givers in your zone from the start, so quests elsewhere on the continent
  can't crowd them out. (In Dun Morogh at level 6 it said nothing.)

## 0.28.0

- **Out of quests because of your level**: when there's nothing to do but
  quests in this zone open up within 2 levels, the To-do list says so:
  `More quests here at level 7: [7] Tools for Steelgrill +2`, with "Kill
  mobs around you to reach level 7" underneath and, in the tooltip, the XP
  left to that level and each quest with its giver and distance. Clicking
  it points the arrow at the first giver. (Before, the guide just said no
  quests were left and sent you to another zone.)
- The zone tip suggests zones on your own continent first: a level 6 in
  Dun Morogh hears about Elwynn Forest, not Teldrassil.

## 0.27.5

- Target button and macro: a mob name inside another one shares a line.
  "Crag Boar", "Large Crag Boar" and "Small Crag Boar" become one
  `/target Crag Boar` line, which matches part of a name and takes the
  nearest of any of them. Before, each had its own `/targetexact` line:
  the most important (Large Crag Boar) always won when one was in range,
  even with a Crag Boar right next to you, and with seven kinds of mobs
  some names didn't fit in the macro's 255 characters at all.
- Taking turns goes by these groups (boars, then troggs, then whelps), and
  the button names the group: `Target: Crag Boar +3`.
- The skull line is shorter, leaving more room for names.

## 0.27.4

Fix from a check of 0.27.3:

- When QuestieDB doesn't say whether an NPC has a role (an older QuestieDB
  or a missing entry), a mob it calls friendly to both factions is a kill
  (with the target button and macro), and only an NPC of your own faction
  counts as handing the item out.

## 0.27.3

- Neutral mobs you kill for a quest item are "Kill" again, with the target
  button and macro. QuestieDB marks some of them as friendly to both
  factions, so since 0.27.1 they read "Get <item> from <mob>" and counted
  as NPCs that stand still. Now a friendly NPC only hands out (or sells)
  an item when it has an NPC role (vendor, gossip, ...); plain creatures
  are always kills.

## 0.27.2

Fixes from a check of the new features:

- "Buy" is now only for the item's vendors. Another friendly NPC that
  QuestieDB lists as a source reads "Get Rhapsody Malt from ..." (some hand
  the item out rather than sell it).
- The arrow on a targeted mob's spawn took the mob name and "vendor" mark
  of the step's first spot: after targeting a mob in a step whose nearest
  spot was a vendor, the arrow showed a distance for a roaming mob. It now
  uses that spawn's own.

## 0.27.1

- Quest items you buy are no longer "kills": QuestieDB lists some vendors
  as droppers (Rhapsody Malt from Innkeeper Belm), so the guide said "Kill
  Innkeeper Belm, Yanni Stoutheart for Rhapsody Malt". NPCs friendly to
  you, and the item's vendors, now read "Buy Rhapsody Malt from Innkeeper
  Belm, Yanni Stoutheart". The other faction's vendors are left out, and
  the arrow keeps showing the distance to a vendor (it doesn't wander).
- The target macro and button only put the skull on something you can
  attack, not on a vendor or quest giver.

## 0.27.0

- Quest rewards that sell for exactly the same (and no upgrade among
  them) are now all highlighted, labelled "Same value", and chat says to
  take whichever you like. Before, only the first of them got "Best to
  sell".

## 0.26.1

- Dungeon mode: the To-do title is the dungeon's name under
  "PATHWISE · DUNGEON", always on one line. A long name gets smaller type
  instead of wrapping into the divider ("Dungeon: The Deadmines" ran over
  two lines).
- Picking another dungeon: click the dungeon's name in the title (it
  highlights, with a tooltip). Before, only right-clicking the "Normal
  mode" button did it, which was easy to miss: a left-click switches
  between dungeon mode and the normal guide, always back to the same
  dungeon.

## 0.26.0

- **The arrow follows the mob you target**: targeting a mob of the step
  the arrow follows (with the target button, the Pathwise macro, or by
  clicking it) points the arrow at that mob's nearest spawn spot, with its
  name as the label. The game doesn't let addons see where a mob actually
  is, so it points at where it spawns; mobs stay close to that spot. Next
  moves on to the next spawn of the same mob, and quest progress does too.
  Dead mobs (looting) and mobs of no quest change nothing; the next step
  starts from its own nearest spawn again.
- A "Do together" step now knows the spawns of all its quests, not only
  the nearest one's.

## 0.25.1

Fixes from a check of the new features:

- Target macro: one press changes the target once for each of its
  `/targetexact` lines that finds a mob. Pathwise now looks at where the
  target ends up after the press, instead of rewriting the macro (and the
  target button) for every in-between target while the macro is running.
- "On the way" lines are added to a copy of a step's lines, so they can
  never pile up on a list that's kept between updates.

## 0.25.0

- A turn-in close by now waits while there's quest work close by too
  (mobs or objects of other quests within about 300 yards): do it all,
  then hand everything in, instead of being sent to the quest giver while
  you're standing among the mobs. A turn-in whose NPC is within about 50
  yards still comes first, since you're right there.

## 0.24.0

- The target button and the Pathwise macro go through the kinds of mobs
  of a "Do together" step in turn: once you've targeted one kind (say a
  Small Crag Boar), the next click goes for the next kind (Rockjaw Trogg),
  and so on, back to the first. The button's label names the one it goes
  for next. When that kind isn't around, it targets one of the others, as
  before. A change made in a fight waits until the fight ends (the game
  doesn't allow changing them in combat).

## 0.23.1

- "On the way" hints are now only in the To-do list, under the step the
  arrow follows. The arrow keeps its short label (two hints under it were
  too much text).

## 0.23.0

- **On the way**: when the way to your next step passes the mobs or objects
  of another quest you're on, the arrow says so under its label, e.g.
  `On the way: Kill Rockjaw Trogg (A New Threat)`, and the same line shows
  under the step in the To-do list. It counts spawns within about 50 yards
  of the straight line to the target, names at most two quests, and is
  worked out again as you move. Not for routes that go around something
  (much longer than the straight line, like a boat), quests for later, or
  targets right next to you. Needs QuestieDB.

## 0.22.1

Fixes from a check of auto turn-in:

- Full bags: the reward is no longer "taken" when it can't fit (it failed
  and the window stayed open, and every visit to the NPC opened the quest
  again, so its vendor or other options were out of reach). Chat says to
  make room and take it yourself; the quest is opened from the list again
  once your bags change.
- Quests without objectives (escorts, "Report to ...") are only opened
  from the giver's list when the giver marks them complete. An unfinished
  escort could be opened and leave you stuck in its "not done yet"
  window.

## 0.22.0

- **Auto turn-in**: talking to the NPC of a finished quest, Pathwise opens
  it from the list (before any new quest, so a follow-up can be accepted
  right after), completes it and takes the reward - unless there are
  rewards to choose from: then the window stays open with the best one
  highlighted, as before. "Report to ..." quests are handed in too.
  Never for quests that aren't in your quest log (repeatable item hand-ins
  you may want to keep), quests that ask for gold, or while you hold
  **Shift**. Switch it off on the Features page ("Turn in finished
  quests").

## 0.21.2

Fixes from a check of the dungeon guide:

- Repeatable quests (like Dire Maul's tributes) no longer count as
  dungeon quests: they never count as done, so the dungeon could never
  say "You've done every quest" and the quest counts in the list were too
  high.
- A dungeon with no quests for your race and class says so, instead of
  "You've done every quest".
- Inside: a boss loot objective names the boss even when other mobs drop
  the item too; a dungeon quest QuestieDB has no objectives for still
  shows, with the game's own objective text; Blackrock Spire counts even
  if the game calls it a raid instance.
- Auto-accept in dungeon mode takes the dungeon's quests and pre-quests
  whatever their level (as the dungeon list suggests them), and never
  another quest by mistake.
- Dungeon mode learns "the giver doesn't offer it" like the normal guide,
  so a pre-quest that isn't really there stops being suggested.
- With an older QuestieDB that can't list its quests, dungeon mode says so
  instead of "Reading the quest data..." forever.
- The window title no longer redraws the To-do window twice when it
  changes.

## 0.21.1

- Dungeon mode is a toggle now: the footer button in the To-do window says
  what a click switches to - "Dungeon mode" (the last dungeon you picked)
  or "Normal mode" - and one click switches. Right-click it to pick another
  dungeon. Also a key binding (Key Bindings > AddOns > Pathwise) and
  `/pw dungeon toggle`. Chat explains dungeon mode once, then just says the
  mode.
- The arrow's "Next" button is now a small, dim "Next »" text link under
  the distance - brighter and underlined on hover, with a tooltip - instead
  of the big red button.

## 0.21.0

- **Inside dungeons**: the To-do list guides you through the dungeon
  (the game gives addons no position inside, so there's no arrow there). It
  shows one step per boss your quests need, in the dungeon's usual order
  and with where to find it - e.g. "Boss 7 of 8: Edwin VanCleef - the top
  deck of the ship" - with what to do and for which quest underneath; the
  objectives on other mobs "along the way"; and the finished quests to turn
  in afterwards. Works in every classic dungeon, with or without dungeon
  mode (boss orders for all 19 dungeons, names checked against QuestieDB).

## 0.20.1

- Dungeon guide: the entrance is no longer the first step when you're far
  below the dungeon (reported with The Deadmines at a low level). It waits
  at the bottom ("from level 17") until you're within 2 levels of the
  dungeon's range, and even then comes after the quests and pre-quests.
- "Later" now shows where each quest chain starts once you're high enough
  - quest, level, giver and zone (e.g. The Defias Brotherhood from level
  14, Gryan Stoutmantle in Westfall) - instead of only the dungeon's own
  quests at the end of the chains.

## 0.20.0

- **Dungeon guide**: "Dungeons" in the To-do window footer (or
  `/pw dungeon`) lists the classic dungeons for your faction with their
  level range and how many of their quests you have left. Pick one and the
  To-do list turns into **dungeon mode** ("Dungeon: The Deadmines"): only
  that dungeon's quests to pick up, the pre-quests that unlock them
  (followed back through their chains, whatever their zone or level), the
  pre-quests and dungeon quests in your log, the way to the entrance with
  the arrow on it, and the dungeon quests that come at a higher level.
  "Leave dungeon mode" (or `/pw dungeon off`) brings the usual guide back.
  Needs QuestieDB; dungeon entrances are QuestieDB's.

## 0.19.0

- **Auto-accept**: talking to a quest giver, the quests the guide suggests
  are accepted without clicking - the quests to pick up (the same rules as
  the "Pick up" steps, wherever the giver is, so the next part of a chain
  counts too) and your class quests. With several quests in the giver's
  list, the suggested one is opened. Hold **Shift** while talking to skip
  it; switch it off on the Features page. Quests shared by other players
  are never accepted.

## 0.18.4

- Class quest reminders no longer jump ahead of everything: with the
  quest giver known, they join the quest plan like any quest to pick up,
  ordered by distance, with the distance shown. A fresh warlock in
  Coldridge Valley now gets the quest 23 m away first instead of the arrow
  pointing at the Imp quest 173 m off. Important ones (stances, demons,
  forms, totems, poisons, mounts) still go on the route even outside the
  zone you're in.

## 0.18.3

- Azure: the window's resize grip moved inside the window, just above the
  bottom-right corner gem, so it no longer darkens the gem. The other
  themes keep it in the corner.

## 0.18.2

- The Auberdine - Menethil Harbor boat: dock positions measured in game
  (Auberdine 32.4, 43.8; Menethil 4.7, 57.2).

## 0.18.1

- Gear advice for healers and casters: the game names some "Equip:"
  bonuses without the `_SHORT` ending Pathwise expected (seen in game:
  `ITEM_MOD_SPELL_HEALING_DONE` on Pagan Belt of Healing), so +healing
  counted for nothing. Both spellings are matched now.

## 0.18.0

- **Azure theme** (docs/PATHWISE_THEMES_V4.md), matching the Pathwise logo:
  deep blue enamel with a shine at the top, antique-gold rune bands that
  repeat along all four edges, gold corner plates with blue gems, a compass
  crest on the top edge, a gem in the header divider and a new current-step
  highlight (fill with a gold bar on the left). Azure is first in the theme
  list, so the theme numbers moved up by one; your saved theme stays.
- **Fully restart WoW** (not just /reload) so the 7 new textures load.

## 0.17.1

Fixes from a check of the features since 0.14.0:

- Smoother frame rate: the arrow no longer works out the whole way (with
  boats, zeppelins and flights) 20 times a second; it does so for a new
  target, after moving 10 yards or every 2 seconds.
- Faster distances: the ways through portals, boats and zeppelins are
  searched once per position and reused for every spawn, giver and
  trainer that is measured; the pet guide measures each map once instead
  of every spawn pin.
- Trainer: spells that need another spell now also count a higher rank of
  it (e.g. Greater Blessing of Might once you know Blessing of Might rank
  7), or learning it in the same visit; and "coming soon" leaves out
  spells that need something from a class quest you haven't done (bear
  abilities without Bear Form).
- Troll priests no longer get the Touch of Weakness quest reminder (the
  quest data listed Trolls for one of its quests; the spell is Undead
  only).
- Pet guide: pet spell IDs with extra flag bits are read correctly.
- Talent advisor: a talent split over two picks shows its full rank count
  even if the client's talent can't be found.
- The Warhorse and Felsteed reminders say the quest saves you buying a
  mount (riding may still cost gold).

## 0.17.0

- **Class quest reminders** for every class besides the hunter (who
  already had the taming quest): Defensive and Berserker Stance, Redemption,
  The Tome of Valor and the paladin Warhorse, rogue Poisons, the priest
  racial spells for your race, the four shaman totems, the warlock demons
  and Felsteed, and the druid Bear Form, Cure Poison and Aquatic Form.
  From the quest's level, Next Steps shows the step with the arrow on the
  nearest quest giver for your race; once the quest is in your log, the
  quest itself takes over, and the reminder is gone once you've learned
  the spell. Switch them off on the Features page.

## 0.16.0

- **Boats and zeppelins**: the arrow and the step order now know every
  boat and zeppelin between the continents - Auberdine and Theramore to
  Menethil Harbor (Alliance), Ratchet to Booty Bay (everyone), and the
  zeppelins between Orgrimmar, Undercity and Grom'gol (Horde) - plus the
  Feathermoon Stronghold ferry. Each faction only gets its own docks and
  towers.
- On the other side the way can go on by flight (e.g. boat to Menethil,
  then fly to Stormwind), and the Undercity - Grom'gol zeppelin is used
  when it beats walking across the Eastern Kingdoms.
- A waypoint on another continent no longer shows "Can't point from here":
  the arrow leads to the first portal, boat or zeppelin of the way.

## 0.15.0

- **All classes**: warriors, paladins, rogues, priests, shamans, mages,
  warlocks and druids now get the same help as hunters:
  - the trainer reminder and Training list with every class spell (racial
    priest spells and faction teleports only for those who can learn them;
    bear and cat abilities once you have the form);
  - three talent builds each (a leveling build and one per other tree),
    picked by your path or your talents;
  - gear advice with stat weights per path (spell damage, healing and mana
    per 5 for casters, avoidance for tanks, wands for priests, mages and
    warlocks) and what the class can wear or wield.
- The path prompt offers each class's own trees, with a description for
  each, and `/pw spec` takes short names like `prot`, `resto` or `destro`.
- Talent builds can now spread a talent over two picks (e.g. 2 points now,
  3 later).

## 0.14.0

- **Pet ability guide** (hunters): Next Steps shows which ability ranks
  your pet can learn at its level and how - `Teach Claw (Rank 3)` when
  your hunter already knows it, otherwise `Tame a Den Mother (level
  18-19) to learn Claw (Rank 3)` with the arrow on the nearest spawn spot
  (normal beasts first, never elites, dungeons or beasts above your
  level). Open Beast Training once so Pathwise knows what you've learned.
  `/pw pet` lists everything; it can be switched off on the Features page.
- Pathwise is now licensed under GPL-3.0-or-later. It embeds LibTameable-1.0
  (GPL-3.0, data from CMaNGOS and Tamed) and LibStub; see the README.

## 0.13.0

- Settings > Pathwise > **Features** (or `/pw features`): switch single
  features on or off, right away, without /reload - quest guide, quest
  pickups, hearthstone tips, trainer reminder, the Training list, talent
  advice, gear tooltips, the quest reward highlight, sell prices,
  profession advice, the target macro, hunter reminders, the pet guide and
  chat messages.

## 0.12.1

Fixes from a full check of the addon:

- Modules switched off in the saved settings no longer react to anything.
- Faster while moving: picking the nearest mob spawn, quest giver, trainer
  or innkeeper no longer tries flight routes for every point, and the
  flight master and innkeeper lists are built once instead of every update.
- Expert and Artisan First Aid, Cooking and Fishing: no arrow to a trainer
  (they come from a book and a quest); the step says so.
- With the Professions header collapsed in the skills window (which hides
  those skills from addons), Pathwise no longer suggests learning
  professions you may already have.
- Hearthstone: the arrival after using it is recorded once you've really
  arrived (also after a loading screen), Astral Recall counts too, no tip
  when QuestieDB knows no inn in the zone, and the innkeeper arrow appears
  as soon as the NPC list is ready.

## 0.12.0

- Hearthstone tip: when you have 4 or more quest steps in a zone and your
  hearthstone is set somewhere else, the To-do window suggests setting it
  at an inn here, with the arrow to the nearest innkeeper (QuestieDB). It
  moves up when you pass the inn. Pathwise learns where your hearthstone
  is set when you set it, use it, or walk through that town.
  `/pw hearth off` turns it off.

## 0.11.2

- Boats now count the time spent sailing (and waiting for the boat), not
  just the walk to the dock. From Rut'theran the arrow suggests the
  flight to Auberdine when you know it, instead of the slower boat.

## 0.11.1

- Quest pickups skip quests far above your level (red), like the level 60
  cloth donations ("A Donation of Wool") that can be picked up at 12.

## 0.11.0

- Flight paths: Pathwise remembers the flight points your character knows
  (they're read each time you talk to a flight master; `/pw flights` lists
  them). On long trips it suggests flying when that's clearly faster:
  "Fly from Auberdine to <town> (<flight master>)", with a portal first
  when needed. Distances used to order steps count the flight too.

## 0.10.2

- Finish the zone before leaving: far steps in your current zone (its
  capital included, e.g. Darnassus for Teldrassil) come before steps in
  other zones, and a quest to pick up that's turned in in another zone
  (like "Flight to Auberdine") waits until the zone is done. Teldrassil
  turn-ins are no longer left behind when you reach Rut'theran.

## 0.10.1

- Quest pickups no longer suggest quests that aren't really offered, like
  "The Hunter's Path" from Jocaste:
  - with the Questie addon loaded, Questie's own check decides (its list
    of quests that are in the database but not in the game, breadcrumbs,
    reputation, events, ...);
  - quests whose later chain quest (or breadcrumb target) is already done
    or in your log are skipped;
  - when you talk to a quest giver and a suggested quest isn't in their
    list, Pathwise remembers it and only tries again after a level up.

## 0.10.0

- The arrow knows about portals and boats: Rut'theran Village is reached
  through the portal in Darnassus (and back up), and Teldrassil and
  Darkshore through the Rut'theran-Auberdine boat. When a step can't be
  walked to, the arrow leads to the portal or boat first and says which
  one, with the step underneath.
- Distances used to order steps (and to pick the nearest quest giver,
  trainer or spawn) follow these routes, so a step "right below" but
  behind a portal no longer counts as close.

## 0.9.0

- Quest pickups (needs QuestieDB): the To-do window suggests up to 4
  quests you can pick up now, nearest first - right race, class and level,
  not done before, earlier quests in the chain done. The arrow and target
  macro point at the quest giver, and pickups join the same near-first
  route as your other steps.
- When nothing is left to pick up on your continent and nothing to do in
  your log, it suggests zones for your level.
- `/pw pickups off` turns it off.

## 0.8.1

- Settings: a "Distances" choice (Meters / Yards) under General, next to
  the `/pw units` command. The arrow and the To-do window switch right away.

## 0.8.0

- The talent window highlights the recommended talent for your next point
  with a pulsing gold glow, and its tooltip says so. When it's in another
  tree, that tree's tab glows instead.

## 0.7.3

- Hunter taming: once a Taming the Beast quest is in your log, the "Get
  your pet" step (and its arrow to the trainer) goes away; the quest
  itself is the step to follow.
- Quest tasks use the quest's own wording when it isn't a plain kill, e.g.
  "Tame a Webwood Lurker" instead of "Kill Webwood Lurker".

## 0.7.2

- Quest rewards: an upgrade that needs training (or a higher level) first
  only wins if it's a big upgrade (10% or more). A smaller one loses to the
  reward that sells for the most, and chat says which upgrade was passed
  over and why.

## 0.7.1

- Gear you can only use more than 5 levels from now (like mail before 40)
  is no longer called an upgrade. The tooltip says "usable at level 40 -
  you'll have better gear by then", and the quest reward picker goes for
  the best sell value instead. Items within 5 levels still show
  "upgrade at level X".

## 0.7.0

- Distances are shown in meters (`/pw units yards` switches back to
  yards), in the To-do window and on the arrow.
- The arrow shows the distance to fixed places such as a moonwell, herb or
  ore vein. Only mob spawn spots (the mob wanders) still have none.

## 0.6.1

- Gear advisor: armor counted for much less against stats. 1 Stamina now
  equals about 40 armor (it was 10), so an item with +1 Stamina and a bit
  less armor is no longer shown as a downgrade. Between items without
  stats, more armor still wins.

## 0.6.0

- Professions: a recommendation for your class (for hunters Skinning +
  Leatherworking, or Skinning + Mining for gold, Engineering at 60), shown
  once in chat and in `/pw professions`.
- To-do steps: learn the recommended professions, train the next rank
  (Journeyman, Expert, Artisan) when you can - higher up when your skill is
  at the cap - and buy the tool gathering needs (Skinning Knife, Mining
  Pick). With QuestieDB the arrow points to the nearest trainer.
- Beast tooltips show the Skinning skill needed, green or red.
- `/pw professions off` hides it all. Two primary professions of your own
  choice end the suggestions.

## 0.5.0

- The guide arrow is now 3D: a lit, faceted arrowhead tilted as if lying
  on the ground, in 64 pre-rendered directions, with an outline and a
  soft shadow. Its color fades from green (ahead) through yellow (to the
  side) to red (behind you).
- **Fully restart WoW** (not just `/reload`) after updating: the arrow
  texture is a new file.

## 0.4.1

- Far quest steps are now planned as a route: the guide goes to the
  closest one first, then always to the closest one from there. A far
  turn-in in one direction no longer comes before a much closer quest in
  the other direction. Turn-ins still get a small head start.

## 0.4.0

- Dragonflight and Skyhawk get clean gold emblem heads (dragon, eagle) with
  new gems, replacing the sculpted heads from 0.3.0.
- Five new emblem themes: Ironhorn (bull), Frostfang (wolf), Lionheart
  (lion), Moonwatch (owl) and Phoenix Crest (phoenix). 13 themes in all.
- The settings show the theme buttons in a 3-column grid.
- **Fully restart WoW** (not just `/reload`) after updating: the new
  textures are only found on a client start.

## 0.3.0

- Painted, full-color corner art for Dragonflight (dragon heads, rubies),
  Skyhawk (eagle heads, sapphires), Wildwood (branches) and Phoenix Ember
  (feathers). The other four themes are unchanged.
- Wildwood seasons: summer or autumn leaves, or auto (autumn in
  September-November). `/pw season summer|autumn|auto` or the settings.
- New Wildwood colors: dark wood border with a moss line.
- The close button always stays visible above the corner art.
- **Fully restart WoW** (not just `/reload`) after updating: the new
  textures are only found on a client start.

## 0.2.0

- Floating target button for quest mobs (`/pw targetbutton`, settings checkbox)
- The arrow shows no distance on mob spawn spots ("Look around here" on arrival)
- Bug fixes from a full code review: To-do window resizing, footer text,
  overflow line, minimap button, `/pw reset`
- Window themes, resizable To-do window, minimap button
