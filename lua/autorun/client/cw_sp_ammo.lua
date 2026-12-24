matproxy.Add({
    name = "CW_SP_Ammo",
    init = function(self, mat, values)
        self.prefix = "ammocounter/plate_re45/numbers_plate"
    end,
    bind = function(self, mat, ent)
        if not IsValid(LocalPlayer()) then return end
        local weapon = LocalPlayer():GetActiveWeapon()
        if not IsValid(weapon) or weapon:GetClass() ~= "cw_smartpistol" then return end
        local size = weapon.Primary and weapon.Primary.ClipSize
        if not size or size <= 0 then size = weapon:GetMaxClip1() end
        if not size or size <= 0 then return end
        local level = math.Clamp(math.ceil(weapon:Clip1() * 9 / size), 0, 9)
        mat:SetTexture("$basetexture", self.prefix .. level)
    end
})