-- ParadoxCore/Teamfight.lua : original Paradox code.
-- In teamfights bots must press their buttons. When the cautious per-hero logic
-- declines to cast, fire a ready offensive ability on an enemy hero instead of idling.
local T={}
local last={}
local function pickTarget(Fu,en)
    local best,score=nil,-1
    for _,e in ipairs(en) do
        if Fu.IsValidHero(e) and e:IsAlive() and not e:IsIllusion() and Fu.CanCastOnNonMagicImmune(e) then
            local hp=Fu.GetHP(e)
            local sc=(1-hp)*10000+(e:GetLevel() or 1)*100
            if sc>score then score=sc; best=e end
        end
    end
    return best
end
function T.Run(bot)
    if bot==nil or not bot:IsAlive() or bot:IsIllusion() then return end
    local ok,Fu=pcall(require,GetScriptDirectory()..'/FuncLib/func_utils')
    if not ok or not Fu then return end
    if Fu.CanNotUseAbility(bot) then return end
    local en=Fu.GetNearbyHeroes(bot,1200,true,BOT_MODE_NONE) or {}
    if #en==0 then return end
    local al=Fu.GetNearbyHeroes(bot,1200,false,BOT_MODE_NONE) or {}
    if not (#en>=2 or (#al>=2 and #en>=1)) then return end
    local id=bot:GetPlayerID(); local now=DotaTime()
    if last[id] and now-last[id]<0.3 then return end
    local target=pickTarget(Fu,en)
    if target==nil then return end
    for slot=0,5 do
        local ab=bot:GetAbilityInSlot(slot)
        if ab~=nil and not ab:IsNull() and ab:IsTrained() and ab:IsFullyCastable()
           and not ab:IsHidden() and not ab:IsPassive() and not ab:IsTalent() and not ab:IsToggle() then
            local isUlt=ab:IsUltimate()
            if (not isUlt) or #en>=2 or Fu.GetHP(target)<0.5 then
                local r=ab:GetCastRange()
                if r==0 then
                    bot:ActionQueue_UseAbility(ab); last[id]=now; return
                elseif Fu.IsInRange(target,bot,r+150) then
                    bot:ActionQueue_UseAbilityOnEntity(ab,target); last[id]=now; return
                end
            end
        end
    end
end
return T
