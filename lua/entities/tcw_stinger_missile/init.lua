AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

local MISSILE_BOUNDS = Vector(3, 3, 3)

function ENT:Initialize()
	self:SetModel("models/zeron/projectile_stisaac.mdl")
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_BBOX)
	self:SetCollisionBounds(-MISSILE_BOUNDS, MISSILE_BOUNDS)
	self:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
	self:DrawShadow(false)

	self.LaunchTime = CurTime()
	self.ExpiresAt = self.LaunchTime + self.Lifetime
	self.LastThink = self.LaunchTime
	self.Travelled = 0
	self.Direction = self:GetForward():GetNormalized()
	self:SetArmed(false)
end

function ENT:SetLauncher(launcher)
	self.Launcher = launcher
end

function ENT:SetFreeFire(enabled)
	self.FreeFire = enabled == true
end

function ENT:SetLockTarget(target, weapon)
	self.LockTarget = target
	self._TheaterStingerTargetPart = weapon._TheaterStingerTargetPart
	self._TheaterStingerTargetPointLocal = weapon._TheaterStingerTargetPointLocal
end

function ENT:UpdateInboundSound(target)
	if self.InboundSoundTarget == target then return end

	self.InboundSoundGeneration = (self.InboundSoundGeneration or 0) + 1
	if IsValid(self.InboundSoundTarget) then
		self.InboundSoundTarget:StopSound("zeron/stinger/inbound.wav")
	end

	self.InboundSoundTarget = IsValid(target) and target or nil
	if not IsValid(self.InboundSoundTarget) then return end

	local generation = self.InboundSoundGeneration
	local soundDuration = SoundDuration("zeron/stinger/inbound.wav")
	local repeatDelay = 1.006

	local function playInboundSound()
		if not IsValid(self) then return end

		local currentTarget = self.InboundSoundTarget
		if self.InboundSoundGeneration ~= generation or not IsValid(target) or currentTarget ~= target then
			return
		end

		target:EmitSound("zeron/stinger/inbound.wav", 100, 100, 1, CHAN_ITEM)
		timer.Simple(repeatDelay, playInboundSound)
	end

	playInboundSound()
end

function ENT:OnRemove()
	self:UpdateInboundSound(nil)
end

function ENT:Detonate(position)
	if self.HasDetonated then return end
	self.HasDetonated = true

	position = position or self:GetPos()
	local attacker = IsValid(self:GetOwner()) and self:GetOwner() or self
	local damage = DamageInfo()
	damage:SetDamage(self.BlastDamage)
	damage:SetDamageType(DMG_BLAST)
	damage:SetAttacker(attacker)
	damage:SetInflictor(self)
	util.BlastDamageInfo(damage, position, self.BlastRadius)

	local effect = EffectData()
	effect:SetOrigin(position)
	util.Effect("Explosion", effect, true, true)
	self:Remove()
end

function ENT:Think()
	local now = CurTime()
	if now >= self.ExpiresAt then
		self:Detonate()
		return
	end

	local deltaTime = math.Clamp(now - self.LastThink, 0, 0.05)
	self.LastThink = now
	if deltaTime <= 0 then
		self:NextThink(now)
		return true
	end

	local position = self:GetPos()
	local targetPosition
	local targeting = TCWStingerTargeting
	local aircraft = self.LockTarget
	if IsValid(aircraft) then
		local blocked, flare = targeting.Countermeasures(aircraft)
		if blocked then
			if IsValid(flare) and (not UF or not isfunction(UF.IsFlareDecoyCandidate)
				or UF:IsFlareDecoyCandidate(self, aircraft, flare)) then
				self.FlareTarget = flare
			end
			-- Do not resume guidance on the aircraft when the flare burns out.
			self.LockTarget = nil
			self._TheaterStingerTargetPart = nil
			self._TheaterStingerTargetPointLocal = nil
			aircraft = nil
		end
	end

	local decoy = IsValid(self.FlareTarget)
	if decoy then
		targetPosition = self.FlareTarget:WorldSpaceCenter()
	elseif IsValid(aircraft) then
		targetPosition = targeting.TrackedPosition(self, aircraft)
	end

	self:UpdateInboundSound(not decoy and aircraft or nil)

	if targetPosition then
		local distance = position:Distance(targetPosition)
		if self.Travelled >= self.ArmingDistance and distance <= (decoy and 128 or self.ProximityRadius) then
			self:Detonate(targetPosition)
			return
		end
		if not decoy then
			targetPosition = targeting.Lead(self, aircraft, targetPosition, distance)
		end
		local desiredAngles = (targetPosition - position):Angle()
		local currentAngles = self.Direction:Angle()
		local turnStep = self.TurnRate * deltaTime * (decoy and 0.55 or 1)
		currentAngles.p = math.ApproachAngle(currentAngles.p, desiredAngles.p, turnStep)
		currentAngles.y = math.ApproachAngle(currentAngles.y, desiredAngles.y, turnStep)
		self.Direction = currentAngles:Forward()
		self:SetAngles(currentAngles)
	end

	local nextPosition = position + self.Direction * (self.Speed * deltaTime)
	local owner = self:GetOwner()
	local filter = {self}
	if IsValid(self.Launcher) then
		filter[#filter + 1] = self.Launcher
	end
	if IsValid(owner) then
		filter[#filter + 1] = owner
	end

	local trace = util.TraceHull({
		start = position,
		endpos = nextPosition,
		mins = -MISSILE_BOUNDS,
		maxs = MISSILE_BOUNDS,
		filter = filter,
		mask = MASK_SHOT
	})

	if trace.Hit then
		self.Travelled = self.Travelled + position:Distance(trace.HitPos)
		if self.Travelled >= self.ArmingDistance then
			self:SetArmed(true)
		end
		if trace.HitSky then
			self:Remove()
			return
		end

		self:SetPos(trace.HitPos)
		local target = trace.Entity
		if IsValid(target) and not target:IsWorld() then
			local attacker = IsValid(self:GetOwner()) and self:GetOwner() or self
			local damage = DamageInfo()
			damage:SetDamage(self.ImpactDamage)
			damage:SetDamageType(DMG_CRUSH)
			damage:SetDamagePosition(trace.HitPos)
			damage:SetDamageForce(self.Direction * self.ImpactForce)
			damage:SetAttacker(attacker)
			damage:SetInflictor(self)
			target:TakeDamageInfo(damage)
		end

		if self.Travelled < self.ArmingDistance then
			if self.FreeFire then
				local hitNormal = trace.HitNormal
				if hitNormal:LengthSqr() > 0 then
					self.Direction = (self.Direction - 2 * self.Direction:Dot(hitNormal) * hitNormal):GetNormalized()
					self:SetAngles(self.Direction:Angle())
					self:SetPos(trace.HitPos + hitNormal * 4)
					self:NextThink(now)
					return true
				end
			end

			self:Remove()
		else
			self:Detonate(trace.HitPos)
		end
		return
	end

	self.Travelled = self.Travelled + position:Distance(nextPosition)
	if self.Travelled >= self.ArmingDistance then
		self:SetArmed(true)
	end
	self:SetPos(nextPosition)
	self:NextThink(now)
	return true
end
