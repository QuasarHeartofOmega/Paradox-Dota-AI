-- ParadoxCore/Persona.lua : original Paradox code. Per-bot kindness 1..10 (stable).
local P={}
local seed={}
function P.Kindness(bot)
    if bot==nil then return 5 end
    local id=bot:GetPlayerID()
    if seed[id] then return seed[id] end
    local k=((id*7919+13)%10)+1
    seed[id]=k; return k
end
function P.Tier(bot)
    local k=P.Kindness(bot)
    if k<=3 then return "toxic" elseif k<=7 then return "normal" else return "polite" end
end
function P.ProfanityChance(bot)
    return math.max(0,(11-P.Kindness(bot)))/10
end
return P
