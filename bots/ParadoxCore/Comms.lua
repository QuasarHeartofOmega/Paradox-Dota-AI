-- ParadoxCore/Comms.lua : original Paradox code. Gank requests + TP response + listening.
local Fu=require(GetScriptDirectory().."/FuncLib/func_utils")
local Sp=require(GetScriptDirectory().."/ParadoxCore/Speech")
local C={}
local requests={}   -- {loc=,time=,lane=,from=}
local lastReq=0
-- GetTeamMember takes a 1-based team index, NOT a playerID. Convert playerID -> index.
local function HeroByPlayerID(pid)
    local ids=GetTeamPlayers(GetTeam())
    for i=1,#ids do if ids[i]==pid then return GetTeamMember(i) end end
    return nil
end
function C.Prune()
    local now=DotaTime(); local keep={}
    for _,r in ipairs(requests) do if now-r.time<12 then keep[#keep+1]=r end end
    requests=keep
end
function C.Register(loc,lane,from)
    C.Prune(); requests[#requests+1]={loc=loc,lane=lane,time=DotaTime(),from=from}
end
function C.RequestGank(bot,target)
    if bot==nil or target==nil then return end
    if DotaTime()-lastReq<8 then return end
    lastReq=DotaTime()
    local loc=target:GetLocation()
    C.Register(loc,nil,bot:GetPlayerID())
    local lang=(Fu.Customize and Fu.Customize.Localization) or "en"
    local line=Sp.CommentAction(bot,"gank",lang)
    if line then pcall(function() bot:ActionImmediate_Chat(line,true) end) end
end
local LANE_WORDS={top={"top","топ","верх"},mid={"mid","мид","центр"},bot={"bot","бот","низ","bottom"}}
function C.OnPlayerRequest(playerId,text)
    local t=string.lower(text or "")
    local isReq=string.find(t,"gank") or string.find(t,"ганг") or string.find(t,"help") or string.find(t,"помоги") or string.find(t,"来抓") or string.find(t,"ガンク")
    if not isReq then return end
    local hero=HeroByPlayerID(playerId)
    local loc=hero and hero:GetLocation() or nil
    local lane=nil
    for ln,words in pairs(LANE_WORDS) do for _,w in ipairs(words) do if string.find(t,w,1,true) then lane=ln end end end
    if loc then C.Register(loc,lane,playerId) end
end
local TOWERS={TOWER_TOP_1,TOWER_TOP_2,TOWER_TOP_3,TOWER_MID_1,TOWER_MID_2,TOWER_MID_3,TOWER_BOT_1,TOWER_BOT_2,TOWER_BOT_3}
local function nearestTower(loc)
    local best,bd=nil,1e9
    for _,tw in ipairs(TOWERS) do
        local ok,t=pcall(GetTower,GetTeam(),tw)
        if ok and t and not t:IsNull() and t:IsAlive() then
            local d=GetUnitToLocationDistance(t,loc)
            if d<bd then bd=d; best=t end
        end
    end
    return best
end
function C.RespondThink(bot)
    if bot==nil or not bot:IsAlive() then return end
    C.Prune()
    if #requests==0 then return end
    local pos=Fu.Role and Fu.Role.GetPosition(bot) or 3
    if pos~=4 and pos~=5 then return end
    local r=requests[#requests]
    if r.from==bot:GetPlayerID() then return end
    if DotaTime()-r.time>10 then return end
    local tp=Fu.IsItemAvailable and Fu.IsItemAvailable("item_tpscroll") or nil
    if tp==nil or not Fu.CanCastAbility(tp) then return end
    if bot:GetMana()<tp:GetManaCost() then return end
    local tower=nearestTower(r.loc)
    if tower and GetUnitToUnitDistance(bot,tower)>2500 then
        pcall(function() bot:ActionQueue_UseAbilityOnEntity(tp,tower) end)
    end
end
return C
