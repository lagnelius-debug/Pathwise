-- QuestieDB's library: GetLibQuestieDB(6, "Pathwise") on QuestieDB 1.1.12
-- and newer, the LibQuestieDB global only on an older one (issue #15). A
-- separate Lua process (tests/run.lua starts it): each case loads a fresh
-- Pathwise, since QuestieData keeps the library it found.
-- Run alone from the repository root:  lua5.1 tests/run_questiedb_lib.lua

package.path = "./tests/?.lua;" .. package.path
local WoW = require("mock_wow")

local passed, failed = 0, 0
local function check(description, condition)
  if condition then
    passed = passed + 1
  else
    failed = failed + 1
    print("FAIL: [QuestieDB library] " .. description)
  end
end

-- A minimal library with the documented shape.
local function Library()
  local function Entity() return { Get = function() return nil end } end
  return {
    RequireContract = function() return true end,
    Support = { Get = function()
      return { private = { areaIdToUiMapId = "return { [141] = 1438 }", areaIdToUiMapIdOverride = "return {}" } }
    end },
    Quest = Entity(), Npc = Entity(), Item = Entity(), Object = Entity(),
  }
end
-- The global as a reader would see it: notes every read.
local globalReads = 0
local function WatchedGlobal(library)
  return setmetatable({}, { __index = function(_, key)
    globalReads = globalReads + 1
    return library[key]
  end })
end
local function Fresh()
  local Pathwise = WoW.LoadAddon("./Pathwise_Vanilla.toc", "Pathwise")
  WoW.FireEvent("ADDON_LOADED", "Pathwise")
  return Pathwise:GetModule("QuestieData")
end

-- QuestieDB 1.1.12 and newer: asked by name for contract 6.
local calls = {}
LibQuestieDB = WatchedGlobal(Library())
-- (RequireContract is for the global's readers: not asked here.)
local requireAsked = false
local offered = Library()
offered.RequireContract = function() requireAsked = true return false end
GetLibQuestieDB = function(contract, addonName)
  calls[#calls + 1] = { contract, addonName }
  return offered
end
local QuestieData = Fresh()
check("GetLibQuestieDB: QuestieDB is used", QuestieData:IsAvailable() and QuestieData:AreaToUiMap(141) == 1438)
check("... asked for contract 6, with the addon's name", #calls == 1 and calls[1][1] == 6 and calls[1][2] == "Pathwise")
QuestieData:IsAvailable()
check("... asked once", #calls == 1)
check("... and the LibQuestieDB global never read", globalReads == 0)
check("... nor RequireContract asked", not requireAsked)

-- Refused (an incompatible QuestieDB): off, without falling back to the
-- global, and not asked again (QuestieDB tells the player once).
calls = {}
GetLibQuestieDB = function(contract, addonName)
  calls[#calls + 1] = { contract, addonName }
  return nil, "Pathwise needs a newer QuestieDB"
end
QuestieData = Fresh()
check("refused: the integration is off", not QuestieData:IsAvailable())
QuestieData:IsAvailable()
check("... asked once", #calls == 1)
check("... and the global not read instead", globalReads == 0)

-- A GetLibQuestieDB that raises an error: off, Pathwise keeps working.
calls = {}
GetLibQuestieDB = function(contract, addonName)
  calls[#calls + 1] = { contract, addonName }
  error("broken")
end
QuestieData = Fresh()
check("an error from GetLibQuestieDB: the integration is off", not QuestieData:IsAvailable())
QuestieData:IsAvailable()
check("... asked once, and the global not read instead", #calls == 1 and globalReads == 0)

-- A QuestieDB from before 1.1.12: the global, with RequireContract.
GetLibQuestieDB = nil
local library = Library()
local required
library.RequireContract = function(version) required = version return true end
LibQuestieDB = library
QuestieData = Fresh()
check("no GetLibQuestieDB: the LibQuestieDB global is used", QuestieData:IsAvailable() and required == 1)
library = Library()
library.RequireContract = function() return false end
LibQuestieDB = library
QuestieData = Fresh()
check("... and a contract it doesn't support turns the integration off", not QuestieData:IsAvailable())
LibQuestieDB = nil
QuestieData = Fresh()
check("no QuestieDB at all: off", not QuestieData:IsAvailable())

check("no Lua errors", #WoW.errors == 0)
for _, e in ipairs(WoW.errors) do print("  error: " .. tostring(e)) end

print(string.format("%d passed, %d failed", passed, failed))
os.exit(failed == 0 and 0 or 1)
