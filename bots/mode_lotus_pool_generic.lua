-- mode_lotus_pool_generic.lua : original Paradox code. Collect healing lotuses (BOT_MODE_LOTUS_POOL).
-- NOTE: lotus entity name/location should be verified in-game; this fails safe if none found.
local Fu=require(GetScriptDirectory().."/FuncLib/func_utils")
local bot=GetBot()
local function findLotus()
    local best,bd=nil,1e9
    local lists={UNIT_LIST_ALLIED_BUILDINGS,UNIT_LIST_ALLIED_CREEPS}
    for _,list in ipairs(lists) do
        local ok,units=pcall(GetUnitList,list)
        if ok and units then
            for _,u in pairs(units) do
                local okn,name=pcall(function() return u:GetUnitName() end)
                if okn and name and string.find(string.lower(name),"lotus",1,true) then
                    local okp,loc=pcall(function() return u:GetLocation() end)
                    if okp and loc then
                        local d=GetUnitToLocationDistance(bot,loc)
                        if d<bd then bd=d; best=loc end
                    end
                end
            end
        end
    end
    return best,bd
end
function GetDesire()
    if DotaTime()<=0 then return 0 end
    local okc,c=pcall(require,GetScriptDirectory()..'/Customize/general')
    if okc and c and c.Paradox and c.Paradox.Enabled==false then return 0 end
    if ShouldSkipBotThink(bot) then return 0 end
    if Fu.IsInTeamFight(bot,1200) then return 0 end
    local hp=Fu.GetHP(bot); local mp=Fu.GetMP(bot)
    if hp>0.55 and mp>0.45 then return 0 end
    local loc,d=findLotus()
    if loc==nil or d>4000 then return 0 end
    return RemapValClamped(0.6-(hp*0.3),0,1,BOT_MODE_DESIRE_NONE,BOT_MODE_DESIRE_MODERATE)
end
function Think()
    local loc=findLotus()
    if loc then bot:Action_MoveToLocation(loc) end
end
