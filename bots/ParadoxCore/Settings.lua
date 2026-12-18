-- ParadoxCore/Settings.lua : original Paradox code. Slim fair-play settings (no bonuses, no HTTP).
local D = require(GetScriptDirectory().."/ParadoxCore/Difficulty")
local Settings = {}
Settings.Difficulty = D.Get()
Settings.Humanize = true
Settings.KeywordChat = true
Settings.TrashTalkLevel = 1
Settings.Localization = "en"
Settings.ThinkLess = 1
return Settings
