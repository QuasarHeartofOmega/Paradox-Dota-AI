-- BotsLib/hero_bex.lua : original Paradox code.
-- Bex & Bogg (npc_dota_hero_bex) : ranged INT disabler/initiator/support.
-- Kit source: official Dota 2 datafeed (hero_id 150). Madness innate; Cosmic Horrors (Q),
-- Eldritch Grasp (W), Shriek of Shuggoth (E), The Howling Mass (R).
local a={}
local b=GetBot()
local c=require(GetScriptDirectory()..'/FuncLib/func_utils')
local d=require(GetScriptDirectory()..'/FuncLib/systems/ability_context')
local f=c.Skill.GetTalentList(b)
local g=c.Skill.GetAbilityList(b)
local h=c.Item.GetRoleItemsBuyList(b)
local i={['t25']={0,10},['t20']={0,10},['t15']={10,0},['t10']={10,0}}
local j={{1,2,1,3,1,6,1,2,2,2,6,3,3,3,6}}
local k=c.Skill.GetRandomBuild(j)
local l=c.Skill.GetTalentBuild(i)
local m={}
m['pos_5']={"item_tango","item_double_branches","item_blood_grenade","item_magic_wand","item_arcane_boots","item_glimmer_cape","item_force_staff","item_aghanims_shard","item_ultimate_scepter","item_pipe","item_shivas_guard","item_octarine_core","item_refresher","item_ultimate_scepter_2","item_moon_shard"}
m['pos_4']={"item_tango","item_double_branches","item_blood_grenade","item_magic_wand","item_arcane_boots","item_blink","item_glimmer_cape","item_guardian_greaves","item_aghanims_shard","item_force_staff","item_ultimate_scepter","item_shivas_guard","item_octarine_core","item_ultimate_scepter_2","item_moon_shard"}
m['pos_3']={"item_tango","item_double_branches","item_magic_wand","item_arcane_boots","item_blink","item_pipe","item_crimson_guard","item_aghanims_shard","item_ultimate_scepter","item_shivas_guard","item_heart","item_octarine_core","item_refresher","item_ultimate_scepter_2","item_moon_shard"}
m['pos_2']={"item_tango","item_double_branches","item_faerie_fire","item_null_talisman","item_arcane_boots","item_blink","item_kaya","item_veil_of_discord","item_aghanims_shard","item_ultimate_scepter","item_kaya_and_sange","item_shivas_guard","item_sheepstick","item_octarine_core","item_refresher","item_ultimate_scepter_2","item_moon_shard"}
m['pos_1']={"item_tango","item_double_branches","item_magic_wand","item_arcane_boots","item_blink","item_maelstrom","item_kaya","item_aghanims_shard","item_ultimate_scepter","item_gungir","item_shivas_guard","item_octarine_core","item_refresher","item_ultimate_scepter_2","item_moon_shard"}
a['sBuyList']=m[h] or m['pos_5']
a['sSellList']={"item_quelling_blade","item_magic_wand","item_glimmer_cape"}
k,l,a['sBuyList'],a['sSellList']=c.SetUserHeroInit(k,l,a['sBuyList'],a['sSellList'])
a['sSkillList']=c.Skill.GetSkillList(g,k,f,l)
a['bDeafaultAbility']=false
a['bDeafaultItem']=true
local n=SafeAbility(b:GetAbilityByName(g[1]),'sAbilityList[1]','bex') -- Cosmic Horrors
local o=SafeAbility(b:GetAbilityByName(g[2]),'sAbilityList[2]','bex') -- Eldritch Grasp
local p=SafeAbility(b:GetAbilityByName(g[3]),'sAbilityList[3]','bex') -- Shriek of Shuggoth
local q=SafeAbility(b:GetAbilityByName(g[6]),'sAbilityList[6]','bex') -- The Howling Mass
local I,F,H=0,1,{}
function a.MinionThink(K) end -- Cosmic Horrors are uncontrollable per kit
function a.SkillsComplement()
    if c.CanNotUseAbility(b) or b:IsInvisible() then return end
    local L=d.Build(b)
    I=L.aetherRange; F=L.hp; H=L.enemies
    local z,A=a.ConsiderR()
    if z>0 then c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbility(q) return end
    local t,u=a.ConsiderQ()
    if t>0 then c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbilityOnLocation(n,u) return end
    local v,w=a.ConsiderW()
    if v>0 then c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbilityOnEntity(o,w) return end
    local x,y=a.ConsiderE()
    if x>0 then c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbilityOnLocation(p,y) return end
end
function a.ConsiderR()
    if not q:IsFullyCastable() then return BOT_ACTION_DESIRE_NONE,nil end
    local Q=c.GetEnemyList(b,1200)
    if c.IsGoingOnSomeone(b) and #Q>=2 then return BOT_ACTION_DESIRE_HIGH,b:GetLocation() end
    if c.IsInTeamFight(b,1200) and #Q>=2 and F>0.4 then return BOT_ACTION_DESIRE_HIGH,b:GetLocation() end
    if c.IsRetreating(b) and F<0.3 and #Q>=1 then return BOT_ACTION_DESIRE_LOW,b:GetLocation() end
    return BOT_ACTION_DESIRE_NONE,nil
end
function a.ConsiderQ()
    if not n:IsFullyCastable() then return BOT_ACTION_DESIRE_NONE,nil end
    local M=n:GetCastRange()+50+I
    local P=n:GetSpecialValueInt("aoe"); if P==0 then P=300 end
    local N=n:GetCastPoint()
    if c.IsInTeamFight(b,1200) then
        local R=b:FindAoELocation(true,true,b:GetLocation(),M,P,0,0)
        if R.count>=2 then return BOT_ACTION_DESIRE_HIGH,R.targetloc end
    end
    if c.IsGoingOnSomeone(b) then
        local S=c.GetProperTarget(b)
        if c.IsValidHero(S) and c.CanCastOnNonMagicImmune(S) and c.IsInRange(S,b,M+150) then
            return BOT_ACTION_DESIRE_HIGH,S:GetExtrapolatedLocation(N)
        end
    end
    return BOT_ACTION_DESIRE_NONE,nil
end
function a.ConsiderW()
    if not o:IsFullyCastable() then return BOT_ACTION_DESIRE_NONE,nil end
    local M=o:GetCastRange()+50+I
    local allies=c.GetNearbyHeroes(b,M,false,BOT_MODE_NONE) or {}
    local best,bd=nil,1e9
    for _,al in ipairs(allies) do
        if c.IsValid(al) and not al:IsIllusion() then
            local en=c.GetNearbyHeroes(al,500,true,BOT_MODE_NONE) or {}
            if #en>=1 then
                local dd=c.GetUnitToUnitDistance(b,al)
                if dd<bd then bd=dd; best=al end
            end
        end
    end
    if best~=nil then return BOT_ACTION_DESIRE_HIGH,best end
    if #(c.GetNearbyHeroes(b,500,true,BOT_MODE_NONE) or {})>=1 then return BOT_ACTION_DESIRE_LOW,b end
    return BOT_ACTION_DESIRE_NONE,nil
end
function a.ConsiderE()
    if not p:IsFullyCastable() then return BOT_ACTION_DESIRE_NONE,nil end
    if b:IsChanneling() or F<0.35 then return BOT_ACTION_DESIRE_NONE,nil end
    local M=p:GetCastRange()+30+I
    local P=p:GetSpecialValueInt("aoe"); if P==0 then P=400 end
    local N=p:GetCastPoint()
    if c.IsInTeamFight(b,1200) then
        local R=b:FindAoELocation(true,true,b:GetLocation(),M,P/2,0,0)
        if R.count>=2 then return BOT_ACTION_DESIRE_LOW,R.targetloc end
    end
    if c.IsGoingOnSomeone(b) then
        local S=c.GetProperTarget(b)
        if c.IsValidHero(S) and c.CanCastOnNonMagicImmune(S) and c.IsInRange(S,b,M+150) then
            return BOT_ACTION_DESIRE_HIGH,S:GetExtrapolatedLocation(N)
        end
    end
    return BOT_ACTION_DESIRE_NONE,nil
end
return a
