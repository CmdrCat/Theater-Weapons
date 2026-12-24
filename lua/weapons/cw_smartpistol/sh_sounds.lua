local path = "weapons/re45/"
CustomizableWeaponry:addFireSound("CW_SMART_RE45_FIRE", {
    path .. "fire_1.ogg", path .. "fire_2.ogg", path .. "fire_3.ogg"
}, 1, 95, CHAN_WEAPON, 100, 100)

local function event(frame, file)
    local name = "CW_SP_" .. file
    CustomizableWeaponry:addReloadSound(name, path .. "wpn_re45_" .. file .. ".ogg")
    return {time = frame / 30, sound = name}
end

SWEP.Sounds = {
    reload = {
        event(4, "reload_magpull_fr4_2ch_v1_01"),
        event(28, "reload_maginsert_fr28_2ch_v2_01"),
        event(37, "reload_magpat_fr35_2ch_v2_02"),
        event(40, "reload_handrest_fr40_2ch_v1_01")
    },
    reload_empty = {
        event(4, "emptyreload_magpull_fr4_2ch_v1_01"),
        event(27, "emptyreload_maginsert_fr27_2ch_v2_01"),
        event(47, "emptyreload_boltback_fr47_2ch_v1_01"),
        event(50, "emptyreload_boltfront_fr50_2ch_v2_01"),
        event(55, "emptyreload_handrest_fr55_2ch_v1_01")
    }
}