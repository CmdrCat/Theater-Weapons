local att = {}
att.name = "doi_atow_kalashniluger"
att.displayName = "Kalishniluger"
att.displayNameShort = "AK"
att.SpeedDec = 5

att.statModifiers = {FireDelayMult = -0.624906227,
					 DamageMult = -0.416666667,
					 RecoilMult = -0.3,
					 HipSpreadMult = -0.2,
					 VelocitySensitivityMult = 1.5}

if CLIENT then
	att.displayIcon = surface.GetTextureID("atts/khyber")
	att.description = {[1] = {t = "Fully-automatic variant with AK furniture", c = CustomizableWeaponry.textColors.COSMETIC},
					   [2] = {t = "Decreases damage fall off by 25%", c = CustomizableWeaponry.textColors.POSITIVE}
					  }
end

function att:attachFunc()
	self.SprintingEnabled = true
	self.KalishnilugerPos = Vector(0, -6, 0)
	self.KalishnilugerAng = Vector(0, 0, 4.698)
	self.ForegripOverride = true

	self.CustomizePos = Vector(8, -1, 4)
	self.CustomizeAng = Vector(15, 45, 30)
	self.CustomizationMenuScale = 0.01
	self.CustomizationMenuOffset = Vector(0, 1, 0)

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
	self:revertToOriginalIronsights()

	self.CustomizePos = self.CustomizePos_Orig
	self.CustomizeAng = self.CustomizeAng_Orig
	self.CustomizationMenuScale = 0.0135
	self.CustomizationMenuOffset = Vector(0, 0, 0)

	self:CycleFiremodes()
	self.FireModes = {"semi","safe"}
	self:CycleFiremodes()
	self:CycleFiremodes()
end

CustomizableWeaponry:registerAttachment(att)