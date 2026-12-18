-- ParadoxCore/Think.lua : original Paradox code. Per-bot coordinator (throttled).
local Fu=require(GetScriptDirectory().."/FuncLib/func_utils")
local Cm=require(GetScriptDirectory().."/ParadoxCore/Comms")
local Co=require(GetScriptDirectory().."/ParadoxCore/Coach")
local Sp=require(GetScriptDirectory().."/ParadoxCore/Speech")
local J=require(GetScriptDirectory().."/ParadoxCore/Jungle")
local T={}
local last={}
local lastComment={}
function T.Run(bot)
    if bot==nil or not bot:IsAlive() then return end
    if DotaTime()<=0 then return end
    local id=bot:GetPlayerID(); local now=DotaTime()
    if last[id] and now-last[id]<1.0 then return end
    last[id]=now
    pcall(function() Cm.RespondThink(bot) end)
    pcall(function() Co.Think() end)
    pcall(function() J.Prune() end)
    -- auto gank request when an enemy is killable nearby
    pcall(function()
        local en=Fu.GetNearbyHeroes(bot,1200,true,BOT_MODE_NONE) or {}
        for _,e in ipairs(en) do
            if Fu.IsValidHero(e) and Fu.GetHP(e)<0.35 and Fu.GetHP(bot)>0.5 then
                Cm.RequestGank(bot,e); break
            end
        end
    end)
    -- natural action commentary on mode change
    pcall(function()
        local mode=bot:GetActiveMode()
        if lastComment[id]~=mode and now-(lastComment[id.."_t"] or 0)>15 then
            lastComment[id]=mode; lastComment[id.."_t"]=now
            local map={[BOT_MODE_FARM]="farm",[BOT_MODE_PUSH_TOWER_TOP]="push",[BOT_MODE_PUSH_TOWER_MID]="push",[BOT_MODE_PUSH_TOWER_BOT]="push",[BOT_MODE_ROSHAN]="roshan",[BOT_MODE_LOTUS_POOL]="lotus"}
            local act=map[mode]
            if act then
                local lang=(Fu.Customize and Fu.Customize.Localization) or "en"
                local line=Sp.CommentAction(bot,act,lang)
                if line then bot:ActionImmediate_Chat(line,true) end
            end
        end
    end)
end
return T
