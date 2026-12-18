-- ParadoxCore/Humanize.lua : original Paradox code.
-- Human-factor simulation: reaction delay, aim jitter (misses), forgotten wards, tower-dive errors.
local D = require(GetScriptDirectory().."/ParadoxCore/Difficulty")
local H = {}
local state = {}
local function S(bot)
    local id = bot:GetPlayerID()
    if not state[id] then state[id] = { nextAction = 0 } end
    return state[id]
end
local function ReactionDelay(bot)
    local hf = D.HumanFactor()
    return 0.03 + 0.12 * hf + RandomFloat(0, 0.05) * hf
end
function H.GateAction(bot)
    if bot == nil then return true end
    local s = S(bot)
    local now = DotaTime()
    if now < s.nextAction then return false end
    s.nextAction = now + ReactionDelay(bot)
    return true
end
function H.AimOffset(bot, loc, castRange)
    if loc == nil then return loc end
    local hf = D.HumanFactor()
    if RandomFloat(0,1) > 0.35 * hf then return loc end
    if RandomFloat(0,1) > (0.10 + 0.45 * hf) then return loc end
    local r = (castRange or 600) * (0.04 + 0.10 * hf)
    local ang = RandomFloat(0, 2*math.pi)
    return loc + Vector(math.cos(ang)*r, math.sin(ang)*r, 0)
end
function H.ShouldForgetWard(bot)
    return RandomFloat(0,1) < (0.05 + 0.30 * D.HumanFactor())
end
function H.ShouldDive(bot)
    if bot==nil or not bot:IsAlive() then return false end
    local ok,Fu=pcall(require,GetScriptDirectory()..'/FuncLib/func_utils')
    if not ok or not Fu then return false end
    local hp=Fu.GetHP(bot)
    if hp<0.3 then return false end
    local en=Fu.GetNearbyHeroes(bot,1200,true,BOT_MODE_NONE) or {}
    for _,e in ipairs(en) do
        if Fu.IsValidHero(e) and e:IsAlive() then
            local ehp=Fu.GetHP(e)
            if ehp<0.4 and hp>0.45 then return true end
            if ehp<0.25 and hp>0.3 then return true end
        end
    end
    return false
end
function H.Reset(bot) if bot then state[bot:GetPlayerID()] = nil end end
return H
