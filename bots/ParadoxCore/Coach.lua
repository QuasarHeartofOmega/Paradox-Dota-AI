-- ParadoxCore/Coach.lua : original Paradox code. !coach hints with situation analysis.
local Fu=require(GetScriptDirectory().."/FuncLib/func_utils")
local Co={}
local enabled={}
local lastAdvice=0
-- GetTeamMember takes a 1-based team index, NOT a playerID. Convert playerID -> index.
local function HeroByPlayerID(pid)
    local ids=GetTeamPlayers(GetTeam())
    for i=1,#ids do if ids[i]==pid then return GetTeamMember(i) end end
    return nil
end
function Co.Toggle(playerId)
    enabled[playerId]=not enabled[playerId]
    return enabled[playerId]
end
function Co.IsEnabled(playerId) return enabled[playerId]==true end
local function advice(hero)
    local t=DotaTime()
    local hp=Fu.GetHP(hero)
    local nw=hero:GetNetWorth()
    local lvl=hero:GetLevel()
    if hp<0.3 then return "Низкий HP — отойди и полечись / Low HP, back off and heal." end
    if not Fu.HasItem(hero,"item_tpscroll") then return "Купи TP / Buy a Town Portal Scroll." end
    if t<10*60 then
        if hero:GetLastHits()< (t/60)*4 then return "Добивай крипов (last hits) / Focus on last hits." end
        if hp<0.6 then return "Не лезь под башню, держи линию / Don't dive, hold the lane." end
        return "Фарми линию и купи реген / Farm the lane and buy regen."
    elseif t<25*60 then
        if not Fu.HasItem(hero,"item_black_king_bar") and nw>4000 then return "Собери BKB / Build Black King Bar." end
        return "Ставь варды, пушь линию, смотри Рошана / Ward, push, watch Roshan."
    else
        if not Fu.HasItem(hero,"item_black_king_bar") then return "Нужен BKB перед дракой / You need BKB before fighting." end
        return "Группуйся, Рошан, затем заход на хайграунд / Group, Roshan, then high ground."
    end
end
function Co.Think()
    if DotaTime()-lastAdvice<20 then return end
    local any=false
    for pid,on in pairs(enabled) do if on then any=true end end
    if not any then return end
    lastAdvice=DotaTime()
    for pid,on in pairs(enabled) do
        if on then
            local hero=HeroByPlayerID(pid)
            if hero and not hero:IsNull() and hero:IsAlive() then
                local ok,msg=pcall(advice,hero)
                if ok and msg then
                    local bot=GetBot()
                    if bot then pcall(function() bot:ActionImmediate_Chat("[Coach] "..msg,true) end) end
                end
            end
        end
    end
end
return Co
