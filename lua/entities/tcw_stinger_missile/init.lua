AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

local MISSILE_BOUNDS = Vector(3, 3, 3)

local function isCountermeasure(ent)
	if not IsValid(ent) then return false end

	local class = ent:GetClass()
	return ent.lvsFlare == true or ent.IsCountermeasure == true or class == "lvs_missile_countermeasure" or class == "glide_flare"
end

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

function ENT:SetLockTarget(target)
	self.LockTarget = target
	if isCountermeasure(target) then
		self.FlareTarget = target
		self.FlareTargetLocked = true
		self.FlareTargetPosition = target:WorldSpaceCenter()
	end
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
	if not self.FlareTargetLocked and targeting then
		local flare = targeting.FindMissileFlare(position)
		if IsValid(flare) then
			self.FlareTarget = flare
			self.FlareTargetLocked = true
		end
	end

	if self.FlareTargetLocked then
		if IsValid(self.FlareTarget) then
			self.FlareTargetPosition = self.FlareTarget:WorldSpaceCenter()
		end
		targetPosition = self.FlareTargetPosition
	elseif IsValid(self.LockTarget) then
		targetPosition = self.LockTarget:WorldSpaceCenter()
	end

	if targetPosition and self.Travelled >= self.ArmingDistance and position:DistToSqr(targetPosition) <= self.ProximityRadius * self.ProximityRadius then
		self:Detonate(targetPosition)
		return
	end

	if targetPosition then
		local desiredAngles = (targetPosition - position):Angle()
		local currentAngles = self.Direction:Angle()
		local turnStep = self.TurnRate * deltaTime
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
		if self.Travelled < self.ArmingDistance then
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