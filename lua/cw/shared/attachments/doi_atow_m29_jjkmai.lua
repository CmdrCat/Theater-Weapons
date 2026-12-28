local att = {}
att.name = "doi_atow_m29_jjkmai"
att.displayName = "Cursed Technique: Construction"
att.displayNameShort = "Cursed Technique"

att.statModifiers = {ReloadSpeedMult = 1}

if CLIENT then
	att.displayIcon = surface.GetTextureID("atts/cursedtechnique")
	att.description = {[1] = {t = "Construction: Fire a bullet reinforced with Cursed Energy, dealing double damage.", c = CustomizableWeaponry.textColors.CURSED},
                       [2] = {t = "Construction can be cast as long as the cylinder is empty, at the cost of 50 HP.", c = CustomizableWeaponry.textColors.CURSED}
                    }
end

function att:attachFunc()
	self.PrintName = "M629"
	self.Trivia = {text = "Mai Zenin's cursed technique allows her to create matter out of nothing at the cost of most of her cursed energy and severe backlash.", x = -850, y = -400}

	self.MaiOriginalThink = self.IndividualThink
    self.CursedDamage = self.Damage
    self.CursedRecoil = self.Recoil
    self.MaiLastClip = self:Clip1() or 0
    self.MaiCursedShotQueued = false
    self.MaiOriginalPrimaryAttack = self.PrimaryAttack

    self.PrimaryAttack = function(wep)
        local owner = wep.Owner
        if wep:Clip1() == 0 and IsValid(owner) and owner:KeyPressed(IN_ATTACK)
            and wep:canFireWeapon(1) and wep:canFireWeapon(2) and wep:canFireWeapon(3) and not wep.dt.Safe then
            return
        end

        return wep.MaiOriginalPrimaryAttack(wep)
    end

	self.IndividualThink = function(wep)
		if wep.MaiOriginalThink and wep.MaiOriginalThink ~= wep.IndividualThink then
            wep.MaiOriginalThink(wep)
        end
		local owner = wep.Owner
        local clip = wep:Clip1() or 0
        local previousClip = wep.MaiLastClip or clip
        local canFire = wep:canFireWeapon(1) and wep:canFireWeapon(2) and wep:canFireWeapon(3) and not wep.dt.Safe

        if clip == 0 then
            wep.SemiAutoTriggerBuffer = 0
            wep.SemiAutoQueuedShot = false
            if previousClip == 0 and wep.Owner:KeyPressed(IN_ATTACK) and canFire then
                wep.MaiCursedShotQueued = true
            end
        else
            wep.MaiCursedShotQueued = false
        end

        if wep.MaiCursedShotQueued and (not canFire or clip ~= 0) then
            wep.MaiCursedShotQueued = false
        end

        -- Fire the queued reinforced bullet as soon as the regular shot cooldown ends.
        if wep.MaiCursedShotQueued and CurTime() >= wep:GetNextPrimaryFire() then
            wep.MaiCursedShotQueued = false
            local healthAfterCost = owner:Health() - 50
            wep:SetClip1(1)
            owner:SetHealth(math.max(healthAfterCost, 0))
            wep.Damage = wep.CursedDamage * 2  
            wep.Recoil = wep.CursedRecoil * 2
            wep.FireSound = "CW_BER_BULL_FIRE"
            wep:PrimaryAttack()

            if SERVER and healthAfterCost <= 0 then
                owner:Kill()
            end
        end
        wep.Damage = wep.CursedDamage -- Resets damage after firing the reinforced bullet
        wep.Recoil = wep.CursedRecoil -- Resets recoil after firing the reinforced bullet

        wep.MaiLastClip = clip
	end

end

function att:detachFunc()
	self.PrintName = "M29"
	self.Trivia = {text = "Fire quickly for double-action or slower for single-action.", x = -350, y = -400}

	if self.MaiOriginalThink then
        self.IndividualThink = self.MaiOriginalThink
    end
    if self.MaiOriginalPrimaryAttack then
        self.PrimaryAttack = self.MaiOriginalPrimaryAttack
    end

	self.MaiOriginalThink = nil
    self.MaiOriginalPrimaryAttack = nil
    self.MaiLastClip = nil
    self.MaiCursedShotQueued = nil
end

CustomizableWeaponry:registerAttachment(att)