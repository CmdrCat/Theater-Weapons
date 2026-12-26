AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

local MISSILE_HALF_LENGTH = 10
local MISSILE_RADIUS = 2
local MISSILE_BOUNDS = Vector(MISSILE_HALF_LENGTH, MISSILE_RADIUS, MISSILE_RADIUS)

local function getMissileSweepBounds(direction)
	return Vector(
		MISSILE_RADIUS + MISSILE_HALF_LENGTH * math.abs(direction.x),
		MISSILE_RADIUS + MISSILE_HALF_LENGTH * math.abs(direction.y),
		MISSILE_RADIUS + MISSILE_HALF_LENGTH * math.abs(direction.z)
	)
end

function ENT:Initialize()
	self:SetModel("models/zeron/projectile_stisaac.mdl")
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_BBOX)
	self:SetCollisionBounds(-MISSILE_BOUNDS, MISSILE_BOUNDS)
	self:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
	self:DrawShadow(false)

	self.LaunchTime = CurTime()
	if not self.Starstreak then
		self.ExpiresAt = self.LaunchTime + self.Lifetime
	end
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

function ENT:SetStarstreak(launcher, blastDamage, impactDamage, speed)
	self.Starstreak = true
	self.Launcher = launcher
	self.BlastDamage = tonumber(blastDamage) or self.BlastDamage
	self.ImpactDamage = tonumber(impactDamage) or self.ImpactDamage
	self.Speed = tonumber(speed) or self.Speed
	self.ExpiresAt = nil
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

		target:EmitSound("zeron/stinger/inbound.wav", 77, 100, 1, CHAN_ITEM)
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

function ENT:BecomeDud(position, hitNormal)
	self.Dud = true
	self:UpdateInboundSound(nil)
	self.LockTarget = nil
	hitNormal = hitNormal:GetNormalized()
	self:SetPos(position)
	self:PhysicsInitBox(-MISSILE_BOUNDS, MISSILE_BOUNDS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

	local clearance = MISSILE_HALF_LENGTH * math.abs(self.Direction:Dot(hitNormal))
		+ MISSILE_RADIUS + 2
	local dudPosition = position + hitNormal * clearance
	self:SetPos(dudPosition)

	local physics = self:GetPhysicsObject()
	if IsValid(physics) then
		physics:Wake()
		physics:EnableGravity(true)
		local bounceDirection = self.Direction - 2 * self.Direction:Dot(hitNormal) * hitNormal
		physics:SetVelocity(bounceDirection * (self.Speed * 0.15) + hitNormal * 100)
		physics:AddAngleVelocity(VectorRand() * 180)
	end

	timer.Simple(15, function()
		if IsValid(self) and self.Dud then
			self:Remove()
		end
	end)
end

function ENT:Think()
	if self.Dud then return end

	local now = CurTime()
	if self.ExpiresAt and now >= self.ExpiresAt then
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
	local owner = self:GetOwner()
	local aircraft = self.LockTarget
	local decoy = false
	if self.Starstreak then
		local launcherRunning = IsValid(self.Launcher) and self.Launcher.dt
			and self.Launcher.dt.State == CW_RUNNING
		local launcherSafe = IsValid(self.Launcher) and self.Launcher.dt
			and self.Launcher.dt.Safe
		local launcherReloading = IsValid(self.Launcher)
			and (self.Launcher.ReloadDelay
				or (self.Launcher.ShotgunReloadState and self.Launcher.ShotgunReloadState ~= 0))
		local launcherEquipped = IsValid(owner) and IsValid(self.Launcher)
			and owner:GetActiveWeapon() == self.Launcher
		local cannotTrack = not launcherEquipped or launcherRunning or launcherSafe or launcherReloading
			or (IsValid(owner) and owner:KeyDown(IN_SPEED))
		if not cannotTrack then
			aircraft = IsValid(self.Launcher) and self.Launcher.StarstreakAssistTarget or nil
			if IsValid(aircraft) and targeting and targeting.Countermeasures(aircraft) then
				aircraft = nil
			end

			if IsValid(aircraft) and targeting then
				targetPosition = targeting.TrackedPosition(self.Launcher, aircraft)
			elseif IsValid(owner) then
				local aimStart = owner:GetShootPos()
				local aimEnd = aimStart + owner:GetAimVector() * 20000
				local aimTrace = util.TraceLine({
					start = aimStart,
					endpos = aimEnd,
					filter = {owner, self.Launcher, self},
					mask = MASK_SHOT
				})
				targetPosition = aimTrace.Hit and aimTrace.HitPos or aimEnd
			end
		end
	else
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

		decoy = IsValid(self.FlareTarget)
		if decoy then
			targetPosition = self.FlareTarget:WorldSpaceCenter()
		elseif IsValid(aircraft) then
			targetPosition = targeting.TrackedPosition(self, aircraft)
		end

		self:UpdateInboundSound(not decoy and aircraft or nil)
	end

	if targetPosition then
		local distance = position:Distance(targetPosition)
		if self.Travelled >= self.ArmingDistance
			and distance <= (decoy and 128 or self.ProximityRadius)
			and (not self.Starstreak or IsValid(aircraft)) then
			self:Detonate(targetPosition)
			return
		end
		if not decoy and not self.Starstreak then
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
	local filter = {self}
	if IsValid(self.Launcher) then
		filter[#filter + 1] = self.Launcher
	end
	if IsValid(owner) then
		filter[#filter + 1] = owner
	end

	local sweepBounds = getMissileSweepBounds(self.Direction)
	local trace = util.TraceHull({
		start = position,
		endpos = nextPosition,
		mins = -sweepBounds,
		maxs = sweepBounds,
		filter = filter,
		mask = MASK_SHOT
	})

	if trace.Hit then
		local impactCenter = trace.HitPos
		self.Travelled = self.Travelled + position:Distance(trace.HitPos)
		if self.Travelled >= self.ArmingDistance then
			self:SetArmed(true)
		end
		if trace.HitSky then
			self:Remove()
			return
		end

		self:SetPos(impactCenter)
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
					self:SetPos(impactCenter + hitNormal * 4)
					self:NextThink(now)
					return true
				end
				self:Remove()
			else
				self:BecomeDud(impactCenter, trace.HitNormal)
			end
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
