-- ParadoxCore/Macro.lua : original Paradox code. Difficulty/aggression tuning.
local D=require(GetScriptDirectory().."/ParadoxCore/Difficulty")
local M={}
-- Unfair bots are more decisive/aggressive; Easy less. Multiplies mode desires.
function M.Factor()
    local d=D.Get()
    if d>=(DOTA_BOT_DIFFICULTY_UNFAIR or 4) then return 1.18 end
    if d==(DOTA_BOT_DIFFICULTY_HARD or 3) then return 1.05 end
    if d==(DOTA_BOT_DIFFICULTY_MEDIUM or 2) then return 1.0 end
    return 0.9
end
return M
