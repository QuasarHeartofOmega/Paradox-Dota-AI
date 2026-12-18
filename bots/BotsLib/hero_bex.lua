-- BotsLib/hero_bex.lua : original Paradox code.
-- Bex & Bogg (npc_dota_hero_bex) : ranged INT disabler/initiator/support.
-- Kit source: official Dota 2 datafeed (hero_id 150). Madness innate; Cosmic Horrors (Q),
-- Eldritch Grasp (W), Shriek of Shuggoth (E), The Howling Mass (R).
local a={}
local b=GetBot()
local c=require(GetScriptDirectory()..'/FuncLib/func_utils')
local f=c.Skill.GetTalentList(b)
local g=c.Skill.GetAbilityList(b)
local h=c.Item.GetRoleItemsBuyList(b)
local i={['t25']={0,10},['t20']={0,10},['t15']={10,0},['t10']={10,0}}
local j={{1,2,1,3,1,6,1,2,2,2,6,3,3,3,6}}
local k=c.Skill.GetRandomBuild(j)
local l=c.Skill.GetTalentBuild(i)
local m={}
m['pos_5']={"item_tango","item_double_branches","item_blood_grenade","item_magic_wand","item_arcane_boots","item_blink","item_glimmer_cape","item_force_staff","item_aghanims_shard","item_ultimate_scepter","item_pipe","item_shivas_guard","item_octarine_core","item_refresher","item_ultimate_scepter_2","item_moon_shard"}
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

-- Howling Mass roll state (steer while transformed).
local rollUntil=0
local rollIntent="engage"

-- Resolve abilities BY NAME at cast time (robust to load order / facets / slots).
local function AB(name)
    local ok,ab=pcall(function() return b:GetAbilityByName(name) end)
    if ok and ab~=nil and not ab:IsNull() then return ab end
    return nil
end
local function ready(ab)
    return ab~=nil and ab:IsTrained() and ab:IsFullyCastable() and not ab:IsHidden()
end
local function enemiesNear(r) return c.GetNearbyHeroes(b,r,true,BOT_MODE_NONE) or {} end
local function alliesNear(r) return c.GetNearbyHeroes(b,r,false,BOT_MODE_NONE) or {} end
local function weakest(en)
    local best,hp=nil,1e9
    for _,e in ipairs(en) do
        if c.IsValidHero(e) and e:IsAlive() then
            local hh=e:GetHealth()
            if hh<hp then hp=hh; best=e end
        end
    end
    return best
end

function a.MinionThink(K) end -- Cosmic Horrors are uncontrollable

function a.SkillsComplement()
    if b==nil or not b:IsAlive() then return end

    -- While rolling (The Howling Mass): steer INTO enemies (engage) or to fountain (escape).
    if DotaTime()<rollUntil then
        if rollIntent=="escape" then
            b:Action_MoveToLocation(c.GetTeamFountain())
        else
            local t=weakest(enemiesNear(1800))
            if t then b:Action_MoveToLocation(t:GetExtrapolatedLocation(0.25))
            else b:Action_MoveToLocation(c.GetTeamFountain()) end
        end
        return
    end

    if b:IsInvisible() or b:IsChanneling() then return end
    if c.CanNotUseAbility(b) then return end
    local hp=c.GetHP(b)
    local en=enemiesNear(1400)
    local target=weakest(en)
    local Q=AB("bex_cosmic_horrors")
    local W=AB("bex_eldritch_grasp")
    local E=AB("bex_shriek")
    local R=AB("bex_howling_mass")

    -- 1) Defensive ult: low HP + enemy near -> barrier + roll AWAY to fountain.
    if ready(R) and hp<0.45 and #en>=1 then
        rollUntil=DotaTime()+9; rollIntent="escape"
        c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbility(R) return
    end
    -- 2) Engage ult: 2+ enemies close -> roll INTO them.
    if ready(R) and #en>=2 and hp>0.4 then
        rollUntil=DotaTime()+9; rollIntent="engage"
        c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbility(R) return
    end
    if target==nil then return end
    -- 3) Q root+damage+Madness on an enemy HERO in range.
    if ready(Q) then
        local r=Q:GetCastRange()+150
        if c.IsInRange(target,b,r) then
            c.SetQueuePtToINT(b,true)
            b:ActionQueue_UseAbilityOnLocation(Q,target:GetExtrapolatedLocation(Q:GetCastPoint()))
            return
        end
    end
    -- 4) W grasp: pull enemies near an ally (or self) that is close to enemies.
    if ready(W) then
        local pick=nil
        for _,al in ipairs(alliesNear(W:GetCastRange()+100)) do
            if c.IsValid(al) and not al:IsIllusion() and #(c.GetNearbyHeroes(al,500,true,BOT_MODE_NONE) or {})>=1 then
                pick=al break
            end
        end
        if pick==nil and #en>=1 then pick=b end
        if pick~=nil then
            c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbilityOnEntity(W,pick) return
        end
    end
    -- 5) E cone channel ONLY when safe: enemy heroes present, decent HP, not badly outnumbered.
    if ready(E) and hp>0.5 and #en>=1 and #alliesNear(900)>=#en-1 then
        local r=E:GetCastRange()+100
        if c.IsInRange(target,b,r) then
            c.SetQueuePtToINT(b,true)
            b:ActionQueue_UseAbilityOnLocation(E,target:GetExtrapolatedLocation(E:GetCastPoint()))
            return
        end
    end
    -- 6) Fallback: cast Q on an enemy hero whenever castable (guarantees she uses spells).
    if ready(Q) and c.IsInRange(target,b,Q:GetCastRange()+200) then
        c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbilityOnLocation(Q,target:GetLocation()) return
    end
end
return a
