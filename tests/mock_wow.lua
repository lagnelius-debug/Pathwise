-- Minimal mock of the WoW Classic Era API, enough to load Pathwise outside the
-- game and exercise Core logic. This is NOT a faithful emulation: it only
-- catches Lua errors, load-order mistakes and logic bugs. Real behaviour must
-- still be verified in game.
--
-- Not loaded by the TOC; run with:  lua5.1 tests/run.lua

local WoW = {}
_G.WoW = WoW

-- WoW's global aliases and the project ID (Classic Era) libraries read.
strmatch, strfind, strsub, strlower, strupper = string.match, string.find, string.sub, string.lower, string.upper
tinsert, tremove, wipe = table.insert, table.remove, function(t) for k in pairs(t) do t[k] = nil end return t end
WOW_PROJECT_CLASSIC, WOW_PROJECT_ID = 2, 2

WoW.chat = {}
WoW.timers = {}
WoW.frames = {}
WoW.unknownEvents = { PLAYER_TALENT_UPDATE = true } -- pretend these don't exist

-- Character state the API functions read from. Tests mutate this.
WoW.state = {
  name = "Testhunter",
  realm = "Mockrealm",
  class = { "Hunter", "HUNTER", 3 },
  race = { "Night Elf", "NightElf", 4 },
  faction = { "Alliance", "Alliance" },
  level = 1,
  xp = 0,
  xpMax = 400,
  rested = nil,
  inCombat = false,
  zone = "Teldrassil",
  subZone = "Shadowglen",
  mapID = 1438,
  inventory = {}, -- [slot] = { id, name }
  talentTabs = {
    { name = "Beast Mastery", talents = {
      { "Improved Aspect of the Hawk", 1, 2, 0, 5 },
      { "Endurance Training", 1, 3, 0, 5 },
      { "Improved Eyes of the Beast", 2, 1, 0, 2 },
    } },
    { name = "Marksmanship", talents = {
      { "Improved Concussive Shot", 1, 1, 0, 5 },
      { "Efficiency", 1, 2, 0, 5 },
    } },
    { name = "Survival", talents = {
      { "Monster Slaying", 1, 1, 0, 3 },
      { "Humanoid Slaying", 1, 2, 0, 3 },
    } },
  },
  skills = {
    { "Professions", true, true },
    { "Skinning", false, false, 1, 75 },
    { "Weapon Skills", true, true },
    { "Bows", false, false, 5, 5 },
    { "Daggers", false, false, 1, 5 },
  },
}

local function Strip(message)
  return (message:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1"))
end

function WoW.ClearChat()
  WoW.chat = {}
end

function WoW.ChatContains(text)
  for _, line in ipairs(WoW.chat) do
    if line:find(text, 1, true) then
      return true
    end
  end
  return false
end

---------------------------------------------------------------------------
-- Frames
---------------------------------------------------------------------------

local FrameMethods = {}
FrameMethods.__index = function(self, key)
  local method = rawget(FrameMethods, key)
  if method then
    return method
  end
  -- Private mock fields ("_level") and lowercase fields addons set themselves
  -- ("label", "type") are plain nil when unset.
  if key:sub(1, 1) == "_" or key:sub(1, 1):match("%l") then
    return nil
  end
  -- Any unknown method is a no-op returning nil.
  return function() end
end

function FrameMethods:RegisterEvent(event)
  if WoW.unknownEvents[event] then
    error("Attempt to register unknown event \"" .. event .. "\"")
  end
  self._events[event] = true
end
function FrameMethods:UnregisterEvent(event) self._events[event] = nil end
function FrameMethods:SetScript(name, fn) self._scripts[name] = fn end
function FrameMethods:GetScript(name) return self._scripts[name] end
function FrameMethods:HookScript(name, fn)
  local old = self._scripts[name]
  self._scripts[name] = function(...) if old then old(...) end fn(...) end
end
function FrameMethods:Show()
  if not self._shown and self._template then
    local template = self._template
    if template:find("Secure") and WoW.state.inCombat then error("ADDON_ACTION_BLOCKED: Show in combat") end
  end
  local was = self._shown
  self._shown = true
  if not was and self._scripts.OnShow then self._scripts.OnShow(self) end
end
function FrameMethods:Hide()
  if self._shown and self._template then
    local template = self._template
    if template:find("Secure") and WoW.state.inCombat then error("ADDON_ACTION_BLOCKED: Hide in combat") end
  end
  local was = self._shown
  self._shown = false
  if was and self._scripts.OnHide then self._scripts.OnHide(self) end
end
function FrameMethods:IsShown() return self._shown end
function FrameMethods:IsVisible() return self._shown end
function FrameMethods:SetShown(shown) if shown then self:Show() else self:Hide() end end
function FrameMethods:SetText(text) self._text = text end
function FrameMethods:GetText() return self._text end
function FrameMethods:Click() if self._scripts.OnClick then self._scripts.OnClick(self, "LeftButton") end end
function FrameMethods:GetName() return self._name end
function FrameMethods:GetParent() return self._parent end
function FrameMethods:GetWidth() return self._width or 100 end
function FrameMethods:GetHeight() return self._height or 20 end
function FrameMethods:SetWidth(w) self._width = w end
function FrameMethods:SetHeight(h) self._height = h end
function FrameMethods:SetSize(w, h) self._width, self._height = w, h end
function FrameMethods:GetStringWidth() return #(self._text or "") * 6 end
function FrameMethods:SetRotation(radians) self._rotation = radians end
function FrameMethods:SetPoint(...) self._points = self._points or {}; self._points[#self._points + 1] = { ... } end
function FrameMethods:ClearAllPoints() self._points = {} end
function FrameMethods:GetPoint(i) local p = self._points and self._points[i or 1]; if p then return unpack(p) end end
function FrameMethods:SetAllPoints(other) self._points = { { "ALL", other } } end
function FrameMethods:SetTexture(path) self._texture = path end
function FrameMethods:SetTexCoord(...) self._texcoord = { ... } end
function FrameMethods:SetColorTexture(r, g, b, a) self._colorTexture = { r, g, b, a } end
function FrameMethods:SetBackdrop(backdrop) self._backdrop = backdrop end
-- Status bars.
function FrameMethods:SetStatusBarTexture(path) self._barTexture = path end
function FrameMethods:SetStatusBarColor(r, g, b, a) self._barColor = { r, g, b, a } end
function FrameMethods:SetMinMaxValues(low, high) self._min, self._max = low, high end
function FrameMethods:SetValue(value) self._value = value end
function FrameMethods:GetValue() return self._value end
function FrameMethods:SetBackdropColor(r, g, b, a) self._backdropColor = { r, g, b, a } end
function FrameMethods:SetBackdropBorderColor(r, g, b, a) self._borderColor = { r, g, b, a } end
function FrameMethods:SetTextColor(r, g, b) self._textColor = { r, g, b } end
function FrameMethods:SetWordWrap(wrap) self._wordWrap = wrap end
function FrameMethods:SetFontObject(object) self._fontObject, self._fontSize = object, nil end
function FrameMethods:SetFont(font, size, flags) self._font, self._fontSize = font, size end
function FrameMethods:GetFont() return self._font or "Fonts\\FRIZQT__.TTF", self._fontSize or 16, "" end
function FrameMethods:SetChecked(checked) self._checked = checked end
function FrameMethods:GetChecked() return self._checked end
function FrameMethods:SetVertexColor(r, g, b) self._color = { r, g, b } end
function FrameMethods:GetID() return self._id or 0 end
function FrameMethods:SetID(id) self._id = id end
function FrameMethods:GetFrameLevel() return self._level or 1 end
function FrameMethods:SetFrameLevel(level) self._level = level end
function FrameMethods:SetParent(parent) self._parent = parent end
-- Secure templates: changing them in combat is blocked like in game.
local function CheckProtected(frame, what)
  if frame._template and frame._template:find("Secure") and WoW.state.inCombat then
    error("ADDON_ACTION_BLOCKED: " .. what .. " on a protected frame in combat")
  end
end
function FrameMethods:SetAttribute(key, value)
  CheckProtected(self, "SetAttribute")
  self._attributes = self._attributes or {}
  self._attributes[key] = value
end
function FrameMethods:GetAttribute(key) return self._attributes and self._attributes[key] end

local function NewObject(kind, name, parent)
  local object = setmetatable({
    _kind = kind, _name = name, _parent = parent,
    _events = {}, _scripts = {}, _shown = true,
  }, FrameMethods)
  return object
end

function FrameMethods:CreateFontString(name)
  return NewObject("FontString", name, self)
end
WoW.textureCount = 0
function FrameMethods:CreateTexture(name)
  WoW.textureCount = WoW.textureCount + 1
  return NewObject("Texture", name, self)
end

function CreateFrame(kind, name, parent, template)
  local frame = NewObject(kind, name, parent)
  frame._template = template
  if template and template:find("UIPanelCloseButton") then
    frame._scripts.OnClick = function(self) self:GetParent():Hide() end
  end
  WoW.frames[#WoW.frames + 1] = frame
  if name then _G[name] = frame end
  return frame
end

function WoW.FireEvent(event, ...)
  for _, frame in ipairs(WoW.frames) do
    if frame._events[event] and frame._scripts.OnEvent then
      frame._scripts.OnEvent(frame, event, ...)
    end
  end
end

UIParent = NewObject("Frame", "UIParent")
UISpecialFrames = {}
DEFAULT_CHAT_FRAME = {
  AddMessage = function(_, message)
    WoW.chat[#WoW.chat + 1] = Strip(message)
    if WoW.echo then print(Strip(message)) end
  end,
}
BackdropTemplateMixin = {}
-- Tooltips: lines are stored as TextLeftN font strings like the real ones.
local function NewTooltip(name)
  local tooltip = NewObject("GameTooltip", name, UIParent)
  tooltip._lines = 0
  function tooltip:NumLines() return self._lines end
  function tooltip:AddLine(text)
    self._lines = self._lines + 1
    local fontString = _G[name .. "TextLeft" .. self._lines] or NewObject("FontString")
    fontString._text = text
    _G[name .. "TextLeft" .. self._lines] = fontString
  end
  function tooltip:AddDoubleLine(left, right)
    self:AddLine(tostring(left) .. " | " .. tostring(right))
  end
  function tooltip:ClearLines()
    for i = 1, self._lines do _G[name .. "TextLeft" .. i]._text = nil end
    self._lines = 0
    self._link = nil
  end
  function tooltip:GetItem() return self._link and "name", self._link end
  function tooltip:GetOwner() return self._owner end
  return tooltip
end
GameTooltip = NewTooltip("GameTooltip")
ItemRefTooltip = NewTooltip("ItemRefTooltip")

-- Shows an item in a tooltip like hovering it would, returns the Pathwise line.
function WoW.HoverItem(itemID, tooltip, owner)
  tooltip = tooltip or GameTooltip
  tooltip:ClearLines()
  tooltip._owner = owner
  tooltip._link = WoW.ItemLink(itemID)
  tooltip:AddLine(WoW.items[itemID].name)
  if tooltip._scripts.OnTooltipSetItem then
    tooltip._scripts.OnTooltipSetItem(tooltip)
  end
  for i = 1, tooltip._lines do
    local text = _G[tooltip:GetName() .. "TextLeft" .. i]._text
    if text and text:find("Pathwise: ", 1, true) then
      return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
    end
  end
end
time = os.time
WoW.now = 1000
function GetTime() return WoW.now end
WoW.errors = {}
function geterrorhandler()
  return function(err) WoW.errors[#WoW.errors + 1] = err end
end

-- All text lines of a tooltip (color codes stripped).
function WoW.TooltipLines(tooltip)
  local lines = {}
  for i = 1, tooltip._lines do
    local text = _G[tooltip:GetName() .. "TextLeft" .. i]._text
    lines[#lines + 1] = text and (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) or ""
  end
  return lines
end

-- Minimap: 140 px wide, centered at (1000, 700) on screen, scale 1.
Minimap = NewObject("Frame", "Minimap", UIParent)
Minimap._width = 140
function Minimap:GetCenter() return 1000, 700 end
function Minimap:GetEffectiveScale() return 1 end
WoW.mouse = { 1000, 700 }
function GetCursorPosition() return WoW.mouse[1], WoW.mouse[2] end

MerchantFrame = NewObject("Frame", "MerchantFrame", UIParent)
MerchantFrame._shown = false

---------------------------------------------------------------------------
-- Timers
---------------------------------------------------------------------------

WoW.tickers = {}
-- The flight map's "fly there" (hooked by Pathwise's flight timer).
function TakeTaxiNode(index) WoW.takenTaxiNode = index end
C_Timer = {
  After = function(seconds, fn)
    WoW.timers[#WoW.timers + 1] = fn
  end,
  -- Tickers don't run by themselves in tests; WoW.RunTickers runs each once.
  NewTicker = function(seconds, fn)
    WoW.tickers[#WoW.tickers + 1] = fn
  end,
}

function WoW.RunTickers()
  for _, fn in ipairs(WoW.tickers) do fn() end
  WoW.RunTimers()
end

function WoW.RunTimers()
  while #WoW.timers > 0 do
    local fn = table.remove(WoW.timers, 1)
    fn()
  end
end

---------------------------------------------------------------------------
-- Game API (reads WoW.state)
---------------------------------------------------------------------------

local S = WoW.state

function GetBuildInfo() return "1.15.9", "99999", "Jan 1 2026", 11509 end
C_AddOns = {
  GetAddOnMetadata = function(_, field)
    if field == "Version" then return "0.1.0-test" end
  end,
}
function InCombatLockdown() return S.inCombat end
WoW.bagCounts = {} -- [itemID] = count, for GetItemCount
function GetItemCount(itemID) return WoW.bagCounts[itemID] or 0 end
function UnitAffectingCombat() return S.inCombat end

function UnitName(unit)
  if unit == "npc" then return S.npcName end
  if unit == "pet" then return S.pet and S.pet.name end
  if unit == "target" then return S.targetName end
  return S.name
end
function UnitIsDead(unit) return unit == "target" and S.targetDead == true end
function UnitExists(unit)
  if unit == "npc" then return S.npcName ~= nil end
  if unit == "pet" then return S.pet ~= nil end
  if unit == "target" then return S.targetName ~= nil end
  return true
end

-- Ammo: the ammo slot entry's .count is the total in bags.
function GetInventoryItemCount(_, slot)
  local item = S.inventory[slot]
  return item and (item.count or 1) or 0
end

-- Pet: S.pet = { name, happiness, foods = { ... } } or nil
function HasPetUI() return S.pet ~= nil, S.pet ~= nil end
function GetPetHappiness() return S.pet and S.pet.happiness end
function GetPetFoodTypes() return unpack(S.pet and S.pet.foods or {}) end

-- Macros
WoW.macros = {} -- list of { name, icon, body, perCharacter }
WoW.cursor = nil
MAX_CHARACTER_MACROS = 18
function GetMacroIndexByName(name)
  for i, macro in ipairs(WoW.macros) do
    if macro.name == name then return i end
  end
  return 0
end
function GetNumMacros()
  local general, character = 0, 0
  for _, macro in ipairs(WoW.macros) do
    if macro.perCharacter then character = character + 1 else general = general + 1 end
  end
  return general, character
end
function CreateMacro(name, icon, body, perCharacter)
  if S.inCombat then error("CreateMacro in combat") end
  WoW.macros[#WoW.macros + 1] = { name = name, icon = icon, body = body, perCharacter = perCharacter }
  return #WoW.macros
end
function EditMacro(index, name, icon, body)
  if S.inCombat then error("EditMacro in combat") end
  local macro = WoW.macros[index]
  macro.name, macro.icon, macro.body = name, icon, body
end
function PickupMacro(index) WoW.cursor = WoW.macros[index] end
function GetRealmName() return S.realm end
function UnitClass() return S.class[1], S.class[2], S.class[3] end
function UnitRace() return S.race[1], S.race[2], S.race[3] end
function UnitFactionGroup() return S.faction[1], S.faction[2] end
function UnitLevel() return S.level end
function UnitXP() return S.xp end
function UnitXPMax() return S.xpMax end
function GetXPExhaustion() return S.rested end
function GetMaxPlayerLevel() return 60 end

INVSLOT_AMMO = 0
function GetInventoryItemID(_, slot)
  local item = S.inventory[slot]
  return item and item.id
end
-- Item database for GetItemInfo / GetItemStats. Inventory entries refer to
-- these by id. Fields: name, quality, minLevel, equipLoc, classID, subclassID,
-- sell, stats.
WoW.items = {
  [2504] = { name = "Worn Shortbow", equipLoc = "INVTYPE_RANGED", classID = 2, subclassID = 2,
             stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 2.5 } },
  [2092] = { name = "Worn Dagger", equipLoc = "INVTYPE_WEAPON", classID = 2, subclassID = 15,
             stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 1.6 } },
  [2512] = { name = "Rough Arrow", equipLoc = "INVTYPE_AMMO", classID = 6, subclassID = 2, stats = {} },
  [6123] = { name = "Novice's Robe", equipLoc = "INVTYPE_ROBE", classID = 4, subclassID = 1, stats = {} },
  [12345] = { name = "Uncached Axe", equipLoc = "INVTYPE_WEAPON", classID = 2, subclassID = 0,
              stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 2.0 } },
  -- Your screenshot: only armor apart.
  [9040] = { name = "Frayed Cloak", equipLoc = "INVTYPE_CLOAK", classID = 4, subclassID = 1, stats = { RESISTANCE0_NAME = 5 } },
  [9041] = { name = "Worn Hide Cloak", equipLoc = "INVTYPE_CLOAK", classID = 4, subclassID = 1, stats = { RESISTANCE0_NAME = 9 } },
  [9042] = { name = "Another Frayed Cloak", equipLoc = "INVTYPE_CLOAK", classID = 4, subclassID = 1, stats = { RESISTANCE0_NAME = 5 } },
  [148] = { name = "Rugged Trapper's Boots", equipLoc = "INVTYPE_FEET", classID = 4, subclassID = 2, stats = {} },
  [2309] = { name = "Ragged Leather Boots", equipLoc = "INVTYPE_FEET", classID = 4, subclassID = 2,
             stats = { RESISTANCE0_NAME = 16 } },
  [9001] = { name = "Agile Boots", equipLoc = "INVTYPE_FEET", classID = 4, subclassID = 2,
             stats = { RESISTANCE0_NAME = 20, ITEM_MOD_AGILITY_SHORT = 2 } },
  [9002] = { name = "Flimsy Boots", equipLoc = "INVTYPE_FEET", classID = 4, subclassID = 1,
             stats = { RESISTANCE0_NAME = 10, ITEM_MOD_AGILITY_SHORT = 2 } },
  [9003] = { name = "Chain Vest", equipLoc = "INVTYPE_CHEST", classID = 4, subclassID = 3, minLevel = 15,
             stats = { RESISTANCE0_NAME = 80 } },
  [9004] = { name = "Plate Helm", equipLoc = "INVTYPE_HEAD", classID = 4, subclassID = 4, sell = 50,
             stats = { RESISTANCE0_NAME = 200 } },
  [9005] = { name = "Heavy Mace", equipLoc = "INVTYPE_WEAPON", classID = 2, subclassID = 4, sell = 120,
             stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 9 } },
  [9006] = { name = "Hunting Bow", equipLoc = "INVTYPE_RANGED", classID = 2, subclassID = 2, minLevel = 8,
             stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 5.0, ITEM_MOD_AGILITY_SHORT = 1 } },
  [9030] = { name = "Bow Five Levels Up", equipLoc = "INVTYPE_RANGED", classID = 2, subclassID = 2, minLevel = 10,
             stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 5.0 } },
  [9031] = { name = "Bow Six Levels Up", equipLoc = "INVTYPE_RANGED", classID = 2, subclassID = 2, minLevel = 11,
             stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 5.0 } },
  [9007] = { name = "Ring of Agility", equipLoc = "INVTYPE_FINGER", classID = 4, subclassID = 0,
             stats = { ITEM_MOD_AGILITY_SHORT = 3 } },
  [9008] = { name = "Ring of Stamina", equipLoc = "INVTYPE_FINGER", classID = 4, subclassID = 0,
             stats = { ITEM_MOD_STAMINA_SHORT = 3 } },
  [9009] = { name = "Ring of Spirit", equipLoc = "INVTYPE_FINGER", classID = 4, subclassID = 0,
             stats = { ITEM_MOD_SPIRIT_SHORT = 2 } },
  [9010] = { name = "Big Axe", equipLoc = "INVTYPE_2HWEAPON", classID = 2, subclassID = 1,
             stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6, ITEM_MOD_AGILITY_SHORT = 4 } },
  [9012] = { name = "Quest Token", equipLoc = "", classID = 12, subclassID = 0, sell = 0, stats = {} },
  [9013] = { name = "Thistlewood Staff", equipLoc = "INVTYPE_2HWEAPON", classID = 2, subclassID = 10,
              stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 4, ITEM_MOD_AGILITY_SHORT = 2 } },
  [9014] = { name = "Thistlewood Maul", equipLoc = "INVTYPE_2HWEAPON", classID = 2, subclassID = 5, sell = 512,
              stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 4 } },
  [9015] = { name = "Thistlewood Dagger", equipLoc = "INVTYPE_WEAPON", classID = 2, subclassID = 15,
              stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 2.5 } },
  [9016] = { name = "Thistlewood Blade", equipLoc = "INVTYPE_WEAPON", classID = 2, subclassID = 7,
              stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 2.6 } },
  [9017] = { name = "Tough Jerky", equipLoc = "", classID = 0, subclassID = 0, sell = 6, stats = {} },
  [9018] = { name = "Refreshing Spring Water", equipLoc = "", classID = 0, subclassID = 0, sell = 6, stats = {} },
  [9011] = { name = "Sharp Dagger", equipLoc = "INVTYPE_WEAPON", classID = 2, subclassID = 15,
             stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 3, ITEM_MOD_AGILITY_SHORT = 1 } },
}

function WoW.ItemLink(itemID)
  local item = WoW.items[itemID]
  return string.format("|cffffffff|Hitem:%d::::::::1:::::::|h[%s]|h|r", itemID, item and item.name or "?")
end

WoW.uncachedItems = {} -- [itemID] = true: GetItemInfo returns nil

local function IsUncached(itemID)
  if WoW.uncachedItems[itemID] then return true end
  for _, item in pairs(S.inventory) do
    if item.id == itemID and item.uncached then return true end
  end
  return false
end

-- Like the real client, the ammo slot (0) never returns a link.
function GetInventoryItemLink(_, slot)
  local item = S.inventory[slot]
  if not item or item.uncached or slot == 0 then return nil end
  return WoW.ItemLink(item.id)
end

local function ItemIDOf(item)
  if type(item) == "number" then return item end
  return tonumber(tostring(item):match("item:(%d+)"))
end

function GetItemInfo(item)
  local itemID = ItemIDOf(item)
  local data = WoW.items[itemID]
  if not data or IsUncached(itemID) then return nil end
  return data.name, WoW.ItemLink(itemID), data.quality or 1, 5, data.minLevel or 0, "Type", "SubType", 1,
    data.equipLoc, "icon", data.sell or 1, data.classID, data.subclassID
end

function GetItemStats(link)
  local data = WoW.items[ItemIDOf(link)]
  if not data then return nil end
  local copy = {}
  for k, v in pairs(data.stats) do copy[k] = v end
  return copy
end

function GetNumTalentTabs() return #S.talentTabs end
function GetTalentTabInfo(tab)
  local t = S.talentTabs[tab]
  local spent = 0
  for _, talent in ipairs(t.talents) do spent = spent + talent[4] end
  return t.name, "icon", spent, "file"
end
function GetNumTalents(tab) return #S.talentTabs[tab].talents end
function GetTalentInfo(tab, index)
  local talent = S.talentTabs[tab].talents[index]
  return talent[1], "icon", talent[2], talent[3], talent[4], talent[5], false, true
end
function UnitCharacterPoints()
  local spent = 0
  for _, tab in ipairs(S.talentTabs) do
    for _, talent in ipairs(tab.talents) do spent = spent + talent[4] end
  end
  return math.max(0, S.level - 9 - spent), 0
end

function WoW.SetTalentRank(tab, index, rank)
  S.talentTabs[tab].talents[index][4] = rank
end

function GetNumSkillLines() return #S.skills end
function GetSkillLineInfo(i)
  local s = S.skills[i]
  -- name, isHeader, isExpanded, rank, tempPoints, modifier, maxRank, isAbandonable
  return s[1], s[2], s[3], s[4] or 0, 0, 0, s[5] or 0, s[1] == "Skinning"
end

function GetRealZoneText() return S.zone end
function GetSubZoneText() return S.subZone end
-- Maps: world rectangles in yards (top > bottom, left > right).
WoW.mapRects = {
  [1438] = { continent = 1, top = 10000, left = 12000, bottom = 7000, right = 9000 }, -- Teldrassil
  [1439] = { continent = 1, top = 7000, left = 12000, bottom = 3000, right = 8000 },  -- Darkshore
  -- Kalimdor (the continent map, what flight maps show): 20000 x 20000 yd
  [1414] = { continent = 1, top = 12000, left = 14000, bottom = -8000, right = -6000 },
  -- Darnassus: Teldrassil x 0.20-0.40, y 0.25-0.55
  [1457] = { continent = 1, top = 9250, left = 11400, bottom = 8350, right = 10800 },
  [1429] = { continent = 0, top = 1000, left = 1000, bottom = 0, right = 0 },          -- Elwynn
  -- More of a made-up Kalimdor and Eastern Kingdoms, for boats and zeppelins.
  [1411] = { continent = 1, top = 0, left = 0, bottom = -4000, right = -3000 },        -- Durotar
  [1413] = { continent = 1, top = 0, left = 4000, bottom = -6000, right = 0 },         -- the Barrens
  [1444] = { continent = 1, top = -2000, left = 9000, bottom = -7000, right = 4000 },  -- Feralas
  [1445] = { continent = 1, top = -6000, left = 2000, bottom = -9000, right = -1000 }, -- Dustwallow Marsh
  [1415] = { continent = 0, top = 10000, left = 6000, bottom = -8000, right = -6000 }, -- Eastern Kingdoms
  [1420] = { continent = 0, top = 9000, left = 2000, bottom = 6000, right = -1000 },   -- Tirisfal Glades
  [1437] = { continent = 0, top = 4000, left = 2000, bottom = 1500, right = -1000 },   -- Wetlands
  [1434] = { continent = 0, top = -1000, left = 2000, bottom = -6000, right = -1000 }, -- Stranglethorn Vale
}
S.mapX, S.mapY, S.facing = 0.5, 0.5, 0

local function Vector(x, y)
  return { x = x, y = y, GetXY = function(self) return self.x, self.y end }
end
CreateVector2D = Vector
C_Map = {
  GetBestMapForUnit = function() return S.mapID end,
  GetPlayerMapPosition = function(mapID)
    if S.mapX == nil then return nil end
    return Vector(S.mapX, S.mapY)
  end,
  GetWorldPosFromMapPos = function(mapID, pos)
    local r = WoW.mapRects[mapID]
    if not r then return nil end
    return r.continent, Vector(r.top - pos.y * (r.top - r.bottom), r.left - pos.x * (r.left - r.right))
  end,
  GetMapInfo = function(mapID) return { name = "Map " .. mapID } end,
}
function GetPlayerFacing() return S.facing end

---------------------------------------------------------------------------
-- Quest turn-in
---------------------------------------------------------------------------

WoW.questChoices = {} -- item IDs offered as reward choices

function GetNumQuestChoices() return #WoW.questChoices end
function GetQuestItemLink(kind, index)
  local itemID = WoW.questChoices[index]
  if kind ~= "choice" or not itemID or WoW.uncachedItems[itemID] then return nil end
  return WoW.ItemLink(itemID)
end
function GetQuestItemInfo(kind, index)
  local itemID = WoW.questChoices[index]
  local item = itemID and WoW.items[itemID]
  return item and item.name, "icon", 1, 1, true
end

-- Reward buttons as the QuestInfo system builds them.
function WoW.SetupRewardButtons(count)
  QuestInfoRewardsFrame = NewObject("Frame", "QuestInfoRewardsFrame", UIParent)
  QuestInfoRewardsFrame.RewardButtons = {}
  for i = 1, count do
    local button = NewObject("Button", "QuestInfoRewardsFrameQuestInfoItem" .. i, QuestInfoRewardsFrame)
    button.type = "choice"
    button:SetID(i)
    QuestInfoRewardsFrame.RewardButtons[i] = button
  end
end

---------------------------------------------------------------------------
-- Quest log
---------------------------------------------------------------------------

-- Entries: { header = true, title, collapsed } or
-- { title, level, group, complete (1 / -1 / nil), questID, objectives = { { text, finished } } }
WoW.questLog = {}

function GetNumQuestLogEntries() return #WoW.questLog end
function GetQuestLogTitle(i)
  local e = WoW.questLog[i]
  if not e then return nil end
  if e.header then return e.title, 0, 0, true, e.collapsed or false end
  return e.title, e.level, e.group or 0, false, false, e.complete, 0, e.questID
end
-- Timed quests: an entry's `timer` (seconds left), as the game's quest timer
-- list gives it.
function GetQuestTimers()
  local timers = {}
  for _, e in ipairs(WoW.questLog) do
    if e.timer then timers[#timers + 1] = e.timer end
  end
  return unpack(timers)
end
function GetQuestIndexForTimer(n)
  local count = 0
  for i, e in ipairs(WoW.questLog) do
    if e.timer then
      count = count + 1
      if count == n then return i end
    end
  end
end
function GetNumQuestLeaderBoards(i)
  local e = WoW.questLog[i]
  return e and e.objectives and #e.objectives or 0
end
function GetQuestLogLeaderBoard(j, i)
  local o = WoW.questLog[i].objectives[j]
  return o.text, o.type or "monster", o.finished
end

---------------------------------------------------------------------------
-- Spells and spellbook
---------------------------------------------------------------------------

WoW.knownSpells = {} -- [spellID] = true
WoW.spellNames = {}  -- [spellID] = name; filled from the addon's data after loading

-- Weapon/armor skills the test hunter has learned (kept separate so tests
-- can reset WoW.knownSpells without losing them).
WoW.skills = {
  [264] = true,  -- Bows
  [1180] = true, -- Daggers
  [196] = true,  -- One-Handed Axes
  [197] = true,  -- Two-Handed Axes
  [9078] = true, -- Cloth
  [9077] = true, -- Leather
}
function IsSpellKnown(id) return WoW.knownSpells[id] == true or WoW.skills[id] == true end
function IsPlayerSpell(id) return IsSpellKnown(id) end
WoW.spellNames[227] = "Staves"
WoW.spellNames[201] = "One-Handed Swords"
WoW.spellNames[8737] = "Mail"
function GetSpellInfo(id)
  local name = WoW.spellNames[id]
  if not name then return nil end
  return name, nil, "icon" .. id
end
function GetSpellSubtext() return nil end
-- Spells the game doesn't have (WoW Forever removed some Classic ranks).
WoW.removedSpells = {}
C_Spell = { DoesSpellExist = function(id) return not WoW.removedSpells[id] end }

function hooksecurefunc(a, b, c)
  local tbl, name, fn = a, b, c
  if type(a) == "string" then tbl, name, fn = _G, a, b end
  local original = tbl[name]
  tbl[name] = function(...)
    local results = { original(...) }
    fn(...)
    return unpack(results)
  end
end

SpellBookFrame = CreateFrame("Frame", "SpellBookFrame", UIParent)
SpellBookFrame._shown = false
function SpellBookFrame:UpdateSkillLineTabs() end
for i = 1, 4 do
  CreateFrame("CheckButton", "SpellBookSkillLineTab" .. i, SpellBookFrame)
end

---------------------------------------------------------------------------
-- Addon loading
---------------------------------------------------------------------------

SlashCmdList = {}

function WoW.LoadAddon(tocPath, addonName)
  local namespace = {}
  local dir = tocPath:match("^(.*)/[^/]*$") or "."
  for line in io.lines(tocPath) do
    line = line:gsub("\r", "")
    if line ~= "" and not line:match("^#") then
      local path = dir .. "/" .. line:gsub("\\", "/")
      local chunk = assert(loadfile(path))
      chunk(addonName, namespace)
    end
  end
  return namespace
end

function WoW.Slash(message)
  SlashCmdList.PATHWISE(message)
end

return WoW
