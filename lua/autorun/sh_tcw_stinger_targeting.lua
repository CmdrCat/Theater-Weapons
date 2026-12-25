AddCSLuaFile()
if CLIENT then return end

local Targeting = {}
TCWStingerTargeting = Targeting
Targeting.LockTime = 1.5

local STINGER_AIR_BASES = {
	["lvs_base_fighterplane"] = true,
	["lvs_base_helicopter"] = true,
}
local STINGER_SEAT_CLASS = "prop_vehicle_prisoner_pod"
local STINGER_NPC_TARGETS = {
	["npc_helicopter"] = true,
	["npc_combinedropship"] = true,
	["npc_combinegunship"] = true,
}
local FF15_NPC_TARGETS = {
	["npc_combine_camera"] = true,
	["npc_turret_ceiling"] = true,
	["npc_cscanner"] = true,
	["npc_turret_floor"] = true,
	["npc_rollermine_friendly"] = true,
	["npc_hunter"] = true,
	["npc_manhack"] = true,
	["npc_rollermine"] = true,
	["npc_clawscanner"] = true,
	["npc_strider"] = true,
	["npc_dog"] = true,
	["npc_manhack_hacked"] = true,
	["npc_rollermine_hacked"] = true,
	["npc_turret_floor_resistance"] = true,
	["npc_antlionguardian"] = true,
	["npc_antlionguard"] = true,
}
local STINGER_NPC_TARGET_CLASSES = {
	"npc_helicopter",
	"npc_combinedropship",
	"npc_combinegunship",
}

-- A slightly wider acquisition cone makes nearby aircraft easier to hold in
-- the sight, while the increased range allows useful long-distance locks.
local STINGER_LOCK_CONE = 7
local STINGER_LOCK_RANGE = 20000
local STINGER_WWII_AIRCRAFT = {
	["lvs_plane_p47"] = true,
	["lvs_plane_p51"] = true,
	["lvs_plane_spitfire"] = true,
	["lvs_plane_stuka"] = true,
}

local function IsStingerWWIIAircraft( ent )
	return IsValid( ent ) and STINGER_WWII_AIRCRAFT[ent:GetClass()] == true
end

local function GetStingerAirBase( ent )
	if not IsValid( ent ) then return nil end

	local className = ent:GetClass()
	local visited = {}

	for _ = 1, 16 do
		if not isstring( className ) or className == "" or visited[className] then
			return nil
		end

		if STINGER_AIR_BASES[className] then return className end

		visited[className] = true

		local stored = scripted_ents.GetStored( className )
		local ENT = istable( stored ) and (stored.t or stored) or nil
		className = istable( ENT ) and ENT.Base or nil
	end

	return nil
end

local function IsStingerAirVehicle( ent )
	if GetStingerAirBase( ent ) ~= nil then return true end

	if IsValid(ent) and ent.isWacAircraft == true then return true end

	return IsValid( ent ) and ent.IsGlideVehicle == true and Glide and isfunction( Glide.IsAircraft ) and Glide.IsAircraft( ent )
end

local function GetStingerGlideVehicle( ent )
	local current = ent

	for _ = 1, 8 do
		if not IsValid( current ) then return NULL end
		if current.IsGlideVehicle == true then return current end

		if current:GetClass() == STINGER_SEAT_CLASS then
			local owner = current:GetOwner()
			if IsValid( owner ) and owner.IsGlideVehicle == true then return owner end
		end

		current = current:GetParent()
	end

	return NULL
end

local function IsStingerLockTarget( ent )
	if not IsValid( ent ) then return false end
	if STINGER_NPC_TARGETS[ent:GetClass()] then return true end

	if ent:GetClass() == STINGER_SEAT_CLASS then
		local glideVehicle = GetStingerGlideVehicle( ent )
		if IsValid( glideVehicle ) then return IsStingerAirVehicle( glideVehicle ) end
		return true
	end

	return IsStingerAirVehicle( ent )
end

local function ResolveLVSVehicle( ent )
	if not IsValid( ent ) then return NULL end
	if ent.LVS then return ent end

	if isfunction( ent.lvsGetVehicle ) then
		local vehicle = ent:lvsGetVehicle()

		if IsValid( vehicle ) and vehicle.LVS then return vehicle end
	end

	for _, getterName in ipairs( { "GetVehicle", "GetBase" } ) do
		local getter = ent[getterName]

		if isfunction( getter ) then
			local vehicle = getter( ent )

			if IsValid( vehicle ) and vehicle.LVS then return vehicle end
		end
	end

	local current = ent

	for _ = 1, 8 do
		local parent = current:GetParent()

		if not IsValid( parent ) then break end
		if parent.LVS then return parent end

		current = parent
	end

	return NULL
end

local function isFlare(ent)
	if not IsValid(ent) then return false end
	local class = ent:GetClass()
	return ent.lvsFlare or ent.IsCountermeasure == true or class == "unity_flare"
		or class == "lvs_missile_countermeasure" or class == "glide_flare"
end

local function IsFF15AdditionalLockTarget(ent)
	if not IsValid(ent) or ent:IsWorld() or ent:IsPlayer() then return false end

	local class = ent:GetClass()
	if ent:IsNPC() then
		return STINGER_NPC_TARGETS[class] == true or FF15_NPC_TARGETS[class] == true
	end
	return true
end

local function ResolveStingerAirVehicle( ent )
	if not IsValid( ent ) then return NULL end

	-- LVS flares expose GetVehicle too, but aren't aircraft components.
	if isFlare(ent) then return NULL end
	local vehicle = ResolveLVSVehicle( ent )

	if IsStingerAirVehicle( vehicle ) then return vehicle end
	if IsStingerAirVehicle( ent ) then return ent end

	local current = ent
	for _ = 1, 8 do
		current = current:GetParent()
		if not IsValid( current ) then break end
		if IsStingerAirVehicle( current ) then return current end
	end

	return NULL
end

local function ResolveStingerLockTarget( ent )
	if not IsValid( ent ) then return NULL end
	if STINGER_NPC_TARGETS[ent:GetClass()] then return ent end
	if ent:GetClass() == STINGER_SEAT_CLASS then
		return IsStingerLockTarget( ent ) and ent or NULL
	end

	local aircraft = ResolveStingerAirVehicle( ent )
	if IsValid( aircraft ) then return aircraft end

	local current = ent
	for _ = 1, 8 do
		current = current:GetParent()
		if not IsValid( current ) then break end
		if current:GetClass() == STINGER_SEAT_CLASS then
			return IsStingerLockTarget( current ) and current or NULL
		end
	end

	return NULL
end

-- Share flare lookups across launchers and missiles. Some aircraft spawn
-- countermeasures without setting the native LVS no-target timer.
local flares, nextScan = {}, 0
local function activeFlares(now)
	if now < nextScan then return flares end
	nextScan = now + 0.05
	flares = {}
	local function collect(list)
		for _, flare in pairs(list or {}) do
			if IsValid(flare) then flares[flare] = true end
		end
	end
	if LVS and isfunction(LVS.GetFlares) then collect(LVS:GetFlares()) end
	collect(ents.FindByClass("unity_flare"))
	collect(ents.FindByClass("lvs_missile_countermeasure"))
	if Glide then collect(Glide.flares) end
	return flares
end

function Targeting.Countermeasures(aircraft)
	for flare in pairs(activeFlares(CurTime())) do
		if IsValid(flare) and flare:WorldSpaceCenter():DistToSqr(aircraft:WorldSpaceCenter()) <= 300 * 300 then
			local source = isfunction(flare.GetVehicle) and flare:GetVehicle()
			if not IsValid(source) then source = flare:GetOwner() end
			if not IsValid(source) then source = flare:GetParent() end
			if source == aircraft or ResolveLVSVehicle(source) == aircraft then
				return true, flare
			end
			if not IsValid(source) then
				return true, flare
			end
		end
	end
	return false
end

local function GetStingerTrackedPosition( tracker, target )
	local part = tracker._TheaterStingerTargetPart

	if IsValid( part ) and ResolveStingerLockTarget( part ) == target then
		local localPoint = tracker._TheaterStingerTargetPointLocal

		if isvector( localPoint ) then return part:LocalToWorld( localPoint ) end

		return part:WorldSpaceCenter()
	end

	local targetPos = target:LocalToWorld( target:OBBCenter() )

	if isfunction( target.GetMissileOffset ) then
		local missileOffset = target:GetMissileOffset()

		if isvector( missileOffset ) then targetPos = target:LocalToWorld( missileOffset ) end
	end

	return targetPos
end


local function CollectStingerAircraftParts( target )
	local parts = { target }
	local seen = { [target] = true }
	local queue = { target }
	local cursor = 1

	while cursor <= #queue and #parts < 48 do
		local parent = queue[cursor]
		cursor = cursor + 1

		for _, child in ipairs( parent:GetChildren() ) do
			if not seen[child] then
				seen[child] = true
				queue[#queue + 1] = child

				if ResolveStingerAirVehicle( child ) == target and child:GetClass() ~= "lvs_helicopter_rotor" then
					parts[#parts + 1] = child
				end
			end
		end
	end

	return parts
end

local function GetStingerComponentLockPoint( part, root, startPos, forward )
	if not IsValid(part) or not IsValid(root) then return nil end
	if part == root then return root:LocalToWorld( root:OBBCenter() ) end

	-- Rotor helpers are large invisible discs, not valid Stinger lock points.
	if part:GetClass() == "lvs_helicopter_rotor" then return nil end

	local center = part:WorldSpaceCenter()
	local alongRay = (center - startPos):Dot( forward )

	if alongRay <= 0 or alongRay > STINGER_LOCK_RANGE then return nil end

	local nearestOnRay = startPos + forward * alongRay
	local radius = math.max( (part:OBBMaxs() - part:OBBMins()):Length() * 0.5, 6 )

	if center:DistToSqr( nearestOnRay ) > radius * radius then return nil end

	return isfunction( part.NearestPoint ) and part:NearestPoint( nearestOnRay ) or center
end

Targeting.TrackedPosition = GetStingerTrackedPosition

local function canSee( self, entity, part, targetPos )
	if not IsValid( self.Owner ) or not IsValid( entity ) then return false end

	local pos = isvector( targetPos ) and targetPos or entity:LocalToWorld( entity:OBBCenter() )

	local tr = util.TraceLine( {
		start = self.Owner:GetShootPos(),
		endpos = pos,
		filter = {self.Owner, self}, mask = MASK_SHOT } )

	if not tr.Hit or tr.Entity == entity or tr.Entity == part then return true end
	if not IsValid( tr.Entity ) then return false end

	return ResolveStingerLockTarget( tr.Entity ) == entity
end

function Targeting.Valid( self, entity, allowAdditionalTargets )
	if not IsValid( self.Owner ) then return false end
	if not IsStingerLockTarget(entity)
		and not (allowAdditionalTargets and IsFF15AdditionalLockTarget(entity)) then
		return false
	end
	if Targeting.Countermeasures(entity) then return false end

	local targetPos = GetStingerTrackedPosition( self, entity )
	local offset = targetPos - self.Owner:GetShootPos()
	local distance = offset:Length()

	if distance <= 1 or distance >= STINGER_LOCK_RANGE then return false end

	local angle = math.deg( math.acos( math.Clamp( self.Owner:GetAimVector():Dot( offset:GetNormalized() ), -1, 1 ) ) )

	return angle < STINGER_LOCK_CONE and canSee( self, entity, self._TheaterStingerTargetPart, targetPos )
end

local vehicles, refreshAt = {}, 0
local function aircraft()
	local now = CurTime()
	if now >= refreshAt then
		refreshAt = now + 3
		vehicles = {}
		local seen = {}
		local function addVehicle( ent )
			if IsStingerLockTarget( ent ) and not seen[ent] then
				seen[ent] = true
				vehicles[#vehicles + 1] = ent
			end
		end

		if LVS and isfunction(LVS.GetVehicles) then
			for _, ent in pairs(LVS:GetVehicles() or {}) do
				addVehicle( ent )
			end
		end

		for _, ent in ipairs( ents.GetAll() ) do
			if ent.IsGlideVehicle or ent.isWacAircraft == true then
				addVehicle( ent )
			end
		end

		for _, seat in ipairs( ents.FindByClass( STINGER_SEAT_CLASS ) ) do
			addVehicle( seat )
		end

		for _, className in ipairs(STINGER_NPC_TARGET_CLASSES) do
			for _, npc in ipairs(ents.FindByClass(className)) do
				addVehicle(npc)
			end
		end
	end
	return vehicles
end

local additionalTargets, additionalTargetsRefreshAt = {}, 0
local function GetFF15AdditionalTargets()
	local now = CurTime()
	if now >= additionalTargetsRefreshAt then
		additionalTargetsRefreshAt = now + 1
		additionalTargets = {}
		for _, ent in ipairs(ents.GetAll()) do
			if IsFF15AdditionalLockTarget(ent) then
				additionalTargets[#additionalTargets + 1] = ent
			end
		end
	end
	return additionalTargets
end

function Targeting.Find( self, allowAdditionalTargets )
	if not IsValid( self.Owner ) then return NULL end

	local startPos = self.Owner:GetShootPos()
	local forward = self.Owner:GetAimVector()
	local directTrace = util.TraceHull( {
		start = startPos,
		endpos = startPos + forward * STINGER_LOCK_RANGE,
		mins = Vector( -4, -4, -4 ),
		maxs = Vector( 4, 4, 4 ),
		filter = { self.Owner, self },
		mask = MASK_SHOT,
	} )
	local directTarget = ResolveStingerLockTarget( directTrace.Entity)

	if not IsValid(directTarget) and allowAdditionalTargets
		and IsFF15AdditionalLockTarget(directTrace.Entity) then
		directTarget = directTrace.Entity
	end

	if IsValid( directTarget ) and directTrace.Entity:GetClass() ~= "lvs_helicopter_rotor" then
		return directTarget, directTrace.Entity, directTrace.HitPos, 0
	end

	local closestTarget = NULL
	local closestPart = NULL
	local closestPoint = nil
	local closestDistance = math.huge

	local targets = aircraft()
	if allowAdditionalTargets then
		local allTargets = {}
		local seen = {}
		for _, target in ipairs(targets) do
			seen[target] = true
			allTargets[#allTargets + 1] = target
		end
		for _, target in ipairs(GetFF15AdditionalTargets()) do
			if not seen[target] then
				seen[target] = true
				allTargets[#allTargets + 1] = target
			end
		end
		targets = allTargets
	end

	for _, target in ipairs(targets) do
		local parts
		if IsStingerLockTarget(target) then
			parts = CollectStingerAircraftParts(target)
		else
			parts = {target}
		end

		for _, part in ipairs(parts) do
			local targetPos = GetStingerComponentLockPoint( part, target, startPos, forward )

			if targetPos then
				local offset = targetPos - startPos
				local distance = offset:Length()

				if distance > 1 and distance < STINGER_LOCK_RANGE then
					local angle = math.deg( math.acos( math.Clamp( forward:Dot( offset:GetNormalized() ), -1, 1 ) ) )

					if angle < STINGER_LOCK_CONE and canSee( self, target, part, targetPos ) then
						local sightDistance = select( 1, util.DistanceToLine( startPos, startPos + forward * STINGER_LOCK_RANGE, targetPos ) )

						if sightDistance < closestDistance then
							closestTarget = target
							closestPart = part
							closestPoint = targetPos
							closestDistance = sightDistance
						end
					end
				end
			end
		end
	end

	return closestTarget, closestPart, closestPoint, closestDistance
end

function Targeting.Lead(missile, target, point, distance)
	local wwii = IsStingerWWIIAircraft(target)
	local factor, cap = wwii and 0.25 or 0.45, wwii and 0.4 or 0.7
	local time = math.min(distance / math.max(missile.Speed, 1000) * factor, cap)
	return point + target:GetVelocity() * (time * math.Clamp(distance / 700, 0.15, 1))
end
