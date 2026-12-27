local att = {}
att.name = "tcw_ff15stinger"
att.displayName = "FF-15 Stinger Variant"
att.displayNameShort = "FF-15"

if CLIENT then
	att.displayIcon = surface.GetTextureID("atts/cgi")
	att.description = {[1] = {t = "Programmable ammunition can be switched by changing fire modes between Free-Fire / Lock-On.", c = CustomizableWeaponry.textColors.COSMETIC},
					   [2] = {t = "Free-Fire mode allows for firing HE missiles without target acquisition.", c = CustomizableWeaponry.textColors.COSMETIC},
					   [3] = {t = "Lock-On mode allows for locking onto any entity and synthetic/large beings with anti-armor missiles.", c = CustomizableWeaponry.textColors.COSMETIC},
					   [4] = {t = "Decreases blast damage to 215 / 750", c = CustomizableWeaponry.textColors.NEGATIVE},
					   [5] = {t = "Increases Free-Fire missile blast radius to 9.5 M", c = CustomizableWeaponry.textColors.POSITIVE}}
end

function att:attachFunc()
	self.PrintName = "FF-15 Stinger"
	self.Trivia = {text = "Conceptualized after World War IV, the FF-15 Stinger is a more cost-effective variant that allowed operators the choice to free-fire in a pinch.", x = -375, y = -500}
	self.StingerOriginalFireModes = self.StingerOriginalFireModes or self.FireModes
	self.StingerOriginalFireModesEnabled = self.StingerOriginalFireModesEnabled or self.FiremodesEnabled
	self.FireModes = {"tcw_stinger_freefire", "tcw_stinger_lockon"}
	self.FireModes.last = 1
	self.FiremodesEnabled = true
	self:SelectFiremode("tcw_stinger_freefire")
end

function att:detachFunc()
	self.PrintName = "FIM-92 Stinger"
	self.Trivia = {text = "One of the most recognizable anti-air missile launchers, the FIM-92 Stinger is highly effective, with a lengthy history to back it up.", x = -300, y = -500}
	self.FireModes = self.StingerOriginalFireModes or {"single", "safe"}
	self.FiremodesEnabled = self.StingerOriginalFireModesEnabled
	self:SelectFiremode("single")
end

CustomizableWeaponry:registerAttachment(att)
