-- mode_farm_generic.lua - ИСПРАВЛЕННАЯ ВЕРСИЯ
-- Исправлены: фарм после 6 слотов, утечки памяти, логика принятия решений

if GetBot():IsInvulnerable() or not GetBot():IsHero() or not string.find(GetBot():GetUnitName(),"hero") or GetBot():IsIllusion() then return end

local a = require(GetScriptDirectory()..'/FuncLib/systems/utils')
local b = require(GetScriptDirectory()..'/FuncLib/systems/version')
local c = require(GetScriptDirectory()..'/FuncLib/systems/localization')
local d = require(GetScriptDirectory()..'/Customize/general')
local e = GetBot()
local f = {}
local g = require(GetScriptDirectory()..'/FuncLib/func_utils')
local ss = require(GetScriptDirectory()..'/FuncLib/systems/six_slots')

-- КРИТИЧНО: Локальные переменные вместо глобальных для предотвращения утечек
local farmLocation = nil
local preferredCamp = nil
local lastChatTime = 0
local nearbyCreeps = {}
local laneCreeps = {}
local farmState = 0
local lastStateChange = 0
local farmCommitUntil = 1
local isCore = false
local isMid = false
local isCarry = false
local lastKillComparison = -100
local team = GetTeam()
local hasWarned = false
local numHumanEnemies, numBotEnemies = g.Utils.NumHumanBotPlayersInTeam(GetOpposingTeam())
local numHumanAllies, numBotAllies = g.Utils.NumHumanBotPlayersInTeam(team)
local lastFullInventoryCheck = 0
local fullInventoryCount = 6
local maxFarmAttempts = 10
local farmAttempts = 0

-- НОВАЯ ФУНКЦИЯ: Проверка полного инвентаря
local function IsInventoryFull()
    local emptySlots = 0
    for slot = 0, 5 do
        if e:GetItemInSlot(slot) == nil then
            emptySlots = emptySlots + 1
        end
    end
    return emptySlots == 0
end

-- НОВАЯ ФУНКЦИЯ: Проверка наличия предметов для покупки
local function HasItemsToBuy()
    if not e.purchaseListInReverseOrder then
        return false
    end
    return #e.purchaseListInReverseOrder > 0
end

-- НОВАЯ ФУНКЦИЯ: Очистка кэша состояний
local function CleanupGameStates()
    if g.Utils['GameStates'] then
        local cutoff = DotaTime() - 60
        for key, value in pairs(g.Utils['GameStates']) do
            if type(value) == 'table' and value.time and value.time < cutoff then
                g.Utils['GameStates'][key] = nil
            end
        end
    end
end

-- НОВАЯ ФУНКЦИЯ: Очистка локальных переменных
local function CleanupLocalVars()
    nearbyCreeps = {}
    laneCreeps = {}
    if preferredCamp then
        preferredCamp = nil
    end
end

local R = {
    [BOT_MODE_LANING] = 'mode_laning',
    [BOT_MODE_FARM] = 'mode_farming',
    [BOT_MODE_PUSH_TOWER_TOP] = 'mode_pushing',
    [BOT_MODE_PUSH_TOWER_MID] = 'mode_pushing',
    [BOT_MODE_PUSH_TOWER_BOT] = 'mode_pushing',
    [BOT_MODE_DEFEND_TOWER_TOP] = 'mode_defending',
    [BOT_MODE_DEFEND_TOWER_MID] = 'mode_defending',
    [BOT_MODE_DEFEND_TOWER_BOT] = 'mode_defending',
    [BOT_MODE_RETREAT] = 'mode_retreating',
    [BOT_MODE_ROSHAN] = 'mode_roshan',
    [BOT_MODE_ATTACK] = 'mode_fighting',
    [BOT_MODE_ROAM] = 'mode_roaming',
    [BOT_MODE_TEAM_ROAM] = 'mode_fighting',
    [BOT_MODE_SIDE_SHOP] = 'mode_tormentor'
}

if BOT_MODE_WATCHER then
    R[BOT_MODE_WATCHER] = 'mode_tormentor'
end

function f.GetModeLocaleKey(S)
    return R[S] or 'mode_other'
end

if farmLocation == nil then
    farmLocation = e:GetLocation()
end

function GetDesire()
    if ShouldSkipBotThink(e) then
        return 0
    end
    
    -- Шесть крупных предметов в основных слотах: фарм больше не нужен
    if ss.IsSixSlotted(e) then
        if IsDebug and DotaTime() > lastChatTime + 15 then
            lastChatTime = DotaTime()
            log('[FARM-SKIP] %s six-slotted, stop farming', e:GetUnitName())
        end
        return 0.0
    end
    -- КРИТИЧНО: Проверка полного инвентаря
    if IsInventoryFull() and not HasItemsToBuy() then
        if IsDebug and DotaTime() > lastChatTime + 15 then
            lastChatTime = DotaTime()
            log('[FARM-SKIP] %s inventory full, no items to buy', e:GetUnitName())
        end
        return 0.0
    end
    
    -- Lone Druid bear special handling
    if e.isBear or string.find(e:GetUnitName(), 'lone_druid_bear') then
        local hasScepter = e:HasModifier('modifier_item_ultimate_scepter_consumed') or e:FindItemSlot('item_ultimate_scepter') >= 0
        if not hasScepter then
            local utils = require(GetScriptDirectory()..'/FuncLib/systems/utils')
            local loneDruid = utils.GetLoneDruid(e)
            if loneDruid and loneDruid.hero and g.IsValidHero(loneDruid.hero) and loneDruid.hero:IsAlive() then
                if loneDruid.hero:GetActiveMode() == BOT_MODE_FARM then
                    return loneDruid.hero:GetActiveModeDesire() + 0.05
                end
            end
        end
    end
    
    local success, desire = pcall(GetDesireHelper)
    if not success then
        if IsDebug then
            log('[FARM-ERROR] %s %s', e:GetUnitName(), tostring(desire))
        end
        return BOT_MODE_DESIRE_VERYLOW
    end
    
    g.Utils['GameStates'] = g.Utils['GameStates'] or {}
    g.Utils['GameStates']['defendPings'] = g.Utils['GameStates']['defendPings'] or {pingedTime = GameTime()}
    
    if desire > 0.5 and GameTime() - g.Utils['GameStates']['defendPings'].pingedTime <= 5.0 and (e._lastDefIgnoreChat or 0) + 15 < DotaTime() then
        e._lastDefIgnoreChat = DotaTime()
        local modeKey = f.GetModeLocaleKey(e:GetActiveMode())
        local modeName = c.Get(modeKey) or modeKey
        local message = c.Get('say_not_defending')
        if message then
            e:ActionImmediate_Chat(string.format(message, modeName), false)
        end
    end
    
    if IsDebug and DotaTime() > 3*60 and DotaTime() > lastChatTime + 10 then
        lastChatTime = DotaTime()
        log('[FARM-DESIRE] %s t=%.0f raw=%.2f exit=%s mode=%s pos=%d prefCamp=%s invFull=%s',
            e:GetUnitName(), DotaTime(), desire, tostring(e._farmExitReason or 'normal'),
            tostring(e:GetActiveMode()), g.GetPosition(e), tostring(preferredCamp ~= nil),
            tostring(IsInventoryFull()))
    end
    
    if desire > 0 and e:GetUnitName() ~= 'npc_dota_hero_huskar' then
        desire = desire * RemapValClamped(g.GetHP(e), 0.3, 0.7, 0, 1)
    end
    
    if desire > 0 and g.IsInTeamFight(e, 1200) then
        desire = desire * 0.4
    end
    
    if desire > 0.3 then
        local maxDefendDesire = math.max(
            GetDefendLaneDesire(LANE_TOP),
            GetDefendLaneDesire(LANE_MID),
            GetDefendLaneDesire(LANE_BOT)
        )
        if maxDefendDesire > 0.55 then
            desire = desire * RemapValClamped(maxDefendDesire, 0.4, 0.8, 1, 0.3)
        end
    end
    
    local pushFrequency = d.Push_Frequency or 1
    if (numHumanEnemies > 0 or numHumanAllies > 0) and pushFrequency <= 1 then
        pushFrequency = 2
    end
    
    if pushFrequency >= 3 then
        desire = desire * 0.3
    elseif pushFrequency >= 2 then
        desire = desire * 0.65
    end
    
    if desire > 0.15 then
        e._farmCommitUntil = DotaTime() + 3.0
        e._farmCommitFloor = desire * 0.7
    end
    
    if e._farmCommitUntil and DotaTime() <= e._farmCommitUntil then
        desire = math.max(desire, e._farmCommitFloor or 0)
    end
    
    return desire
end

function GetDesireHelper()
    e._farmExitReason = nil
    
    -- Периодическая очистка кэша (каждые 30 секунд)
    if math.floor(DotaTime()) % 30 == 0 then
        CleanupGameStates()
    end
    
    if preferredCamp == nil then
        preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
    end
    
    if DotaTime() - lastStateChange > a.CachedVarsCleanTime then
        a.CleanupCachedVars()
        lastStateChange = DotaTime()
    end
    
    g.Utils['GameStates'] = g.Utils['GameStates'] or {}
    g.Utils['GameStates']['defendPings'] = g.Utils['GameStates']['defendPings'] or {pingedTime = GameTime()}
    
    local recentDefendPing = GameTime() - g.Utils['GameStates']['defendPings'].pingedTime <= 5.0
    
    if recentDefendPing then
        local shouldDefend = false
        local ourTeam = GetTeam()
        local tier2And3Towers = {TOWER_TOP_2, TOWER_MID_2, TOWER_BOT_2, TOWER_TOP_3, TOWER_MID_3, TOWER_BOT_3}
        
        for _, towerType in pairs(tier2And3Towers) do
            local tower = GetTower(ourTeam, towerType)
            if tower ~= nil and tower:IsAlive() then
                local enemiesNearTower = g.GetEnemiesNearLoc(tower:GetLocation(), 1200)
                if #enemiesNearTower >= 2 then
                    shouldDefend = true
                    break
                end
            end
        end
        
        if shouldDefend then
            e._farmExitReason = 'defend_ping'
            return BOT_MODE_DESIRE_VERYLOW
        end
    end
    
    local ourAncient = GetAncient(GetTeam())
    if g.Utils.CountEnemyHeroesOnHighGround(GetTeam()) >= 2 or (ourAncient and g.Utils.CountEnemyHeroesNear(ourAncient:GetLocation(), 2500) >= 1) then
        e._farmExitReason = 'enemies_on_hg'
        return BOT_MODE_DESIRE_NONE
    end
    
    if not isCore then
        isCore = true
        isMid = g.GetPosition(e) == 2
        isCarry = g.GetPosition(e) == 1
    end
    
    if DotaTime() < 50 then
        e._farmExitReason = 'too_early'
        return 0.0
    end
    
    local maxDefendDesire = math.max(
        GetDefendLaneDesire(LANE_TOP),
        GetDefendLaneDesire(LANE_MID),
        GetDefendLaneDesire(LANE_BOT)
    )
    
    if maxDefendDesire > 0.5 then
        local defendLane, _ = g.GetMostDefendLaneDesire()
        local laneFront = GetLaneFrontLocation(GetTeam(), defendLane, 0)
        local alliesNearFront = g.GetAlliesNearLoc(laneFront, 2500)
        
        if #alliesNearFront >= 3 then
            local distanceToFront = GetUnitToLocationDistance(e, laneFront)
            local hasTP = g.Item.GetItemCharges(e, 'item_tpscroll') >= 1
            
            if distanceToFront <= 3500 or hasTP then
                e._farmExitReason = 'serious_defend'
                return BOT_MODE_DESIRE_VERYLOW
            end
        end
    end
    
    local loneDruid = g.CheckLoneDruid()
    local currentMode = e:GetActiveMode()
    local currentDesire = e:GetActiveModeDesire()
    local isAlive = e:IsAlive()
    local isRealHero = not e:HasModifier('modifier_arc_warden_tempest_double') and not g.IsMeepoClone(e)
    local enemiesNearby = g.GetEnemiesNearLoc(e:GetLocation(), 1600)
    local alliesNearTormentor = g.GetAlliesNearLoc(g.GetTormentorLocation(GetTeam()), 1600)
    local alliesNearRoshan = g.GetAlliesNearLoc(g.GetCurrentRoshanLocation(), 1200)
    local roshanAlive = g.IsRoshanAlive()
    local ourNetWorth, enemyNetWorth = g.GetInventoryNetworth()
    local netWorthAdvantage = ourNetWorth - enemyNetWorth
    local ourAliveHeroes = g.GetNumOfAliveHeroes(true)
    local enemyAliveHeroes = g.GetNumOfAliveHeroes(false)
    
    if not isAlive or g.IsInLaningPhase() or 
       (g.IsDefending(e) and currentDesire > BOT_MODE_DESIRE_MODERATE) or
       (g.IsDoingRoshan(e) and isRealHero) or
       (g.IsDoingTormentor(e) and isRealHero) or
       DotaTime() < 50 or
       ((currentMode == BOT_MODE_SECRET_SHOP or currentMode == BOT_MODE_RUNE or 
         currentMode == BOT_MODE_WARD or currentMode == BOT_MODE_RETREAT or 
         currentMode == BOT_MODE_OUTPOST) and currentDesire > 0) or
       (#alliesNearTormentor >= 2 and e.tormentor_state == true) or
       (#alliesNearRoshan >= 2 and roshanAlive and isRealHero) or
       (g.DoesTeamHaveAegis() and not g.IsEarlyGame() and enemyAliveHeroes >= 4) or
       f.IsUnitAroundLocation(GetAncient(GetTeam()):GetLocation(), 3200) or
       #enemiesNearby > 0 or
       (ourAliveHeroes <= 1 and netWorthAdvantage > 10000) then
        
        if DotaTime() > 10*60 and DotaTime() > (e._lastFarmEarlyLog or 0) + 15 then
            e._lastFarmEarlyLog = DotaTime()
            log(string.format('[FARM-EARLY] %s t=%.0f laning=%s defend=%s rosh=%s tor=%s enemies=%d ancient=%s aegis=%s nwAdv=%s alive=%dv%d',
                e:GetUnitName(), DotaTime(),
                tostring(g.IsInLaningPhase()),
                tostring(g.IsDefending(e) and currentDesire > BOT_MODE_DESIRE_MODERATE),
                tostring(g.IsDoingRoshan(e) and isRealHero),
                tostring(g.IsDoingTormentor(e) and isRealHero),
                #enemiesNearby,
                tostring(f.IsUnitAroundLocation(GetAncient(GetTeam()):GetLocation(), 3200)),
                tostring(g.DoesTeamHaveAegis() and not g.IsEarlyGame() and enemyAliveHeroes >= 4),
                tostring(ourAliveHeroes <= 1 and netWorthAdvantage > 10000),
                enemyAliveHeroes, ourAliveHeroes))
        end
        
        e._farmExitReason = 'early_exit'
        return BOT_MODE_DESIRE_NONE
    end
    
    if not isAlive then
        e._farmExitReason = 'dead'
        return BOT_MODE_DESIRE_NONE
    end
    
    for i = 1, #GetTeamPlayers(GetTeam()) do
        local ally = GetTeamMember(i)
        if e ~= ally and g.IsValidHero(ally) and g.IsInRange(e, ally, 2000) and g.IsRetreating(ally) then
            local enemiesTargetingAlly = g.GetHeroesTargetingUnit(enemiesNearby, ally)
            if #enemiesTargetingAlly >= 2 or ally:WasRecentlyDamagedByAnyHero(1.0) then
                e._farmExitReason = 'retreating_ally'
                return BOT_MODE_DESIRE_NONE
            end
        end
    end
    
    local teamFightLocation = g.GetTeamFightLocation(e)
    if teamFightLocation ~= nil and GetUnitToLocationDistance(e, teamFightLocation) < 2500 then
        if e:GetLevel() >= 18 or not g.IsCore(e) then
            e._farmExitReason = 'teamfight_nearby'
            return BOT_MODE_DESIRE_NONE
        end
    end
    
    if f.IsUnitAroundLocation(GetAncient(GetTeam()):GetLocation(), 3000) then
        e._farmExitReason = 'enemies_at_ancient'
        return BOT_MODE_DESIRE_NONE
    end
    
    local gameTimeMinute = math.floor(DotaTime()) % 60
    
    if not g.Role.IsCampRefreshDone() and g.Role.GetAvailableCampCount() < g.Role.GetCampCount() and 
       (DotaTime() > 20 and gameTimeMinute > 0 and gameTimeMinute < 2) then
        g.Role['availableCampTable'], g.Role['campCount'] = g.Site.RefreshCamp(e)
        g.Role['hasRefreshDone'] = true
    end
    
    if g.Role.IsCampRefreshDone() and gameTimeMinute > 52 then
        g.Role['hasRefreshDone'] = false
    end
    
    nearbyCreeps = g.Role['availableCampTable']
    
    if isAlive and e:HasModifier('modifier_arc_warden_tempest_double') then
        if roshanAlive then
            for _, ally in pairs(alliesNearRoshan) do
                if ally ~= e and g.IsValidHero(ally) and ally:GetUnitName() == 'npc_dota_hero_arc_warden' and g.IsDoingRoshan(ally) then
                    local attackTarget = ally:GetAttackTarget()
                    if (g.IsRoshan(attackTarget) and g.GetHP(attackTarget) < 0.4) or currentMode == BOT_MODE_ITEM then
                        if preferredCamp == nil then
                            preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
                        end
                        return RemapValClamped(g.GetHP(e), 0.2, 0.7, BOT_MODE_DESIRE_MODERATE, BOT_MODE_DESIRE_VERYHIGH)
                    end
                end
            end
        end
    end
    
    if isAlive and g.IsMeepoClone(e) then
        if roshanAlive then
            for _, ally in pairs(alliesNearRoshan) do
                if ally ~= e and g.IsValidHero(ally) and not g.IsMeepoClone(ally) and ally:GetUnitName() == 'npc_dota_hero_meepo' and g.IsDoingRoshan(ally) then
                    local attackTarget = ally:GetAttackTarget()
                    if (g.IsRoshan(attackTarget) and g.GetHP(attackTarget) < 0.25) or currentMode == BOT_MODE_ITEM then
                        if preferredCamp == nil then
                            preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
                        end
                        return RemapValClamped(g.GetHP(e), 0.2, 0.7, BOT_MODE_DESIRE_MODERATE, BOT_MODE_DESIRE_VERYHIGH)
                    end
                end
            end
        end
    end
    
    if g.DoesTeamHaveAegis() and not g.IsEarlyGame() and enemyAliveHeroes >= 4 then
        e._farmExitReason = 'aegis_push'
        return BOT_MODE_DESIRE_VERYLOW
    end
    
    if DotaTime() > lastStateChange + 5.0 then
        lastStateChange = DotaTime()
        local ourKills = g.GetNumOfTeamTotalKills(false)
        local enemyKills = g.GetNumOfTeamTotalKills(true)
        
        if enemyKills > ourKills + 35 and g.Role.NotSayRate() then
            g.Role['sayRate'] = true
            if RandomInt(1, 6) < 3 then
                e:ActionImmediate_Chat(c.Get('say_will_lose'), true)
            else
                e:ActionImmediate_Chat(c.Get('say_will_lose_2'), true)
            end
        end
        
        if ourKills > enemyKills + 24 and g.Role.NotSayRate() then
            g.Role['sayRate'] = true
            if RandomInt(1, 6) < 3 then
                e:ActionImmediate_Chat(c.Get('say_will_win'), true)
            else
                e:ActionImmediate_Chat(c.Get('say_will_win_2'), true)
            end
        end
    end
    
    local allyCount = g.GetAllyCount(e, 1400)
    if allyCount >= 4 or (e:GetLevel() >= 23 and allyCount >= 3) or GetRoshanDesire() > BOT_MODE_DESIRE_VERYHIGH then
        local nearbyNeutrals = e:GetNearbyNeutralCreeps(e:GetAttackRange())
        if #nearbyNeutrals == 0 then
            lastStateChange = DotaTime()
        end
    end
    
    local midas = g.IsItemAvailable('item_hand_of_midas')
    if g.IsInAllyArea(e) and g.CanCastAbility(midas) then
        if preferredCamp == nil then
            preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
        end
        return RemapValClamped(g.GetHP(e), 0.2, 0.7, BOT_MODE_DESIRE_MODERATE, BOT_MODE_DESIRE_VERYHIGH)
    end
    
    if g.IsDefending(e) and currentDesire >= 0.75 then
        local defendLane, _ = g.GetMostDefendLaneDesire()
        local laneFront = GetLaneFrontLocation(GetTeam(), defendLane, -600)
        local alliesNearFront = g.GetAlliesNearLoc(laneFront, 2200)
        local nearbyNeutrals = e:GetNearbyNeutralCreeps(Min(e:GetAttackRange(), 1600))
        
        if #nearbyNeutrals == 0 and #alliesNearFront >= 2 and (not isCarry or e:GetLevel() >= 15 or g.IsLateGame()) then
            lastStateChange = DotaTime()
        end
    end
    
    if lastStateChange > DotaTime() - 3.0 and not isCarry and not isMid then
        e._farmExitReason = 'team_activity'
        return BOT_MODE_DESIRE_VERYLOW
    end
    
    local pushingAllies = 0
    for i = 1, #GetTeamPlayers(GetTeam()) do
        local ally = GetTeamMember(i)
        if ally ~= nil and ally ~= e and ally:IsAlive() then
            local mode = ally:GetActiveMode()
            if mode == BOT_MODE_PUSH_TOWER_TOP or mode == BOT_MODE_PUSH_TOWER_MID or mode == BOT_MODE_PUSH_TOWER_BOT then
                pushingAllies = pushingAllies + 1
            end
        end
    end
    
    if isMid and g.IsLateGame() then
        if e:GetActiveMode() == BOT_MODE_ASSEMBLE then
            lastStateChange = DotaTime()
        end
        
        if DotaTime() - lastStateChange < 5 then
            e._farmExitReason = 'assemble'
            return BOT_MODE_DESIRE_VERYLOW
        end
        
        if g.IsTeamActivityCount(e, 3) then
            e._farmExitReason = 'team_activity_3'
            return BOT_MODE_DESIRE_VERYLOW
        end
    end
    
    if pushingAllies >= 4 then
        e._farmExitReason = '4_allies_pushing'
        return BOT_MODE_DESIRE_VERYLOW
    end
    
    local isTimeToFarm = g.Site.IsTimeToFarm(e)
    local isDefending = g.IsDefending(e)
    local armor = e:GetArmor()
    local shouldFarm = GetGameMode() ~= GAMEMODE_MO and isTimeToFarm and 
                       (not isDefending or currentDesire < BOT_MODE_DESIRE_MODERATE) and
                       (e:GetUnitName() ~= 'npc_dota_hero_lone_druid_bear' or 
                        (e:HasScepter() and not g.IsValid(loneDruid.hero)))
    
    if IsDebug and DotaTime() > 3*60 and not shouldFarm and DotaTime() > (e._lastFarmBlockLog or 0) + 10 then
        e._lastFarmBlockLog = DotaTime()
        log('[FARM-BLOCK] %s t=%.0f SKIPPED: isTimeToFarm=%s defending=%s armor=%.0f pos=%s',
            e:GetUnitName(), DotaTime(), tostring(isTimeToFarm), tostring(isDefending), armor, tostring(g.GetPosition(e)))
    end
    
    if shouldFarm then
        if preferredCamp == nil then
            preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
        end
        
        if g.GetDistanceFromEnemyFountain(e) > 4000 then
            laneCreeps = e:GetNearbyLaneCreeps(1600, true)
            if #laneCreeps == 0 and g.IsInAllyArea(e) and f.IsNearLaneFront(e) then
                laneCreeps = e:GetNearbyLaneCreeps(1600, false)
            end
        end
        
        if #laneCreeps > 0 then
            local enemiesNearCreeps = g.GetEnemiesNearLoc(g.GetCenterOfUnits(laneCreeps), 1600)
            if #enemiesNearCreeps == 0 then
                farmLocation = g.GetCenterOfUnits(laneCreeps)
                return BOT_MODE_DESIRE_VERYHIGH
            end
        end
        
        if #laneCreeps == 0 then
            local ourFountain = g.GetTeamFountain()
            local enemyFountain = g.GetEnemyFountain()
            local bestLane = nil
            local bestScore = 0
            
            for _, lane in pairs({LANE_TOP, LANE_MID, LANE_BOT}) do
                local laneFront = GetLaneFrontLocation(GetTeam(), lane, 0)
                local distanceToFront = GetUnitToLocationDistance(e, laneFront)
                local distanceFromOurFountain = g.GetDistance(laneFront, ourFountain)
                local distanceFromEnemyFountain = g.GetDistance(laneFront, enemyFountain)
                
                if distanceFromOurFountain < distanceFromEnemyFountain and distanceToFront < 6000 then
                    local enemiesNearFront = g.GetLastSeenEnemiesNearLoc(laneFront, 1600)
                    if #enemiesNearFront == 0 then
                        local score = (1/math.max(1, distanceToFront)) * (distanceFromEnemyFountain/math.max(1, distanceToFront))
                        if score > bestScore then
                            bestScore = score
                            bestLane = lane
                        end
                    end
                end
            end
            
            if bestLane ~= nil then
                local laneFront = GetLaneFrontLocation(GetTeam(), bestLane, 0)
                if not IsLocationPassable(laneFront) then
                    laneFront = g.AdjustLocationWithOffsetTowardsFountain(laneFront, 200)
                end
                
                if IsLocationPassable(laneFront) then
                    farmLocation = laneFront
                    return BOT_MODE_DESIRE_VERYHIGH
                end
            end
        end
        
        if #laneCreeps == 0 then
            if preferredCamp == nil then
                preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
            end
            
            if IsDebug then
                log('[FARM-CAMP] %s t=%.0f prefCamp=%s farmState=%d',
                    e:GetUnitName(), DotaTime(), tostring(preferredCamp ~= nil), farmState)
            end
            
            if preferredCamp ~= nil then
                if not g.Site.IsModeSuitableToFarm(e) then
                    preferredCamp = nil
                    e._farmExitReason = 'mode_not_suitable_' .. tostring(currentMode)
                    return BOT_MODE_DESIRE_VERYLOW
                elseif e:GetHealth() <= 200 then
                    preferredCamp = nil
                    lastStateChange = DotaTime()
                    e._farmExitReason = 'low_hp'
                    return BOT_MODE_DESIRE_VERYLOW
                elseif farmState == farmCommitUntil then
                    e._farmExitReason = 'farming_camp'
                    return BOT_MODE_DESIRE_ABSOLUTE
                else
                    farmLocation = preferredCamp.cattr.location
                    e._farmExitReason = 'walk_to_camp'
                    return BOT_MODE_DESIRE_VERYHIGH
                end
            end
        end
        
        if preferredCamp == nil then
            preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
            if preferredCamp ~= nil then
                farmLocation = preferredCamp.cattr.location
            end
        end
        
        if not g.IsInLaningPhase() and g.IsCore(e) and DotaTime() > 5*60 then
            if preferredCamp == nil then
                preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
            end
            if preferredCamp ~= nil then
                return BOT_MODE_DESIRE_VERYHIGH
            end
        end
        
        if not g.IsInLaningPhase() and (g.IsLateGame() or e:GetLevel() >= 18) then
            if preferredCamp == nil then
                preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
            end
            if preferredCamp ~= nil then
                return BOT_MODE_DESIRE_LOW
            end
        end
        
        if currentDesire < 0.1 and DotaTime() > 5*60 then
            if preferredCamp ~= nil then
                return BOT_MODE_DESIRE_MODERATE
            end
            laneCreeps = e:GetNearbyLaneCreeps(1600, true)
            if #laneCreeps > 0 then
                return BOT_MODE_DESIRE_MODERATE
            end
        end
        
        e._farmExitReason = 'end_fallback'
        return BOT_MODE_DESIRE_VERYLOW
    end
    
    return BOT_MODE_DESIRE_VERYLOW
end

function OnStart()
end

function OnEnd()
    -- КРИТИЧНО: Очистка всех локальных переменных
    preferredCamp = nil
    farmState = 0
    laneCreeps = {}
    nearbyCreeps = {}
    e._farmCommitKind = nil
    e._farmCommitAt = 0
    e:SetTarget(nil)
    
    -- Очистка кэша
    CleanupLocalVars()
    CleanupGameStates()
end

local lastThinkLog = 0

function Think()
    if IsDebug then
        local currentTime = DotaTime()
        if currentTime > lastThinkLog + 3 then
            lastThinkLog = currentTime
            local cannotAct = g.CanNotUseAction(e)
            local nearbyLaneCreeps = e:GetNearbyLaneCreeps(1200, true)
            local nearbyNeutrals = e:GetNearbyNeutralCreeps(900)
            log('[FARM-THINK] %s t=%.0f desire=%.2f canNotUse=%s farmState=%d prefCamp=%s laneCreeps=%d neutrals=%d invFull=%s',
                e:GetUnitName(), currentTime, e:GetActiveModeDesire(), tostring(cannotAct),
                farmState, tostring(preferredCamp ~= nil), #(nearbyLaneCreeps or {}), #(nearbyNeutrals or {}),
                tostring(IsInventoryFull()))
        end
    end
    
    if g.CanNotUseAction(e) then
        return
    end
    
    if g.GetHP(e) < 0.35 and e:WasRecentlyDamagedByAnyHero(3.0) then
        local fountain = g.GetTeamFountain()
        e:Action_MoveToLocation(fountain)
        return
    end
    
    local pushingAllies = {}
    for i = 1, #GetTeamPlayers(GetTeam()) do
        local ally = GetTeamMember(i)
        if ally ~= nil and ally ~= e and ally:IsAlive() then
            local mode = ally:GetActiveMode()
            if mode == BOT_MODE_PUSH_TOWER_TOP or mode == BOT_MODE_PUSH_TOWER_MID or mode == BOT_MODE_PUSH_TOWER_BOT then
                if GetUnitToUnitDistance(e, ally) < 5000 then
                    table.insert(pushingAllies, ally)
                end
            end
        end
    end
    
    if #pushingAllies >= 3 then
        local center = g.GetCenterOfUnits(pushingAllies)
        local offset = math.max(e:GetAttackRange()/2, 150)
        local adjustedCenter = g.AdjustLocationWithOffsetTowardsFountain(center, offset)
        e:Action_MoveToLocation(adjustedCenter)
        return
    end
    
    if e.isBear or string.find(e:GetUnitName(), 'lone_druid_bear') then
        local utils = require(GetScriptDirectory()..'/FuncLib/systems/utils')
        local loneDruid = utils.GetLoneDruid(e)
        if loneDruid and loneDruid.hero and g.IsValidHero(loneDruid.hero) then
            local heroTarget = loneDruid.hero:GetAttackTarget()
            if g.IsValid(heroTarget) and g.CanBeAttacked(heroTarget) and GetUnitToUnitDistance(e, heroTarget) < 1200 then
                e:Action_AttackUnit(heroTarget, true)
                return
            end
            local distanceToHero = GetUnitToUnitDistance(e, loneDruid.hero)
            if distanceToHero > 500 then
                e:Action_MoveToLocation(loneDruid.hero:GetLocation())
                return
            end
        end
    end
    
    local gameTimeMinute = math.floor(DotaTime()) % 60
    
    if preferredCamp == nil and farmLocation and IsLocationPassable(farmLocation) and GetUnitToLocationDistance(e, farmLocation) > 1200 then
        local nearbyLaneCreeps = e:GetNearbyLaneCreeps(900, true)
        local nearbyNeutrals = e:GetNearbyNeutralCreeps(500)
        if #nearbyLaneCreeps == 0 and #nearbyNeutrals == 0 then
            e:Action_MoveToLocation(farmLocation)
            return
        end
    end
    
    local commitDuration = 4.0
    e._farmCommitKind = e._farmCommitKind or nil
    e._farmCommitAt = e._farmCommitAt or 0
    local currentTime = GameTime()
    local isCommitted = e._farmCommitKind ~= nil and currentTime - e._farmCommitAt < commitDuration
    local nearbyLaneCreeps = e:GetNearbyLaneCreeps(900, true)
    local preferLane = true
    
    if preferredCamp ~= nil and nearbyLaneCreeps ~= nil and #nearbyLaneCreeps > 0 then
        local campLocation = preferredCamp.cattr.location
        local distanceToCamp = GetUnitToLocationDistance(e, campLocation)
        local distanceToLane = GetUnitToUnitDistance(e, nearbyLaneCreeps[1])
        preferLane = distanceToLane * 1.3 < distanceToCamp
    end
    
    if isCommitted and e._farmCommitKind == 'camp' then
        preferLane = false
    end
    
    if nearbyLaneCreeps ~= nil and #nearbyLaneCreeps > 0 and farmState ~= farmCommitUntil and preferLane then
        e._farmCommitKind = 'lane'
        e._farmCommitAt = currentTime
        
        local nearbyTowers = e:GetNearbyTowers(1600, true)
        if g.IsValidBuilding(nearbyTowers[1]) then
            if nearbyTowers[1]:GetAttackTarget() == e or e:WasRecentlyDamagedByTower(5.0) then
                e:Action_MoveToLocation(g.VectorAway(e:GetLocation(), nearbyTowers[1]:GetLocation(), 1600))
                return
            end
        end
        
        local weakestCreep = nil
        local lowestHP = math.huge
        
        for _, creep in pairs(nearbyLaneCreeps) do
            if g.IsValid(creep) and g.CanBeAttacked(creep) and not g.IsRoshan(creep) and not g.IsTormentor(creep) then
                local hp = creep:GetHealth()
                if hp < lowestHP then
                    lowestHP = hp
                    weakestCreep = creep
                end
            end
        end
        
        if g.IsValid(weakestCreep) then
            local attackRange = e:GetAttackRange()
            if GetUnitToUnitDistance(e, weakestCreep) > attackRange then
                e:Action_MoveToLocation(weakestCreep:GetLocation())
                return
            else
                e:Action_AttackUnit(weakestCreep, false)
                return
            end
        end
    end
    
    e._farm_repick_at = e._farm_repick_at or 0
    
    if GameTime() >= (e._farm_repick_at or 0) then
        e._farm_repick_at = GameTime() + 3.0
        
        if preferredCamp == nil then
            preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
        else
            local distanceToCamp = GetUnitToLocationDistance(e, preferredCamp.cattr.location)
            if distanceToCamp > 1500 then
                local newCamp = g.Site.GetClosestNeutralSpwan(e, g.Role['availableCampTable'])
                if newCamp and newCamp ~= preferredCamp then
                    local distanceToNewCamp = GetUnitToLocationDistance(e, newCamp.cattr.location)
                    if distanceToNewCamp + 1000 < distanceToCamp and not g.Site.IsCampDangerous(e, newCamp) then
                        preferredCamp = newCamp
                    end
                end
            end
        end
    end
    
    if preferredCamp == nil then
        preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
    end
    
    if preferredCamp ~= nil then
        local campLocation = preferredCamp.cattr.location
        local distanceToCamp = GetUnitToLocationDistance(e, campLocation)
        local nearbyLaneCreeps = e:GetNearbyLaneCreeps(1200, true)
        
        if #nearbyLaneCreeps > 0 then
            local laneCenter = g.GetCenterOfUnits(nearbyLaneCreeps)
            local distanceToLane = GetUnitToLocationDistance(e, laneCenter)
            local enemiesNearLane = g.GetEnemiesNearLoc(laneCenter, 1600)
            local isLaneSafer = GetUnitToLocationDistance(nearbyLaneCreeps[1], g.GetEnemyFountain()) < GetUnitToLocationDistance(nearbyLaneCreeps[1], g.GetTeamFountain())
            
            if #enemiesNearLane == 0 and distanceToLane < distanceToCamp and not isLaneSafer then
                local targetCreep = nearbyLaneCreeps[1]
                if g.IsValid(targetCreep) and g.CanBeAttacked(targetCreep) then
                    if GetUnitToUnitDistance(e, targetCreep) > e:GetAttackRange() then
                        e:Action_MoveToLocation(targetCreep:GetLocation())
                    else
                        e:Action_AttackUnit(targetCreep, false)
                    end
                    return
                end
            end
        end
        
        local nearbyCreeps = e:GetNearbyCreeps(900, true)
        local alliesNearCamp = g.GetAlliesNearLoc(campLocation, 800)
        local allyFarming = false
        
        for _, ally in pairs(alliesNearCamp) do
            if ally ~= e and g.IsValidHero(ally) and not ally:IsIllusion() and g.IsFarming(ally) and g.IsAttacking(ally) then
                allyFarming = true
                break
            end
        end
        
        if allyFarming and distanceToCamp > 200 then
            g.Role['availableCampTable'], preferredCamp = g.Site.UpdateAvailableCamp(e, preferredCamp, g.Role['availableCampTable'])
            nearbyCreeps = g.Role['availableCampTable']
            preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
        end
        
        if preferredCamp ~= nil then
            campLocation = preferredCamp.cattr.location
            distanceToCamp = GetUnitToLocationDistance(e, campLocation)
            nearbyCreeps = e:GetNearbyCreeps(900, true)
            
            if (f.IsLocCanBeSeen(campLocation) and distanceToCamp <= 600) or distanceToCamp <= 250 then
                local hasCreeps = false
                for _, creep in pairs(nearbyCreeps) do
                    if g.IsValid(creep) and not g.IsRoshan(creep) and not g.IsTormentor(creep) then
                        hasCreeps = true
                        break
                    end
                end
                
                if not hasCreeps then
                    g.Role['availableCampTable'], preferredCamp = g.Site.UpdateAvailableCamp(e, preferredCamp, g.Role['availableCampTable'])
                    nearbyCreeps = g.Role['availableCampTable']
                    preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
                    farmState = 0
                end
            end
            
            if #nearbyCreeps > 0 then
                local targetCreep = nil
                local lowestHP = math.huge
                local ancientCreep = nil
                
                for _, creep in pairs(nearbyCreeps) do
                    if g.IsValid(creep) and g.CanBeAttacked(creep) and not g.IsRoshan(creep) and not g.IsTormentor(creep) then
                        if not creep:IsAncientCreep() or (e:GetLevel() >= 10 and e:GetArmor() >= 6) then
                            local hp = creep:GetHealth()
                            if hp < lowestHP then
                                lowestHP = hp
                                targetCreep = creep
                            end
                        elseif GetUnitToUnitDistance(e, creep) < 500 then
                            ancientCreep = creep
                        end
                    end
                end
                
                local target = targetCreep or ancientCreep
                
                if g.IsValid(target) then
                    farmState = farmCommitUntil
                    e._farmCommitKind = 'camp'
                    e._farmCommitAt = currentTime
                    e:SetTarget(target)
                    e:Action_AttackUnit(target, false)
                    return
                else
                    if distanceToCamp < 300 then
                        farmState = 0
                        e._farmCommitKind = nil
                        g.Role['availableCampTable'], preferredCamp = g.Site.UpdateAvailableCamp(e, preferredCamp, g.Role['availableCampTable'])
                        nearbyCreeps = g.Role['availableCampTable']
                        preferredCamp = g.Site.GetClosestNeutralSpwan(e, nearbyCreeps)
                    else
                        e._farmCommitKind = 'camp'
                        e._farmCommitAt = currentTime
                        e:Action_MoveToLocation(campLocation)
                        return
                    end
                end
            else
                if distanceToCamp > 200 then
                    e._farmCommitKind = 'camp'
                    e._farmCommitAt = currentTime
                    e:Action_MoveToLocation(campLocation)
                    return
                end
            end
        end
    end
    
    if IsDebug then
        log('[FARM-FALLBACK] %s t=%.0f prefCamp=%s laneCreeps=%d',
            e:GetUnitName(), DotaTime(), tostring(preferredCamp ~= nil), #(laneCreeps or {}))
    end
    
    local closestLaneFront = nil
    local shortestDistance = 99999
    
    for _, lane in pairs({LANE_TOP, LANE_MID, LANE_BOT}) do
        local laneFront = GetLaneFrontLocation(GetTeam(), lane, 0)
        local distance = GetUnitToLocationDistance(e, laneFront)
        if distance < shortestDistance then
            shortestDistance = distance
            closestLaneFront = laneFront
        end
    end
    
    if closestLaneFront ~= nil then
        e:Action_AttackMove(closestLaneFront)
    else
        local radiantFountain = Vector(-7174.000000,-6671.00000,0.000000)
        local direFountain = Vector(7023.000000,6450.000000,0.000000)
        e:Action_AttackMove((radiantFountain + direFountain) / 2)
    end
end

function f.IsNearLaneFront(e)
    local threshold = 1600
    for _, lane in pairs({LANE_TOP, LANE_MID, LANE_BOT}) do
        local laneFront = GetLaneFrontLocation(GetTeam(), lane, 0)
        if GetUnitToLocationDistance(e, laneFront) <= threshold then
            return true
        end
    end
    return false
end

function f.IsUnitAroundLocation(location, radius)
    for i, player in pairs(GetTeamPlayers(GetOpposingTeam())) do
        if IsHeroAlive(player) then
            local lastSeen = GetHeroLastSeenInfo(player)
            if lastSeen ~= nil then
                local info = lastSeen[1]
                if info ~= nil and g.GetDistance(location, info.location) <= radius and info.time_since_seen < 1.0 then
                    return true
                end
            end
        end
    end
    return false
end

function f.CouldBlade(e, location)
    local blade = g.IsItemAvailable("item_quelling_blade")
    if blade == nil then
        blade = g.IsItemAvailable("item_bfury")
    end
    
    if blade ~= nil and blade:IsFullyCastable() then
        local nearbyTrees = e:GetNearbyTrees(380)
        local distance = GetUnitToLocationDistance(e, location)
        local point1 = g.Site.GetXUnitsTowardsLocation(e, location, 32)
        local point2 = g.Site.GetXUnitsTowardsLocation(e, location, distance - 32)
        
        for _, tree in pairs(nearbyTrees) do
            if tree ~= nil then
                local treeLocation = GetTreeLocation(tree)
                local result = PointToLineDistance(point1, point2, treeLocation)
                if result ~= nil and result.within and result.distance <= 96 and g.GetLocationToLocationDistance(treeLocation, location) < distance then
                    e:Action_UseAbilityOnTree(blade, tree)
                    return true
                end
            end
        end
    end
    
    return false
end

function f.CouldBlink(e, location)
    local blinkRange = 1199
    local blink = g.IsItemAvailable("item_blink")
    local heroName = e:GetUnitName()
    
    if heroName == "npc_dota_hero_antimage" then
        blink = e:GetAbilityByName("antimage_blink")
        blinkRange = blink:GetSpecialValueInt('AbilityCastRange')
    end
    
    if heroName == "npc_dota_hero_queenofpain" then
        blink = e:GetAbilityByName("queenofpain_blink")
        blinkRange = g.GetProperCastRange(false, e, blink:GetCastRange())
    end
    
    if blink ~= nil and blink:IsFullyCastable() and g.IsRunning(e) then
        local distance = GetUnitToLocationDistance(e, location)
        local blinkLocation = g.Site.GetXUnitsTowardsLocation(e, location, blinkRange)
        
        if distance <= 600 then
            return false
        elseif distance < blinkRange + 1 then
            if heroName == "npc_dota_hero_antimage" then
                e:Action_ClearActions(true)
                if not g.IsPTReady(e, ATTRIBUTE_INTELLECT) then
                    g.SetQueueSwitchPtToINT(e)
                end
                e:ActionQueue_UseAbilityOnLocation(blink, location)
                return true
            end
            e:Action_UseAbilityOnLocation(blink, location)
            return true
        elseif IsLocationPassable(blinkLocation) then
            if heroName == "npc_dota_hero_antimage" then
                e:Action_ClearActions(true)
                if not g.IsPTReady(e, ATTRIBUTE_INTELLECT) then
                    g.SetQueueSwitchPtToINT(e)
                end
                e:ActionQueue_UseAbilityOnLocation(blink, blinkLocation)
                return true
            end
            e:Action_UseAbilityOnLocation(blink, blinkLocation)
            return true
        end
    end
    
    return false
end

function f.IsLocCanBeSeen(location)
    if GetUnitToLocationDistance(e, location) < 180 then
        return true
    end
    
    local offset1 = location + Vector(5, 0)
    local offset2 = location + Vector(0, 10)
    local offset3 = location + Vector(-15, 0)
    local offset4 = location + Vector(0, -20)
    
    return IsLocationVisible(offset4) and IsLocationVisible(offset3) and IsLocationVisible(offset1) and IsLocationVisible(offset2) and IsRadiusVisible(location, 10)
end
