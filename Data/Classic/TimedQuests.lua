local addonName, Pathwise = ...

-- Timed quests: [questID] = the time allowed, in seconds. The game says a
-- quest is timed only once it's taken (its timer, Platform.AddQuestTimers);
-- before that, Pathwise knows it from here and from what it has seen
-- (Pathwise.db.timedQuests, learned by every character on the account).
-- Core/QuestAdvisor.lua suggests picking one up only when nothing else is
-- left around it, never takes it automatically, and once it's taken puts it
-- before everything else.
--
-- Sources: the quests' own objective text in QuestieDB (classicQuestDB),
-- which gives the time.
Pathwise.Data.TimedQuests = {
  [257] = 900,   -- A Hunter's Boast (Loch Modan): "within 15 minutes"
  [258] = 720,   -- A Hunter's Challenge (Loch Modan): "within 12 minutes"
  [3364] = 300,  -- Scalding Mornbrew Delivery (Dun Morogh): "in five minutes"
  [3843] = 3600, -- The Newest Member of the Family (Feralas to the Hinterlands): "1 hour"
  [6022] = 600,  -- To Kill With Purpose (Eastern Plaguelands): "in under 10 minutes"
}
