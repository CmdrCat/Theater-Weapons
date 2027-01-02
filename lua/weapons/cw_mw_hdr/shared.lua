if not CustomizableWeaponry then return end

AddCSLuaFile()
AddCSLuaFile("sh_sounds.lua")
include("sh_sounds.lua")

SWEP.Base = "cw_base"
SWEP.Category = "TCW - Sniper Rifles"
SWEP.PrintName = "HDR"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.magType = "srMag"
SWEP.Slot = 3
SWEP.SlotPos = 0
SWEP.NormalHoldType = "ar2"
SWEP.RunHoldType = "passive"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_mw_hdr.mdl"
SWEP.WorldModel = "models/weapons/w_combine_sniper.mdl"

CustomizableWeaponry:registerAmmo("12.7x108MM", "12.7x108MM Rounds", 12.7, 108)

SWEP.BackupSights = {
["xrkonpoint"] = {[1] = Vector(-9,10,0.5), [2] = Vector(0,0, -40)},
["md_hdr_scope"] =  {[1] = Vector(-9,10,0.5), [2] = Vector(0,0,-55)}
	}

if CLIENT then

    SWEP.HDRScopePos = Vector(-5.3185, -11, -0.10)
    SWEP.HDRScopeAng = Vector(0, 0, -8.441)
    SWEP.HDRScopeMountOffset = Vector(0, 0, 0)

    Material("entities/cw_mw_hdr.png"):SetMatrix("$basetexturetransform", Matrix())

    SWEP.SelectIcon = surface.GetTextureID("atts/cw_hdr_rifle")
    SWEP.WepSelectIcon = SWEP.SelectIcon
    killicon.Add("cw_mw_hdr", "atts/cw_hdr_kill", Color(255, 255, 255))

    function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
        local w = math.min(wide, tall * 2)
        local h = w / 2
        surface.SetDrawColor(255, 255, 255, alpha or 255)
        surface.SetTexture(self.SelectIcon)
        surface.DrawTexturedRect(x + (wide - w) / 2, y + (tall - h) / 2, w, h)
    end

    SWEP.MuzzleEffect = "muzzle_center_M82"
    SWEP.MuzzleAttachmentName = "muzzle"
    SWEP.PosBasedMuz = true
    SWEP.ShellScale = 1.14
    SWEP.SightWithRail = false
    SWEP.AimBreathingEnabled = false
    SWEP.FullAimViewModelRecoil = false
    SWEP.IronsightPos = Vector(-5.38, -3, 0.9)
    SWEP.IronsightAng = Vector(0.4, -0.8, -8.6)
    
    SWEP.POINTPos = Vector(-5.35, -3, 1)
    SWEP.POINTAng = Vector(0.4, -0.8, -8.6)
    
	SWEP.ThermalPos = Vector(-5.38, -3, 0.25)
    SWEP.ThermalAng = Vector(0.4, -0.8, -8.6)

    SWEP.AttachmentModelsVM = {
    ["md_bipod"] = { type = "Model", model = "models/wystan/attachments/bipod.mdl", bone = "tag_weapon", rel = "", pos = Vector(27,0,-1.5), angle = Angle(0, 90, 0), size = Vector(1,1,1), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {[1] = 1} },
    ["xrkonpoint"] = { type = "Model", model = "models/shared/optics/r_xrkonpoint.mdl", bone = "tag_weapon", rel = "", pos = Vector(5,0,3), angle = Angle(0,0,0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
    ["md_thermal"] = { type = "Model", model = "models/bunneh/elcan.mdl", bone = "tag_weapon", rel = "", pos = Vector(0,0.5,-4.25), angle = Angle(0, 90, 0), size = Vector(1.25,1.25,1.25), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
    ["md_snip2_m200_heavy_muzzle_brake"] = {type = "Model", model = "models/attachments/heavy_muzzle_brake.mdl", bone = "tag_weapon", rel = "", pos = Vector(15,0,-2.45), angle = Angle(0, 90, 0), size = Vector(1.1,1.1,1.1)},
	["md_saker222"] = { type = "Model", model = "models/cw2/attachments/556suppressor.mdl", bone = "tag_weapon", rel = "", pos = Vector(7.5,0,-3.6), angle = Angle(0, 90, 0), size = Vector(1.5,1.5,1.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
	["hard20"] = { type = "Model", model = "models/shared/muzzles/r_harbinger20.mdl", bone = "tag_weapon", rel = "", pos = Vector(42.5,0,0.95), angle = Angle(0,0,0), size = Vector(1.75,1.75,1.75)},
	
        hdr_iron = {type = "Model", model = "models/weapons/c_mw_hdr_iron.mdl",
            bone = "tag_sling", pos = Vector(), angle = Angle()}
    }

    SWEP.CustomizationMenuScale = 0.025

    SWEP.Trivia = {text = "\"Protect her with your life, she will do the same for you.\" - Hadir", x = 100, y = -500}

    local function position(ent, name, offset, angles)
        local id = ent:LookupBone(name)
        if not id then return end
        ent:ManipulateBonePosition(id, offset)
        if angles then ent:ManipulateBoneAngles(id, angles) end
    end

    local function configure(ent)
        position(ent, "j_mag1", Vector(-11.292, 0, 0.6))
        position(ent, "j_mag2", Vector(-100, 30, 0.6))
        position(ent, "tag_brass", Vector(3, 0, -0.3), Angle(-45, 0, 0))
        for _, name in ipairs({"j_bullet1", "j_bullet2"}) do
            local id = ent:LookupBone(name)
            if id then ent:ManipulateBoneScale(id, Vector(0.0001, 0.0001, 0.0001)) end
        end
    end

    local function showScope(ent, enabled, offset)
        local id = ent:LookupBone("tag_scope")
        if not id then return end
        local scale = enabled and Vector(1, 1, 1) or Vector(0.0001, 0.0001, 0.0001)
        ent:ManipulateBonePosition(id, offset)
        ent:ManipulateBoneScale(id, scale)
    end

    function SWEP:UpdateHDRScope(enabled)
        showScope(self.CW_VM, enabled, self.HDRScopeMountOffset)
    end

    local function updateIrons(wep)
        wep:setAttachmentModelState("hdr_iron", not wep.Attachments[1].last)
    end

    function SWEP:updateAttachmentPositions()
        updateIrons(self)
        weapons.GetStored("cw_base").updateAttachmentPositions(self)
    end

    function SWEP:IndividualInitialize()
        configure(self.CW_VM)
        self:UpdateHDRScope(self.ActiveAttachments.md_hdr_scope == true)
        updateIrons(self)
    end

    function SWEP:_drawAttachmentModel(data, vm)
        local part, parent = data.ent, vm or self.CW_VM
        if not IsValid(part) then return end
        -- Only the irons share the rifle skeleton. CW2 positions all other models.
        if data ~= self.AttachmentModelsVM.hdr_iron then
            if part:GetParent() == self.CW_VM or part:GetParent() == self.CW_VM2 then
                part:RemoveEffects(EF_BONEMERGE)
                part:SetParent(NULL)
            end
            return weapons.GetStored("cw_base")._drawAttachmentModel(self, data, parent)
        end
        if part:GetParent() ~= parent then
            part:RemoveEffects(EF_BONEMERGE)
            part:SetParent(parent)
            part:AddEffects(EF_BONEMERGE)
        end
        part:SetupBones()
        part:DrawModel()
    end

    function SWEP:CreateShell()
        if self:Clip1() <= 1 or self.Owner:ShouldDrawLocalPlayer() or self.NoShells then return end
        CustomizableWeaponry.actionSequence.new(self, 27 / 30, nil, function()
            if not IsValid(self.CW_VM) then return end
            local port = self.CW_VM:GetAttachment(self.CW_VM:LookupAttachment("shell"))
            if port then
                CustomizableWeaponry.shells.make(self, port.Pos, EyeAngles(), port.Ang:Forward() * 200, 0.6, 10)
            end
        end)
    end
end

SWEP.Attachments = {
    [1] = {header = "Sight", offset = {800, -450}, atts = {"xrkonpoint", "md_thermal", "md_hdr_scope"}},
    [2] = {header = "Muzzle", offset = {-500, -500}, atts= {"md_saker222", "hard20" ,"md_snip2_m200_heavy_muzzle_brake"}},
    [3] = {header = "Underbarrel", offset = {-500, 100}, atts= {"md_bipod"}},
    ["+reload"] = {header = "Ammo", offset = {1450, 500}, atts = {"am_magnum", "am_matchgrade", "am_atow_lowvel", "am_atow_heavy", "am_atow_ap", "am_raufoss"}}
}

SWEP.FireModes = {"bolt"}
SWEP.Primary.ClipSize = 5
SWEP.Primary.DefaultClip = 45
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "12.7x108MM"
SWEP.Chamberable = true
SWEP.SpeedDec = 100
SWEP.FireDelay = 1.95
SWEP.UseSuppressedSound = false
SWEP.FireSoundSuppressed = "CW_HDR_SUPPRESSED"
SWEP.FireSound = SWEP.UseSuppressedSound and SWEP.FireSoundSuppressed or "CW_HDR_FIRE"
SWEP.Recoil = 3.4
SWEP.SemiAutoQueuedShot = false
SWEP.SemiAutoTriggerBuffer = 0
SWEP.SemiAutoTriggerBufferUntil = 0
SWEP.HipSpread = 0.15
SWEP.AimSpread = 0
SWEP.VelocitySensitivity = 1.65
SWEP.MaxSpreadInc = 0.1
SWEP.SpreadPerShot = 0.0002
SWEP.SpreadCooldown = 0.0005
SWEP.Shots = 1
SWEP.Damage = 200
SWEP.DeployTime = 41 / 30
SWEP.ReloadSpeed = 1
SWEP.ReloadTime = 2.9
SWEP.ReloadTime_Empty = 3.4
SWEP.ReloadHalt = 117 / 30
SWEP.ReloadHalt_Empty = 146 / 30
SWEP.SnapToIdlePostReload = true
SWEP.LuaViewmodelRecoil = false
SWEP.ADSFireAnim = true
SWEP.BipodFireAnim = true
SWEP.AimBreathingIntensity = 1
SWEP.Animations = {
    idle = "idle", draw = "draw", draw_first = "draw_first", holster = "holster",
    fire = "fire", fire_ads = "fire_ads", bolt = "bolt", bolt_ads = "bolt_ads",
    reload = "reload", reload_empty = "reload_empty", inspect = "inspect"
}

function SWEP:GetDeployTime()
    return self.HDRDrawn and self.DeployTime or 55 / 30
end

function SWEP:drawAnimFunc()
    self:sendWeaponAnim(self.HDRDrawn and "draw" or "draw_first", self.DrawSpeed)
    self.HDRDrawn = true
end

function SWEP:fireAnimFunc()
    self:sendWeaponAnim(self.dt.State == CW_AIMING and "fire_ads" or "fire", 1, 0, true)
    -- The empty reload starts by pulling the bolt back.
    if self:Clip1() <= 1 then return end
    CustomizableWeaponry.actionSequence.new(self, 11 / 30, nil, function()
        if self.ReloadDelay or self.Owner:GetActiveWeapon() ~= self then return end
        self:sendWeaponAnim(self.dt.State == CW_AIMING and "bolt_ads" or "bolt", 1, 0, true)
    end)
end

SWEP.EffectiveRange_Orig = 5 * 39.37
SWEP.DamageFallOff_Orig = 0.15


function SWEP:IndividualThink()
    self.EffectiveRange = 5 * 39.37
    self.DamageFallOff = 0.15

    local active = self.ActiveAttachments
    if active.am_magnum then self.EffectiveRange = self.EffectiveRange * 1.15 end
    if active.am_matchgrade then self.DamageFallOff = self.DamageFallOff * 0.5 end
    if active.am_atow_lowvel then self.DamageFallOff = self.DamageFallOff * 1.2 end
    if active.am_atow_heavy then
        self.EffectiveRange = self.EffectiveRange * 1.1
        self.DamageFallOff = self.DamageFallOff * 0.925
    end
end

SWEP.bulletCallback = function( att, tr, dmg )
	if tr.HitGroup == HITGROUP_HEAD then
		dmg:ScaleDamage(2/1.2)
	end
end

function SWEP:DrawWorldModel()
    local owner = self:GetOwner()
    local pos, ang
    if IsValid(owner) then
        local model = owner:GetModel()
        if self.HDRHandModel ~= model then
            self.HDRHandModel = model
            self.HDRHandBone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        end
        if self.HDRHandBone then
            pos, ang = owner:GetBonePosition(self.HDRHandBone)
            if pos and ang then
                pos = pos + ang:Forward() * 20.5 + ang:Right() * 1.1 - ang:Up() * 8
                ang:RotateAroundAxis(ang:Up(), 180)
                ang:RotateAroundAxis(ang:Right(), 13)
                ang:RotateAroundAxis(ang:Forward(), 180)
            end
        end
    end
    self:SetRenderOrigin(pos)
    self:SetRenderAngles(ang)
    self:DrawModel()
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
