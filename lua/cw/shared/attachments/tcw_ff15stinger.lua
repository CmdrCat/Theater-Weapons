local att = {}
att.name = "tcw_ff15stinger"
att.displayName = "FF-15 Stinger Variant"
att.displayNameShort = "FF-15"

if CLIENT then
	att.displayIcon = surface.GetTextureID("atts/cgi")
	att.description = {[1] = {t = "Programmable ammunition can be switched by changing fire modes between Free-Fire / Lock-On.", c = CustomizableWeaponry.textColors.COSMETIC},
					   [2] = {t = "Free-Fire mode allows for firing HE missiles without target acquisition.", c = CustomizableWeaponry.textColors.COSMETIC},
					   [3] = {t = "Lock-On mode allows for locking onto any entity and synthetic/large beings with anti-armor missiles.", c = CustomizableWeaponry.textColors.COSMETIC},
					   [4] = {t = "Increases capacity to 10 rounds", c = CustomizableWeaponry.textColors.POSITIVE},
					   [5] = {t = "Decreases blast damage to 215 / 750", c = CustomizableWeaponry.textColors.NEGATIVE},
					   [6] = {t = "Increases Free-Fire missile blast radius to 9.5 M", c = CustomizableWeaponry.textColors.POSITIVE}}
end

function att:attachFunc()
	self.PrintName = "FF-15 Stinger"
	self.StingerOriginalFireModes = self.StingerOriginalFireModes or self.FireModes
	self.StingerOriginalFireModesEnabled = self.StingerOriginalFireModesEnabled or self.FiremodesEnabled
	self.FireModes = {"tcw_stinger_freefire", "tcw_stinger_lockon"}
	self.FireModes.last = 1
	self.FiremodesEnabled = true
	self:SelectFiremode("tcw_stinger_freefire")
end

function att:detachFunc()
	self.PrintName = "FIM-92 Stinger"
	self.FireModes = self.StingerOriginalFireModes or {"single", "safe"}
	self.FiremodesEnabled = self.StingerOriginalFireModesEnabled
	self:SelectFiremode("single")
end

CustomizableWeaponry:registerAttachment(att)
