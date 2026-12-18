-- ParadoxCore/ParadoxCore.lua : original Paradox aggregator.
return {
    Difficulty  = require(GetScriptDirectory().."/ParadoxCore/Difficulty"),
    Humanize    = require(GetScriptDirectory().."/ParadoxCore/Humanize"),
    KeywordChat = require(GetScriptDirectory().."/ParadoxCore/KeywordChat"),
    Settings    = require(GetScriptDirectory().."/ParadoxCore/Settings"),
}
