local att = {}
att.name = "tcw_stinger_starstreak"
att.displayName = "Starstreak Conversion"
att.displayNameShort = "Starstreak"
att.StarstreakBlastDamage = 100 -- Damage points
att.StarstreakImpactDamage = 200 -- Damage points
att.StarstreakSpeed = 1500 -- Hammer units per second
att.laserRange = 4096
att.laserBeamRange = 75
att.colorType = CustomizableWeaponry.colorableParts.COLOR_TYPE_BEAM
att.LaserPosAdjust = Vector(6.35, 15, 1.8)
att.LaserAngAdjust = Angle(-17.9, -1.4, 0)

if CLIENT then
	att.displayIcon = surface.GetTextureID("atts/mw3")
	att.reticle = "cw2/reticles/aim_reticule"
	local laserBeam = Material("sprites/physbeam")
	local laserDot = Material("sprites/glow04_noz")
	local laserTrace = {}
	att.description = {
		[1] = {t = "Laser-guided, semi-automatic conversion", c = CustomizableWeaponry.textColors.COSMETIC},
		[2] = {t = "Aim down sights near valid targets for assisted guidance", c = CustomizableWeaponry.textColors.COSMETIC},
		[3] = {t = "Increases capacity to 10 rounds", c = CustomizableWeaponry.textColors.POSITIVE},
		[4] = {t = "Decreases blast damage to 100", c = CustomizableWeaponry.textColors.NEGATIVE},
		[5] = {t = "Decreases missile velocity to 28.58 M/s", c = CustomizableWeaponry.textColors.NEGATIVE}
	}

	function att:elementRender()
		local owner = self:GetOwner()
		if not IsValid(owner) or owner:GetActiveWeapon() ~= self or not IsValid(self.CW_VM) then return end
		if owner:KeyDown(IN_SPEED) or self.dt.State == CW_RUNNING then return end
		if self.dt.Safe or self.FireMode == "safe" then return end
		if self.ReloadDelay and CurTime() < self.ReloadDelay then return end

		local viewModel = self.CW_VM
		local sequence = viewModel:GetSequenceName(viewModel:GetSequence())
		local cycle = viewModel:GetCycle()
		local sequenceName = sequence and string.lower(sequence) or ""
		local isReloadSequence = string.find(sequenceName, "reload", 1, true)
			or string.find(sequenceName, "insert", 1, true)
		if isReloadSequence and cycle < 0.99 then return end

		local viewModels = {{model = self.CW_VM, mirrored = false, hand = "primary"}}
		if self.isDualwield and IsValid(self.CW_VM2) then
			viewModels[#viewModels + 1] = {model = self.CW_VM2, mirrored = true, hand = "mirrored"}
		end

		for _, handData in ipairs(viewModels) do
			local emitterViewModel = handData.model
			local position = emitterViewModel:GetPos()
			local sourceAngles = self:getLaserAngles(emitterViewModel)
			local angles = Angle(sourceAngles.p, sourceAngles.y, sourceAngles.r)
			local angleAdjust = att.LaserAngAdjust or Angle(0, 0, 0)

			angles:RotateAroundAxis(angles:Right(), angleAdjust.p)
			angles:RotateAroundAxis(angles:Up(), angleAdjust.y)
			angles:RotateAroundAxis(angles:Forward(), angleAdjust.r)

			local direction = angles * 1
			if not self.freeAimOn and self.dt.State == CW_AIMING then
				local viewPunch = owner:GetViewPunchAngles()
				direction.p = owner:EyeAngles().p + viewPunch.p
			end
			local forward = direction:Forward()
			local posAdjust = att.LaserPosAdjust or Vector(0, 0, 0)
			local offsetX = handData.mirrored and not self.ViewModelFlip and -posAdjust.x or posAdjust.x
			local laserStart = position
				+ angles:Right() * offsetX
				+ angles:Forward() * posAdjust.y
				+ angles:Up() * posAdjust.z

			laserTrace.start = laserStart
			laserTrace.endpos = laserStart + forward * att.laserRange
			laserTrace.filter = owner
			laserTrace.mask = MASK_SHOT
			local trace = util.TraceLine(laserTrace)

			self._laserLastPosByAttachment = self._laserLastPosByAttachment or {}
			local lastPosByHand = self._laserLastPosByAttachment[att.name]
			if not lastPosByHand then
				lastPosByHand = {}
				self._laserLastPosByAttachment[att.name] = lastPosByHand
			end
			local lastLaserPos = lastPosByHand[handData.hand] or trace.HitPos
			lastPosByHand[handData.hand] = lastLaserPos

			local distance = math.Clamp(att.laserRange * trace.Fraction, 0, att.laserBeamRange)
			local uv = math.max(distance / 32, 1)
			if util.PointContents(trace.HitPos) != CONTENTS_SOLID and not self.NearWall then
				local renderColor = self:getSightColor(att.name) or Color(255, 0, 0, 255)
				local laserHQ = GetConVarNumber("cw_laser_quality") > 1
				render.SetBlend(1)
				renderColor.a = 255
				render.SetMaterial(laserBeam)
				render.DrawBeam(laserStart + forward, trace.HitPos, 1, 1, 5000, renderColor)
				render.DrawBeam(laserStart + forward, trace.HitPos, 1, 0, uv, renderColor)

				if laserHQ then
					render.DrawBeam(laserStart + forward, trace.HitPos, 1, 0, uv, renderColor)
					render.DrawBeam(laserStart + forward, trace.HitPos, 1, 0, uv, renderColor)
				end

				renderColor.a = 255
				render.SetMaterial(laserDot)
				if GetConVarNumber("cw_laser_blur") >= 1 then
					render.DrawBeam(lastLaserPos, trace.HitPos, 1.5, 0, 0.99, renderColor)
					local movement = math.Clamp(lastLaserPos:Distance(trace.HitPos), 0, 2)
					movement = 1 - movement / 2
					if movement < 2 then
						renderColor.a = 255 * movement
						render.DrawSprite(trace.HitPos, 1.5, 1.5, renderColor)
						if laserHQ then
							renderColor.a = 33 * movement
							render.DrawSprite(trace.HitPos, 3, 3, renderColor)
						end
					end
				else
					render.DrawSprite(trace.HitPos, 1.5, 1.5, renderColor)
					if laserHQ then
						renderColor.a = 33
						render.DrawSprite(trace.HitPos, 3, 3, renderColor)
					end
				end

				lastPosByHand[handData.hand] = trace.HitPos
			end
		end
	end
end

function att:attachFunc()
	self.StarstreakOriginalFireModes = self.StarstreakOriginalFireModes or self.FireModes
	self.StarstreakOriginalClipSize = self.StarstreakOriginalClipSize or self.Primary.ClipSize
	self.StarstreakOriginalClipSizeOrig = self.StarstreakOriginalClipSizeOrig or self.Primary.ClipSize_Orig
	self.StarstreakOriginalAutomatic = self.StarstreakOriginalAutomatic
	if self.StarstreakOriginalAutomatic == nil then
		self.StarstreakOriginalAutomatic = self.Primary.Automatic
	end
	self.StarstreakOriginalAuto = self.StarstreakOriginalAuto
	if self.StarstreakOriginalAuto == nil then
		self.StarstreakOriginalAuto = self.Primary.Auto
	end

	self.PrintName = "Starstreak"
	self.Trivia = {text = "The Starstreak is a special laser-guided variant, which was used by SAS operators to engage a large number of Inner Circle aircraft.", x = -310, y = -500}
	self.Primary.ClipSize = 10
	self.Primary.ClipSize_Orig = 10
	self.Primary.Automatic = false
	self.Primary.Auto = false
	self.FireModes = {"semi", "safe"}
	self.FireModes.last = 1
	self.StarstreakBlastDamage = att.StarstreakBlastDamage
	self.StarstreakImpactDamage = att.StarstreakImpactDamage
	self.StarstreakSpeed = att.StarstreakSpeed
	self:SelectFiremode("semi")
	self:SetClip1(10)
end

function att:detachFunc()
	self.PrintName = "FIM-92 Stinger"
	self.Trivia = {text = "One of the most recognizable anti-air missile launchers, the FIM-92 Stinger is highly effective, with a lengthy history to back it up.", x = -300, y = -500}
	self.FireModes = self.StarstreakOriginalFireModes or {"single", "safe"}
	self.Primary.ClipSize = self.StarstreakOriginalClipSize or self.Primary.ClipSize_ORIG_REAL
	self.Primary.ClipSize_Orig = self.StarstreakOriginalClipSizeOrig or self.Primary.ClipSize_ORIG_REAL
	self.Primary.Automatic = self.StarstreakOriginalAutomatic
	self.Primary.Auto = self.StarstreakOriginalAuto
	local excessAmmo = math.max(self:Clip1() - self.Primary.ClipSize, 0)
	if excessAmmo > 0 then
		if SERVER and IsValid(self:GetOwner()) then
			self:GetOwner():GiveAmmo(excessAmmo, self.Primary.Ammo, true)
		end
		self:SetClip1(self.Primary.ClipSize)
	end

	self.StarstreakBlastDamage = nil
	self.StarstreakImpactDamage = nil
	self.StarstreakSpeed = nil
	self:SelectFiremode("single")
	if IsValid(self.StarstreakCheckSoundPlayer) then
		self.StarstreakCheckSoundPlayer:StopSound("zeron/stinger/check.wav")
	end
	self.StarstreakCheckSoundPlayer = nil
	self.NextStarstreakCheckSound = nil
	if self.UpdateStarstreakInboundSound then
		self:UpdateStarstreakInboundSound(nil)
	end
	self.StarstreakAssistTarget = nil
	self.StarstreakAssistPart = nil
	self.StarstreakAssistPointLocal = nil
end

CustomizableWeaponry:registerAttachment(att)
