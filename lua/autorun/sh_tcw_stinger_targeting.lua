AddCSLuaFile()

TCWStingerTargeting = TCWStingerTargeting or {}

local Targeting = TCWStingerTargeting
local FLARE_RANGE = 30 * 39.37
local FLARE_RANGE_SQR = FLARE_RANGE * FLARE_RANGE
local AIM_HULL = Vector(24, 24, 24)
local HULL_AXES = {"x", "y", "z"}

local function isCountermeasure(ent)
	return IsValid(ent) and (ent.lvsFlare == true or ent.IsCountermeasure == true or ent:GetClass() == "glide_flare")
end

function Targeting.GetFlares()
	local flares = {}
	local seen = {}

	local function addFlare(ent)
		if isCountermeasure(ent) and not seen[ent] then
			seen[ent] = true
			flares[#flares + 1] = ent
		end
	end

	if LVS and isfunction(LVS.GetFlares) then
		for _, ent in ipairs(LVS:GetFlares()) do
			addFlare(ent)
		end
	end

	if Glide and istable(Glide.flares) then
		for _, ent in ipairs(Glide.flares) do
			addFlare(ent)
		end
	end

	return flares
end

function Targeting.FindAimTarget(owner, range)
	if not IsValid(owner) then return nil end

	local origin = owner:GetShootPos()
	local direction = owner:GetAimVector()
	local maxRange = range or 32768
	local filter = {owner}
	local activeWeapon = owner:GetActiveWeapon()
	if IsValid(activeWeapon) then
		filter[#filter + 1] = activeWeapon
	end

	local trace = util.TraceHull({
		start = origin,
		endpos = origin + direction * maxRange,
		mins = -AIM_HULL,
		maxs = AIM_HULL,
		filter = filter,
		mask = MASK_SOLID
	})

	local target = trace.Entity
	if IsValid(target) and target ~= owner and not target:IsWorld() then
		return target
	end
end

function Targeting.FindAimFlareInHull(owner, range)
	if not IsValid(owner) then return nil end

	local origin = owner:GetShootPos()
	local direction = owner:GetAimVector()
	local maxRange = range or 32768
	local closestFlare
	local closestEntry = math.huge

	for _, flare in ipairs(Targeting.GetFlares()) do
		local flarePos = flare:WorldSpaceCenter()
		local relative = flarePos - origin
		local entry = 0
		local exit = maxRange
		local intersectsHull = true

		for _, axis in ipairs(HULL_AXES) do
			local axisDirection = direction[axis]
			local axisOffset = relative[axis]
			local extent = AIM_HULL[axis]

			if math.abs(axisDirection) < 0.000001 then
				if math.abs(axisOffset) > extent then
					intersectsHull = false
					break
				end
			else
				local near = (axisOffset - extent) / axisDirection
				local far = (axisOffset + extent) / axisDirection
				if near > far then near, far = far, near end
				entry = math.max(entry, near)
				exit = math.min(exit, far)
				if entry > exit then
					intersectsHull = false
					break
				end
			end
		end

		if intersectsHull and exit >= 0 and entry < closestEntry then
			closestFlare = flare
			closestEntry = math.max(entry, 0)
		end
	end

	return closestFlare
end

function Targeting.FindMissileFlare(missilePos)
	local closestFlare
	local closestDistanceSqr = FLARE_RANGE_SQR

	for _, flare in ipairs(Targeting.GetFlares()) do
		local distanceSqr = flare:WorldSpaceCenter():DistToSqr(missilePos)
		if distanceSqr <= closestDistanceSqr then
			closestFlare = flare
			closestDistanceSqr = distanceSqr
		end
	end

	return closestFlare
end