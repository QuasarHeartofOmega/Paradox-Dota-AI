-- ParadoxCore/Jungle.lua : original Paradox code. One bot per camp (claim registry).
local J={}
local claims={}   -- key -> {id=,time=}
local function key(camp)
    if camp.idx~=nil then return tostring(camp.idx) end
    local l=camp.cattr and camp.cattr.location
    if l then return math.floor(l.x)..","..math.floor(l.y) end
    return nil
end
function J.Prune()
    local now=DotaTime(); local keep={}
    for k,v in pairs(claims) do if now-v.time<20 then keep[k]=v end end
    claims=keep
end
function J.Filter(bot,camps)
    J.Prune()
    if camps==nil then return camps end
    local id=bot:GetPlayerID(); local out={}
    for _,c in ipairs(camps) do
        local k=key(c); local cl=k and claims[k]
        if cl==nil or cl.id==id or DotaTime()-cl.time>=20 then out[#out+1]=c end
    end
    if #out==0 then return camps end
    return out
end
function J.Claim(bot,camp)
    local k=key(camp); if k then claims[k]={id=bot:GetPlayerID(),time=DotaTime()} end
end
return J
