local cw = CustomizableWeaponry
cw:addFireSound("CW_HDR_FIRE", "iw8_hdr/fire/hdr_shot.ogg", 1, 110, CHAN_WEAPON, 100, 100)
cw:addFireSound("CW_HDR_SUPPRESSED", "iw8_hdr/fire/hdr_supp.wav", 1, 80, CHAN_WEAPON, 100, 100)

local registered = {}
local function event(frame, suffix)
    local name = "CW_HDR_" .. suffix
    if not registered[name] then
        local file = suffix == "drop" and "iw8_phys_mag_drop_ar_metal_concrete_03" or "wpn_iw8_hdr_" .. suffix .. "_1"
        cw:addReloadSound(name, "iw8_hdr/foley/" .. file .. ".wav")
        registered[name] = true
    end
    return {time = frame / 30, sound = name}
end

SWEP.Sounds = {
    draw_first = {event(1, "first_raise_start"), event(12, "first_raise_bolt_forward"),
        event(25, "first_raise_mvmnt"), event(40.5, "first_raise_end")},
    draw = {event(1, "start"), event(27.5, "first_raise_end")},
    bolt = {event(5.5, "bolt_back2"), event(18, "bolt_forward")},
    reload = {event(1, "start"), event(16.7, "mag_grab"), event(21.5, "mag_out"),
        event(70, "mag_in1"), event(79, "mag_in2"), event(88.3, "end")},
    reload_empty = {event(1, "empty_start"), event(1, "empty_bolt_back1"),
        event(36, "empty_mag_grab"), event(43.5, "empty_mag_out"), event(68, "drop"),
        event(86, "empty_mag_in1"), event(96, "empty_mag_in2"),
        event(118, "empty_end"), event(119, "empty_bolt_forward")},
    inspect = {event(3, "inspect_part1"), event(58, "inspect_part2"), event(117, "inspect_part3")}
}
SWEP.Sounds.bolt_ads = SWEP.Sounds.bolt
