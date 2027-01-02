if not CustomizableWeaponry then return end

AddCSLuaFile()
AddCSLuaFile("cl_targeting.lua")
AddCSLuaFile("sh_sounds.lua")
include("sh_sounds.lua")

SWEP.Base = "cw_base"
SWEP.Category = "TCW - Pistols"
SWEP.PrintName = "Smart Pistol MK3"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.UseHands = true
SWEP.NormalHoldType = "pistol"
SWEP.RunHoldType = "pistol"
-- Keep player sprint movement, but skip CW2's lowered, fire-blocking state.
SWEP.SprintingEnabled = false
SWEP.DisableSprintViewSimulation = true
SWEP.MoveType = 1
SWEP.ViewModel = "models/weapons/c_apex_re45.mdl"
SWEP.WorldModel	= "models/weapons/w_alyx_gun.mdl"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.Attachments = {}
SWEP.AttachmentModelsVM = {}
SWEP.IronsightPos = Vector(0, 4, 0)
SWEP.IronsightAng = Vector(0, 0, 0)
SWEP.FireModes = {"auto", "semi", "safe"}
SWEP.Primary.Ammo = ".45 ACP"
SWEP.Primary.ClipSize = 12
SWEP.Primary.DefaultClip = 84
SWEP.Primary.Automatic = true
SWEP.Chamberable = true
SWEP.Damage = 39
SWEP.Shots = 1
SWEP.FireDelay = 0.16
SWEP.ADSFireDelay = 60 / 780
SWEP.Recoil = 0.9
SWEP.HipSpread = 0.025
SWEP.AimSpread = 0.001
SWEP.ClumpSpread = nil
SWEP.VelocitySensitivity = 1
SWEP.MaxSpreadInc = 0.055
SWEP.SpreadPerShot = 0.008
SWEP.SpreadCooldown = 0.18
SWEP.SpeedDec = 5
SWEP.TracerFrequency = 1
SWEP.FireSound = "CW_SMART_RE45_FIRE"
SWEP.DeployTime = 0.67
SWEP.ReloadSpeed = 1
SWEP.ReloadTime = 1.5
SWEP.ReloadTime_Empty = 1.9
SWEP.ReloadHalt = 2
SWEP.ReloadHalt_Empty = 2.53
SWEP.SnapToIdlePostReload = true
SWEP.LuaViewmodelRecoil = false
SWEP.ADSFireAnim = true
SWEP.Animations = {
    idle = "idle", draw = "draw", holster = "holster",
    sprint_in = "sprint_in", sprint = "sprint", sprint_out = "sprint_out",
    iron_in = "iron_in", iron_idle = "iron_idle", iron_out = "iron_out",
    fire = {"fire", "fire2"}, iron_fire = {"iron_fire", "iron_fire2"},
    reload = "reload", reload_empty = "reload_empty"
}

SWEP.bulletCallback = function( att, tr, dmg )
	if tr.HitGroup == HITGROUP_HEAD then
		dmg:ScaleDamage( 1.5 / 1.2 ) -- 1.2 multiplied by this value is the resulting multiplier
	end
end

SWEP.AttachmentModelsVM = {["md_insight_x2"] = { type = "Model", model = "models/cw2/attachments/pistollaser.mdl", bone = "def_c_base", pos = Vector(0, -1, 5), angle = Angle(-90, 0, -90), size = Vector(0.2, 0.09, 0.09), bodygroups = {[1] = 1}}}
SWEP.Attachments = {[1] = {header = "Laser", offset = {-625, 200}, atts = {"md_insight_x2"}},
["+reload"] = {header = "Ammo", offset = {600, -50}, atts = {"am_magnum", "am_matchgrade", "am_atow_lowvel", "am_atow_heavy", "am_atow_ap", "am_atow_riot"}}}

    SWEP.Trivia = {text = "An RE-45 fell into the wrong assembly line at Lastimosa Armory, leading to the birth of the Smart Pistol MK3.", x = -550, y = -400}

	SWEP.LaserPosAdjust = Vector(0.5, 0, -20)
	SWEP.LaserAngAdjust = Angle(0, 180, 0)

-- CW2 schedules fire and reload timing inside PrimaryAttack on both realms.
function SWEP:PrimaryAttack()
    local hipDelay = self.FireDelay
    if self.dt.State == CW_AIMING then
        self.FireDelay = self.ADSFireDelay
    elseif self:HasSmartMark() then
        self.FireDelay = self.SmartFireDelay
    end
    weapons.GetStored("cw_base").PrimaryAttack(self)
    self.FireDelay = hipDelay
end

function SWEP:fireAnimFunc()
    self:sendWeaponAnim(self.dt.State == CW_AIMING and "iron_fire" or "fire", 1, 0, true)
end

-- HUD frame width and height only. 1 matches the full tracking window.
SWEP.HUDScale = 0.4

-- Horizontal and vertical half angles of the tracking window.
-- Double both projected half-extents of the previous tracking window.
local trackScale = math.sqrt(1.25) * 2
SWEP.TrackYaw = math.deg(math.atan(math.tan(math.rad(15)) * trackScale))
SWEP.TrackPitch = math.deg(math.atan(math.tan(math.rad(9)) * trackScale))
-- Multiplayer Smart Ammo settings, in seconds per mark.
SWEP.TrackRange = 1250
SWEP.LockMin, SWEP.LockMax = 0.25, 0.45
SWEP.NPCLockMin, SWEP.NPCLockMax = 0.10, 0.20
SWEP.NewTargetDelay = 0.10
SWEP.SmartFireDelay = 0.125
SWEP.MaxTargetedBurst = 12
SWEP.LockSlots = 12

function SWEP:HasSmartMark()
    if not self:TrackingEnabled() then return false end
    local now = CurTime()
    for _, t in ipairs(self.SPTracks or {}) do
        if IsValid(t.ent) and t.progress + (now - t.updated) * t.rate >= t.spent + 1 then return true end
    end
    return false
end

function SWEP:IsSmartProjectile(ent)
    local class = ent:GetClass()
    return class == "cw_grenade_thrown" or class == "npc_grenade_frag"
end

-- Cache local hitbox data, never the animated world position.
local headBoxes = {}
function SWEP:SmartAimPoint(ent)
    if self:IsSmartProjectile(ent) then return ent:WorldSpaceCenter() end
    local model = ent:GetModel()
    local set = ent.GetHitboxSet and ent:GetHitboxSet() or 0
    if model then
        local box = headBoxes[model]
        if not box or box.set ~= set then
            box = {set = set}
            local count = ent:GetHitBoxCount(set) or 0
            for index = 0, count - 1 do
                if ent:GetHitBoxHitGroup(index, set) == HITGROUP_HEAD then
                    local mins, maxs = ent:GetHitBoxBounds(index, set)
                    if mins and maxs then
                        box.bone = ent:GetHitBoxBone(index, set)
                        box.center = (mins + maxs) * 0.5
                        break
                    end
                end
            end
            box.bone = box.bone or ent:LookupBone("ValveBiped.Bip01_Head1")
            headBoxes[model] = box
        end
        if box.bone then
            local matrix = ent:GetBoneMatrix(box.bone)
            if matrix then
                if box.center then return matrix * box.center end
                return matrix:GetTranslation()
            end
        end
    end
    if ent:IsPlayer() then return ent:EyePos() end
    local eyes = ent:LookupAttachment("eyes")
    local attachment = eyes and eyes > 0 and ent:GetAttachment(eyes)
    return attachment and attachment.Pos or ent:WorldSpaceCenter()
end

function SWEP:TrackingEnabled()
    return self.dt.State == CW_IDLE and not self.dt.Safe and not self.ReloadDelay
        and self:Clip1() > 0 and self.dt.HolsterDelay == 0
end

if CLIENT then
    SWEP.SelectIcon = surface.GetTextureID("vgui/apex_re45")
    killicon.Add("cw_smartpistol", "vgui/apex_killicon_re45", Color(100, 235, 255))
    SWEP.MuzzleEffect = "muzzleflash_suppressed"
    SWEP.MuzzleAttachmentName = "1"
    SWEP.Shell = "smallshell"
	SWEP.ShellScale = 0.7
    SWEP.DrawTraditionalWorldModel = false
    SWEP.WM = SWEP.WorldModel
    SWEP.WMPos = Vector(1.5, 4.82, -1.43)
    SWEP.WMAng = Vector(-10, 0, 180)
    SWEP.CrosshairEnabled = false

    SWEP.EffectiveRange_Orig = 20 *39.37
    SWEP.DamageFallOff_Orig = .45

    -- RE45 left arm and finger bones are independent roots. Translate them
    -- together so the support hand drops out of view without stretching.
    local lowered = {pos = Vector(0, 0, -32)}
    local sprintGrip = {}
    for _, part in ipairs({"UpperArm", "Forearm", "Hand"}) do
        sprintGrip["ValveBiped.Bip01_L_" .. part] = lowered
    end
    for finger = 0, 4 do
        local name = "ValveBiped.Bip01_L_Finger" .. finger
        sprintGrip[name] = lowered
        sprintGrip[name .. "1"] = lowered
        sprintGrip[name .. "2"] = lowered
    end
    SWEP.ForegripOverride = true
    SWEP.ForegripOverridePos = {sprint = sprintGrip, normal = {}}
    SWEP.ForegripParent = "normal"
    SWEP.ForeGripOffsetCycle_Draw = 1
    SWEP.ForeGripOffsetCycle_Reload = 1
    SWEP.ForeGripOffsetCycle_Reload_Empty = 1

    -- Use the actual sequence so a shot or a quick aim reversal cannot leave
    -- the model in a pose that no longer matches CW2's aiming state.
    local function updatePose(wep, vm, aiming, running)
        local seq = vm:GetSequenceName(vm:GetSequence())
        local cycle = vm:GetCycle()
        local done = cycle >= 0.99
        if seq == "draw" or seq == "reload" or seq == "reload_empty" then
            if not done then return end
        elseif seq == "holster" then
            return
        end

        if running then
            if (seq == "fire" or seq == "fire2" or seq == "iron_fire" or seq == "iron_fire2") and not done then
                return
            end
            if seq == "sprint_in" then
                if done then wep:playAnim("sprint", 1, 0) end
            elseif seq ~= "sprint" then
                wep:playAnim("sprint_in", 1, seq == "sprint_out" and (1 - cycle) or 0)
            end
            return
        elseif not aiming and (seq == "sprint" or seq == "sprint_in") then
            wep:playAnim("sprint_out", 1, seq == "sprint_in" and (1 - cycle) or 0)
            return
        end

        local entering = seq == "iron_in"
        local exiting = seq == "iron_out"
        local aimed = entering or seq == "iron_idle" or seq == "iron_fire" or seq == "iron_fire2"
        if aiming ~= aimed then
            local reverse = entering or exiting
            wep:playAnim(aiming and "iron_in" or "iron_out", 1, reverse and (1 - cycle) or 0)
        elseif done and seq ~= "iron_idle" and seq ~= "idle" then
            wep:playAnim(aiming and "iron_idle" or "idle", 1, 0)
        end
    end

    SWEP.ViewModelOffset = Vector(-1, 4, -2) -- hipfire: right, forward, up
    SWEP.CrouchRoll = -35 -- degrees, negative tilts left
    SWEP.Offset = Vector(-5, 3.5, 0) -- right, forward, up

    function SWEP:drawViewModel()
        local owner, vm = self:GetOwner(), self.CW_VM
        if not IsValid(owner) or not IsValid(vm) then return end

        -- Remember the takeoff grip until landing, even if speed drops midair.
        if owner:OnGround() then
            self.SPSprintGrip = owner:KeyDown(IN_SPEED)
                and owner:GetVelocity():Length2D() > owner:GetWalkSpeed() * self.RunStateVelocity
        end

        local ready = not self.dt.Safe and self.dt.HolsterDelay == 0 and not self:isReloading()
        local aiming = self.dt.State == CW_AIMING
        local running = ready and self.dt.State == CW_IDLE and owner:OnGround() and self.SPSprintGrip
        local hip = self.dt.State == CW_IDLE and not running
        local crouched = ready and hip and owner:Crouching()
        local step = FrameTime() * 7
        local hipBlend = math.Approach(self.SPHipBlend or 0, ready and hip and 1 or 0, step)
        local blend = math.Approach(self.SPCrouchBlend or 0, crouched and 1 or 0, step)
        if blend ~= self.SPCrouchBlend or hipBlend ~= self.SPHipBlend or self.SPLastOffset ~= self.ViewModelOffset then
            self.SPLastOffset = self.ViewModelOffset
            self.SPHipBlend = hipBlend
            self.SPCrouchBlend = blend
            self.ViewModelOffsetAng = Angle(0, 0, self.CrouchRoll * blend)
            self.ViewModelOffsetPos = self.ViewModelOffset * hipBlend + self.Offset * blend
        end

        if ready and (aiming or hip or running) then
            updatePose(self, vm, aiming, running)
        end
        -- Let the native sprint sequences animate both arms. Keep sprint shots one-handed.
        local seq = vm:GetSequenceName(vm:GetSequence())
        local firing = seq == "fire" or seq == "fire2"
        self.ForegripParent = ready and self.SPSprintGrip and not aiming and firing and "sprint" or "normal"
        weapons.GetStored("cw_base").drawViewModel(self)
    end

    function SWEP:IndividualInitialize()
        self.CW_VM:SetBodygroup(2, 1)
    end
    include("cl_targeting.lua")
else
    include("sv_targeting.lua")
end

local serverTargetingThink = SERVER and SWEP.IndividualThink or nil

-- CW2 calls this once per shot before it subtracts ammunition.
function SWEP:FireBullet(damage, cone, clump, count)
    local target, aimPoint = self:GetReadyTarget()
    if not target then
        return weapons.GetStored("cw_base").FireBullet(self, damage, cone, clump, count)
    end
    -- Only the server emits the tracked shot so a stale client lock cannot deal damage.
    if CLIENT then return end
    local owner = self:GetOwner()
    local origin = owner:GetShootPos()
    local direction = (aimPoint - origin):GetNormalized()
    local info = DamageInfo()
    info:SetAttacker(owner)
    info:SetInflictor(self)
    info:SetDamageType(DMG_BULLET)
    info:SetDamage(damage)
    info:SetDamagePosition(aimPoint)
    info:SetDamageForce(direction * (damage * 0.3))
    info:SetAmmoType(game.GetAmmoID(self.Primary.Ammo))

    -- Spend once before damage hooks can kill the target or reset the weapon.
    self:ConsumeLock()
    if target:GetClass() == "cw_grenade_thrown" then
        target:Fuse(0)
    elseif target:GetClass() == "npc_grenade_frag" then
        target:Fire("SetTimer", "0", 0)
    else
        target:DispatchTraceAttack(info, {
            Entity = target, Hit = true, HitGroup = HITGROUP_HEAD,
            StartPos = origin, HitPos = aimPoint, HitNormal = -direction,
            Normal = direction, Fraction = 1
        }, direction)
    end




    local tracer = EffectData()
    tracer:SetStart(origin)
    tracer:SetOrigin(aimPoint)
    tracer:SetEntity(self)
    tracer:SetAttachment(1)
    tracer:SetScale(5000)
    util.Effect("Tracer", tracer, true, true)
end

function SWEP:IndividualThink()
    self.EffectiveRange = 20 * 39.37
    self.DamageFallOff = 0.45
    self.ClumpSpread_Orig = nil

    self.bulletCallback = function( att, tr, dmg )
	    if tr.HitGroup == HITGROUP_HEAD then
		    dmg:ScaleDamage( 1.5 / 2 ) -- 2 multiplied by this value is the resulting multiplier
	    end
    end

    if self.ActiveAttachments.am_magnum then
	self.EffectiveRange = ((self.EffectiveRange * 1.15))
    end
    if self.ActiveAttachments.am_matchgrade then
	self.DamageFallOff = ((self.DamageFallOff * 0.5))
    end
    if self.ActiveAttachments.am_atow_lowvel then
	self.DamageFallOff = ((self.DamageFallOff * 1.2))
    end
    if self.ActiveAttachments.am_atow_heavy then
	self.EffectiveRange = ((self.EffectiveRange * 1.1))
	self.DamageFallOff = ((self.DamageFallOff * 0.925))
    end

    if serverTargetingThink then
        serverTargetingThink(self)
    end
end

function SWEP:Holster(wep)
	-- can't switch if neither the weapon we want to switch to or the wep we're trying to switch to are not valid
	if not IsValid(wep) and not IsValid(self.SwitchWep) then
		self.SwitchWep = nil
		return false
	end
	
	local CT = CurTime()
	
	-- can't holster if we have a global delay on the weapon
	if CT < self.GlobalDelay or CT < self.HolsterWait then
		self.dt.HolsterDelay = CurTime() + self.HolsterTime
		self.dt.State = CW_HOLSTER_START
		self.dt.HolsterDelay = 0
	end
	
	if self.dt.HolsterDelay ~= 0 and CT < self.dt.HolsterDelay then
		return false
	end
	
	-- can't holster if there are sequenced actions
	if #self._activeSequences > 0 then
		return false
	end
	
	if self.ReloadDelay then
		self.dt.HolsterDelay = CurTime() + self.HolsterTime
		self.dt.State = CW_HOLSTER_START
		self.dt.HolsterDelay = 0
	end
	
	if self.dt.State ~= CW_HOLSTER_START then
		self.dt.HolsterDelay = CurTime() + self.HolsterTime
	end
	
	self.dt.State = CW_HOLSTER_START
	
	-- if holster sequence is over, let us select the desired weapon
	if self.SwitchWep and self.dt.State == CW_HOLSTER_START and CurTime() > self.dt.HolsterDelay then
		self.dt.State = CW_IDLE
		self.dt.HolsterDelay = 0
		
		return true
	end
	
	-- if it isn't, make preparations for it
	self.ShotgunReloadState = 0
	self.ReloadDelay = nil
	
	if self:filterPrediction() then
		if self.holsterSound then -- quick'n'dirty prediction fix
			self:EmitSound("CW_HOLSTER", 70, 100)
			self.holsterSound = false
			
			if IsFirstTimePredicted() then
				if self.holsterAnimFunc then
					self:holsterAnimFunc()
				else
					if self.Animations.holster then
						self:sendWeaponAnim("holster")
					end
				end
			end
		end
	end
	
	self.SwitchWep = wep
	self.SuppressTime = nil
	
	if self.dt.M203Active then
		if SERVER and SP then
			SendUserMessage("CW20_M203OFF", self.Owner)
		end
		
		if CLIENT then
			self:resetM203Anim()
		end
	end

	self.dt.M203Active = false
end

local simpleTextColor = Color(255, 210, 0, 255)
local mod = 25

function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
	if self.SelectIcon then
		surface.SetTexture(self.SelectIcon)
		
		wide = wide - mod
		
		x = x + (mod / 2)
		y = y + (mod / 4) + (wide / 8)
		
		surface.SetDrawColor(255, 255, 255, alpha)
		
		surface.DrawTexturedRect(x, y, wide, (wide / 2))
	else
		simpleTextColor.a = alpha
		draw.SimpleText(self.IconLetter, self.SelectFont, x + wide / 2, y + tall * 0.2, simpleTextColor, TEXT_ALIGN_CENTER)
	end
end
