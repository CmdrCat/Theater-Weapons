local att = {}
att.name = "doi_atow_kalashniluger"
att.displayName = "Kalishniluger"
att.displayNameShort = "AK"

att.statModifiers = {FireDelayMult = -29 / 85,
					 DamageMult = -3 / 26,
					 RecoilMult = -0.25,
					 VelocitySensitivityMult = 0.5}

if CLIENT then
	att.displayIcon = surface.GetTextureID("atts/khyber")
	att.description = {[1] = {t = "AR receiver and integrated suppressor allows for a higher fire rate at the cost of lethality.", c = CustomizableWeaponry.textColors.COSMETIC},
					   [2] = {t = "Increases damage fall off by 23%", c = CustomizableWeaponry.textColors.NEGATIVE}
					  }
end

function att:attachFunc()
	self.SprintingEnabled = true
	self.KalishnilugerPos = Vector(0, -6, 0)
	self.KalishnilugerAng = Vector(0, 0, 4.698)
	self.ForegripOverride = true
    self.ForegripParent = "kalish"
	self:setupCurrentIronsights(self.KalishnilugerIronPos, self.KalishnilugerIronAng)
	if not self:isAttachmentActive("sights") then
		self:updateIronsights("KalishnilugerIron")
	else
		self:updateIronsights("KalishnilugerReflex")
	end

	self:CycleFiremodes() 
	self.FireModes = {"semi","safe","auto"}
	self:CycleFiremodes()
	self:CycleFiremodes()

	if CLIENT and self.AttachmentModelsVM and self.AttachmentModelsVM.doi_atow_kalashniluger then
		local models = self.AttachmentModelsVM.doi_atow_kalashniluger.models

		local handguard = models[1] and models[1].ent
		local stock = models[2] and models[2].ent

		if IsValid(handguard) then
			handguard:SetBodygroup(0, 1)
			handguard:SetBodygroup(1, 1)
			handguard:SetBodygroup(2, 1)
			handguard:SetBodygroup(3, 0)
			handguard:SetBodygroup(4, 1)
			handguard:SetBodygroup(5, 1)
		end

		if IsValid(stock) then
			stock:SetBodygroup(0, 1)
			stock:SetBodygroup(1, 1)
			stock:SetBodygroup(2, 0)
			stock:SetBodygroup(3, 1)
			stock:SetBodygroup(4, 1)
			stock:SetBodygroup(5, 1)
		end
	end
end

function att:detachFunc()
	self.SprintingEnabled = false
	self.KalishnilugerPos = nil
    self.KalishnilugerAng = nil
	self.ForegripOverride = false
    self.ForegripParent = "none"
	self:revertToOriginalIronsights()

	self:CycleFiremodes()
	self.FireModes = {"semi","safe"}
	self:CycleFiremodes()
	self:CycleFiremodes()
end

CustomizableWeaponry:registerAttachment(att)