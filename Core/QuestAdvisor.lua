local addonName, Pathwise = ...

-- Quest log advisor: follows the quest log live and turns it into ordered
-- Next Steps (turn in, almost done, do here, do elsewhere, later, grey).
-- Uses only what the client knows about the quests in the log; no quest
-- database needed.

local L = Pathwise.L
local Platform = Pathwise.Platform

local QuestAdvisor = Pathwise:NewModule("QuestAdvisor")

-- QUEST_LOG_UPDATE fires in bursts; wait this long and update once.
local UPDATE_DELAY = 0.3

-- A quest with at least this share of its objectives done is "almost done".
local ALMOST_DONE = 0.5

-- Quest steps whose location is within this distance count as nearby and
-- come first; farther ones wait (turn-ins included) until the nearby work
-- is done, then follow as a route (see RouteFar).
QuestAdvisor.NEAR_YARDS = 300

-- While the player moves, re-sort by distance after moving this far,
-- checking every MOVE_CHECK_SECONDS.
local MOVE_REPLAN_YARDS = 40
local MOVE_CHECK_SECONDS = 5

local lastPlanPosition -- { mapID, x, y } where the last plan was made
local lastPickups = {} -- the quests to pick up suggested by the last plan

-- A turn-in close by waits while there's quest work close by too (do it
-- all, then hand everything in) - unless its NPC is within this distance.
QuestAdvisor.TURN_IN_HERE_YARDS = 50

-- Quests whose nearest objectives are this close to each other are done
-- together as one step (e.g. Timberling Seeds and Timberling Sprouts).
QuestAdvisor.TOGETHER_YARDS = 120

-- Far steps are done as a route: each next one is the closest to where the
-- previous one ends. Turn-ins and pickups count as this much closer than
-- they are (they're quick), but a far turn-in in the other direction
-- doesn't come before a much closer quest any more.
QuestAdvisor.TURN_IN_PULL = 0.75

-- Quests to pick up (from QuestieDB): at most this many, nearest first.
QuestAdvisor.MAX_PICKUPS = 4
-- How many of the nearest pickups the focus area is chosen from.
QuestAdvisor.PICKUP_POOL = 60
-- With this many quests under way (each with a place to do it), or this
-- many in the log at all (ready to hand in too), no new ones are
-- suggested: finish what's in the log first (reported: a list of quests
-- to pick up "just because they're close by", and with 19 quests in the
-- log a quest giver 23 m away).
QuestAdvisor.BUSY_QUESTS = 4
QuestAdvisor.BUSY_LOG_QUESTS = 10
-- A quest turned in this far from where it's picked up leads on to another
-- place (Supplies to Tannok: Coldridge Valley to Kharanos, both Dun
-- Morogh): it waits until the work around here is done.
QuestAdvisor.LEADS_AWAY_YARDS = 600
-- Choosing the area to quest in when there's nothing to do in this one:
-- this many yards of travel halve an area's worth.
QuestAdvisor.FOCUS_DISTANCE = 2000

-- "Next zone" suggestion: at most this many zones listed.
local MAX_ZONES = 3
-- With nothing to do: quests in this zone up to this many levels ahead are
-- mentioned (at most MAX_UPCOMING of them).
QuestAdvisor.UPCOMING_LEVELS = 2
QuestAdvisor.MAX_UPCOMING = 4

local DIFFICULTY_COLORS = {
  RED = "ff2020",
  ORANGE = "ff8040",
  YELLOW = "ffd100",
  GREEN = "40c040",
  GREY = "808080",
}

local updatePending = false
local knownComplete -- [questID] = true; nil until the first scan
local lastLogSignature -- QuestAdvisor.LogSignature of the log at the last plan
local lastPlanTime -- when the last plan was made
-- A QUEST_LOG_UPDATE with the log unchanged still re-plans when the last
-- plan is this old (seconds): a cheap safety net.
QuestAdvisor.REPLAN_MAX_AGE = 10

-- The questline the player is on: a quest taken up to this long after
-- turning in the one it follows on from (its pre-quest, or the one before
-- it in the chain) counts as the questline; its steps come before what's
-- merely close by, and its next quest is suggested even when it's
-- elsewhere (reported: after travelling to turn a quest in, the guide led
-- to the nearest quests instead of on with the chain).
QuestAdvisor.QUESTLINE_SECONDS = 900
-- At most this many next quests of the questline to pick up.
QuestAdvisor.QUESTLINE_PICKUPS = 3
-- Questing somewhere else: with this many quests under way in the area the
-- player is in (not of the questline), the questline waits until they
-- leave it (reported: the guide pulled away from Desolace's quests, taken
-- on purpose, to the questline's hard Sealed Folder in Hillsbrad).
QuestAdvisor.QUESTLINE_LOCAL_WORK = 3
local recentTurnIns = {} -- [questID] = time it was turned in
local questlineState -- { localWork, waits } of the last plan (/pw bug)

-- How the questline stood at the last plan: { localWork = quests under way
-- in the player's area, waits = true when they come first }, or nil.
function QuestAdvisor:GetQuestlineState()
  return questlineState
end
local logBefore -- [questID] = true: the quest log at the last plan

-- Quests turned in within QUESTLINE_SECONDS: list of IDs.
local function RecentTurnIns()
  local now, list = Platform.GetTime(), {}
  for questID, time in pairs(recentTurnIns) do
    if now - time <= QuestAdvisor.QUESTLINE_SECONDS then
      list[#list + 1] = questID
    end
  end
  return list
end

-- Marks the quests of the questline (quest.questline): the ones saved as
-- such, and the ones new in the log that follow on from a quest just turned
-- in. Returns the quests just turned in.
local function MarkQuestline(quests)
  local saved = Pathwise.charDB.questline
  local QuestieData = Pathwise:GetModule("QuestieData")
  local recent = RecentTurnIns()
  local inLog = {}
  for _, quest in ipairs(Platform.GetQuestLog()) do
    if quest.questID then
      inLog[quest.questID] = true
    end
  end
  for _, quest in ipairs(quests) do
    local id = quest.questID
    if id and logBefore and not logBefore[id] and not saved[id] then
      for _, done in ipairs(recent) do
        if QuestieData:FollowsOn(id, done) then
          saved[id] = true
          break
        end
      end
    end
    quest.questline = id and saved[id] or nil
  end
  logBefore = inLog
  return recent
end

-- A quest turned in: its follow-ups are the questline; it's no longer one.
function QuestAdvisor:OnQuestTurnedIn(_, questID)
  if questID then
    recentTurnIns[questID] = Platform.GetTime()
    Pathwise.charDB.questline[questID] = nil
  end
  self:ScheduleUpdate()
end

-- A step skipped with Next: a questline quest in it no longer comes first.
function QuestAdvisor:OnStepSkipped(_, itemId)
  local saved = Pathwise.charDB.questline
  local any = false
  for id in tostring(itemId):gmatch("quest:(%d+)") do
    id = tonumber(id)
    if saved[id] then
      saved[id], any = nil, true
    end
  end
  if any then
    self:ScheduleUpdate()
  end
end

-- A quest left the log (abandoned): no longer a questline.
function QuestAdvisor:OnQuestRemoved(_, questID)
  if type(questID) == "number" then
    Pathwise.charDB.questline[questID] = nil
  end
  self:ScheduleUpdate()
end

---------------------------------------------------------------------------
-- Pure helpers
---------------------------------------------------------------------------

-- Classic quest colors: red 5+ levels above, orange 3-4 above, yellow
-- within 2, green down to the green range, grey below that.
function QuestAdvisor.Difficulty(questLevel, playerLevel, greenRange)
  local diff = questLevel - playerLevel
  if diff >= 5 then
    return "RED"
  elseif diff >= 3 then
    return "ORANGE"
  elseif diff >= -2 then
    return "YELLOW"
  elseif -diff <= greenRange then
    return "GREEN"
  end
  return "GREY"
end

-- Share of objectives done (0..1), or nil for quests without objectives.
function QuestAdvisor.Progress(quest)
  local done, total = 0, 0
  for _, objective in ipairs(quest.objectives) do
    if objective.need and objective.need > 0 then
      done = done + math.min(objective.have or 0, objective.need)
      total = total + objective.need
    else
      done = done + (objective.finished and 1 or 0)
      total = total + 1
    end
  end
  if total == 0 then
    return nil
  end
  return done / total
end

local function QuestText(quest, difficulty)
  return string.format("|cff%s[%d] %s|r", DIFFICULTY_COLORS[difficulty], quest.level, quest.title)
end

local function Detail(quest)
  local lines = { quest.zone or "" }
  for _, objective in ipairs(quest.objectives) do
    local color = objective.finished and "|cff40c040" or "|cffffffff"
    lines[#lines + 1] = color .. "- " .. (objective.text or "?") .. "|r"
  end
  return lines
end

-- Ready to hand in: the client marks it complete, or it has no objectives
-- at all ("talk to X", "deliver this letter"), which the client never
-- reports as complete even though only the turn-in is left.
-- Quest categories the guide leaves out: WoW Forever's Camping 101
-- profession quests (QuestieDB's sort "Camping"; done whenever the player
-- has the skill, not worth a trip).
local LEFT_OUT_SORTS = { [-666] = true }
local LEFT_OUT_TITLES = { "^Camping 101:" }

function QuestAdvisor.LeftOut(quest)
  for _, pattern in ipairs(LEFT_OUT_TITLES) do
    if quest.title and quest.title:find(pattern) then
      return true
    end
  end
  local sort = quest.questID and Pathwise:GetModule("QuestieData"):QuestInfo(quest.questID, "zoneOrSort")
  return LEFT_OUT_SORTS[sort] == true
end

-- The quest log without the quests the guide leaves out; collapsed headers
-- pass through.
function QuestAdvisor.Guided(quests, collapsed)
  local list = {}
  for _, quest in ipairs(quests or {}) do
    if not QuestAdvisor.LeftOut(quest) then
      list[#list + 1] = quest
    end
  end
  return list, collapsed
end

-- Whether a quest's chain (QuestieDB's next quests) reaches a quest that
-- isn't grey for the player.
local MAX_CHAIN = 10
function QuestAdvisor.LeadsOnToWorthwhile(questID, level, greenRange)
  local QuestieData = Pathwise:GetModule("QuestieData")
  local id, seen = questID, {}
  for _ = 1, MAX_CHAIN do
    id = id and QuestieData:QuestInfo(id, "nextQuestInChain")
    if type(id) ~= "number" or id <= 0 or seen[id] then
      return false
    end
    seen[id] = true
    local nextLevel = QuestieData:QuestInfo(id, "questLevel")
    if type(nextLevel) ~= "number" or nextLevel <= 0
      or QuestAdvisor.Difficulty(nextLevel, level, greenRange) ~= "GREY" then
      return true
    end
  end
  return false
end

-- Dungeon mode's level rule: a dungeon's quests count above the player's
-- level too (it's done in a group), and its own quests (`inDungeon`) when
-- grey too - they're done in the run anyway (reported: Knowledge in the
-- Deeps in Ironforge was "missing" but never suggested). Any other grey
-- one only while it leads on to one still worth doing - through its
-- chain, or as the pre-quest of one of the dungeon's quests, its own grey
-- ones included (`dungeonQuests`: [questID] = true, pre-quests included).
function QuestAdvisor.DungeonOutOfRange(level, greenRange, dungeonQuests, inDungeon)
  local QuestieData = Pathwise:GetModule("QuestieData")
  local function Grey(questID)
    local questLevel = QuestieData:QuestInfo(questID, "questLevel")
    return type(questLevel) == "number" and questLevel > 0
      and QuestAdvisor.Difficulty(questLevel, level, greenRange) == "GREY"
  end
  local function Unlocks(questID, depth)
    for otherID in pairs(dungeonQuests or {}) do
      local single = QuestieData:QuestInfo(otherID, "preQuestSingle") or {}
      local group = QuestieData:QuestInfo(otherID, "preQuestGroup") or {}
      local needs = false
      for _, list in ipairs({ single, group }) do
        for _, id in ipairs(list) do
          needs = needs or id == questID
        end
      end
      -- (The dungeon's own quests are worth it grey too, so the grey
      -- quests before them are steps as well - asked for in game.)
      if needs and (not Grey(otherID) or (inDungeon and inDungeon[otherID])
        or (depth < 15 and Unlocks(otherID, depth + 1))) then
        return true
      end
    end
    return false
  end
  return function(questLevel, questID)
    return QuestAdvisor.Difficulty(questLevel, level, greenRange) == "GREY"
      and not (questID and ((inDungeon and inDungeon[questID])
        or QuestAdvisor.LeadsOnToWorthwhile(questID, level, greenRange) or Unlocks(questID, 1)))
  end
end

function QuestAdvisor.IsReady(quest)
  return quest.complete or (#quest.objectives == 0 and not quest.failed)
end

-- The step kind a quest needs an arrow target for, if any.
local function TargetKind(quest, difficulty)
  if quest.failed then
    return nil
  elseif QuestAdvisor.IsReady(quest) then
    return "turnIn"
  elseif quest.suggestedGroup >= 2 or difficulty == "RED" or difficulty == "GREY" then
    return nil
  end
  return "do"
end

-- Is the quest in the player's area? The quest log header is often a zone
-- name, but sometimes a subzone ("Shadowglen" while the client reports the
-- zone as Teldrassil and the subzone as Aldrassil), so a target on the
-- player's current map also counts.
local function IsHere(quest, location, target)
  if not location then
    return false
  end
  if quest.zone and (quest.zone == location.zone or quest.zone == location.subZone) then
    return true
  end
  return target ~= nil and location.mapID ~= nil and target.mapID == location.mapID
end

-- The target's tasks ("Kill Timberling", ...) as Next Steps sub-lines.
local function TaskLines(target, level)
  local lines = {}
  for _, task in ipairs(target and target.tasks or {}) do
    lines[#lines + 1] = { text = task, level = level, task = true }
  end
  return lines
end

-- Merges "do" steps whose targets are within TOGETHER_YARDS of each other
-- into one step: "Do together: A + B", with all their mobs in the target
-- macro and all their tasks under the arrow. Other items pass through.
function QuestAdvisor.CombineNearby(items)
  local Waypoints = Pathwise:GetModule("Waypoints")
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  local function Close(a, b)
    local distance = Waypoints.Vector(a.target.mapID, a.target.x, a.target.y, b.target.mapID, b.target.x, b.target.y)
    return distance ~= nil and distance <= QuestAdvisor.TOGETHER_YARDS
  end

  local candidates, result = {}, {}
  for _, item in ipairs(items) do
    if item.kind == "do" and item.target and item.priority >= P.QUEST_ELSEWHERE and not item.timed then
      candidates[#candidates + 1] = item
    else
      result[#result + 1] = item
    end
  end

  local grouped = {}
  for _, seed in ipairs(candidates) do
    if not grouped[seed] then
      local group = { seed }
      grouped[seed] = true
      -- Grow the group with anything close to any member.
      local added = true
      while added do
        added = false
        for _, other in ipairs(candidates) do
          if not grouped[other] then
            for _, member in ipairs(group) do
              if Close(member, other) then
                group[#group + 1] = other
                grouped[other] = true
                added = true
                break
              end
            end
          end
        end
      end

      if #group == 1 then
        result[#result + 1] = seed
      else
        -- Nearest member first; it provides the arrow position.
        table.sort(group, function(a, b)
          return (a.distance or math.huge) < (b.distance or math.huge)
        end)
        local names, titles, ids, detail, npcNames, tasks, subLines = {}, {}, {}, {}, {}, {}, {}
        local seenNpc, seenTask = {}, {}
        local priority = 0
        for _, member in ipairs(group) do
          names[#names + 1] = member.questName
          titles[#titles + 1] = member.title
          ids[#ids + 1] = member.id
          priority = math.max(priority, member.priority)
          detail[#detail + 1] = member.questName
          for _, line in ipairs(member.detail or {}) do
            detail[#detail + 1] = "  " .. line
          end
          -- Each quest with its own tasks under it.
          subLines[#subLines + 1] = { text = member.questName, level = 1 }
          for _, line in ipairs(TaskLines(member.target, 2)) do
            subLines[#subLines + 1] = line
          end
          for _, npc in ipairs(member.target.names or {}) do
            if not seenNpc[npc] then
              seenNpc[npc] = true
              npcNames[#npcNames + 1] = npc
            end
          end
          for _, task in ipairs(member.target.tasks or {}) do
            if not seenTask[task] then
              seenTask[task] = true
              tasks[#tasks + 1] = task
            end
          end
        end
        local nearest = group[1]
        local target = {}
        for key, value in pairs(nearest.target) do
          target[key] = value
        end
        target.names, target.tasks = npcNames, tasks
        -- Every member's spawns (the arrow goes to the nearest spawn of
        -- the mob the player targets, whichever quest it's for).
        local spawnPoints = {}
        for _, member in ipairs(group) do
          for _, point in ipairs(member.target.spawnPoints or {}) do
            spawnPoints[#spawnPoints + 1] = point
          end
        end
        target.spawnPoints = spawnPoints
        -- (Every quest's mobs, the nearest kinds first: the macro has room
        -- for about ten.)
        local nameDistance = {}
        for _, member in ipairs(group) do
          for name, distance in pairs(member.target.nameDistance or {}) do
            if not nameDistance[name] or distance < nameDistance[name] then
              nameDistance[name] = distance
            end
          end
        end
        target.nameDistance = nameDistance
        target.names = Pathwise:GetModule("Waypoints").SortNames(npcNames, nameDistance)
        -- Short arrow label: where it points now, plus how many more quests.
        local more = #group == 2 and L.ARROW_MORE_QUEST or string.format(L.ARROW_MORE_QUESTS, #group - 1)
        target.label = (nearest.target.label or nearest.title) .. more
        local distanceText = nearest.distance and string.format(L.QA_DISTANCE, Pathwise.FormatDistance(nearest.distance)) or ""
        result[#result + 1] = {
          id = table.concat(ids, "+"),
          priority = priority,
          text = string.format(L.QA_TOGETHER, table.concat(names, " + ")) .. distanceText,
          -- When it's the current step, the quests are listed underneath.
          expandedText = string.format(L.QA_TOGETHER_COUNT, #group) .. distanceText,
          subLines = subLines,
          detail = detail,
          target = target,
          kind = "do",
          distance = nearest.distance,
          order = nearest.order,
          members = group,
        }
      end
    end
  end
  return result
end

-- Pure function (apart from map geometry): quests -> Next Steps items, in
-- recommended order. Steps with a known location are ordered by distance:
-- nearby ones (NEAR_YARDS) first, far ones after the steps without a
-- location, as a route (RouteFar).
-- location: { zone, subZone, mapID, x, y } of the player.
-- locate(quest, kind) optionally returns an arrow target for a quest
-- ("turnIn" for complete quests, "do" for quests to work on).
-- pickups: optional quests to pick up (QuestieData:GetPickups), which join
-- the same near/far order as kind "pickup"; class quest steps
-- (Classes/ClassQuests.lua, with classQuest = true) join it the same way.
-- A pickup's note is added to its details. anyZone: see RouteFar.
-- A class quest step as a quest to pick up: near or far by its distance.
-- The important ones (urgent) are never held back for "finish the zone
-- first" (RouteFar).
local function ClassQuestItem(step)
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  local near = step.distance ~= nil and step.distance <= QuestAdvisor.NEAR_YARDS
  local text = step.text
  if step.distance then
    text = text .. string.format(L.QA_DISTANCE, Pathwise.FormatDistance(step.distance))
  end
  local giver = step.target.npcName or (step.target.names and step.target.names[1]) or "?"
  return {
    id = "classquest:" .. step.key,
    priority = near and P.QUEST_NEAR or P.QUEST_FAR,
    urgent = step.important,
    text = text,
    detail = { step.detail },
    target = step.target,
    kind = "pickup",
    title = step.text,
    questName = step.text,
    distance = step.distance,
    subLines = { { text = string.format(L.TASK_PICKUP, giver), level = 1, task = true } },
    order = { step.distance or math.huge, 0, 0, 0 },
  }
end

function QuestAdvisor.Plan(quests, playerLevel, greenRange, location, locate, pickups, anyZone, focus)
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  local items = {}

  for _, quest in ipairs(quests) do
    local difficulty = QuestAdvisor.Difficulty(quest.level, playerLevel, greenRange)
    local progress = QuestAdvisor.Progress(quest)
    local targetKind = TargetKind(quest, difficulty)
    local target = targetKind and locate and locate(quest, targetKind) or nil
    local here = IsHere(quest, location, target)
    local name = QuestText(quest, difficulty)
    local priority, text

    local distance
    if target and location and location.mapID and location.x then
      distance = Pathwise:GetModule("Waypoints").TravelDistance(location.mapID, location.x, location.y,
        target.mapID, target.x, target.y)
    end
    local near = distance ~= nil and distance <= QuestAdvisor.NEAR_YARDS
    local far = distance ~= nil and not near

    if quest.failed then
      priority, text = P.QUEST_FAILED, string.format(L.QA_FAILED, name)
    elseif QuestAdvisor.IsReady(quest) and difficulty == "GREY" and not near and quest.leadsOn == false then
      -- A grey quest that leads nowhere worth going: not worth a trip.
      priority, text = P.QUEST_GREY, string.format(L.QA_GREY_TURN_IN, name)
    elseif QuestAdvisor.IsReady(quest) then
      priority = far and P.QUEST_FAR or P.QUEST_TURN_IN
      text = string.format(L.QA_TURN_IN, name)
    elseif quest.suggestedGroup >= 2 then
      priority, text = P.QUEST_LATER, string.format(L.QA_GROUP, name, quest.suggestedGroup)
    elseif difficulty == "RED" then
      priority, text = P.QUEST_LATER, string.format(L.QA_LATER, quest.level - 2, name)
    elseif difficulty == "GREY" then
      priority, text = P.QUEST_GREY, string.format(L.QA_GREY, name)
    elseif progress and progress >= ALMOST_DONE then
      priority = near and P.QUEST_NEAR_ALMOST_DONE or far and P.QUEST_FAR or P.QUEST_ALMOST_DONE
      text = string.format(L.QA_ALMOST_DONE, name, progress * 100)
    elseif near then
      priority, text = P.QUEST_NEAR, string.format(L.QA_HERE, name)
    elseif here then
      priority, text = far and P.QUEST_FAR or P.QUEST_HERE, string.format(L.QA_HERE, name)
    else
      -- (Another zone; with a known location it joins the far route.)
      priority = far and P.QUEST_FAR or P.QUEST_ELSEWHERE
      text = string.format(L.QA_ELSEWHERE, name, quest.zone or "?")
    end
    -- The questline the player is on: before what's merely close by.
    local detail = Detail(quest)
    if quest.questline and priority >= P.QUEST_ELSEWHERE and priority < P.QUEST_CHAIN then
      priority = P.QUEST_CHAIN
      detail[#detail + 1] = L.QA_QUESTLINE
    end
    if difficulty == "ORANGE" and priority >= P.QUEST_ELSEWHERE and not QuestAdvisor.IsReady(quest) then
      text = text .. " " .. L.QA_HARD
    end
    if distance and priority >= P.QUEST_ELSEWHERE then
      text = text .. string.format(L.QA_DISTANCE, Pathwise.FormatDistance(distance))
    end
    -- A timed quest under way: straight there, before anything else
    -- (reported: Scalding Mornbrew Delivery - five minutes to Anvilmar, and
    -- its turn-in waited while there were troggs to kill close by).
    local timed = quest.timeLeft ~= nil and not quest.failed
    if timed then
      priority = P.QUEST_TIMED
      text = string.format(QuestAdvisor.IsReady(quest) and L.QA_TIMED_TURN_IN or L.QA_TIMED_DO, name)
      if distance then
        text = text .. string.format(L.QA_DISTANCE, Pathwise.FormatDistance(distance))
      end
      detail[#detail + 1] = L.QA_TIMED_DETAIL
    end

    items[#items + 1] = {
      id = "quest:" .. tostring(quest.questID or quest.title),
      priority = priority,
      -- (Never grouped with other quests, and no "on the way" hints: they
      -- would hold the player up.)
      timed = timed or nil,
      text = text,
      detail = detail,
      target = target,
      kind = targetKind,
      title = quest.title,
      questName = name,
      distance = distance,
      -- What to do, shown under the line when it's the current step.
      subLines = TaskLines(target, 1),
      -- Within a priority: nearest first, then current zone, then most
      -- progress, then lowest level (easiest first).
      order = { distance or math.huge, here and 0 or 1, -(progress or 0), quest.level },
    }
  end

  -- Quest work close by: a near turn-in waits until it's done.
  local workNear = false
  for _, item in ipairs(items) do
    if item.kind == "do" and item.distance and item.distance <= QuestAdvisor.NEAR_YARDS
      and (item.priority == P.QUEST_NEAR or item.priority == P.QUEST_NEAR_ALMOST_DONE) then
      workNear = true
    end
  end
  if workNear then
    for _, item in ipairs(items) do
      if item.kind == "turnIn" and item.priority == P.QUEST_TURN_IN and item.distance
        and item.distance > QuestAdvisor.TURN_IN_HERE_YARDS then
        item.priority = P.QUEST_HERE
      end
    end
  end

  local Travel = Pathwise:GetModule("Travel")
  for _, pickup in ipairs(pickups or {}) do
    if pickup.classQuest then
      items[#items + 1] = ClassQuestItem(pickup)
    else
      local difficulty = QuestAdvisor.Difficulty(pickup.level, playerLevel, greenRange)
      local name = QuestText(pickup, difficulty)
      local near = pickup.distance <= QuestAdvisor.NEAR_YARDS
      local detail = { string.format(L.QA_PICKUP_DETAIL, pickup.giver or "?") }
      -- Turned in in another zone (e.g. "Flight to Auberdine"): taking it
      -- leads away, so it waits until the steps in this zone are done.
      local leadsAway = QuestAdvisor.PickupLeadsAway(pickup)
      local limit = QuestAdvisor.TimeLimit(pickup.questID)
      if limit then
        local finish = pickup.finishPoint
        detail[#detail + 1] = finish and finish.npcName
          and string.format(L.QA_PICKUP_TIMED, math.ceil(limit / 60), finish.npcName)
          or string.format(L.QA_PICKUP_TIMED_ANY, math.ceil(limit / 60))
      elseif leadsAway then
        local finish = pickup.finishPoint
        local finishMap = pickup.finishMapID or (finish and finish.mapID)
        local mapName = finishMap and Platform.GetMapName(finishMap) or "?"
        detail[#detail + 1] = finish and finish.npcName and string.format(L.QA_PICKUP_LEADS_ON, finish.npcName, mapName)
          or string.format(L.QA_PICKUP_LEADS_AWAY, mapName)
      end
      if pickup.note then
        detail[#detail + 1] = pickup.note
      end
      local priority = (near and not leadsAway) and P.QUEST_NEAR or P.QUEST_FAR
      -- (A timed one waits even on the questline.)
      if pickup.questline and not limit then
        priority = P.QUEST_CHAIN
        detail[#detail + 1] = L.QA_QUESTLINE_NEXT
      end
      items[#items + 1] = {
        id = "pickup:" .. pickup.questID,
        priority = priority,
        leadsAway = leadsAway,
        text = string.format(L.QA_PICKUP, name) .. string.format(L.QA_DISTANCE, Pathwise.FormatDistance(pickup.distance)),
        detail = detail,
        target = pickup.target,
        kind = "pickup",
        title = pickup.title,
        questName = name,
        distance = pickup.distance,
        subLines = { { text = string.format(L.TASK_PICKUP, pickup.giver or "?"), level = 1, task = true } },
        order = { pickup.distance, 0, 0, pickup.level },
      }
    end
  end

  items = QuestAdvisor.CombineNearby(items)

  table.sort(items, function(a, b)
    if a.priority ~= b.priority then
      return a.priority > b.priority
    end
    for i = 1, 4 do
      if a.order[i] ~= b.order[i] then
        return a.order[i] < b.order[i]
      end
    end
    return a.text < b.text
  end)
  QuestAdvisor.RouteFar(items, location, anyZone, focus)
  return items
end

---------------------------------------------------------------------------
-- The area to quest in
---------------------------------------------------------------------------

-- What there is to do, area by area (zone groups: a zone with its
-- capital): { zone, value, distance } for each quest step with a known
-- place (to do: 1.5, turn in: 1, a grey dead end: 0.3) and each pickup
-- (green: 0.6, else 1; one that's turned in in another area, like an
-- errand to another city: 0.2 - it doesn't keep the player there; a
-- dungeon's: 0.3 - it's done in the dungeon, with a group).
function QuestAdvisor.ZoneWork(quests, pickups, level, greenRange, location, locate)
  local Travel = Pathwise:GetModule("Travel")
  local DungeonGuide = Pathwise:GetModule("DungeonGuide")
  local Waypoints = Pathwise:GetModule("Waypoints")
  local work = {}
  local function Distance(target)
    return location and location.mapID and location.x
      and Waypoints.TravelDistance(location.mapID, location.x, location.y, target.mapID, target.x, target.y) or nil
  end
  for _, quest in ipairs(quests) do
    local difficulty = QuestAdvisor.Difficulty(quest.level, level, greenRange)
    local kind = TargetKind(quest, difficulty)
    local target = kind and locate and locate(quest, kind)
    if target then
      local value = kind == "do" and 1.5 or (difficulty == "GREY" and quest.leadsOn == false) and 0.3 or 1
      work[#work + 1] = { zone = Travel.ZoneGroup(target.mapID), value = value, distance = Distance(target) }
    end
  end
  for _, pickup in ipairs(pickups or {}) do
    local difficulty = QuestAdvisor.Difficulty(pickup.level, level, greenRange)
    local zone = Travel.ZoneGroup(pickup.target.mapID)
    local away = QuestAdvisor.PickupLeadsAway(pickup)
    local inDungeon = DungeonGuide.OfQuest(pickup.questID) ~= nil
    work[#work + 1] = { zone = zone, value = away and 0.2 or inDungeon and 0.3 or difficulty == "GREEN" and 0.6 or 1,
      distance = pickup.distance }
  end
  return work
end

-- How many quests in the log are under way: there's something left to do
-- for them, at a known place, and they're worth doing alone (not red,
-- grey or group quests).
function QuestAdvisor.Ongoing(quests, level, greenRange, locate)
  local count = 0
  for _, quest in ipairs(quests) do
    local kind = TargetKind(quest, QuestAdvisor.Difficulty(quest.level, level, greenRange))
    if kind == "do" and locate and locate(quest, kind) then
      count = count + 1
    end
  end
  return count
end

-- The area to quest in: the player's own while there's anything worth
-- doing there (finish the zone first), else the one with the most to do
-- for the way there - the quests already taken count most, so the guide
-- goes on where the player was questing. Also the next best area after
-- it. work: QuestAdvisor.ZoneWork; currentZone: the player's zone group.
function QuestAdvisor.FocusZone(work, currentZone)
  local value, nearest = {}, {}
  for _, entry in ipairs(work) do
    value[entry.zone] = (value[entry.zone] or 0) + entry.value
    if entry.distance and (not nearest[entry.zone] or entry.distance < nearest[entry.zone]) then
      nearest[entry.zone] = entry.distance
    end
  end
  local scores = {}
  for zone, total in pairs(value) do
    local score = nearest[zone] and total / (1 + nearest[zone] / QuestAdvisor.FOCUS_DISTANCE) or 0
    if zone == currentZone and total >= 1 then
      score = math.huge
    end
    scores[#scores + 1] = { zone = zone, score = score }
  end
  table.sort(scores, function(a, b)
    if a.score ~= b.score then
      return a.score > b.score
    end
    return a.zone < b.zone
  end)
  return scores[1] and scores[1].score > 0 and scores[1].zone or nil,
    scores[2] and scores[2].score > 0 and scores[2].zone or nil
end

-- The starting areas only hold a character up to this level (a higher one
-- passing through Northshire isn't kept there).
QuestAdvisor.START_AREA_MAX_LEVEL = 12

-- The starting area (Data.StartAreas) a map position is in, or nil.
function QuestAdvisor.StartAreaAt(mapID, x, y)
  if not (mapID and x and y) then
    return nil
  end
  for index, area in ipairs(Pathwise.Data.StartAreas or {}) do
    local box = area.box
    if area.mapID == mapID and x >= box[1] and x <= box[3] and y >= box[2] and y <= box[4] then
      return index
    end
  end
  return nil
end

-- Whether picking up a quest leads away from here: it's turned in in
-- another zone, or far from its giver in this one.
function QuestAdvisor.PickupLeadsAway(pickup)
  if pickup.leadsAway ~= nil then
    return pickup.leadsAway
  end
  -- A timed quest waits the same way: picked up last, the player can go
  -- straight to its end.
  if QuestAdvisor.TimeLimit(pickup.questID) then
    pickup.leadsAway = true
    return true
  end
  local Travel = Pathwise:GetModule("Travel")
  local away = false
  if pickup.target and pickup.finishMapID then
    away = Travel.ZoneGroup(pickup.finishMapID) ~= Travel.ZoneGroup(pickup.target.mapID)
  end
  local finish = pickup.finishPoint
  if not away and pickup.target and finish and finish.x then
    local yards = Pathwise:GetModule("Waypoints").Vector(pickup.target.mapID, pickup.target.x, pickup.target.y,
      finish.mapID, finish.x, finish.y)
    away = yards ~= nil and yards > QuestAdvisor.LEADS_AWAY_YARDS
  end
  pickup.leadsAway = away
  return away
end

-- Timed quests (Data/Classic/TimedQuests.lua, and the ones seen with a
-- timer running, Pathwise.db.timedQuests): the seconds allowed, or nil.
function QuestAdvisor.TimeLimit(questID)
  if not questID then
    return nil
  end
  local known = Pathwise.Data.TimedQuests
  local learned = Pathwise.db and Pathwise.db.timedQuests
  return known and known[questID] or learned and learned[questID] or nil
end

-- The pickups to suggest (pool: nearest first): the close ones and the
-- focus area's, then - if there's room - the next area's. Not single
-- quests scattered over the map.
-- Quests that lead away (QuestAdvisor.PickupLeadsAway) wait until there's
-- nothing else here: no other pickups and, with `busy`, quests under way
-- (reported: Supplies to Tannok suggested before Coldridge Valley's
-- quests were done).
-- startArea: the starting area the player is in (QuestAdvisor.StartAreaAt):
-- only its own pickups, besides the close ones.
function QuestAdvisor.FocusPickups(pool, focus, nextZone, limit, busy, startArea)
  local Travel = Pathwise:GetModule("Travel")
  local chosen, taken = {}, {}
  local function Take(keep)
    for _, pickup in ipairs(pool) do
      if #chosen < limit and not taken[pickup] and keep(pickup) then
        taken[pickup] = true
        chosen[#chosen + 1] = pickup
      end
    end
  end
  local function Here(pickup)
    local target = pickup.target
    return pickup.distance <= QuestAdvisor.NEAR_YARDS or (Travel.ZoneGroup(target.mapID) == focus
      and (not startArea or QuestAdvisor.StartAreaAt(target.mapID, target.x, target.y) == startArea))
  end
  Take(function(pickup)
    return Here(pickup) and not QuestAdvisor.PickupLeadsAway(pickup)
  end)
  if #chosen == 0 and not busy then
    Take(Here)
  end
  -- (Not from a starting area: it's finished first, then its breadcrumb
  -- leads on.)
  if nextZone and not startArea then
    Take(function(pickup)
      return Travel.ZoneGroup(pickup.target.mapID) == nextZone and not QuestAdvisor.PickupLeadsAway(pickup)
    end)
  end
  table.sort(chosen, function(a, b) return a.distance < b.distance end)
  return chosen
end

-- "On the way" hints: spawns of another quest's mobs or objects within this
-- many yards of the straight line to a step's target, e.g. "On the way:
-- Kill Rockjaw Trogg (A New Threat)" while walking to a turn-in.
QuestAdvisor.ON_THE_WAY_YARDS = 50
-- Only for walks of this length (shorter: it's all "here" anyway; longer:
-- the route rarely is a straight line).
local ON_THE_WAY_MIN_YARDS = 60
local ON_THE_WAY_MAX_YARDS = 1200
-- A route this much longer than the straight line goes around something
-- (a mountain, a boat): the line says nothing about the way.
local ON_THE_WAY_DETOUR = 1.5
local MAX_ON_THE_WAY = 2
-- The grid cell (yards) spawns are sorted into: the corridor's width.
local ON_THE_WAY_CELL = QuestAdvisor.ON_THE_WAY_YARDS
-- [spawn list] = { continent, grid, count }; gone with the list.
local onTheWayGrids = setmetatable({}, { __mode = "k" })

-- The quests of an item: itself, or the members of a "do together" step.
local function Members(item)
  return item.members or { item }
end

-- Adds "On the way" lines under each step that walks past another quest's
-- spawns (in the To-do list only; the arrow keeps its short label).
function QuestAdvisor.AddOnTheWay(items, location)
  if not (location and location.mapID and location.x) then
    return
  end
  local Waypoints = Pathwise:GetModule("Waypoints")
  local continent, n0, w0 = Waypoints.ToWorld(location.mapID, location.x, location.y)
  if not continent then
    return
  end
  local P = Pathwise:GetModule("NextSteps").PRIORITY

  -- The spawns of the quests still to do, in world positions.
  local sources = {}
  for _, item in ipairs(items) do
    if item.kind == "do" and item.priority >= P.QUEST_ELSEWHERE then
      for _, member in ipairs(Members(item)) do
        -- (In a grid of corridor-sized cells: an item many creatures drop
        -- has thousands of spawns - Chapter I in Stranglethorn: 3800 - and
        -- only the cells along the way are looked at.)
        -- (Kept with the spawn list, which stays the same while the
        -- quest's progress does.)
        local points = member.target and member.target.spawnPoints or {}
        local cached = onTheWayGrids[points]
        if not cached or cached.continent ~= continent then
          local grid, count = {}, 0
          for _, point in ipairs(points) do
            local c, n, w = Waypoints.PointWorld(point)
            if c == continent and point.task then
              count = count + 1
              local key = math.floor(n / ON_THE_WAY_CELL) .. ":" .. math.floor(w / ON_THE_WAY_CELL)
              grid[key] = grid[key] or {}
              table.insert(grid[key], { n, w, point.task, count })
            end
          end
          cached = { continent = continent, grid = grid, count = count }
          onTheWayGrids[points] = cached
        end
        if cached.count > 0 then
          sources[#sources + 1] = { item = item, title = member.title, grid = cached.grid }
        end
      end
    end
  end
  if #sources == 0 then
    return
  end

  local corridor = QuestAdvisor.ON_THE_WAY_YARDS * QuestAdvisor.ON_THE_WAY_YARDS
  for _, item in ipairs(items) do
    local target = item.target
    if target and item.priority >= P.QUEST_ELSEWHERE and not item.timed then
      local c, n1, w1 = Waypoints.ToWorld(target.mapID, target.x, target.y)
      local dn, dw = (n1 or 0) - n0, (w1 or 0) - w0
      local length = math.sqrt(dn * dn + dw * dw)
      if c == continent and length >= ON_THE_WAY_MIN_YARDS and length <= ON_THE_WAY_MAX_YARDS
        and not (item.distance and item.distance > length * ON_THE_WAY_DETOUR) then
        local hints = {}
        for _, source in ipairs(sources) do
          if source.item ~= item and #hints < MAX_ON_THE_WAY then
            -- The spots within the corridor: the cells along the line,
            -- two cells to each side, then the exact distance.
            local near, looked = {}, {}
            local steps = math.ceil(length / ON_THE_WAY_CELL)
            for step = 0, steps do
              local cn = math.floor((n0 + dn * step / steps) / ON_THE_WAY_CELL)
              local cw = math.floor((w0 + dw * step / steps) / ON_THE_WAY_CELL)
              for i = -2, 2 do
                for j = -2, 2 do
                  local key = (cn + i) .. ":" .. (cw + j)
                  if not looked[key] then
                    looked[key] = true
                    for _, spot in ipairs(source.grid[key] or {}) do
                      -- Distance from the spot to the line player -> target.
                      local t = ((spot[1] - n0) * dn + (spot[2] - w0) * dw) / (length * length)
                      t = math.max(0, math.min(1, t))
                      local en, ew = n0 + t * dn - spot[1], w0 + t * dw - spot[2]
                      if en * en + ew * ew <= corridor then
                        near[#near + 1] = spot
                      end
                    end
                  end
                end
              end
            end
            -- (In the spawn list's order, as before.)
            table.sort(near, function(a, b) return a[4] < b[4] end)
            local tasks, seen = {}, {}
            for _, spot in ipairs(near) do
              if not seen[spot[3]] then
                seen[spot[3]] = true
                tasks[#tasks + 1] = spot[3]
              end
            end
            if #tasks > 0 then
              hints[#hints + 1] = string.format(L.ON_THE_WAY, table.concat(tasks, ", "), source.title or "?")
            end
          end
        end
        if #hints > 0 then
          -- (A copy: a step's lines may be a table kept elsewhere.)
          local lines = {}
          for _, line in ipairs(item.subLines or {}) do
            lines[#lines + 1] = line
          end
          for _, hint in ipairs(hints) do
            lines[#lines + 1] = { text = hint, level = 1, onTheWay = true }
          end
          item.subLines = lines
        end
      end
    end
  end
end

-- Reorders the far steps (all QUEST_FAR, so next to each other after the
-- sort) into a route: starting at the player, always go to the closest
-- remaining step from where the last one was, turn-ins pulled closer by
-- TURN_IN_PULL. Without this, a far turn-in to the west came before a much
-- closer quest to the east, and the player crossed the zone twice.
-- The zone is finished before leaving it: steps in the player's zone (its
-- capital included) come first, then steps elsewhere and pickups that lead
-- away - otherwise e.g. the boat from Rut'theran to Darkshore "won" over
-- the turn-ins still waiting up on Teldrassil.
-- anyZone: no "finish the zone first" (dungeon mode). focus: the area to
-- quest in (QuestAdvisor.FocusZone) - its steps come next, before the
-- rest.
function QuestAdvisor.RouteFar(items, location, anyZone, focus)
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  local first, last
  for index, item in ipairs(items) do
    if item.priority == P.QUEST_FAR then
      first, last = first or index, index
    end
  end
  if not first or not location or not location.mapID or not location.x then
    return
  end
  local Waypoints = Pathwise:GetModule("Waypoints")
  local Travel = Pathwise:GetModule("Travel")
  local zone = Travel.ZoneGroup(location.mapID)
  -- 1: this zone, 2: the focus area, 3: elsewhere.
  local function Tier(item)
    if anyZone or item.urgent then
      return 1
    elseif item.leadsAway then
      return 3
    end
    local group = Travel.ZoneGroup(item.target.mapID)
    return group == zone and 1 or group == focus and 2 or 3
  end
  local pending = {}
  for index = first, last do
    pending[#pending + 1] = items[index]
  end
  local at = location
  for index = first, last do
    local tier = 3
    for _, item in ipairs(pending) do
      tier = math.min(tier, Tier(item))
    end
    local bestIndex, bestCost
    for candidate, item in ipairs(pending) do
      -- While steps in this zone (then the focus area) are left, only
      -- they count.
      if Tier(item) == tier then
        local target = item.target
        local distance = Waypoints.TravelDistance(at.mapID, at.x, at.y, target.mapID, target.x, target.y) or math.huge
        local quick = item.kind == "turnIn" or item.kind == "pickup"
        local cost = distance * (quick and QuestAdvisor.TURN_IN_PULL or 1)
        if not bestCost or cost < bestCost then
          bestIndex, bestCost = candidate, cost
        end
      end
    end
    items[index] = table.remove(pending, bestIndex)
    at = items[index].target
  end
  local firstTier = Tier(items[first])
  if firstTier <= 2 then
    QuestAdvisor.ImproveRoute(items, first, location, function(item)
      return Tier(item) == firstTier
    end)
  end
end

-- The cost of walking from a to a step (turn-ins and pickups pulled closer:
-- they're quick).
local function LegCost(a, item)
  local target = item.target
  local distance = Pathwise:GetModule("Waypoints").TravelDistance(a.mapID, a.x, a.y, target.mapID, target.x, target.y)
    or math.huge
  return distance * ((item.kind == "turnIn" or item.kind == "pickup") and QuestAdvisor.TURN_IN_PULL or 1)
end

-- Smooths the route through the zone (the steps from `first` on while
-- they're in it): the nearest-next order often crosses back over itself,
-- so any stretch that makes the whole walk shorter when done the other way
-- round is turned around (2-opt), until none does.
QuestAdvisor.ROUTE_IMPROVE_MAX = 16 -- steps at most (the work grows fast)
function QuestAdvisor.ImproveRoute(items, first, location, InZone)
  local last = first - 1
  while items[last + 1] and items[last + 1].priority == items[first].priority and InZone(items[last + 1])
    and last - first + 1 < QuestAdvisor.ROUTE_IMPROVE_MAX do
    last = last + 1
  end
  if last - first < 2 then
    return
  end
  local cache = {}
  local function Cost(fromIndex, toItem)
    local from = fromIndex and items[fromIndex].target or location
    local key = tostring(from) .. ">" .. tostring(toItem)
    if not cache[key] then
      cache[key] = LegCost(from, toItem)
    end
    return cache[key]
  end
  -- (Costs are one-way - pickups and turn-ins are pulled closer - so a
  -- reversal is measured over the whole stretch.)
  local function StretchCost(i, j)
    local total = Cost(i > first and i - 1 or nil, items[i])
    for k = i + 1, j do
      total = total + Cost(k - 1, items[k])
    end
    if j < last then
      total = total + Cost(j, items[j + 1])
    end
    return total
  end
  local improved, rounds = true, 0
  while improved and rounds < 50 do
    improved, rounds = false, rounds + 1
    for i = first, last - 1 do
      for j = i + 1, last do
        local before = StretchCost(i, j)
        -- Reverse i..j in place, measure, keep or undo.
        local a, b = i, j
        while a < b do
          items[a], items[b] = items[b], items[a]
          a, b = a + 1, b - 1
        end
        if StretchCost(i, j) < before - 1 then
          improved = true
        else
          a, b = i, j
          while a < b do
            items[a], items[b] = items[b], items[a]
            a, b = a + 1, b - 1
          end
        end
      end
    end
  end
end

---------------------------------------------------------------------------
-- Live updates
---------------------------------------------------------------------------

-- A dungeon's quest QuestieDB knows no turn-in place for (no turn-in NPC -
-- WoW Forever's new dungeons - or one only inside): it's turned in at the
-- dungeon, so the arrow goes to its entrance - not back to where it was
-- picked up (reported: Songblade Search, picked up in Lakeshire, turned in
-- at the Wetlands excavation site). nil for other quests and steps.
-- (Asked only when QuestieData:GetTarget found no turn-in.)
function QuestAdvisor.DungeonTurnIn(quest, kind)
  if kind ~= "turnIn" or not quest.questID then
    return nil
  end
  local DungeonGuide = Pathwise:GetModule("DungeonGuide")
  local dungeon = DungeonGuide.OfQuest(quest.questID)
  if not dungeon then
    return nil
  end
  local entrance = DungeonGuide:EntranceTarget(dungeon)
  if not entrance then
    return nil
  end
  local target = {}
  for key, value in pairs(entrance) do
    target[key] = value
  end
  target.label = string.format(L.ARROW_TURN_IN_DUNGEON, quest.title or "?", dungeon.name)
  return target
end

-- What the quest pickups are chosen with (QuestieData:GetPickups).
local function PickupContext(quests, level, greenRange)
  local inLog = {}
  for _, quest in ipairs(quests) do
    if quest.questID then
      inLog[quest.questID] = true
    end
  end
  local notOffered = Pathwise.charDB.notOffered
  return {
    level = level,
    inLog = inLog,
    -- Dungeon quests wait for dungeon mode (reported: Gyrodrillmatic
    -- Excavationators suggested in Ironforge's Tinker Town).
    noDungeon = true,
    -- Too easy (grey) or far too hard (red, e.g. the level 60 cloth
    -- donations that can be picked up at 12): not worth suggesting.
    outOfRange = function(questLevel)
      local difficulty = QuestAdvisor.Difficulty(questLevel, level, greenRange)
      return difficulty == "GREY" or difficulty == "RED"
    end,
    -- The giver didn't offer it when the player talked to them at this
    -- level (see OnQuestGiverShown); try again after a level up.
    -- A class quest reminder already points at the quest.
    skip = function(questID)
      return notOffered[questID] ~= nil and level <= notOffered[questID]
        or Pathwise:GetModule("ClassQuests"):Covers(questID)
    end,
  }
end

-- The next quests of the questline to pick up: what follows on from the
-- quests just turned in, wherever their givers are (marked questline).
local function QuestlinePickups(recent, quests, level, greenRange)
  local QuestieData = Pathwise:GetModule("QuestieData")
  local only
  for _, done in ipairs(recent) do
    for questID in pairs(QuestieData:FollowUps(done) or {}) do
      only = only or {}
      only[questID] = true
    end
  end
  if not only then
    return {}
  end
  local ctx = PickupContext(quests, level, greenRange)
  ctx.only = only
  local list = QuestieData:GetPickups(ctx, QuestAdvisor.QUESTLINE_PICKUPS) or {}
  for _, pickup in ipairs(list) do
    pickup.questline = true
  end
  return list
end

-- Whether the guide suggests a quest (Core/AutoAccept.lua): a quest of an
-- open class quest, or one it would suggest picking up - with the same
-- rules as the pickups, wherever its giver is (so the next quest of a chain
-- counts too). By ID, or by title when the client gives no ID.
function QuestAdvisor:IsSuggested(questID, title)
  if questID and Pathwise:GetModule("ClassQuests"):Suggests(questID) then
    return true
  end
  -- A timed quest starts its clock when taken: only the player decides when.
  if QuestAdvisor.TimeLimit(questID) then
    return false
  end
  local level = Pathwise:GetModule("Character"):GetSnapshot().level or 1
  local ctx = PickupContext(Platform.GetQuestLog(), level, Platform.GetQuestGreenRange(level))
  local QuestieData = Pathwise:GetModule("QuestieData")
  -- Dungeon mode: the dungeon's quests and pre-quests, above the player's
  -- level too, grey ones while they lead on (as the dungeon plan suggests
  -- them).
  local DungeonGuide = Pathwise:GetModule("DungeonGuide")
  local dungeon = DungeonGuide:GetActive()
  local belongs = dungeon and DungeonGuide:GetQuests(dungeon)
  if belongs and (not questID or belongs.quests[questID]) then
    local dungeonCtx = PickupContext(Platform.GetQuestLog(), level, Platform.GetQuestGreenRange(level))
    dungeonCtx.noDungeon = nil
    dungeonCtx.outOfRange = QuestAdvisor.DungeonOutOfRange(level, Platform.GetQuestGreenRange(level), belongs.quests,
      belongs.inDungeon)
    dungeonCtx.only = belongs.quests
    if QuestieData:WouldSuggest(questID, title, dungeonCtx) then
      return true
    end
  end
  if not (Pathwise.db.questGuide and Pathwise.db.questPickups) then
    return false
  end
  return QuestieData:WouldSuggest(questID, title, ctx) == true
end

-- Dungeon mode (Core/DungeonGuide.lua): only the dungeon's quests and the
-- ones that lead to them, planned like the usual steps but without
-- "finish the zone first"; the dungeon's own quests point at the entrance.
local DUNGEON_MAX_PICKUPS = 12

-- Inside a dungeon: the game gives no position there (no arrow), so the
-- list says where instead - one step per boss the quests need, in the
-- dungeon's order ("Boss 7 of 8: Edwin VanCleef - the top deck of the
-- ship") with what to do there, the objectives on other mobs "along the
-- way", and the quests already done. For the dungeon's quests and any
-- other quest that needs one of its bosses.
local function InsidePlan(dungeon, quests, level, greenRange)
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  local DungeonGuide = Pathwise:GetModule("DungeonGuide")
  local QuestieData = Pathwise:GetModule("QuestieData")
  local belongs = DungeonGuide:GetQuests(dungeon)
  local bosses = {}  -- [boss index] = { lines }
  local along, done = {}, {}
  for _, quest in ipairs(quests) do
    local tasks = QuestieData:QuestTasks(quest) or {}
    local name = QuestText(quest, QuestAdvisor.Difficulty(quest.level, level, greenRange))
    local forBoss, forOther = {}, {}
    for _, task in ipairs(tasks) do
      local bossIndex
      for _, npc in ipairs(task.npcs or {}) do
        bossIndex = bossIndex or DungeonGuide.Boss(dungeon, npc)
      end
      if task.kind == "kill" then
        local line = string.format(L.INSIDE_KILL, task.npcs[1] or "?")
        table.insert(bossIndex and forBoss or forOther, { index = bossIndex, text = line })
      elseif task.kind == "loot" then
        -- From the boss when a boss drops it; else up to two of the mobs.
        local from = bossIndex and dungeon.bosses[bossIndex][1]
          or #task.npcs > 0 and table.concat(task.npcs, ", ", 1, math.min(#task.npcs, 2))
        local line = from and string.format(L.INSIDE_LOOT_FROM, task.item, from) or string.format(L.INSIDE_LOOT, task.item)
        table.insert(bossIndex and forBoss or forOther, { index = bossIndex, text = line })
      elseif task.kind == "event" then
        table.insert(forOther, { text = task.text })
      else
        table.insert(forOther, { text = string.format(L.INSIDE_USE, task.object or "?") })
      end
    end
    local mine = (belongs and belongs.inDungeon[quest.questID]) or #forBoss > 0
    if mine and QuestAdvisor.IsReady(quest) then
      done[#done + 1] = quest
    elseif mine then
      for _, task in ipairs(forBoss) do
        bosses[task.index] = bosses[task.index] or {}
        table.insert(bosses[task.index], { text = string.format(L.INSIDE_FOR, task.text, name), level = 1, task = true })
      end
      local lines = {}
      for _, task in ipairs(forOther) do
        lines[#lines + 1] = { text = task.text, level = 1, task = true }
      end
      -- A dungeon quest QuestieDB has no objectives for: the game's own.
      if #tasks == 0 then
        for _, objective in ipairs(quest.objectives or {}) do
          if not objective.finished and objective.text then
            lines[#lines + 1] = { text = objective.text, level = 1, task = true }
          end
        end
      end
      if #lines > 0 or (#forBoss == 0 and #tasks == 0) then
        along[#along + 1] = { quest = quest, name = name, lines = lines }
      end
    end
  end

  -- (The next boss first: the To-do window opens up the first step.)
  local items = {}
  for index, boss in ipairs(dungeon.bosses or {}) do
    if bosses[index] then
      -- (Without a known order and place: just the boss.)
      local text = dungeon.bossOrder == false and string.format(L.INSIDE_BOSS_ANY, boss[1])
        or string.format(L.INSIDE_BOSS, index, #dungeon.bosses, boss[1], boss[2])
      items[#items + 1] = { id = "inside:boss:" .. index, priority = P.QUEST_NEAR, text = text, subLines = bosses[index] }
    end
  end
  for _, entry in ipairs(along) do
    items[#items + 1] = { id = "inside:along:" .. tostring(entry.quest.questID or entry.quest.title), priority = P.QUEST_NEAR,
      text = string.format(L.INSIDE_ALONG, entry.name), subLines = entry.lines }
  end
  for _, quest in ipairs(done) do
    items[#items + 1] = { id = "inside:done:" .. tostring(quest.questID or quest.title), priority = P.QUEST_ELSEWHERE,
      text = string.format(L.INSIDE_DONE, QuestText(quest, QuestAdvisor.Difficulty(quest.level, level, greenRange))) }
  end
  if #items == 0 then
    items[1] = { id = "inside:none", priority = P.QUEST_ELSEWHERE, text = string.format(L.INSIDE_NONE, dungeon.name) }
  end
  return items
end

local function DungeonPlan(dungeon, quests, level, greenRange, location, Locate)
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  local DungeonGuide = Pathwise:GetModule("DungeonGuide")
  local belongs = DungeonGuide:GetQuests(dungeon)
  local items = {}
  if belongs then
    local mine = {}
    for _, quest in ipairs(quests) do
      if quest.questID and belongs.quests[quest.questID] then
        mine[#mine + 1] = quest
      end
    end
    local entrance = DungeonGuide:EntranceTarget(dungeon)
    local function DungeonLocate(quest, kind)
      if kind == "do" and entrance and belongs.inDungeon[quest.questID] then
        return entrance -- (its objectives are inside)
      end
      return Locate(quest, kind)
    end
    local ctx = PickupContext(quests, level, greenRange)
    ctx.noDungeon = nil
    ctx.only = belongs.quests
    -- A dungeon's quests count above the player's level too (it's done in a
    -- group). A grey one only while its chain leads on to a quest still
    -- worth doing (a grey pre-quest can unlock one).
    ctx.outOfRange = QuestAdvisor.DungeonOutOfRange(level, greenRange, belongs.quests, belongs.inDungeon)
    local pickups = Pathwise:GetModule("QuestieData"):GetPickups(ctx, DUNGEON_MAX_PICKUPS) or {}
    for _, pickup in ipairs(pickups) do
      -- (Dungeon mode routes everything as one trip: nothing "leads away".)
      pickup.finishMapID, pickup.finishPoint, pickup.leadsAway = nil, nil, false
      if not belongs.inDungeon[pickup.questID] then
        pickup.note = string.format(L.DUNGEON_PREQUEST, dungeon.name)
      end
    end
    local planned = QuestAdvisor.Plan(mine, level, greenRange, location, DungeonLocate, pickups, true)
    lastPickups = pickups -- (so "not offered" is learned here too)
    -- Every quest first, then the dungeon: its own quests' steps (they
    -- point at the entrance) wait below the pickups and pre-quest steps,
    -- after the line that names the quests still missing.
    local inside = {}
    for _, item in ipairs(planned) do
      local atEntrance = item.kind == "do" and entrance ~= nil and item.priority >= P.QUEST_ELSEWHERE
      for _, member in ipairs(item.members or { item }) do
        atEntrance = atEntrance and member.target == entrance
      end
      if atEntrance then
        item.priority = P.QUEST_ELSEWHERE
        inside[#inside + 1] = item
      else
        items[#items + 1] = item
      end
    end
    items[#items + 1] = DungeonGuide:MissingItem(dungeon, quests, ctx, pickups)
    for _, item in ipairs(inside) do
      items[#items + 1] = item
    end
  end
  for _, item in ipairs(DungeonGuide:ExtraItems(dungeon, quests)) do
    items[#items + 1] = item
  end
  return items
end

-- True when no quest step is worth walking to (nothing to do, turn in or
-- pick up).
local function NothingToDo(items)
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  for _, item in ipairs(items) do
    if item.priority >= P.QUEST_ELSEWHERE and (item.kind == "do" or item.kind == "turnIn" or item.kind == "pickup") then
      return false
    end
  end
  return true
end

function QuestAdvisor:Update()
  local DungeonGuide = Pathwise:GetModule("DungeonGuide")
  local inside = DungeonGuide:GetInside()
  local dungeon = DungeonGuide:GetActive()
  if not Pathwise.db.questGuide and not dungeon and not inside then
    lastPickups = {}
    Pathwise:GetModule("NextSteps"):SetItems("quests", {})
    Pathwise:FireCallback("QUESTS_PLANNED", {})
    return
  end
  local snapshot = Pathwise:GetModule("Character"):GetSnapshot()
  local level = snapshot.level or 1
  local log, collapsedHeaders = Platform.GetQuestLog()
  lastLogSignature = QuestAdvisor.LogSignature(log)
  -- (Timed quests seen are remembered for the account: the next character
  -- is told before taking one.)
  Pathwise.db.timedQuests = Pathwise.db.timedQuests or {}
  for _, quest in ipairs(log) do
    if quest.questID and quest.timeLeft then
      local learned = Pathwise.db.timedQuests
      learned[quest.questID] = math.max(learned[quest.questID] or 0, math.ceil(quest.timeLeft))
    end
  end
  -- (The kept spawns of quests that left the log go.)
  local inLog = {}
  for _, quest in ipairs(log) do
    if quest.questID then
      inLog[quest.questID] = true
    end
  end
  Pathwise:GetModule("QuestieData"):KeepTargets(inLog)
  lastPlanTime = Platform.GetTime()
  local quests, collapsed = QuestAdvisor.Guided(log, collapsedHeaders)
  local recentTurnIns = MarkQuestline(quests)
  -- (Dungeon mode plans one trip: no questline first there.)
  if inside or dungeon then
    for _, quest in ipairs(quests) do
      quest.questline = nil
    end
  end
  local zone = snapshot.zone or {}
  local mapID, x, y = Platform.GetPlayerMapPosition()
  local location = { zone = zone.zone, subZone = zone.subZone, mapID = mapID, x = x, y = y }
  lastPlanPosition = mapID and { mapID = mapID, x = x, y = y } or nil
  local QuestLocations = Pathwise:GetModule("QuestLocations")
  local QuestieData = Pathwise:GetModule("QuestieData")
  QuestLocations:OnQuestsScanned(quests)
  -- QuestieDB knows exact locations; learned spots are the fallback.
  local function Locate(quest, kind)
    return QuestieData:GetTarget(quest, kind) or QuestAdvisor.DungeonTurnIn(quest, kind)
      or QuestLocations:GetTarget(quest, kind)
  end
  local greenRange = Platform.GetQuestGreenRange(level)
  -- Whether a quest leads on to one still worth doing (a quest further in
  -- its chain isn't grey); false only when QuestieDB says it doesn't.
  if QuestieData:IsAvailable() then
    for _, quest in ipairs(quests) do
      if quest.questID then
        quest.leadsOn = QuestAdvisor.LeadsOnToWorthwhile(quest.questID, level, greenRange)
      end
    end
  end
  local items
  if inside then
    lastPickups = {}
    items = InsidePlan(inside, quests, level, greenRange)
  elseif dungeon then
    lastPickups = {}
    items = DungeonPlan(dungeon, quests, level, greenRange, location, Locate)
  else
    -- Class quest steps first: the pickups below leave their quests out.
    local ClassQuests = Pathwise:GetModule("ClassQuests")
    local classSteps = ClassQuests:GetSteps()
    -- Quests to pick up (nil while QuestieDB's quest list is being scanned,
    -- or without QuestieDB).
    -- (Each quest's place is looked up once: the focus and the plan both
    -- need it.)
    local located = {}
    local function LocateOnce(quest, kind)
      local key = tostring(quest.questID or quest.title) .. ":" .. kind
      if located[key] == nil then
        located[key] = Locate(quest, kind) or false
      end
      return located[key] or nil
    end
    -- Questing here (enough quests under way in this area, apart from the
    -- questline): the questline waits until the player moves on.
    local here = mapID and Pathwise:GetModule("Travel").ZoneGroup(mapID)
    -- (Quests to do or turn in here - at a known place in this area, or
    -- listed under this zone in the quest log when their place isn't known,
    -- like reputation quests; red and grey ones aren't work.)
    -- Questline quests here count too (a chain in this area is questing
    -- here - reported: Desolace's own follow-ups left out, and the
    -- questline in Hillsbrad came first again).
    local localWork = 0
    for _, quest in ipairs(here and quests or {}) do
      local kind = TargetKind(quest, QuestAdvisor.Difficulty(quest.level, level, greenRange))
      local target = kind and LocateOnce(quest, kind)
      if kind and (target and Pathwise:GetModule("Travel").ZoneGroup(target.mapID) == here
        or not target and quest.zone ~= nil and quest.zone == zone.zone) then
        localWork = localWork + 1
      end
    end
    local questlineWaits = localWork >= QuestAdvisor.QUESTLINE_LOCAL_WORK
    questlineState = { localWork = localWork, waits = questlineWaits }
    if questlineWaits then
      -- (The questline elsewhere waits, and one here is just one of the
      -- quests here, on the route by distance - reported: a questline
      -- turn-in 2 km away in Booty Bay before quests 300 m away.)
      for _, quest in ipairs(quests) do
        quest.questline = nil
      end
    end
    local pickups, focus, areaItem
    if Pathwise.db.questPickups then
      local pool = QuestieData:GetPickups(PickupContext(quests, level, greenRange), QuestAdvisor.PICKUP_POOL)
      if pool then
        local Travel = Pathwise:GetModule("Travel")
        local work = QuestAdvisor.ZoneWork(quests, pool, level, greenRange, location, LocateOnce)
        local nextZone
        focus, nextZone = QuestAdvisor.FocusZone(work, mapID and Travel.ZoneGroup(mapID))
        local ongoing = QuestAdvisor.Ongoing(quests, level, greenRange, LocateOnce)
        if ongoing >= QuestAdvisor.BUSY_QUESTS or #quests >= QuestAdvisor.BUSY_LOG_QUESTS then
          pickups = {}
        else
          pickups = QuestAdvisor.FocusPickups(pool, focus, nextZone, QuestAdvisor.MAX_PICKUPS, ongoing > 0,
            level <= QuestAdvisor.START_AREA_MAX_LEVEL and QuestAdvisor.StartAreaAt(mapID, x, y) or nil)
        end
        -- Questing moves on to another area: say where, and why there.
        if focus and mapID and focus ~= Travel.ZoneGroup(mapID) then
          local count = 0
          for _, entry in ipairs(work) do
            if entry.zone == focus and entry.value >= 0.6 then
              count = count + 1
            end
          end
          if count >= 2 then
            areaItem = { id = "quest:area", priority = Pathwise:GetModule("NextSteps").PRIORITY.QUEST_FAR + 1,
              text = string.format(L.QA_AREA, Platform.GetMapName(focus) or "?", count),
              detail = { L.QA_AREA_DETAIL } }
          end
        end
      end
    end
    -- The questline's next quests: even elsewhere, or with a full log.
    if Pathwise.db.questPickups and not questlineWaits then
      for _, next in ipairs(QuestlinePickups(recentTurnIns, quests, level, greenRange)) do
        local known = false
        for _, pickup in ipairs(pickups or {}) do
          if pickup.questID == next.questID then
            pickup.questline, known = true, true
          end
        end
        if not known then
          pickups = pickups or {}
          pickups[#pickups + 1] = next
        end
      end
    end
    lastPickups = pickups or {}
    -- Class quest steps with a known giver join the plan like pickups.
    local planned = {}
    for _, pickup in ipairs(pickups or {}) do
      planned[#planned + 1] = pickup
    end
    for _, step in ipairs(classSteps) do
      if ClassQuests.InQuestPlan(step) then
        step.classQuest = true
        step.distance = mapID and Pathwise:GetModule("Waypoints").TravelDistance(mapID, x, y,
          step.target.mapID, step.target.x, step.target.y, true)
        planned[#planned + 1] = step
      end
    end
    items = QuestAdvisor.Plan(quests, level, greenRange, location, LocateOnce, planned, nil, focus)
    if areaItem then
      table.insert(items, 1, areaItem)
    end
    -- Nothing to do: quests here a level or two from now, else other zones.
    local zoneItem
    if pickups and NothingToDo(items) then
      -- (Givers in this zone only.)
      local Travel = Pathwise:GetModule("Travel")
      local upcoming = mapID and QuestieData:GetUpcoming(level, level + QuestAdvisor.UPCOMING_LEVELS, function(atLevel)
        local ctx = PickupContext(quests, atLevel, Platform.GetQuestGreenRange(atLevel))
        ctx.future = true
        return ctx
      end, QuestAdvisor.MAX_UPCOMING, function(target)
        return Travel.ZoneGroup(target.mapID) == Travel.ZoneGroup(mapID)
      end)
      local xp, xpMax = Platform.GetXP()
      zoneItem = QuestAdvisor.UpcomingItem(items, upcoming, level, xp, xpMax)
      if not zoneItem then
        local continent = mapID and Pathwise:GetModule("Waypoints").ToWorld(mapID, x, y)
        zoneItem = QuestAdvisor.NextZoneItem(items, level, snapshot.faction, zone.zone, continent)
      end
    end
    if zoneItem then
      items[#items + 1] = zoneItem
    end

    if #collapsed > 0 then
      items[#items + 1] = {
        id = "quest:collapsed",
        priority = 0,
        text = string.format(L.QA_COLLAPSED, table.concat(collapsed, ", ")),
      }
    end
  end
  if not inside then
    QuestAdvisor.AddOnTheWay(items, location)
  end
  Pathwise:GetModule("NextSteps"):SetItems("quests", items)
  -- (For the hearthstone tip: how much there is to do in this zone.)
  Pathwise:FireCallback("QUESTS_PLANNED", items)

  -- Chat nudge when a quest becomes complete (not for quests that were
  -- already complete when we first looked).
  local nowComplete = {}
  for _, quest in ipairs(quests) do
    if quest.complete and quest.questID then
      nowComplete[quest.questID] = true
      if knownComplete and not knownComplete[quest.questID] and Pathwise.db.chatMessages then
        Pathwise:Printf(L.QA_NOW_COMPLETE, quest.title)
      end
    end
  end
  knownComplete = nowComplete
end

-- Nothing to do, but quests in this zone open up a level or two from now:
-- a step saying so (which level, which quests, how much XP is left), or
-- nil. upcoming: QuestieData:GetUpcoming's list, already for this zone.
-- xp, xpMax: the player's XP in this level.
function QuestAdvisor.UpcomingItem(items, upcoming, level, xp, xpMax)
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  if not NothingToDo(items) or not upcoming or #upcoming == 0 then
    return nil
  end
  local first = upcoming[1]
  local atLevel = 0
  for _, quest in ipairs(upcoming) do
    if quest.atLevel == first.atLevel then
      atLevel = atLevel + 1
    end
  end
  local name = string.format("[%d] %s", first.level, first.title)
  local text = string.format(L.UPCOMING, first.atLevel, name)
  if atLevel > 1 then
    text = text .. string.format(L.UPCOMING_MORE, atLevel - 1)
  end
  local detail = {}
  if first.atLevel == level + 1 and xp and xpMax and xpMax > 0 then
    detail[1] = string.format(L.UPCOMING_XP, xpMax - xp, first.atLevel)
  else
    detail[1] = string.format(L.UPCOMING_LEVELS, first.atLevel - level, first.atLevel)
  end
  for _, quest in ipairs(upcoming) do
    detail[#detail + 1] = string.format(L.UPCOMING_QUEST, quest.atLevel, quest.level, quest.title,
      quest.giver or "?", Pathwise.FormatDistance(quest.distance))
  end
  return {
    id = "level:next",
    priority = P.QUEST_ZONE,
    text = text,
    detail = detail,
    -- (Clicking the line points the arrow at the first one's giver.)
    target = first.target,
    subLines = { { text = string.format(L.UPCOMING_TASK, first.atLevel), level = 1, task = true } },
  }
end

-- When there's nothing left to pick up on this continent and nothing to do
-- from the quest log: a step suggesting zones for the player's level
-- (Data/Classic/Zones.lua), or nil.
-- continent: the player's (0/1, as Waypoints.ToWorld says): its zones come
-- first - a gnome in Dun Morogh hears about Elwynn Forest, not Teldrassil.
function QuestAdvisor.NextZoneItem(items, level, faction, currentZone, continent)
  local P = Pathwise:GetModule("NextSteps").PRIORITY
  if not NothingToDo(items) then
    return nil
  end
  local zones, others = {}, {}
  for _, zone in ipairs(Pathwise.Data.Zones[faction] or {}) do
    if zone.min <= level and level < zone.max and zone.name ~= currentZone then
      local here = continent == nil or Pathwise.Data.ZoneContinent[zone.name] == continent
      local list = here and zones or others
      list[#list + 1] = string.format(L.ZONE_RANGE, zone.name, zone.min, zone.max)
    end
  end
  for _, zone in ipairs(others) do
    zones[#zones + 1] = zone
  end
  for i = #zones, MAX_ZONES + 1, -1 do
    zones[i] = nil
  end
  if #zones == 0 then
    return nil
  end
  return {
    id = "zone:next",
    priority = P.QUEST_ZONE,
    text = string.format(L.ZONE_NEXT, zones[1]),
    detail = { string.format(L.ZONE_OPTIONS, table.concat(zones, ", ")), L.ZONE_DETAIL },
  }
end

-- Talking to an NPC whose window lists every quest they offer: a suggested
-- pickup from this NPC that isn't in the list isn't really available (the
-- quest database can be wrong, or a condition isn't known to Pathwise).
-- Remember that, so it isn't suggested again at this level.
function QuestAdvisor:OnQuestGiverShown(event)
  local npc = Platform.GetInteractionNPCName()
  local offered = Platform.GetOfferedQuests(event)
  if not npc or not offered then
    return
  end
  local ids, titles = {}, {}
  for _, quest in ipairs(offered) do
    if quest.questID then
      ids[quest.questID] = true
    end
    if quest.title then
      titles[quest.title] = true
    end
  end
  local level = Pathwise:GetModule("Character"):GetSnapshot().level or 1
  local changed = false
  for _, pickup in ipairs(lastPickups) do
    if pickup.giver == npc and not ids[pickup.questID] and not titles[pickup.title] then
      Pathwise.charDB.notOffered[pickup.questID] = level
      self:Debugf("%s doesn't offer %s (%d); not suggested again at this level.", npc, pickup.title, pickup.questID)
      changed = true
    end
  end
  if changed then
    self:ScheduleUpdate()
  end
end

-- A suggested quest the player passed up: walked away from its giver
-- without it ("left"), or pressed Next on it ("next"). It's left out until
-- the next level - its giver may not offer it yet (a pre-quest QuestieDB
-- doesn't know), or the player doesn't want it.
function QuestAdvisor:OnPickupPassedUp(_, questID, how)
  if not questID or Platform.IsQuestCompleted(questID) then
    return
  end
  for _, quest in ipairs(Platform.GetQuestLog()) do
    if quest.questID == questID then
      return
    end
  end
  local title
  for _, pickup in ipairs(lastPickups) do
    if pickup.questID == questID then
      title = pickup.title
    end
  end
  local level = Pathwise:GetModule("Character"):GetSnapshot().level or 1
  Pathwise.charDB.notOffered[questID] = level
  Pathwise:Printf(how == "next" and L.PICKUP_SKIPPED or L.PICKUP_LEFT,
    title or Pathwise:GetModule("QuestieData"):QuestInfo(questID, "name") or ("#" .. questID))
  self:ScheduleUpdate()
end

-- The quest log in short: what a plan depends on in it (quests, their
-- progress and state). QUEST_LOG_UPDATE fires much more often than the log
-- changes (reported: small stutters while questing - every one re-planned).
function QuestAdvisor.LogSignature(quests)
  local parts = {}
  for _, quest in ipairs(quests or {}) do
    parts[#parts + 1] = tostring(quest.questID or quest.title) .. ":" .. tostring(quest.complete) .. ":"
      .. tostring(quest.failed)
    for _, objective in ipairs(quest.objectives or {}) do
      parts[#parts + 1] = tostring(objective.text) .. (objective.finished and "+" or "-")
    end
  end
  return table.concat(parts, "|")
end

-- ifLogChanged: only re-plan if the quest log changed since the last plan
-- (QUEST_LOG_UPDATE); any other request re-plans in any case.
local updateForced = false
function QuestAdvisor:ScheduleUpdate(ifLogChanged)
  if not ifLogChanged then
    updateForced = true
  end
  if updatePending then
    return
  end
  updatePending = true
  Platform.After(UPDATE_DELAY, function()
    updatePending = false
    local forced = updateForced
    updateForced = false
    if not forced and lastLogSignature ~= nil and lastPlanTime
      and Platform.GetTime() - lastPlanTime < QuestAdvisor.REPLAN_MAX_AGE
      and QuestAdvisor.LogSignature(Platform.GetQuestLog()) == lastLogSignature then
      return
    end
    QuestAdvisor:Update()
  end)
end

-- The quest log changed - or not: QUEST_LOG_UPDATE also fires without a
-- change.
function QuestAdvisor:OnQuestLogUpdate()
  self:ScheduleUpdate(true)
end

local UPDATE_SECTIONS = { all = true, level = true, zone = true }

function QuestAdvisor:OnCharacterUpdated(_, _, section)
  if UPDATE_SECTIONS[section] then
    self:ScheduleUpdate()
  end
end

function QuestAdvisor:OnQuestEvent()
  self:ScheduleUpdate()
end

-- (Fires for party members too: only the player's own log matters.)
function QuestAdvisor:OnUnitQuestLogChanged(_, unit)
  if unit == "player" then
    self:ScheduleUpdate(true)
  end
end

function QuestAdvisor:OnInitialize()
  self:RegisterCallback("CHARACTER_UPDATED", "OnCharacterUpdated")
  -- Reached a spawn the arrow pointed at: pick the next one.
  self:RegisterCallback("WAYPOINT_VISITED", "OnQuestEvent")
  -- QuestieDB's quest list is scanned: pickups can be suggested now.
  self:RegisterCallback("QUESTIE_PICKUPS_READY", "OnQuestEvent")
  -- A suggested quest walked away from, or skipped with Next.
  self:RegisterCallback("PICKUP_PASSED_UP", "OnPickupPassedUp")
  -- A step skipped with Next.
  self:RegisterCallback("STEP_SKIPPED", "OnStepSkipped")
end

-- Re-plans when the player has moved far enough since the last plan, so
-- the order (and the arrow) keeps following what's nearest.
function QuestAdvisor:CheckMovement()
  local mapID, x, y = Platform.GetPlayerMapPosition()
  if not mapID or not lastPlanPosition then
    return
  end
  local moved = Pathwise:GetModule("Waypoints").Vector(lastPlanPosition.mapID, lastPlanPosition.x,
    lastPlanPosition.y, mapID, x, y)
  if not moved or moved >= MOVE_REPLAN_YARDS then
    self:ScheduleUpdate()
  end
end

function QuestAdvisor:OnEnable()
  Platform.Every(MOVE_CHECK_SECONDS, function()
    QuestAdvisor:CheckMovement()
  end)
  self:RegisterEvent("QUEST_LOG_UPDATE", "OnQuestLogUpdate")
  -- (Also on quest progress; on the modern client (Forever) as a second
  -- signal, in case QUEST_LOG_UPDATE came before the objective changed.)
  self:RegisterEvent("UNIT_QUEST_LOG_CHANGED", "OnUnitQuestLogChanged")
  self:RegisterEvent("QUEST_ACCEPTED", "OnQuestEvent")
  self:RegisterEvent("QUEST_REMOVED", "OnQuestRemoved")
  self:RegisterEvent("QUEST_TURNED_IN", "OnQuestTurnedIn")
  self:RegisterEvent("GOSSIP_SHOW", "OnQuestGiverShown")
  self:RegisterEvent("QUEST_GREETING", "OnQuestGiverShown")
end

---------------------------------------------------------------------------
-- /pw quests
---------------------------------------------------------------------------

Pathwise:RegisterCommand("quests", function()
  QuestAdvisor:Update()
  local any = false
  for _, item in ipairs(Pathwise:GetModule("NextSteps"):GetItems()) do
    if item.id:find("^quest:") then
      if not any then
        Pathwise:Print(L.QA_HEADER)
        any = true
      end
      Pathwise:PrintLine("  " .. item.text)
    end
  end
  if not any then
    Pathwise:Print(L.QA_NONE)
  end
end, L.CMD_QUESTS)

-- How distances are shown: "meters" or "yards". The step texts carry them,
-- so the plan is rebuilt; the arrow follows by itself. Fires
-- DISTANCE_UNIT_CHANGED (unit).
function QuestAdvisor:SetDistanceUnit(unit)
  Pathwise.db.distanceUnit = unit == "yards" and "yards" or "meters"
  self:Update()
  Pathwise:FireCallback("DISTANCE_UNIT_CHANGED", Pathwise.db.distanceUnit)
end

-- /pw units meters|yards (also in the settings: General > Distances)
Pathwise:RegisterCommand("units", function(args)
  args = args:lower()
  if args == "meters" or args == "m" or args == "yards" or args == "yd" then
    local yards = args == "yards" or args == "yd"
    QuestAdvisor:SetDistanceUnit(yards and "yards" or "meters")
    Pathwise:Print(yards and L.UNITS_SET_YARDS or L.UNITS_SET_METERS)
  else
    Pathwise:Print(L.UNITS_USAGE)
  end
end, L.CMD_UNITS)

-- /pw why <quest name or ID>: why the guide does or doesn't suggest
-- picking up a quest, now and at the next levels.
-- Quests nearby the guide doesn't suggest, and why (/pw why here, the bug
-- report): QuestieData:NearbyNotSuggested with the current context.
QuestAdvisor.NEARBY_EXPLAIN_YARDS = 300
function QuestAdvisor:NearbyNotSuggested(limit)
  local level = Pathwise:GetModule("Character"):GetSnapshot().level or 1
  local ctx = PickupContext(Platform.GetQuestLog(), level, Platform.GetQuestGreenRange(level))
  return Pathwise:GetModule("QuestieData"):NearbyNotSuggested(ctx, QuestAdvisor.NEARBY_EXPLAIN_YARDS, limit)
end

Pathwise:RegisterCommand("why", function(args)
  if args == "" then
    Pathwise:Print(L.WHY_USAGE)
    return
  end
  if args:lower() == "here" then
    local list = QuestAdvisor:NearbyNotSuggested(15)
    if not list then
      Pathwise:Print(L.WHY_NOT_READY)
    elseif #list == 0 then
      Pathwise:Print(L.WHY_HERE_NONE)
    else
      Pathwise:Print(L.WHY_HERE_HEADER)
      for _, entry in ipairs(list) do
        Pathwise:PrintLine(string.format(L.WHY_HERE_LINE, entry.level or 0, entry.title or "?", entry.id,
          entry.giver or "?", Pathwise.FormatDistance(entry.distance), L["WHY_" .. entry.reason] or entry.reason))
      end
    end
    return
  end
  local snapshot = Pathwise:GetModule("Character"):GetSnapshot()
  local level = snapshot.level or 1
  local quests = Platform.GetQuestLog()
  local results = Pathwise:GetModule("QuestieData"):Explain(args, level, level + QuestAdvisor.UPCOMING_LEVELS,
    function(atLevel)
      local ctx = PickupContext(quests, atLevel, Platform.GetQuestGreenRange(atLevel))
      ctx.future = atLevel > level
      -- (Dungeon mode suggests dungeon quests.)
      ctx.noDungeon = not Pathwise:GetModule("DungeonGuide"):GetActive() or nil
      return ctx
    end)
  if not results then
    Pathwise:Print(L.WHY_NOT_READY)
    return
  elseif #results == 0 then
    Pathwise:Printf(L.WHY_NOT_FOUND, args)
    return
  end
  local Travel = Pathwise:GetModule("Travel")
  local mapID = Platform.GetPlayerMapPosition()
  for _, entry in ipairs(results) do
    local where
    if entry.mapID and mapID and Travel.ZoneGroup(entry.mapID) == Travel.ZoneGroup(mapID) then
      where = L.WHY_THIS_ZONE
    else
      where = entry.mapID and (Platform.GetMapName(entry.mapID) or "?") or L.WHY_NO_GIVER
    end
    local distance = entry.distance and Pathwise.FormatDistance(entry.distance) or "?"
    -- (-1: a quest at the player's level.)
    local questLevel = (entry.level == nil or entry.level == -1) and level or entry.level
    Pathwise:Printf(L.WHY_HEADER, questLevel, entry.title or "?", entry.id, entry.requiredLevel or 1,
      entry.giver or "?", where, distance)
    for atLevel = level, level + QuestAdvisor.UPCOMING_LEVELS do
      local reason = entry.reasons[atLevel]
      Pathwise:Printf(L.WHY_AT_LEVEL, atLevel, reason and (L["WHY_" .. reason] or reason) or L.WHY_OK)
    end
    if entry.questieDoable == false then
      Pathwise:Print(L.WHY_QUESTIE_NOW)
    end
  end
end, L.CMD_WHY)

-- /pw pickups on|off: suggest quests to pick up (needs QuestieDB)
Pathwise:RegisterCommand("pickups", function(args)
  args = args:lower()
  if args == "on" or args == "off" then
    Pathwise.db.questPickups = args == "on"
    Pathwise:Print(args == "on" and L.PICKUPS_ON or L.PICKUPS_OFF)
    QuestAdvisor:Update()
  else
    Pathwise:Print(L.PICKUPS_USAGE)
  end
end, L.CMD_PICKUPS)
