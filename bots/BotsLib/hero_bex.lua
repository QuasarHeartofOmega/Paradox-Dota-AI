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

function a.MinionThink(K)
    -- Control illusions (e.g. from an illusion rune) instead of leaving them AFK.
    if c.IsValidUnit(K) then
        if K:IsIllusion() then K.isIllusion=true end
        local okM,Min=pcall(require,GetScriptDirectory()..'/FuncLib/hero/minion')
        if okM and Min and Min.IllusionThink then Min.IllusionThink(K) end
    end
end

-- Target valuation: the Madness payoff is biggest on a strong carry, so prioritise
-- high-value cores and targets already carrying Madness stacks.
local function valueOf(e)
    if e==nil then return 0 end
    local ok,nw=pcall(function() return e:GetNetWorth() end)
    local okl,lv=pcall(function() return e:GetLevel() end)
    local v=(ok and nw or 0)+(okl and lv or 1)*250
    local okc,ic=pcall(function() return c.IsCore(e) end)
    if okc and ic then v=v+3000 end
    return v
end
local MAD={"modifier_bex_madness","modifier_bex_madness_stacks","modifier_bex_madness_counter","modifier_bex_cosmic_horrors"}
local function madnessStacks(e)
    local best=0
    for _,m in ipairs(MAD) do
        local ok,n=pcall(function() return e:GetModifierStackCount(m) end)
        if ok and type(n)=="number" and n>best then best=n end
    end
    return best
end
local function priorityTarget(en)
    local best,score=nil,-1
    for _,e in ipairs(en) do
        if c.IsValidHero(e) and e:IsAlive() and not e:IsIllusion() then
            local sc=valueOf(e)+madnessStacks(e)*1500
            if sc>score then score=sc; best=e end
        end
    end
    return best
end

function a.SkillsComplement()
    if b==nil or not b:IsAlive() then return end

    -- While rolling (The Howling Mass): steer INTO the priority carry (engage) or to fountain (escape).
    if DotaTime()<rollUntil then
        if rollIntent=="escape" then
            b:Action_MoveToLocation(c.GetTeamFountain())
        else
            local t=priorityTarget(enemiesNear(2000))
            if t then b:Action_MoveToLocation(t:GetExtrapolatedLocation(0.25))
            else b:Action_MoveToLocation(c.GetTeamFountain()) end
        end
        return
    end

    if b:IsInvisible() or b:IsChanneling() then return end
    if c.CanNotUseAbility(b) then return end
    local hp=c.GetHP(b)
    local en=enemiesNear(1400)
    local target=priorityTarget(en)
    local Q=AB("bex_cosmic_horrors")
    local W=AB("bex_eldritch_grasp")
    local E=AB("bex_shriek")
    local R=AB("bex_howling_mass")

    -- 1) Defensive ult: low HP + enemy near -> barrier + roll AWAY to fountain.
    if ready(R) and hp<0.4 and #en>=1 then
        rollUntil=DotaTime()+9; rollIntent="escape"
        c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbility(R) return
    end
    -- 2) Engage ult: roll INTO the enemy carry/core (Madness payoff is biggest on a strong target).
    if ready(R) and hp>0.45 then
        local core=priorityTarget(en)
        if core~=nil and (#en>=2 or core:GetLevel()>=12) then
            rollUntil=DotaTime()+9; rollIntent="engage"
            c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbility(R) return
        end
    end
    if target==nil then return end
    -- 3) Q root+damage+Madness on the priority enemy HERO in range.
    if ready(Q) then
        local r=Q:GetCastRange()+150
        if c.IsInRange(target,b,r) then
            c.SetQueuePtToINT(b,true)
            b:ActionQueue_UseAbilityOnLocation(Q,target:GetExtrapolatedLocation(Q:GetCastPoint()))
            return
        end
    end
    -- 4) W grasp: ONLY when enemies are actually inside the grasp area (never waste mana on empty space).
    if ready(W) and #en>=1 then
        local wr=W:GetCastRange()+100
        local pick=nil
        for _,al in ipairs(alliesNear(wr)) do
            if c.IsValid(al) and not al:IsIllusion() and #(c.GetNearbyHeroes(al,450,true,BOT_MODE_NONE) or {})>=1 then
                pick=al break
            end
        end
        if pick==nil and #(c.GetNearbyHeroes(b,550,true,BOT_MODE_NONE) or {})>=1 then pick=b end
        if pick~=nil and c.IsInRange(pick,b,wr) then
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
    -- 6) Aghanim/Shard-granted active abilities: press any other castable active when an enemy is in range.
    if #en>=1 then
        for slot=0,5 do
            local ab=b:GetAbilityInSlot(slot)
            if ab~=nil and not ab:IsNull() and ab:IsTrained() and ab:IsFullyCastable() and not ab:IsHidden()
               and not ab:IsPassive() and not ab:IsTalent() and not ab:IsToggle() then
                local nm=ab:GetName()
                if nm~="bex_cosmic_horrors" and nm~="bex_eldritch_grasp" and nm~="bex_shriek" and nm~="bex_howling_mass"
                   and nm~="generic_hidden" and not string.find(nm,"attribute_bonus") then
                    local r=ab:GetCastRange()
                    if r==0 then
                        c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbility(ab) return
                    elseif c.IsInRange(target,b,r+150) then
                        c.SetQueuePtToINT(b,true)
                        b:ActionQueue_UseAbilityOnLocation(ab,target:GetExtrapolatedLocation(ab:GetCastPoint()))
                        return
                    end
                end
            end
        end
    end
    -- 7) Fallback: cast Q on the priority enemy hero whenever castable.
    if ready(Q) and c.IsInRange(target,b,Q:GetCastRange()+200) then
        c.SetQueuePtToINT(b,true) b:ActionQueue_UseAbilityOnLocation(Q,target:GetLocation()) return
    end
end
return a
