-- ParadoxCore/Macro.lua : original Paradox code. Difficulty/aggression + farm/push coordination.
local D=require(GetScriptDirectory().."/ParadoxCore/Difficulty")
local Fu=require(GetScriptDirectory().."/FuncLib/func_utils")
local M={}
function M.Factor()
    local d=D.Get()
    if d>=(DOTA_BOT_DIFFICULTY_UNFAIR or 4) then return 1.35 end
    if d==(DOTA_BOT_DIFFICULTY_HARD or 3) then return 1.12 end
    if d==(DOTA_BOT_DIFFICULTY_MEDIUM or 2) then return 1.0 end
    return 0.85
end
-- Cores (pos1-3) prefer farming over early grouping; supports still roam. Unfair cores group aggressively.
function M.SuppressRoam(bot)
    if bot==nil or not bot:IsAlive() then return false end
    local ok,pos=pcall(function() return Fu.Role.GetPosition(bot) end)
    if not ok or pos==nil or pos>3 then return false end
    if D.Get()>=(DOTA_BOT_DIFFICULTY_UNFAIR or 4) then return false end
    if bot:GetLevel()>=18 then return false end
    local okS,SS=pcall(require,GetScriptDirectory()..'/FuncLib/systems/six_slots')
    if okS and SS and SS.IsSixSlotted(bot) then return false end
    if DotaTime()<8*60 and not Fu.IsInTeamFight(bot,1200) then return true end
    return false
end
function M.PushBoost() return 1.25 end
return M
