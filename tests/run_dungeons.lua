-- Dungeon guide (Core/DungeonGuide.lua, UI/DungeonPicker.lua): dungeon
-- mode shows a dungeon's quests and the pre-quests that lead to them.
local WoW, Pathwise, check, section = ...
local S = WoW.state

local errorsAtStart = #WoW.errors
local NextSteps = Pathwise:GetModule("NextSteps")
local QuestieData = Pathwise:GetModule("QuestieData")
local DungeonGuide = Pathwise:GetModule("DungeonGuide")
local window = _G.PathwiseNextSteps
local P = NextSteps.PRIORITY

local function Item(id)
  for _, item in ipairs(NextSteps:GetItems()) do
    if item.id == id then return item end
  end
end
local function UpdateLog(entries)
  WoW.questLog = entries
  WoW.FireEvent("QUEST_LOG_UPDATE")
  -- (A re-plan in any case: the tests also change QuestieDB's data and
  -- the completed quests, which the log alone doesn't show.)
  Pathwise:GetModule("QuestAdvisor"):ScheduleUpdate()
  WoW.RunTimers()
end

local completed = {}
C_QuestLog = { IsQuestFlaggedCompleted = function(id) return completed[id] == true end }

-- A made-up dungeon with its entrance in Teldrassil.
local L = S.level
local dungeon = { id = 9500, name = "The Test Mines", min = L - 2, max = L + 5, entrances = { { 141, 50, 80 } },
  instance = 9550, bosses = { { "Mine Boss", "the deep end" }, { "Foreman Boss", "the office" } } }
table.insert(Pathwise.Data.Dungeons, dungeon)
local quests = {
  -- (Turned in far from its giver: in normal mode it would "lead away" -
  -- reported crash: dungeon mode broke on such a quest in 0.47.0-0.49.0.)
  [9600] = { name = "Pre-quest", requiredLevel = 1, questLevel = L, zoneOrSort = 141, startedBy = { { 9701 } },
    finishedBy = { { 9704 } } },
  [9601] = { name = "Into the Mines", requiredLevel = 1, questLevel = L, zoneOrSort = 9500, preQuestSingle = { 9600 },
    startedBy = { { 9702 } } },
  [9602] = { name = "Mine Quest", requiredLevel = 1, questLevel = L, zoneOrSort = 9500, startedBy = { { 9702 } },
    -- kill Mine Boss, loot a Mine Key from Mine Rats, a Boss Key that Mine
    -- Boss drops (listed third of its droppers)
    objectives = { { { 9801 } }, nil, { { 9901 }, { 9902 } } } },
  [9603] = { name = "Deep Mine Quest", requiredLevel = L + 5, questLevel = L + 6, zoneOrSort = 9500,
    startedBy = { { 9702 } } },
  [9604] = { name = "Normal Quest", requiredLevel = 1, questLevel = L, zoneOrSort = 141, startedBy = { { 9701 } } },
  -- A chain that starts at a higher level (like The Defias Brotherhood in
  -- Westfall for The Deadmines).
  [9605] = { name = "Chain Start", requiredLevel = L + 3, questLevel = L + 3, zoneOrSort = 141, startedBy = { { 9701 } } },
  -- Repeatable (like Dire Maul's tributes): never "done", so not counted.
  [9607] = { name = "Tribute", requiredLevel = 1, questLevel = L, zoneOrSort = 9500, specialFlags = 1,
    startedBy = { { 9702 } } },
  -- A grey pre-quest: still needed for the chain.
  [9608] = { name = "Old Errand", requiredLevel = 1, questLevel = 1, zoneOrSort = 141, startedBy = { { 9701 } } },
  [9609] = { name = "After The Errand", requiredLevel = 1, questLevel = L, zoneOrSort = 9500, preQuestSingle = { 9608 },
    startedBy = { { 9702 } } },
  [9610] = { name = "Unrelated Grey", requiredLevel = 1, questLevel = 1, zoneOrSort = 141, startedBy = { { 9701 } } },
  -- A grey pre-quest for a grey dungeon quest: a step in dungeon mode
  -- (asked for in game), not in normal mode.
  [9611] = { name = "Grey Errand", requiredLevel = 1, questLevel = 1, zoneOrSort = 141, startedBy = { { 9701 } } },
  [9612] = { name = "Grey Dungeon Quest", requiredLevel = 1, questLevel = 2, zoneOrSort = 9500, preQuestSingle = { 9611 },
    startedBy = { { 9702 } } },
  -- Forever's new dungeons: a quest an item inside starts, and one whose
  -- turn-in NPC QuestieDB doesn't know (reported: Lost Relic Carry,
  -- Songblade Search at the Excavation Site).
  [9613] = { name = "Relic Found Inside", requiredLevel = 1, questLevel = L, zoneOrSort = 9500,
    startedBy = { nil, nil, { 9903 } } },
  [9614] = { name = "Find The Brother", requiredLevel = 1, questLevel = L, zoneOrSort = 9500, startedBy = { { 9701 } } },
  -- A later quest of one of the dungeon's own chains: comes with it, not
  -- one more to get beforehand (reported in a bug check: Necklace
  -- Recovery, Take 2 in Uldaman counted as missing).
  [9615] = { name = "Mine Quest Part Two", requiredLevel = 1, questLevel = L, zoneOrSort = 9500,
    preQuestSingle = { 9602 }, startedBy = { { 9702 } } },
  [9616] = { name = "Mine Quest Part Three", requiredLevel = 1, questLevel = L, zoneOrSort = 9500,
    preQuestSingle = { 9615 }, startedBy = { { 9702 } } },
  -- A grey quest of the dungeon itself (reported: Knowledge in the Deeps
  -- in Ironforge, "missing" but never suggested).
  [9617] = { name = "Old Dungeon Quest", requiredLevel = 1, questLevel = 1, zoneOrSort = 9500,
    startedBy = { { 9702 } } },
  [9606] = { name = "Chain End", requiredLevel = L + 3, questLevel = L + 4, zoneOrSort = 9500, preQuestSingle = { 9605 },
    startedBy = { { 9702 } } },
}
local npcs = {
  [9701] = { name = "Village Elder", spawns = { [141] = { { 58, 41 } } } },
  [9702] = { name = "Mine Foreman", spawns = { [141] = { { 60, 45 } } } },
  [9704] = { name = "Far Away Sage", spawns = { [141] = { { 20, 20 } } } },
  [9801] = { name = "Mine Boss" },
  [9802] = { name = "Mine Rat" },
}
local items = { [9901] = { name = "Mine Key", npcDrops = { 9802 } },
  [9902] = { name = "Boss Key", npcDrops = { 9802, 9803, 9801 } } }
local questGet, npcGet, allIds = LibQuestieDB.Quest.Get, LibQuestieDB.Npc.Get, LibQuestieDB.Quest.GetAllIds
local itemGet = LibQuestieDB.Item.Get
LibQuestieDB.Item.Get = function(id, key)
  if items[id] then return items[id][key] end
  return itemGet(id, key)
end
LibQuestieDB.Quest.Get = function(id, key)
  if quests[id] then return quests[id][key] end
  return questGet(id, key)
end
LibQuestieDB.Npc.Get = function(id, key)
  if npcs[id] then return npcs[id][key] end
  return npcGet(id, key)
end
LibQuestieDB.Quest.GetAllIds = function() return { 9600, 9601, 9602, 9603, 9604, 9605, 9606, 9607, 9608, 9609, 9610, 9611, 9612, 9613, 9614, 9615, 9616, 9617 } end
QuestieData:ResetPickups()
QuestieData:PickupsReady()
WoW.RunTimers()
S.mapID, S.mapX, S.mapY = 1438, 0.58, 0.40
UpdateLog({})

---------------------------------------------------------------------------
section("Dungeons: the list")

local names = {}
for _, d in ipairs(DungeonGuide.List()) do names[d.name] = true end
check("Alliance: no Ragefire Chasm, but The Stockade and The Deadmines", not names["Ragefire Chasm"]
  and names["The Stockade"] and names["The Deadmines"] and names["The Test Mines"])
check("its quests (for this race and class), not repeatable ones", #QuestieData:GetDungeonQuests(9500) == 11)
check("normal mode: the normal quest is suggested", Item("pickup:9604") ~= nil)
-- Reported: Gyrodrillmatic Excavationators (Gnomeregan) suggested in
-- normal mode. A dungeon's quests wait for dungeon mode.
-- (The pre-quest is turned in far away: in normal mode it waits.)
check("normal mode: not the dungeon's quests", Item("pickup:9602") == nil and Item("pickup:9604") ~= nil)
WoW.ClearChat()
WoW.Slash("why mine quest")
check("/pw why says it's a dungeon quest", WoW.ChatContains("a dungeon quest: dungeon mode suggests it"))

---------------------------------------------------------------------------
section("Dungeons: dungeon mode")

WoW.ClearChat()
WoW.Slash("dungeon test mines")
check("/pw dungeon <name> turns it on", DungeonGuide:GetActive() == dungeon
  and WoW.ChatContains("Dungeon mode: The Test Mines."))
check("title: the dungeon's name under PATHWISE · DUNGEON", window.title:GetText() == "The Test Mines"
  and window.label:GetText() == "PATHWISE · DUNGEON")
check("one line: never wrapped", window.title._wordWrap == false)
check("the name can be clicked", window.titleButton:IsShown())
local picker = _G.PathwiseDungeonPicker
window.titleButton:Click()
check("clicking it opens the dungeon list", picker:IsShown())
picker:Hide()
-- A long name gets smaller type to fit (the mock's text is 6 px a letter).
local width = window:GetWidth()
window:SetWidth(150)
window:FitTitle()
local _, size = window.title:GetFont()
check("a long name in a narrow window: smaller type", size < 16)
window:SetWidth(width)
window:FitTitle()
_, size = window.title:GetFont()
check("room again: full size", size == 16)
check("the mode button offers the normal guide", window.dungeons.text:GetText() == "Normal mode")
check("a pre-quest turned in far away: no error, and nothing \"leads away\" in dungeon mode",
  #WoW.errors == errorsAtStart and Item("pickup:9600") ~= nil and not Item("pickup:9600").leadsAway)
local pre, own = Item("pickup:9600"), Item("pickup:9602")
check("the pre-quest to pick up, marked as one", pre ~= nil and pre.detail[#pre.detail]:find("pre-quest", 1, true) ~= nil)
check("the dungeon's own quest to pick up", own ~= nil)
check("not the quest whose pre-quest isn't done", Item("pickup:9601") == nil)
check("a grey quest of the dungeon itself: suggested (done in the run anyway)", Item("pickup:9617") ~= nil)
check("no quests that don't belong to the dungeon", Item("pickup:9604") == nil)
local entrance = Item("dungeon:entrance")
check("a step to the entrance", entrance and entrance.target.mapID == 1438 and math.abs(entrance.target.x - 0.5) < 1e-9
  and math.abs(entrance.target.y - 0.8) < 1e-9 and entrance.text:find("^Go to The Test Mines %(entrance in ") ~= nil)
local later = Item("dungeon:later")
check("later: where the chains go on, not their dungeon quest (" .. tostring(later and later.text) .. ")",
  later and later.text == string.format("Later: 2 quest chains, the first from level %d", L + 3)
  and later.priority == P.QUEST_LATER
  and later.detail[1] == string.format("Chain Start (from level %d): Village Elder, Map 1438", L + 3)
  and later.detail[2]:find("^Deep Mine Quest") ~= nil and #later.detail == 2)
check("about the dungeon's level: the entrance is a step", entrance.priority == P.QUEST_ELSEWHERE)
-- Reported in game: a level 5 character got the Deadmines entrance (17-26)
-- as the first step, before the long quest chain that leads there.
dungeon.min = L + 5
UpdateLog({})
entrance = Item("dungeon:entrance")
check("far below the dungeon: the entrance waits at the bottom, without the arrow",
  entrance.priority == P.QUEST_LATER and entrance.text:find(string.format("from level %d$", L + 5)) ~= nil
  and Pathwise:GetModule("Waypoints"):GetAutoItemId() ~= "dungeon:entrance")
dungeon.min = L - 2

completed[9600] = true
UpdateLog({})
check("pre-quest done: the next one to pick up", Item("pickup:9601") ~= nil and Item("pickup:9600") == nil)

UpdateLog({ { title = "Mine Quest", level = L, questID = 9602, zone = "The Test Mines",
  objectives = { { text = "Mine Rat slain: 0/8" } } } })
local inside = Item("quest:9602")
check("a dungeon quest in the log: the arrow on the entrance", inside and inside.target
  and inside.target.label == "The Test Mines entrance")
-- Reported: the guide didn't say quests were missing; the player should
-- have them all before going in.
local missing = Item("dungeon:missing")
check("missing: the dungeon's quests not done or in the log, named (" .. tostring(missing and missing.text) .. ")",
  missing and missing.text:find("^|cffff8040Missing 7 of 11 quests:|r Into the Mines, Deep Mine Quest %+5 %- %d+ m$") ~= nil
  and missing.priority == P.QUEST_ELSEWHERE)
-- (The arrow: the nearest one to get now - Old Errand's Village Elder,
-- nearer than the Mine Foreman. Reported: Darnassus before Ironforge
-- from Stormwind for Blackfathom Deeps.)
check("missing: highlighted, the arrow on the nearest one to get now, how to get each one underneath",
  missing.target and missing.target.giver == "Village Elder" and missing.kind == "pickup"
  and #missing.subLines == 7 and missing.subLines[1].text == "Into the Mines: pick it up from Mine Foreman, Map 1438")
local function DetailHas(item, text)
  for _, line in ipairs(item and item.detail or {}) do
    if line == text then return true end
  end
end
check("missing: where one is picked up", DetailHas(missing, "Into the Mines: pick it up from Mine Foreman, Map 1438"))
check("missing: what comes first", DetailHas(missing, "After The Errand: first do Old Errand (Village Elder, Map 1438)"))
check("missing: the level it needs", DetailHas(missing,
  string.format("Deep Mine Quest: from level %d (Mine Foreman, Map 1438)", L + 5)))
check("missing: a chain that starts at a higher level", DetailHas(missing,
  string.format("Chain End: first Chain Start, from level %d (Village Elder, Map 1438)", L + 3)))
local function DetailMentions(item, text)
  for _, line in ipairs(item and item.detail or {}) do
    if line:find(text, 1, true) then return true end
  end
end
check("a later quest of the dungeon's own chain isn't missing, however far along",
  not DetailMentions(missing, "Mine Quest Part Two") and not DetailMentions(missing, "Mine Quest Part Three"))
check("an item inside starts one: not missing, said where it's picked up",
  DetailHas(missing, "Picked up inside the dungeon: Relic Found Inside"))
local position = {}
for index, item in ipairs(NextSteps:GetItems()) do position[item.id] = index end
check("the dungeon's own quest waits: pickups, then the missing line, then the dungeon",
  inside.priority == P.QUEST_ELSEWHERE and position["pickup:9601"] < position["dungeon:missing"]
  and position["dungeon:missing"] < position["quest:9602"] and position["quest:9602"] < position["dungeon:entrance"])
UpdateLog({ { title = "Elsewhere Quest", level = L, questID = 9999, zone = "Teldrassil", objectives = {} } })
check("quests that don't belong to the dungeon are left out", Item("quest:9999") == nil)

---------------------------------------------------------------------------
section("Dungeons: the picker")

local Picker = Pathwise:GetModule("DungeonPicker")
Picker:Toggle()
local picker = _G.PathwiseDungeonPicker
check("the picker opens", picker:IsShown())
local rows = {}
for _, f in ipairs(WoW.frames) do
  if f._parent == picker.content and f:IsShown() and f.text then rows[#rows + 1] = f end
end
check("first row: leave dungeon mode", rows[1] and rows[1].text:GetText():find("Leave dungeon mode", 1, true))
local activeRow
for _, row in ipairs(rows) do
  if row.dungeonID == 9500 then activeRow = row end
end
check("the active dungeon is marked, with its level range and quest count", activeRow
  and activeRow.text:GetText():find("(active)", 1, true) and activeRow.text:GetText():find("The Test Mines", 1, true)
  and activeRow.text:GetText():find(string.format("%d%%-%d", L - 2, L + 5)))
-- Reported: the picker counted a dungeon's quests but didn't say where to
-- get them. Hovering a dungeon lists them with their givers.
GameTooltip:ClearLines()
activeRow._scripts.OnEnter(activeRow)
local tip = {}
for i = 1, GameTooltip:NumLines() do tip[#tip + 1] = _G["GameTooltipTextLeft" .. i]:GetText() or "" end
tip = table.concat(tip, " / ")
check("hovering a dungeon: its quests and where to pick them up (" .. tip .. ")",
  tip:find("Mine Quest", 1, true) ~= nil and tip:find("Mine Foreman", 1, true) ~= nil
  and tip:find("dungeon mode", 1, true) ~= nil)
activeRow._scripts.OnLeave(activeRow)
WoW.ClearChat()
rows[1]:Click()
check("leaving: back to the usual guide", DungeonGuide:GetActive() == nil and window.title:GetText() == "To-do"
  and WoW.ChatContains("Normal mode"))
UpdateLog({})
check("normal quests are back", Item("pickup:9604") ~= nil and Item("dungeon:entrance") == nil)
Picker:Toggle()
check("the picker closes", not picker:IsShown())

-- One click switches between the modes (the last dungeon is remembered);
-- right-click picks another dungeon.
NextSteps:SetItems("test", {})
check("normal mode: the button offers dungeon mode", window.dungeons.text:GetText() == "Dungeon mode")
WoW.ClearChat()
window.dungeons:Click()
check("click: back in dungeon mode for the same dungeon, a short chat line", DungeonGuide:GetActive() == dungeon
  and window.dungeons.text:GetText() == "Normal mode" and WoW.ChatContains("Dungeon mode: The Test Mines.")
  and not WoW.ChatContains("switches back"))
window.dungeons:Click()
check("click again: normal mode", DungeonGuide:GetActive() == nil and window.title:GetText() == "To-do")
window.dungeons:GetScript("OnClick")(window.dungeons, "RightButton")
check("right-click: the dungeon list", picker:IsShown() and DungeonGuide:GetActive() == nil)
Picker:Toggle()
PathwiseBinding_Dungeon()
check("the key binding switches too", DungeonGuide:GetActive() == dungeon)
WoW.Slash("dungeon toggle")
check("/pw dungeon toggle", DungeonGuide:GetActive() == nil)

WoW.ClearChat()
WoW.Slash("dungeon atlantis")
check("unknown dungeon", WoW.ChatContains("Unknown dungeon 'atlantis'") and DungeonGuide:GetActive() == nil)

---------------------------------------------------------------------------
section("Dungeons: inside")

-- Inside the dungeon (no position, no arrow): one step per boss the quests
-- need, in order, and the rest "along the way".
IsInInstance = function() return true, "party" end
GetInstanceInfo = function() return "The Test Mines", "party", 1, "Normal", 5, 0, false, 9550 end
local log = { { title = "Mine Quest", level = L, questID = 9602, zone = "The Test Mines",
  objectives = { { text = "Mine Boss slain: 0/1" }, { text = "Mine Key: 0/1" }, { text = "Boss Key: 0/1" } } } }
UpdateLog(log)
check("inside: the dungeon is known by its instance", DungeonGuide:GetInside() == dungeon
  and window.title:GetText() == "The Test Mines")
local boss = Item("inside:boss:1")
check("one step per quest boss, with its place and where (" .. tostring(boss and boss.text) .. ")",
  boss and boss.text == "Boss 1 of 2: Mine Boss - the deep end" and boss.subLines[1].text:find("^Kill Mine Boss %(") ~= nil
  and boss.subLines[1].text:find("Mine Quest", 1, true) and not boss.target)
local along = Item("inside:along:9602")
check("objectives on other mobs: along the way", along and along.subLines[1].text == "Loot Mine Key from Mine Rat")
check("no boss step for bosses no quest needs", Item("inside:boss:2") == nil)
local order = {}
for index, it in ipairs(NextSteps:GetItems()) do order[it.id] = index end
check("the next boss before the rest", order["inside:boss:1"] < order["inside:along:9602"])
check("loot from a boss names the boss, wherever it is among the droppers",
  boss.subLines[2] and boss.subLines[2].text:find("^Loot Boss Key from Mine Boss %(") ~= nil)
-- A dungeon quest QuestieDB has no objectives for: the game's own wording.
table.insert(log, { title = "Chain End", level = L, questID = 9606, zone = "The Test Mines",
  objectives = { { text = "Find the foreman: 0/1" } } })
UpdateLog(log)
local noTasks = Item("inside:along:9606")
check("a quest without known objectives: the game's objectives", noTasks
  and noTasks.subLines[1].text == "Find the foreman: 0/1")
table.remove(log)
IsInInstance = function() return true, "raid" end
UpdateLog(log)
check("a raid-sized instance (Blackrock Spire) counts too", DungeonGuide:GetInside() == dungeon)
IsInInstance = function() return true, "party" end
log[1].objectives[1].finished = true
UpdateLog(log)
check("boss killed but its key not looted yet: the step stays", Item("inside:boss:1") ~= nil)
log[1].objectives[3].finished = true
UpdateLog(log)
check("boss done: its step is gone", Item("inside:boss:1") == nil and Item("inside:along:9602") ~= nil)
log[1].complete = 1
UpdateLog(log)
check("quest done: turn it in after the dungeon", Item("inside:done:9602") ~= nil and Item("inside:along:9602") == nil)
UpdateLog({})
check("no quests for it: says so", Item("inside:none") and Item("inside:none").text == "None of your quests are for The Test Mines.")
IsInInstance, GetInstanceInfo = nil, nil
UpdateLog({})
check("outside again: the usual list", DungeonGuide:GetInside() == nil and Item("inside:none") == nil)

---------------------------------------------------------------------------
section("Dungeons: auto-accept, empty dungeons, older QuestieDB")

local QuestAdvisor = Pathwise:GetModule("QuestAdvisor")
check("normal mode: a grey quest isn't suggested", not QuestAdvisor:IsSuggested(9608))
DungeonGuide:SetDungeon(9500)
check("dungeon mode: its grey pre-quest is (auto-accepted)", QuestAdvisor:IsSuggested(9608))
-- (Asked for in game: the dungeon's own quests count grey too, so the grey
-- quests before them are steps as well.)
check("and a grey pre-quest whose dungeon quest is grey too", QuestAdvisor:IsSuggested(9611))
check("but not a grey quest that doesn't belong to it", not QuestAdvisor:IsSuggested(9610)
  and not QuestAdvisor:IsSuggested(nil, "Unrelated Grey"))
local empty = { id = 9501, name = "The Empty Halls", min = 1, max = 60, instance = 9551, entrances = { { 141, 10, 10 } },
  bosses = {} }
table.insert(Pathwise.Data.Dungeons, empty)
DungeonGuide:SetDungeon(9501)
check("a dungeon with no quests for you says so", Item("dungeon:done")
  and Item("dungeon:done").text == "The Empty Halls has no quests for your race and class.")
LibQuestieDB.Quest.GetAllIds = nil
QuestieData:ResetPickups()
DungeonGuide:SetDungeon(9501)
check("an older QuestieDB (no quest list): says so instead of loading forever", Item("dungeon:loading")
  and Item("dungeon:loading").text:find("newer QuestieDB", 1, true))
DungeonGuide:SetDungeon(nil)
-- A dungeon quest without a known turn-in NPC: to the dungeon, not back to
-- where it was picked up.
Pathwise.db.questLocations[9614] = { pickup = { mapID = 1438, x = 0.58, y = 0.41, npcName = "Village Elder" } }
UpdateLog({ { title = "Find The Brother", level = L, questID = 9614, complete = 1, objectives = {} } })
local brother = Item("quest:9614")
check("a dungeon quest with no turn-in NPC known: turned in at the dungeon (" .. tostring(brother and brother.target
  and brother.target.label) .. ")", brother and brother.target and brother.target.label == "Turn in: Find The Brother (at The Test Mines)")
Pathwise.db.questLocations[9614] = nil
UpdateLog({})
table.remove(Pathwise.Data.Dungeons)
check("normal mode: To-do under PATHWISE, the title not a button", window.title:GetText() == "To-do"
  and window.label:GetText() == "PATHWISE" and not window.titleButton:IsShown())

-- Clean up
LibQuestieDB.Item.Get = itemGet
table.remove(Pathwise.Data.Dungeons)
LibQuestieDB.Quest.Get, LibQuestieDB.Npc.Get, LibQuestieDB.Quest.GetAllIds = questGet, npcGet, allIds
C_QuestLog = nil
QuestieData:ResetPickups()
UpdateLog({})

local foreverOnly = false
for _, dungeon in ipairs(Pathwise.Data.Dungeons) do
  if dungeon.name == "Ruins of Lordaeron" or dungeon.name == "The Hall of Thanes"
    or dungeon.name == "The Shaper's Terrace" then foreverOnly = true end
end
check("Forever's new dungeons aren't in Classic Era's list", not foreverOnly)


---------------------------------------------------------------------------
section("Dungeons: Scarlet Monastery's wings")

-- Reported: Down the Scarlet Path (Desolace), the start of the Cathedral
-- quest's chain, suggested for the whole monastery. Each wing is a dungeon
-- with its own quests; QuestieDB tags them all with area 796.
local smQuests = {
  [261] = { name = "Down the Scarlet Path", requiredLevel = 34, questLevel = 39, zoneOrSort = 405, startedBy = { { 9701 } } },
  [1052] = { name = "Down the Scarlet Path", requiredLevel = 34, questLevel = 40, zoneOrSort = 405,
    preQuestSingle = { 261 }, startedBy = { { 9701 } } },
  [1053] = { name = "In the Name of the Light", requiredLevel = 34, questLevel = 40, zoneOrSort = 796,
    preQuestSingle = { 1052 }, startedBy = { { 9701 } } },
  [1050] = { name = "Mythology of the Titans", requiredLevel = 28, questLevel = 38, zoneOrSort = 796, startedBy = { { 9701 } } },
  [9690] = { name = "Some Other Monastery Quest", requiredLevel = 28, questLevel = 38, zoneOrSort = 796, startedBy = { { 9701 } } },
}
local smGet, smAll = LibQuestieDB.Quest.Get, LibQuestieDB.Quest.GetAllIds
LibQuestieDB.Quest.Get = function(id, key)
  if smQuests[id] then return smQuests[id][key] end
  return smGet(id, key)
end
LibQuestieDB.Quest.GetAllIds = function() return { 261, 1052, 1053, 1050, 9690 } end
QuestieData:ResetPickups()
QuestieData:PickupsReady()
WoW.RunTimers()
local function Has(list, id)
  for _, value in ipairs(list or {}) do if value == id then return true end end
  return false
end
local library, cathedral = DungeonGuide.Get("SMLibrary"), DungeonGuide.Get("SMCathedral")
local libraryQuests = QuestieData:GetDungeonQuests("SMLibrary")
check("the Library: its own quest and the monastery's unlisted ones, not the Cathedral's",
  Has(libraryQuests, 1050) and Has(libraryQuests, 9690) and not Has(libraryQuests, 1053))
check("the Cathedral's chain only for the Cathedral", DungeonGuide:GetQuests(cathedral).quests[261]
  and DungeonGuide:GetQuests(cathedral).quests[1053] and not DungeonGuide:GetQuests(library).quests[261])
local snap = Pathwise:GetModule("Character"):GetSnapshot()
local savedLevel = snap.level
snap.level = 37
check("dungeon mode saved for the whole monastery: the wing for the level (37: the Library)",
  DungeonGuide.Get(796) == library)
Pathwise.charDB.dungeon = 796
check("... and saved as that wing from then on", DungeonGuide:GetActive() == library
  and Pathwise.charDB.dungeon == "SMLibrary")
Pathwise.charDB.dungeon = nil
snap.level = savedLevel
local ordered, previous = true, 0
for _, entry in ipairs(DungeonGuide.List()) do
  ordered = ordered and entry.min >= previous
  previous = entry.min
end
check("the wings in the list in level order", ordered and DungeonGuide.Get("SMGraveyard") and DungeonGuide.Get("SMArmory"))
WoW.Slash("dungeon library")
check("/pw dungeon library: the Library wing", DungeonGuide:GetActive() == library)
WoW.Slash("dungeon cathedral")
IsInInstance = function() return true, "party" end
GetInstanceInfo = function() return "Scarlet Monastery", "party", 1, "Normal", 5, 0, false, 189 end
check("inside: the wing of dungeon mode (one instance for all four)", DungeonGuide:GetInside() == cathedral)
DungeonGuide:SetDungeon(nil)
check("inside without dungeon mode: a wing all the same", DungeonGuide:GetInside() ~= nil
  and DungeonGuide:GetInside().area == 796)
IsInInstance, GetInstanceInfo = nil, nil
LibQuestieDB.Quest.Get, LibQuestieDB.Quest.GetAllIds = smGet, smAll
QuestieData:ResetPickups()
UpdateLog({})

---------------------------------------------------------------------------
section("Dungeons: City of Dalaran and Dalaran's city quests")

-- Issue #6: QuestieDB tags WoW Forever's Dalaran city quests (Unstable
-- Magic for Archmage Celindra, A Taste of Home ...) with area 16560, the
-- dungeon's own (Power Overwhelming, The Grave Knight ...) with 16544. A
-- city quest stays an ordinary pickup, and out of the dungeon, even when
-- tagged with 16544 (notQuests) - here Unstable Magic is.
local forever = { Data = {}, Platform = { flavor = "Forever" } }
assert(loadfile("./Data/Classic/Dungeons.lua"))("Pathwise", forever)
local dalaran
for _, entry in ipairs(forever.Data.Dungeons) do
  if entry.id == 16544 then dalaran = entry end
end
table.insert(Pathwise.Data.Dungeons, dalaran)
local dalaranQuests = {
  [92489] = { name = "Power Overwhelming", requiredLevel = 1, questLevel = L, zoneOrSort = 16544, startedBy = { { 9801 } } },
  [96603] = { name = "Unstable Magic", requiredLevel = 1, questLevel = L, zoneOrSort = 16544, startedBy = { { 9801 } } },
  [96609] = { name = "A Taste of Home", requiredLevel = 1, questLevel = L, zoneOrSort = 16560, startedBy = { { 9801 } } },
  [96990] = { name = "Fel Grove Quest", requiredLevel = 1, questLevel = L, zoneOrSort = 16559, startedBy = { { 9801 } } },
}
local dGet, dAll, dNpc = LibQuestieDB.Quest.Get, LibQuestieDB.Quest.GetAllIds, LibQuestieDB.Npc.Get
LibQuestieDB.Quest.Get = function(id, key)
  if dalaranQuests[id] then return dalaranQuests[id][key] end
  return dGet(id, key)
end
LibQuestieDB.Quest.GetAllIds = function() return { 92489, 96603, 96609, 96990 } end
LibQuestieDB.Npc.Get = function(id, key)
  if id == 9801 then
    return ({ name = "Quest Giver", spawns = { [141] = { { 58, 41 } } } })[key]
  end
  return dNpc(id, key)
end
QuestieData:ResetPickups()
QuestieData:PickupsReady()
WoW.RunTimers()
local cityList = QuestieData:GetDungeonQuests(16544)
check("City of Dalaran: Power Overwhelming and Fel Grove's quest are its own; not the city's Unstable Magic, A Taste of Home",
  Has(cityList, 92489) and Has(cityList, 96990) and not Has(cityList, 96603) and not Has(cityList, 96609))
check("Unstable Magic: no dungeon quest, though tagged with City of Dalaran's area",
  DungeonGuide.OfQuest(96603) == nil and DungeonGuide.OfQuest(92489) == dalaran)
UpdateLog({})
check("normal mode: the city's quests are ordinary pickups, Power Overwhelming waits for dungeon mode",
  Item("pickup:96603") ~= nil and Item("pickup:96609") ~= nil and Item("pickup:92489") == nil)
DungeonGuide:SetDungeon(16544)
UpdateLog({})
check("City of Dalaran's dungeon mode: Power Overwhelming, not the city's quests",
  Item("pickup:92489") ~= nil and Item("pickup:96603") == nil and Item("pickup:96609") == nil)
check("City of Dalaran: eight bosses, the Shade of the Archmage at the end, in order with places",
  #dalaran.bosses == 8 and dalaran.bossOrder == nil and dalaran.bosses[1][1] == "Atrexis the Grave Knight"
  and DungeonGuide.Boss(dalaran, "Shade of the Archmage") == 8 and select(3, DungeonGuide.Boss(dalaran, "Fel Ancient")) ~= nil)
DungeonGuide:SetDungeon(nil)

-- Issue #7: Ruins of Lordaeron. QuestieDB tags most of the Unending
-- Torment chain with the dungeon; its first part (the Abominable Head, from
-- the Baron) is the dungeon's, the later ones are done in the Undercity.
-- A quest tagged with a subzone (King's Alley) is the dungeon's too.
local ruins
for _, entry in ipairs(forever.Data.Dungeons) do
  if entry.id == 16611 then ruins = entry end
end
table.insert(Pathwise.Data.Dungeons, ruins)
dalaranQuests[97288] = { name = "Unending Torment", requiredLevel = 1, questLevel = L, zoneOrSort = 16611, startedBy = { { 9801 } } }
dalaranQuests[97291] = { name = "Unending Torment", requiredLevel = 1, questLevel = L, zoneOrSort = 16611, startedBy = { { 9801 } } }
dalaranQuests[97300] = { name = "King's Alley Quest", requiredLevel = 1, questLevel = L, zoneOrSort = 16612, startedBy = { { 9801 } } }
LibQuestieDB.Quest.GetAllIds = function() return { 97288, 97291, 97300 } end
QuestieData:ResetPickups()
QuestieData:PickupsReady()
WoW.RunTimers()
local ruinsList = QuestieData:GetDungeonQuests(16611)
check("Ruins of Lordaeron: Unending Torment's first part and King's Alley's quest are its own, the Undercity part isn't",
  Has(ruinsList, 97288) and Has(ruinsList, 97300) and not Has(ruinsList, 97291))
UpdateLog({})
check("DungeonGuide.OfQuest agrees: a subzone's quest is the dungeon's, the Undercity part isn't",
  DungeonGuide.OfQuest(97288) == ruins and DungeonGuide.OfQuest(97300) == ruins and DungeonGuide.OfQuest(97291) == nil)
check("normal mode: Unending Torment in the Undercity is an ordinary pickup, the dungeon's part waits",
  Item("pickup:97291") ~= nil and Item("pickup:97288") == nil)

LibQuestieDB.Quest.Get, LibQuestieDB.Quest.GetAllIds, LibQuestieDB.Npc.Get = dGet, dAll, dNpc
for i = #Pathwise.Data.Dungeons, 1, -1 do
  local entry = Pathwise.Data.Dungeons[i]
  if entry == dalaran or entry == ruins then table.remove(Pathwise.Data.Dungeons, i) end
end
QuestieData:ResetPickups()
UpdateLog({})
