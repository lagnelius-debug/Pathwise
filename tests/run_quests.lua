-- Quest log advisor and Next Steps window.
local WoW, Pathwise, check, section = ...
local S = WoW.state

local QuestAdvisor = Pathwise:GetModule("QuestAdvisor")
local NextSteps = Pathwise:GetModule("NextSteps")
local snapshot = Pathwise:GetModule("Character"):GetSnapshot()

local function Strip(text)
  return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

local function QuestTexts()
  local texts = {}
  for _, item in ipairs(NextSteps:GetItems()) do
    if item.id:find("^quest:") then texts[#texts + 1] = Strip(item.text) end
  end
  return texts
end

local function UpdateLog(entries)
  WoW.questLog = entries
  WoW.FireEvent("QUEST_LOG_UPDATE")
  -- (A re-plan in any case: the tests also change QuestieDB's data and
  -- the completed quests, which the log alone doesn't show.)
  Pathwise:GetModule("QuestAdvisor"):ScheduleUpdate()
  WoW.RunTimers()
end

---------------------------------------------------------------------------
section("Quests: pure helpers")

local D = QuestAdvisor.Difficulty
check("difficulty colors", D(15, 10, 5) == "RED" and D(13, 10, 5) == "ORANGE" and D(12, 10, 5) == "YELLOW"
  and D(8, 10, 5) == "YELLOW" and D(5, 10, 5) == "GREEN" and D(4, 10, 5) == "GREY")
check("progress from counts", QuestAdvisor.Progress({ objectives = {
  { have = 6, need = 10 }, { finished = true } } }) == 7 / 11)
check("progress without objectives", QuestAdvisor.Progress({ objectives = {} }) == nil)

-- Reported: Camping 101 quests (WoW Forever's profession quests) - the guide
-- leaves them out.
UpdateLog({ { header = true, title = "Camping" },
  { title = "Camping 101: Leatherworking", level = 6, questID = 97946, objectives = { { text = "Nadyia Maneweaver: 0/1" } } },
  { header = true, title = "Teldrassil" },
  { title = "Webwood Venom", level = 4, questID = 916, objectives = { { text = "Webwood Venom Sac: 6/10" } } } })
local campingTexts = table.concat(QuestTexts(), "|")
check("Camping 101 quests aren't in the guide (" .. campingTexts .. ")", not campingTexts:find("Camping", 1, true)
  and campingTexts:find("Webwood Venom", 1, true) ~= nil)
UpdateLog({})

-- The route through the zone: a nearest-next order that crosses back over
-- itself is smoothed (2-opt). From the west end, nearest-next goes 0.3,
-- then 0.1 (back west), then 0.6, 0.9; smoothed it's 0.1, 0.3, 0.6, 0.9.
do
  local P = NextSteps.PRIORITY
  local function Step(id, x)
    return { id = "quest:" .. id, priority = P.QUEST_FAR, kind = "do",
      target = { mapID = 1438, x = x, y = 0.5, label = "spot " .. id } }
  end
  local items = { Step(1, 0.3), Step(2, 0.1), Step(3, 0.6), Step(4, 0.9) }
  QuestAdvisor.ImproveRoute(items, 1, { mapID = 1438, x = 0.2, y = 0.5 }, function() return true end)
  local order = {}
  for i, item in ipairs(items) do order[i] = item.target.x end
  check("zone route smoothed: no walking back over it (" .. table.concat(order, ", ") .. ")",
    table.concat(order, ",") == "0.1,0.3,0.6,0.9")
end

-- Reported: "Turn in: [15] Elmore's Task - 1583 m" for a level 20 - a grey
-- quest that leads nowhere isn't worth a trip; one that leads on, or one
-- right here, still is.
do
  local P = NextSteps.PRIORITY
  local function Done(id, title, leadsOn)
    return { questID = id, title = title, level = 10, zone = "Teldrassil", suggestedGroup = 0, complete = true,
      failed = false, objectives = {}, leadsOn = leadsOn }
  end
  local far = { mapID = 1438, x = 0.9, y = 0.9, label = "far giver" }
  local here = { zone = "Teldrassil", mapID = 1438, x = 0.1, y = 0.1 }
  local items = QuestAdvisor.Plan({ Done(1, "Dead End", false), Done(2, "Leads On", true) }, 25, 5, here,
    function() return far end)
  local byId = {}
  for _, item in ipairs(items) do byId[item.id] = item end
  check("grey turn-in that leads nowhere, far away: low, no trip (" .. Strip(byId["quest:1"].text) .. ")",
    byId["quest:1"].priority == P.QUEST_GREY and Strip(byId["quest:1"].text):find("^Low XP: ") ~= nil)
  check("grey turn-in that leads on to a quest worth doing: still a turn-in",
    Strip(byId["quest:2"].text):find("^Turn in: ") ~= nil and byId["quest:2"].priority > P.QUEST_GREY)
  items = QuestAdvisor.Plan({ Done(1, "Dead End", false) }, 25, 5, { zone = "Teldrassil", mapID = 1438, x = 0.9, y = 0.9 },
    function() return far end)
  check("grey turn-in right here: turn it in", Strip(items[1].text):find("^Turn in: ") ~= nil)
end

---------------------------------------------------------------------------
section("Quests: plan")

snapshot.level = nil
S.level = 8
WoW.FireEvent("PLAYER_LEVEL_UP", 8)
S.zone, S.subZone = "Teldrassil", "Dolanaar"
WoW.FireEvent("ZONE_CHANGED_NEW_AREA")
WoW.RunTimers()

UpdateLog({
  { header = true, title = "Teldrassil" },
  { title = "Webwood Venom", level = 7, questID = 1, objectives = { { text = "Webwood Venom Sac: 6/10" } } },
  { title = "The Balance of Nature", level = 7, questID = 2, complete = 1,
    objectives = { { text = "Nightsaber slain: 7/7", finished = true } } },
  { title = "Seek Redemption!", level = 7, questID = 3, objectives = { { text = "Fel Cone: 0/3" } } },
  { title = "Crown of the Earth", level = 12, questID = 4, objectives = { { text = "Moonwell water", finished = false } } },
  { title = "The Relics of Wakening", level = 14, questID = 5, objectives = { { text = "Relic: 0/1" } } },
  { title = "Rellian Greenspyre", level = 2, questID = 6, objectives = { { text = "Sample: 0/1" } } },
  { title = "Lost Supplies", level = 8, questID = 7, complete = -1, objectives = {} },
  { header = true, title = "Darkshore" },
  { title = "Buzzbox 827", level = 9, questID = 8, objectives = { { text = "Tide Crawler Legs: 0/6" } } },
  { title = "The Tower of Althalaxx", level = 10, questID = 9, group = 3, objectives = { { text = "Cultist slain: 0/12" } } },
})
local texts = QuestTexts()
check("1: turn in first", texts[1] == "Turn in: [7] The Balance of Nature")
check("2: failed quest", texts[2] == "Failed: [8] Lost Supplies - abandon and pick it up again")
check("3: almost done", texts[3] == "Almost done: [7] Webwood Venom (60%)")
check("4: do here", texts[4] == "Do: [7] Seek Redemption!")
check("5: orange quest here marked hard", texts[5] == "Do: [12] Crown of the Earth (hard)")
check("6: elsewhere", texts[6] == "Do: [9] Buzzbox 827 in Darkshore")
check("7/8: later (red, group)", texts[7] == "Later (level 12): [14] The Relics of Wakening"
  and texts[8] == "Group quest: [10] The Tower of Althalaxx (3 players)")
check("9: grey last", texts[9] == "Low XP: [2] Rellian Greenspyre - consider abandoning")
-- "Talk to" quests have no objectives and never report complete: turn in.
UpdateLog({
  { header = true, title = "Shadowglen" },
  { title = "Tenaron's Summons", level = 5, questID = 77, objectives = {} },
})
check("quest without objectives is a turn-in", QuestTexts()[1] == "Turn in: [5] Tenaron's Summons")
WoW.ClearChat()
WoW.FireEvent("QUEST_LOG_UPDATE")
WoW.RunTimers()
check("no 'quest complete' nudge for talk-to quests", not WoW.ChatContains("Quest complete"))
UpdateLog({
  { header = true, title = "Teldrassil" },
  { title = "Webwood Venom", level = 7, questID = 1, objectives = { { text = "Webwood Venom Sac: 6/10" } } },
  { title = "The Balance of Nature", level = 7, questID = 2, complete = 1,
    objectives = { { text = "Nightsaber slain: 7/7", finished = true } } },
  { title = "Seek Redemption!", level = 7, questID = 3, objectives = { { text = "Fel Cone: 0/3" } } },
})

check("trainer step between turn-ins and quests",
  NextSteps:GetItems()[1].priority >= NextSteps:GetItems()[#NextSteps:GetItems()].priority)

---------------------------------------------------------------------------
section("Quests: far steps as a route")

-- Player in the middle of Teldrassil (0.1 map units = 300 yd here).
local function Quest(id, title, done)
  return { questID = id, title = title, level = 5, zone = "Teldrassil", suggestedGroup = 0,
    complete = done and 1 or nil,
    objectives = done and {} or { { text = "Thing: 0/5" } } }
end
local spots = {}
local function Locate(quest) return spots[quest.questID] end
local function Spot(x, y) return { mapID = 1438, x = x, y = y, label = "spot" } end
local here = { zone = "Teldrassil", subZone = "Dolanaar", mapID = 1438, x = 0.5, y = 0.5 }
local function Order(quests)
  local ids = {}
  for _, item in ipairs(QuestAdvisor.Plan(quests, 5, 4, here, Locate)) do
    ids[#ids + 1] = item.title
  end
  return table.concat(ids, ",")
end

-- The screenshot case: turn-in 1770 yd west, quest 470 yd east.
spots[1], spots[2] = Spot(0.5 - 1770 / 3000, 0.5), Spot(0.5 + 470 / 3000, 0.5)
check("a much closer quest comes before a far turn-in the other way",
  Order({ Quest(1, "West Turn-in", true), Quest(2, "East Quest") }) == "East Quest,West Turn-in")

-- Turn-ins are pulled a bit closer: 550 yd turn-in vs 470 yd quest.
spots[1] = Spot(0.5 - 550 / 3000, 0.5)
check("a turn-in only slightly farther still comes first",
  Order({ Quest(1, "West Turn-in", true), Quest(2, "East Quest") }) == "West Turn-in,East Quest")

-- Route: east A (500 yd), then C right behind A (900 yd from the player but
-- 400 from A), then west B (600 yd from the player) - no zig-zag.
spots[1], spots[2], spots[3] = Spot(0.5 + 500 / 3000, 0.5), Spot(0.5 - 600 / 3000, 0.5), Spot(0.5 + 900 / 3000, 0.5)
check("each next step is the closest to the previous one",
  Order({ Quest(1, "A"), Quest(2, "B"), Quest(3, "C") }) == "A,C,B")

-- Nearby steps (under NEAR_YARDS) still come before the far route.
spots[4] = Spot(0.5, 0.5 + 200 / 3000)
check("nearby first, then the far route",
  Order({ Quest(1, "A"), Quest(2, "B"), Quest(3, "C"), Quest(4, "Near") }) == "Near,A,C,B")

-- A near turn-in waits while there's quest work close by (the screenshot:
-- Turn in The Boar Hunter 109 m away, troggs and whelps all around).
spots = { [1] = Spot(0.5, 0.5 - 120 / 3000), [2] = Spot(0.5 + 40 / 3000, 0.5), [3] = Spot(0.5 - 150 / 3000, 0.5) }
check("near turn-in after the quest work close by",
  Order({ Quest(1, "The Boar Hunter", true), Quest(2, "A New Threat"), Quest(3, "The Troll Cave") })
    == "A New Threat,The Troll Cave,The Boar Hunter")
check("nothing to do close by: the turn-in first, as before",
  Order({ Quest(1, "The Boar Hunter", true) }) == "The Boar Hunter")
spots[1] = Spot(0.5, 0.5 - 30 / 3000)
check("its NPC right here (30 yd): handed in first", Order({ Quest(1, "The Boar Hunter", true), Quest(2, "A New Threat") })
  == "The Boar Hunter,A New Threat")
spots[1], spots[2] = Spot(0.5, 0.5 - 120 / 3000), Spot(0.5 + 500 / 3000, 0.5)
check("the quest work far away: the turn-in first", Order({ Quest(1, "The Boar Hunter", true), Quest(2, "A New Threat") })
  == "The Boar Hunter,A New Threat")

---------------------------------------------------------------------------
section("Quests: timed quests")

-- Reported: Scalding Mornbrew Delivery (five minutes to Anvilmar) - the
-- steps sent the player elsewhere first.
do
  local P = NextSteps.PRIORITY
  local function Timed(quest, seconds) quest.timeLeft = seconds return quest end
  local function Plan(quests, pickups)
    return QuestAdvisor.Plan(quests, 5, 4, here, Locate, pickups)
  end
  -- A timed turn-in 1500 yd away; work and a turn-in right here.
  spots = { [1] = Spot(0.5 - 1500 / 3000, 0.5), [2] = Spot(0.5 + 40 / 3000, 0.5), [3] = Spot(0.5, 0.5 - 20 / 3000) }
  local items = Plan({ Timed(Quest(1, "Scalding Mornbrew Delivery", true), 280), Quest(2, "A New Threat"),
    Quest(3, "The Boar Hunter", true) })
  check("a timed turn-in comes first, before work and a turn-in right here",
    items[1].title == "Scalding Mornbrew Delivery" and items[1].priority == P.QUEST_TIMED, items[1].title)
  check("... above every other kind of step", P.QUEST_TIMED > P.AMMO_CRITICAL and P.QUEST_TIMED > P.QUEST_TURN_IN)
  check("... and says to hurry", Strip(items[1].text):find("^Hurry, turn in: %[5%] Scalding Mornbrew Delivery %(timed%)") ~= nil,
    Strip(items[1].text))
  check("... and why", items[1].detail[#items[1].detail]:find("timed quest", 1, true) ~= nil)
  items = Plan({ Timed(Quest(1, "A Hunter's Boast"), 600), Quest(2, "A New Threat") })
  check("a timed quest to do: first too", items[1].title == "A Hunter's Boast" and Strip(items[1].text):find("^Hurry: ") ~= nil)
  -- Grouped with work close by, it would wait for the other quests.
  spots[1] = Spot(0.5 + 60 / 3000, 0.5)
  items = Plan({ Timed(Quest(1, "A Hunter's Boast"), 600), Quest(2, "A New Threat") })
  check("never grouped with the quests next to it", items[1].title == "A Hunter's Boast" and items[1].members == nil)
  local failed = Timed(Quest(1, "Scalding Mornbrew Delivery"), 0)
  failed.failed = true
  check("failed (the time ran out): the usual failed step", Plan({ failed })[1].priority == P.QUEST_FAILED)

  -- Picking one up: last, never on the questline's priority, and why.
  check("Scalding Mornbrew Delivery is known as timed (5 min)", QuestAdvisor.TimeLimit(3364) == 300
    and QuestAdvisor.TimeLimit(7001) == nil and QuestAdvisor.TimeLimit(nil) == nil)
  local function Mornbrew(questline)
    return { questID = 3364, title = "Scalding Mornbrew Delivery", level = 5, giver = "Nori Pridedrift", distance = 30,
      questline = questline, target = { mapID = 1438, x = 0.5, y = 0.5 + 30 / 3000, label = "Pick up" },
      finishMapID = 1438, finishPoint = { mapID = 1438, x = 0.5, y = 0.5 + 80 / 3000, npcName = "Durnan Furcutter" } }
  end
  check("a timed pickup waits like one that leads away (even with its end close by)",
    QuestAdvisor.PickupLeadsAway(Mornbrew()) == true)
  spots = { [2] = Spot(0.5 + 500 / 3000, 0.5) }
  for _, questline in ipairs({ false, true }) do
    items = Plan({ Quest(2, "A New Threat") }, { Mornbrew(questline) })
    local pickup
    for _, item in ipairs(items) do if item.id == "pickup:3364" then pickup = item end end
    check("the timed pickup after the quest work" .. (questline and ", on the questline too" or ""),
      pickup and pickup.priority == P.QUEST_FAR and items[1].title == "A New Threat")
    check("... and says it's timed" .. (questline and " (questline)" or ""), pickup and pickup.detail[2]
      == "A timed quest: once you take it, you have 5 minutes to turn it in at Durnan Furcutter. It comes after the steps around here and is never taken automatically - pick it up when you can go straight there.",
      pickup and pickup.detail[2])
  end
  spots = {}
end

---------------------------------------------------------------------------
section("Quests: live updates")

WoW.ClearChat()
WoW.questLog[2].objectives[1] = { text = "Webwood Venom Sac: 10/10", finished = true }
WoW.questLog[2].complete = 1
WoW.FireEvent("QUEST_LOG_UPDATE")
WoW.FireEvent("QUEST_LOG_UPDATE")
WoW.RunTimers()
check("chat nudge when a quest completes", WoW.ChatContains("Quest complete: Webwood Venom - turn it in."))
local count = 0
for _, line in ipairs(WoW.chat) do if line:find("Quest complete", 1, true) then count = count + 1 end end
check("one nudge for a burst of updates", count == 1)
check("now listed as turn-in", QuestTexts()[1]:find("Turn in:", 1, true) ~= nil)

WoW.ClearChat()
WoW.FireEvent("QUEST_LOG_UPDATE")
WoW.RunTimers()
check("no repeat nudge", #WoW.chat == 0)

table.remove(WoW.questLog, 3) -- turned in The Balance of Nature
WoW.FireEvent("QUEST_TURNED_IN", 2)
WoW.RunTimers()
for _, text in ipairs(QuestTexts()) do
  check("turned-in quest removed: " .. text, not text:find("Balance of Nature", 1, true))
end

-- Collapsed header
UpdateLog({ { header = true, title = "Teldrassil", collapsed = true } })
check("collapsed header hint", QuestTexts()[1] == "Expand these quest log headers to include their quests: Teldrassil")
UpdateLog({})
WoW.ClearChat()
WoW.Slash("quests")
check("/pw quests empty", WoW.ChatContains("Your quest log is empty."))

---------------------------------------------------------------------------
section("Next Steps window")

local frame = _G.PathwiseNextSteps
Pathwise:GetModule("NextStepsFrame"):SetShown(true)
UpdateLog({
  { header = true, title = "Teldrassil" },
  { title = "The Balance of Nature", level = 7, questID = 2, complete = 1, objectives = {} },
})
local turnInRow
for _, f in ipairs(WoW.frames) do
  if f.text and f._parent == frame.content and f._shown and f.item and Strip(f.text:GetText()):find("Turn in", 1, true) then
    turnInRow = f
  end
end
check("window shows the turn-in step", turnInRow ~= nil)
WoW.Slash("")
check("/pw hides the window and remembers", not frame:IsShown() and Pathwise.db.nextSteps.shown == false)
WoW.Slash("")
check("/pw shows it again", frame:IsShown() and Pathwise.db.nextSteps.shown == true)

---------------------------------------------------------------------------
section("Quests: no needless re-plans")

-- Reported: small stutters while questing. QUEST_LOG_UPDATE fires much
-- more often than the log changes, and every bag change re-planned through
-- the class quests.
do
  local QA = Pathwise:GetModule("QuestAdvisor")
  local plans = 0
  local update = QA.Update
  QA.Update = function(...) plans = plans + 1 return update(...) end
  local entry = { title = "Same Quest", level = S.level, questID = 4242, objectives = { { text = "Boar slain: 1/5" } } }
  WoW.questLog = { entry }
  QA:ScheduleUpdate()
  WoW.RunTimers()
  plans = 0
  WoW.FireEvent("QUEST_LOG_UPDATE")
  WoW.RunTimers()
  check("QUEST_LOG_UPDATE with the log unchanged: no re-plan", plans == 0)
  entry.objectives[1].text = "Boar slain: 2/5"
  WoW.FireEvent("QUEST_LOG_UPDATE")
  WoW.RunTimers()
  check("progress: re-planned", plans == 1)
  WoW.FireEvent("BAG_UPDATE_DELAYED")
  WoW.RunTimers()
  WoW.RunTimers()
  check("a bag change (loot) with the class quests unchanged: no re-plan", plans == 1)
  WoW.now = WoW.now + QA.REPLAN_MAX_AGE + 1
  WoW.FireEvent("QUEST_LOG_UPDATE")
  WoW.RunTimers()
  check("the last plan old: re-planned all the same", plans == 2)
  WoW.FireEvent("QUEST_TURNED_IN", 9999)
  WoW.RunTimers()
  check("a turn-in: re-planned", plans == 3)
  QA.Update = update
  WoW.questLog = {}
  QA:ScheduleUpdate()
  WoW.RunTimers()
end

---------------------------------------------------------------------------
section("Quests: timed quests in the log")

do
  local QA = Pathwise:GetModule("QuestAdvisor")
  Pathwise.db.timedQuests = {}
  UpdateLog({
    { header = true, title = "Teldrassil" },
    { title = "Some Quest", level = S.level, questID = 4243, objectives = { { text = "Boar slain: 1/5" } } },
    { title = "A Timed Errand", level = S.level, questID = 4244, timer = 287, objectives = {} },
  })
  local first = NextSteps:GetItems()[1]
  check("the game's quest timer: that quest is the first step", first and first.id == "quest:4244"
    and first.priority == NextSteps.PRIORITY.QUEST_TIMED, first and first.id)
  check("the timer is read from the log (Platform)", Pathwise.Platform.GetQuestLog()[2].timeLeft == 287)
  check("a timed quest seen is remembered for the account", Pathwise.db.timedQuests[4244] == 287
    and QA.TimeLimit(4244) == 287)
  check("a timed quest is never taken automatically", QA:IsSuggested(3364) == false and QA:IsSuggested(4244) == false)
  -- WoW Forever's client: C_QuestLog.GetTimeAllowed (total, elapsed).
  local saved = C_QuestLog
  C_QuestLog = setmetatable({ GetTimeAllowed = function(id) if id == 4243 then return 300, 120 end end },
    { __index = saved })
  local log = Pathwise.Platform.GetQuestLog()
  check("C_QuestLog.GetTimeAllowed: total minus elapsed", log[1].timeLeft == 180 and log[2].timeLeft == 287)
  C_QuestLog = saved
  Pathwise.db.timedQuests = {}
  UpdateLog({})
end
