-- FuncLib/systems/six_slots.lua : original Paradox code.
-- Detects when a hero already carries 6 "major" finished items in the main inventory.
-- A slot counts only for a big completed item (Butterfly, Battle Fury, BKB, Satanic, ...),
-- NOT for components, consumables, boots or cheap early items.
local S = {}

local CONSUMABLE = {
    item_tpscroll=true, item_ward_observer=true, item_ward_sentry=true, item_ward_dispenser=true,
    item_dust=true, item_smoke_of_deceit=true, item_tango=true, item_double_tango=true,
    item_flask=true, item_clarity=true, item_enchanted_mango=true, item_faerie_fire=true,
    item_blood_grenade=true, item_infused_raindrop=true, item_bottle=true, item_cheese=true,
    item_refresher_shard=true, item_aghanims_shard=true, item_tome_of_knowledge=true,
    item_famango=true, item_great_famango=true, item_greater_famango=true, item_aegis=true,
    item_magic_stick=true, item_magic_wand=true,
}

-- Built items that are still components of a bigger item (do not count as a finished slot).
local COMPONENT = {
    item_sange=true, item_yasha=true, item_kaya=true, item_perseverance=true,
    item_vanguard=true, item_hood_of_defiance=true, item_soul_booster=true,
    item_headdress=true, item_buckler=true, item_ring_of_basilius=true,
    item_urn_of_shadows=true, item_medallion_of_courage=true, item_helm_of_iron_will=true,
    item_mask_of_madness=true, item_quelling_blade=true, item_stout_shield=true,
    item_orb_of_venom=true, item_blight_stone=true, item_orb_of_frost=true,
    item_lesser_crit=true, item_dragon_lance=true, item_maelstrom=true,
}

-- Boots never count as a "core" slot.
local BOOTS = {
    item_boots=true, item_phase_boots=true, item_power_treads=true, item_arcane_boots=true,
    item_tranquil_boots=true, item_travel_boots=true, item_travel_boots_2=true,
    item_guardian_greaves=true,
}

-- Finished items that have no components.
local STANDALONE = {
    item_blink=true, item_moon_shard=true,
}

local function IsMajor(name)
    if name==nil then return false end
    if string.find(name,"recipe") then return false end
    if CONSUMABLE[name] or COMPONENT[name] or BOOTS[name] then return false end
    local cost = GetItemCost(name) or 0
    if cost < 1800 then return false end
    if STANDALONE[name] then return true end
    local ok, comps = pcall(GetItemComponents, name)
    if ok and type(comps)=="table" and #comps > 0 then return true end
    return false
end

function S.MajorItemCount(bot)
    if bot==nil then return 0 end
    local n=0
    for slot=0,5 do
        local it=bot:GetItemInSlot(slot)
        if it~=nil and IsMajor(it:GetName()) then n=n+1 end
    end
    return n
end

function S.IsSixSlotted(bot)
    return S.MajorItemCount(bot) >= 6
end

return S
