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
    return RandomFloat(0,1) < (0.02 + 0.18 * D.HumanFactor())
end
function H.Reset(bot) if bot then state[bot:GetPlayerID()] = nil end end
return H
