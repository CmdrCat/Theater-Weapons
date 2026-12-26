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
SWEP.WorldModel = "models/weapons/w_apex_re45.mdl"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.Attachments = {}
SWEP.AttachmentModelsVM = {}
SWEP.IronsightPos = Vector(0, 4, 0)
SWEP.IronsightAng = Vector(0, 0, 0)
SWEP.FireModes = {"auto", "semi", "safe"}
SWEP.Primary.Ammo = "9x19MM"
SWEP.Primary.ClipSize = 12
SWEP.Primary.DefaultClip = 60
SWEP.Primary.Automatic = true
SWEP.Chamberable = false
SWEP.Damage = 34
SWEP.Shots = 1
SWEP.FireDelay = 0.16
SWEP.ADSFireDelay = 60 / 780
SWEP.Recoil = 0.9
SWEP.HipSpread = 0.025
SWEP.AimSpread = 0.001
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
    iron_in = "iron_in", iron_idle = "iron_idle", iron_out = "iron_out",
    fire = {"fire", "fire2"}, iron_fire = {"iron_fire", "iron_fire2"},
    reload = "reload", reload_empty = "reload_empty"
}

-- CW2 schedules fire and reload timing inside PrimaryAttack on both realms.
function SWEP:PrimaryAttack()
    local hipDelay = self.FireDelay
    if self.dt.State == CW_AIMING then self.FireDelay = self.ADSFireDelay end
    weapons.GetStored("cw_base").PrimaryAttack(self)
    self.FireDelay = hipDelay
end

function SWEP:fireAnimFunc()
    self:sendWeaponAnim(self.dt.State == CW_AIMING and "iron_fire" or "fire", 1, 0, true)
end

-- Horizontal and vertical half angles of the tracking window.
-- Double both projected half-extents of the previous tracking window.
local trackScale = math.sqrt(1.25) * 2
SWEP.TrackYaw = math.deg(math.atan(math.tan(math.rad(15)) * trackScale))
SWEP.TrackPitch = math.deg(math.atan(math.tan(math.rad(9)) * trackScale))
SWEP.TrackRange = 1400
-- Seconds per stage at the center, with additive penalties at full range and off-axis.
SWEP.LockSeconds = 0.12
SWEP.LockRangePenalty = 0.75
SWEP.LockEdgePenalty = 1.0
SWEP.LockSlots = 12

-- Cache local hitbox data, never the animated world position.
local headBoxes = {}
function SWEP:SmartAimPoint(ent)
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
    SWEP.MuzzleEffect = "muzzleflash_pistol"
    SWEP.MuzzleAttachmentName = "1"
    SWEP.Shell = "smallshell"
    SWEP.ShellScale = 0.8
    SWEP.DrawTraditionalWorldModel = false
    SWEP.WM = SWEP.WorldModel
    SWEP.WMPos = Vector(1.5, 4.82, -1.43)
    SWEP.WMAng = Vector(-10, 0, 180)
    SWEP.CrosshairEnabled = false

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
    local function updatePose(wep, vm, aiming)
        local seq = vm:GetSequenceName(vm:GetSequence())
        local cycle = vm:GetCycle()
        local done = cycle >= 0.99
        if seq == "draw" or seq == "reload" or seq == "reload_empty" then
            if not done then return end
        elseif seq == "holster" then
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
        local hip = self.dt.State == CW_IDLE
        local crouched = ready and hip and owner:Crouching()
        local blend = math.Approach(self.SPCrouchBlend or 0, crouched and 1 or 0, FrameTime() * 7)
        if blend ~= self.SPCrouchBlend then
            self.SPCrouchBlend = blend
            self.ViewModelOffsetAng = Angle(0, 0, self.CrouchRoll * blend)
            self.ViewModelOffsetPos = self.Offset * blend
        end

        self.ForegripParent = ready and hip and self.SPSprintGrip and "sprint" or "normal"
        if ready and (aiming or hip) then
            updatePose(self, vm, aiming)
        end
        weapons.GetStored("cw_base").drawViewModel(self)
    end

    function SWEP:IndividualInitialize()
        self.CW_VM:SetBodygroup(2, 1)
    end
    include("cl_targeting.lua")
else
    include("sv_targeting.lua")
end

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
    target:DispatchTraceAttack(info, {
        Entity = target, Hit = true, HitGroup = HITGROUP_HEAD,
        StartPos = origin, HitPos = aimPoint, HitNormal = -direction,
        Normal = direction, Fraction = 1
    }, direction)

    local tracer = EffectData()
    tracer:SetStart(origin)
    tracer:SetOrigin(aimPoint)
    tracer:SetEntity(self)
    tracer:SetAttachment(1)
    tracer:SetScale(5000)
    util.Effect("Tracer", tracer, true, true)
end
