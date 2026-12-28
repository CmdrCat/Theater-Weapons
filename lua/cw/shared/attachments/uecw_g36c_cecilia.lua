local att = {}
att.name = "uecw_g36c_cecilia"
att.displayName = "Snotra Conversion"
att.displayNameShort = "Snotra"

att.statModifiers = {FireDelayMult = 122 / 253}

if CLIENT then
	att.displayIcon = surface.GetTextureID("atts/cecilia")
	att.description = {[1] = {t = "Resilient Mind: After reloading, gain 20 armor", c = CustomizableWeaponry.textColors.FIRE}}
end

function att:attachFunc()
	self.PrintName = "Snotra"
	self.FireSound = "CW_SCARL_FIRE"
	self.FireSoundSuppressed = "CW_SCARL_FIRE_SUPPRESSED"
	self.Trivia = {text = "Even the finest mediators and negotiators need security in the worst of times.", x = 0, y = -800}

	self.CeciliaOriginalThink = self.IndividualThink

	self.IndividualThink = function(wep)
		if wep.CeciliaOriginalThink and wep.CeciliaOriginalThink ~= wep.IndividualThink then
            wep.CeciliaOriginalThink(wep)
        end
		local owner = wep.Owner

		if wep.ReloadDelay then
            wep.CeciliaReloading = true
            return
        end

        if wep.CeciliaReloading then
            wep.CeciliaReloading = false

            if SERVER and IsValid(owner) and owner:IsPlayer() and owner:Armor() < 100 then
				owner:SetArmor(math.min(owner:Armor() + 20, 100))
            end
        end
	end
end

function att:detachFunc()
	self.PrintName = "G36C"
	self.FireSound = "CW_G36C_FIRE"
	self.FireSoundSuppressed = "CW_G36C_FIRE_SUPPRESSED"
	self.Trivia = {text = "A compact German assault rifle that sees widespread use in modern militaries.", x = 0, y = -800}

	if self.CeciliaOriginalThink then
        self.IndividualThink = self.CeciliaOriginalThink
    end
	if SERVER then
		hook.Remove("PlayerDeath", "CeciliaKillTrack" .. self:GetClass())
	end

	self.CeciliaOriginalThink = nil
	self.CeciliaReloading = nil
	self.AbilityCharged = nil
end

CustomizableWeaponry:registerAttachment(att)