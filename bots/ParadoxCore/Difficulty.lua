-- ParadoxCore/Difficulty.lua : original Paradox code.
-- Difficulty is read from the Dota 2 lobby via GetGameDifficulty() (Easy..Unfair).
local D = {}
local cache = { t = -1, val = nil }
local PASSIVE = DOTA_BOT_DIFFICULTY_PASSIVE or 0
local EASY    = DOTA_BOT_DIFFICULTY_EASY    or 1
local MEDIUM  = DOTA_BOT_DIFFICULTY_MEDIUM  or 2
local HARD    = DOTA_BOT_DIFFICULTY_HARD    or 3
local UNFAIR  = DOTA_BOT_DIFFICULTY_UNFAIR  or 4
function D.Get()
    local now = DotaTime()
    if cache.val ~= nil and now - cache.t < 1.0 then return cache.val end
    local ok, v = pcall(GetGameDifficulty)
    v = (ok and v) or MEDIUM
    cache.t, cache.val = now, v
    return v
end
function D.HumanFactor()
    local d = D.Get()
    if d <= PASSIVE then return 1.0 end
    if d == EASY then return 0.85 end
    if d == MEDIUM then return 0.55 end
    if d == HARD then return 0.25 end
    return 0.04
end
function D.SkillFactor()
    local d = D.Get()
    if d <= PASSIVE then return 0.2 end
    if d == EASY then return 0.4 end
    if d == MEDIUM then return 0.6 end
    if d == HARD then return 0.85 end
    return 1.0
end
function D.Name()
    local d = D.Get()
    return ({ [PASSIVE]="Passive", [EASY]="Easy", [MEDIUM]="Medium", [HARD]="Hard", [UNFAIR]="Unfair" })[d] or "Medium"
end
return D
