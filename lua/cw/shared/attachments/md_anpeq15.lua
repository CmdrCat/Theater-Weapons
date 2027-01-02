local att = {}
att.name = "md_anpeq15"
att.displayName = "AN/PEQ-15"
att.displayNameShort = "AN/PEQ"
att.laserRange = 4096
att.laserBeamRange = 75
att.colorType = CustomizableWeaponry.colorableParts.COLOR_TYPE_BEAM

--Horiz, In/Out, Vert
att.LaserPosAdjust = Vector(0.5, 0, 0.15)

att.statModifiers = {VelocitySensitivityMult = -0.2,
HipSpreadMult = -0.5,
DrawSpeedMult = -0.1,
MaxSpreadIncMult = -0.25}

if CLIENT then
	att.displayIcon = surface.GetTextureID("atts/anpeq15")
	att.description = {
		[1] = {t = "Provides an adjustable laser sight.", c = CustomizableWeaponry.textColors.POSITIVE}
	}

	local beam = Material("effects/laser1")
	local laserDot = Material("sprites/glow04_noz")
	
	att.reticle = "cw2/reticles/aim_reticule"
	local td = {}
	
	function att:elementRender()
		local modelData = self.AttachmentModelsVM.md_anpeq15
		if modelData and modelData.models then
			modelData = modelData.models[1]
		end

		if not modelData or not IsValid(modelData.ent) then
			return
		end

		local function drawLaser(pos, sourceAng, mirrored, hand)
			local ang = Angle(sourceAng.p, sourceAng.y, sourceAng.r)
			local angs = nil

			if not self.freeAimOn and self.dt.State == CW_AIMING then
				angs = self.LaserAngAdjustAim
			end
			angs = angs or self.LaserAngAdjust

			ang:RotateAroundAxis(ang:Right(), angs.p)
			ang:RotateAroundAxis(ang:Up(), angs.y)
			ang:RotateAroundAxis(ang:Forward(), angs.r)

			local dir = ang * 1
			if not self.freeAimOn and self.dt.State == CW_AIMING then
				local vp = self.Owner:GetViewPunchAngles()
				dir.p = self.Owner:EyeAngles().p + vp.p
			end
			local fw = dir:Forward()

			local lpa = self.LaserPosAdjust or att.LaserPosAdjust or Vector(0, 0, 0)
			local offsetX = mirrored and not self.ViewModelFlip and -lpa.x or lpa.x
			local laserPos = pos + ang:Right() * offsetX + ang:Forward() * lpa.y + ang:Up() * lpa.z

			td.start = laserPos
			td.endpos = td.start + fw * att.laserRange
			td.filter = self.Owner
			local tr = util.TraceLine(td)

			self._laserLastPosByAttachment = self._laserLastPosByAttachment or {}
			local lastPosByHand = self._laserLastPosByAttachment[att.name]
			if not lastPosByHand then
				lastPosByHand = {}
				self._laserLastPosByAttachment[att.name] = lastPosByHand
			end
			local lastLaserPos = lastPosByHand[hand] or tr.HitPos
			lastPosByHand[hand] = lastLaserPos

			local dist = att.laserRange * tr.Fraction
			if util.PointContents(tr.HitPos) != CONTENTS_SOLID and not self.NearWall then
				local renderColor = self:getSightColor(att.name)
				local laserHQ = GetConVarNumber("cw_laser_quality") > 1
				render.SetBlend(1)
				renderColor.a = 255
				render.SetMaterial(beam)
				render.DrawBeam(laserPos + fw, tr.HitPos, 1, 1, 0, renderColor)

				if laserHQ then
					renderColor.a = 50
					render.DrawBeam(laserPos + fw, laserPos + fw * dist, 0.6, 0, 0.99, renderColor)
					renderColor.a = 25
					render.DrawBeam(laserPos + fw, laserPos + fw * dist, 1, 0, 0.99, renderColor)
				end

				render.SetBlend(1)
				renderColor.a = 255
				render.SetMaterial(laserDot)

				if GetConVarNumber("cw_laser_blur") >= 1 then
					render.DrawBeam(lastLaserPos, tr.HitPos, 1.5, 0, 0.99, renderColor)
					local movement = math.Clamp(lastLaserPos:Distance(tr.HitPos), 0, 2)
					movement = 1 - (movement / 2)
					if movement < 2 then
						renderColor.a = 255 * movement
						render.DrawSprite(tr.HitPos, 5, 5, renderColor)
						if laserHQ then
							renderColor.a = 255 * movement
							render.DrawSprite(tr.HitPos, 10, 10, renderColor)
						end
					end
				else
					render.DrawSprite(tr.HitPos, 1.5, 1.5, renderColor)
					if laserHQ then
						renderColor.a = 33
						render.DrawSprite(tr.HitPos, 3, 3, renderColor)
					end
				end

				lastPosByHand[hand] = tr.HitPos
			end
		end

		self:forEachLaserPose(modelData, drawLaser)
	end
end

CustomizableWeaponry:registerAttachment(att)