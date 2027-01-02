if CustomizableWeaponry then

SWEP.magType = "srMag"

AddCSLuaFile()
AddCSLuaFile("sh_sounds.lua")
include("sh_sounds.lua")

if CLIENT then
	SWEP.DrawCrosshair = false
	SWEP.PrintName = "G2 Contender"
	SWEP.CSMuzzleFlashes = true
	SWEP.ViewModelMovementScale = 1
	
	SWEP.SelectIcon = surface.GetTextureID("vgui/g2")
	killicon.Add("cw_g4p_g2contender", "vgui/killicons/g2", Color(255, 120, 40, 0))
	
	SWEP.EffectiveRange_Orig = 10 * 39.37
	SWEP.DamageFallOff_Orig = .85

	SWEP.MuzzleEffect = "muzzleflash_SR25"
	SWEP.NoSilMuz = true
	SWEP.PosBasedMuz = false
	SWEP.SnapToGrip = true
	SWEP.ShellScale = 0.69
	SWEP.ShellOffsetMul = 1
	SWEP.ShellPosOffset = {x = -2, y = 0, z = 3}
	SWEP.NoShells = true
	SWEP.ForeGripOffsetCycle_Draw = 0
	SWEP.ForeGripOffsetCycle_Reload = 0.65
	SWEP.ForeGripOffsetCycle_Reload_Empty = 0.9
	SWEP.SightWithRail = false
	SWEP.AimBreathingEnabled = false
	
	SWEP.M203OffsetCycle_Reload = 0.65
	SWEP.M203OffsetCycle_Reload_Empty = 0.73
	SWEP.M203OffsetCycle_Draw = 0

	SWEP.CustomizePos_Orig = Vector(5.488, -1.627, -1.821)
	SWEP.CustomizeAng_Orig = Vector(17.009, 29.971, 16.669)

--	SWEP.CustomizePos = Vector(-10.5, -5.8, 0.4)
--	SWEP.CustomizeAng = Vector(27, -50, -30)

	SWEP.CustomizePos_Akimbo = Vector(0, -5, -10)
	SWEP.CustomizeAng_Akimbo = Vector(37.627, 0, 0)
	
	SWEP.IronsightPos = Vector(-2.994, -1.448, 1.21)
	SWEP.IronsightAng = Vector(0, 0, 0)
	
	SWEP.FrontRearPos = Vector(-2.722, -1.882, 0.43)
	SWEP.FrontRearAng = Vector(0.33, 0.15, 0)
	
	SWEP.EoTechPos = Vector(-3, -3.961, 0.216)
	SWEP.EoTechAng = Vector(0, 0, 0)
	
	SWEP.AimpointPos = Vector(-2.995, -3.961, 0.44)
	SWEP.AimpointAng = Vector(0, 0, 0)
	
	SWEP.ReflexPos = Vector(-2.991, -3.961, 0.736)
	SWEP.ReflexAng = Vector(0, 0, 0)
	
	SWEP.BallisticPos = Vector(-2.98, -4.488, 0.426)
	SWEP.BallisticAng = Vector(0, 0, 0)
	
	SWEP.CmorePos = Vector(-2.985, -3.961, 0.592)
	SWEP.CmoreAng = Vector(0, 0, 0)
	
	SWEP.MicroT1Pos = Vector(-3.01, -2.8, 0.75)
	SWEP.MicroT1Ang = Vector(0, 0, 0)
	
	SWEP.ACOGPos = Vector(-3, -3.961, 0.251)
	SWEP.ACOGAng = Vector(0, 0, 0)
	
	SWEP.CSGOACOGPos = Vector(-3, -4.6, 0.52)
	SWEP.CSGOACOGAng = Vector(0, 0, 0)
	
	SWEP.CSGO556Pos = Vector(-3, -4.6, 0.78)
	SWEP.CSGO556Ang = Vector(0, 0, 0)
	
	SWEP.CSGOSSGPos = Vector(-2.995, -5.2, 0.61)
	SWEP.CSGOSSGAng = Vector(0, 0, 0)
	
	SWEP.ELCANPos = Vector(-2.98, -3.961, 0.112)
	SWEP.ELCANAng = Vector(0, 0, 0)

	SWEP.ThermalPos = Vector(-2.98, -3.961, 0.112)
	SWEP.ThermalAng = Vector(0, 0, 0)
	
	SWEP.M203Pos = Vector(-0.562, -2.481, 0.24)
	SWEP.M203Ang = Vector(0, 0, 0)
	
	SWEP.AlternativePos = Vector(-0.32, 0, -0.64)
	SWEP.AlternativeAng = Vector(0, 0, 0)

	SWEP.ACOGAxisAlign = {right = 0, up = 0, forward = 0}
	SWEP.M203CameraRotation = {p = -90, y = 0, r = -90}
	
	SWEP.BaseArm = "v_weapon.Left_Shoulder"
	SWEP.BaseArmBoneOffset = Vector(-50, 0, 0)

	SWEP.ForegripOverridePos = {
	["onehand"] = {
		["v_weapon.Left_Shoulder"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }},
	["akimbo"] = {
		["v_weapon.Left_Shoulder"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, -40), angle = Angle(0, 0, 0) }},
	["nah"] = {
		["v_weapon.Left_Shoulder"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }}
	}
	
	SWEP.AttachmentModelsVM = {
		["md_ballistic"] = { type = "Model", model = "models/bunneh/scope01.mdl", bone = "Front", rel = "", pos = Vector(-7.042, -1.65, 1.264), angle = Angle(0, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
		["md_acog"] = { type = "Model", model = "models/wystan/attachments/2cog.mdl", bone = "Front", rel = "", pos = Vector(-5, 4.05, 0.333), angle = Angle(-90, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.899, 0.899, 0.899), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
		["md_aimpoint"] = { type = "Model", model = "models/wystan/attachments/aimpoint.mdl", bone = "Front", rel = "", pos = Vector(-4.566, 3.92, 0.228), angle = Angle(-90, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.899, 0.899, 0.899), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
		["md_elcan"] = { type = "Model", model = "models/bunneh/elcan.mdl", bone = "Front", rel = "", pos = Vector(-4.5, 3.95, 0.321), angle = Angle(-90, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.899, 0.899, 0.899), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
		["md_thermal"] = { type = "Model", model = "models/bunneh/elcan.mdl", bone = "Front", rel = "", pos = Vector(-4.5, 3.95, 0.321), angle = Angle(-90, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.899, 0.899, 0.899), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
		["md_reflex"] = { type = "Model", model = "models/attachments/kascope.mdl", bone = "Front", rel = "", pos = Vector(3.045, -1.3, -0.004), angle = Angle(-90, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.6, 0.6, 0.6), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
		["md_cmore"] = { type = "Model", model = "models/attachments/cmore.mdl", bone = "Front", rel = "", pos = Vector(1.161, -1.1, -0.004), angle = Angle(-90, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.6, 0.6, 0.6), color = Color(255, 255, 255, 0), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
		["md_saker"] = { type = "Model", model = "models/cw2/attachments/556suppressor.mdl", bone = "Front", rel = "", pos = Vector(1.649, -0.7, -1.5), angle = Angle(0, 90, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255)},
		["md_microt1"] = { type = "Model", model = "models/cw2/attachments/microt1.mdl", bone = "Front", rel = "", pos = Vector(-0.35, -1.26, 0), angle = Angle(90, -90, 0), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.3, 0.3, 0.3), color = Color(255, 255, 255, 255)},		["md_anpeq15"] = { type = "Model", model = "models/cw2/attachments/anpeq15.mdl", bone = "Front", rel = "", pos = Vector(0.059, 14, -0.12), angle = Angle(-180, -90, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },
		["md_uecw_csgo_acog"] = { type = "Model", model = "models/gmod4phun/csgo/eq_optic_acog.mdl", bone = "Front", rel = "", pos = Vector(-5.56, 2.009, -0.04), angle = Angle(0, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.699, 0.699, 0.699), color = Color(255, 255, 255, 255)},
		["md_uecw_csgo_556"] = { type = "Model", model = "models/gmod4phun/csgo/eq_optic_sig.mdl", bone = "Front", rel = "", pos = Vector(-0.42, -0.981, -0.02), angle = Angle(0, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.6, 0.6, 0.6), color = Color(255, 255, 255, 255)},
		["md_uecw_csgo_scope_ssg"] = { type = "Model", model = "models/gmod4phun/csgo/eq_optic_scope_bender.mdl", bone = "Front", rel = "", pos = Vector(0.4, -1, -0.04), angle = Angle(0, 0, -90), mirrorAngleOffset = Angle(0, 180, 180), size = Vector(0.6, 0.6, 0.6), color = Color(255, 255, 255, 255)},
		["md_csgo_silencer_ballistic"] = { type = "Model", model = "models/kali/weapons/csgo/eq_dsr50_suppressor.mdl", bone = "Front", rel = "", pos = Vector(-5.401, -0.681, -0.051), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255)},
		["md_csgo_silencer_rifle"] = { type = "Model", model = "models/kali/weapons/csgo/eq_suppressor_rifle.mdl", bone = "Front", rel = "", pos = Vector(12.96, -0.661, -0.721), angle = Angle(0, 0, 0), mirrorAngleOffset = Angle(0, 180, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255)},
		}

	SWEP.LaserPosAdjust = Vector(1, 0, 0)--{x = 1, y = 0, z = 0}
	SWEP.LaserAngAdjust = Angle(2, 180, 0) --{p = 2, y = 180, r = 0}
	
end

SWEP.LuaViewmodelRecoil = false
SWEP.ADSFireAnim = true
SWEP.ForceBackToHipAfterAimedShot = true
SWEP.GlobalDelayOnShoot = 0.5
SWEP.CustomizationMenuScale = 0.01

SWEP.Trivia = {text = "A precise, single-shot pistol popular with hunters.", x = 0, y = -650}

SWEP.Attachments = {[1] = {header = "Sight", offset = {0, -500},  atts = {"md_microt1", "md_cmore", "md_reflex", "md_elcan", "md_aimpoint", "md_acog", "md_uecw_csgo_acog", "md_uecw_csgo_556", "md_thermal", "md_uecw_csgo_scope_ssg", "md_ballistic"}, exclusions = {md_frontsight = true, md_rearsight = true}},
	[2] = {header = "Muzzle", offset = {-700, -500}, atts = {"md_saker", "md_csgo_silencer_rifle"}},
	[3] = {header = "Technique", offset = {1230, 400}, atts = {"cw_akimbo"}},
	["+reload"] = {header = "Ammo", offset = {800, -100}, atts = {"am_atow_lowvel", "am_atow_ap", "am_snakeshot"}}}
	
--SWEP.AttachmentDependencies = {} -- this is on a PER ATTACHMENT basis, NOTE: the exclusions and dependencies in the Attachments table is PER CATEGORY

SWEP.Animations = {fire = "awm_fire",
	fireDry = "awm_fire",
	reload = "awm_reload",
	idle = "awm_idle",
	draw = "awm_draw"}

SWEP.Animations_Akimbo = {fire = "awm_fire",
	fireDry = "awm_fire",
	reload = "awm_reload",
	idle = "awm_idle",
	draw = "awm_draw",
	fire_right = "awm_fire",
	fireDry_right = "awm_fire",
	reload_right = "awm_reload",
	idle_right = "awm_idle",
	draw_right = "awm_draw"}
	
SWEP.Sounds = {awm_reload = {[1] = {time = 0.5, sound = "CW_G2_OPEN"},
	[2] = {time = 0.55, sound = "CW_G2_CLIPOUT"},
	[3] = {time = 1.0, sound = "CW_G2_SHELL"},
	[4] = {time = 1.35, sound = "CW_G2_CLIPIN"},
	[5] = {time = 2.2, sound = "CW_G2_CLOSE"}},
	awm_draw = {{time = 0.01, sound = "CW_XM8_CLOTH"},
	{time = 0.25, sound = "CW_G2_COCK"}}}

SWEP.SpeedDec = 30

SWEP.BackupSights = {
	["md_microt1"] = {[1] = Vector(-4.5, 5, 1), [2] = Vector(0,0,-30)},
	["md_cmore"] = {[1] = Vector(-4.5, 5, 1), [2] = Vector(0,0,-30)},
	["md_reflex"] = {[1] = Vector(-4.5, 5, 1), [2] = Vector(0,0,-30)},
	["md_aimpoint"] = {[1] = Vector(-4.5, 5, 1), [2] = Vector(0,0,-30)},
	["md_elcan"] = {[1] = Vector(-3.01, 0, -0.76), [2] = Vector(-0.1, -0.15, 0)},
	["md_acog"] = {[1] = Vector(-3, 0, -0.76), [2] = Vector(-0.03, 0, 0)},
	["md_uecw_csgo_acog"] = {[1] = Vector(-4.5, 5, 1), [2] = Vector(0,0,-30)},
	["md_acog"] = {[1] = Vector(-3, 0, -0.76), [2] = Vector(-0.03, 0, 0)},
	["md_uecw_csgo_556"] = {[1] = Vector(-3.005, 0, 0.005), [2] = Vector(0.73, 0, 0)},
	["md_ballistic"] = {[1] = Vector(-4.5, 5, 1), [2] = Vector(0,0,-30)}
}

SWEP.Slot = 1
SWEP.SlotPos = 0
SWEP.NormalHoldType = "ar2"
SWEP.RunHoldType = "passive"
SWEP.FireModes = {"single"}
SWEP.Base = "cw_base"
SWEP.Category = "TCW - Pistols"

SWEP.Author			= "Spy"
SWEP.Contact		= ""
SWEP.Purpose		= ""
SWEP.Instructions	= ""

SWEP.ViewModelFOV	= 70
SWEP.ViewModelFlip	= false
SWEP.ViewModel		= "models/weapons/v_cstm_g2.mdl"
SWEP.WorldModel		= "models/weapons/w_snip_scout.mdl"

SWEP.ViewModel_AkimboL = "models/weapons/v_cstm_g2.mdl"
SWEP.ViewModel_AkimboR = "models/weapons/v_cstm_g2.mdl"

SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true

SWEP.Primary.ClipSize		= 1
SWEP.Primary.DefaultClip	= 6
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= ".30 Winchester"
SWEP.Chamberable = false

SWEP.FireDelay = 0.1
SWEP.FireSound = "CW_G2_FIRE"
SWEP.FireSoundSuppressed = "CW_G2_FIRE_SUPPRESSED"
SWEP.Recoil = 2.6

SWEP.HipSpread = 0.13
SWEP.AimSpread = 0.003
SWEP.VelocitySensitivity = 1.19
SWEP.MaxSpreadInc = 0.1
SWEP.SpreadPerShot = 0.0002
SWEP.SpreadCooldown = 0.0005
SWEP.Shots = 1
SWEP.Damage = 200
SWEP.DeployTime = 0.6

SWEP.ReloadSpeed = 1
SWEP.ReloadTime = 2.6
SWEP.ReloadTime_Empty = 2.6
SWEP.ReloadHalt = 3
SWEP.ReloadHalt_Empty = 3
SWEP.SnapToIdlePostReload = true

function SWEP:IndividualThink()
self.Owner.ViewAff = 0
clip = self:Clip1()
self.EffectiveRange = 10 * 39.37
self.DamageFallOff = .85
self.FireSound = "CW_G2_FIRE"
self.FireSoundSuppressed = "CW_G2_FIRE_SUPPRESSED"
if self.ActiveAttachments.am_snakeshot then
	self.FireSound = "DOIM37_FIRE"
	self.FireSoundSuppressed = "CW_SAIGA12K_FIRE_SUPPRESSED"
end
if self.ActiveAttachments.am_atow_lowvel then
	self.DamageFallOff = ((self.DamageFallOff * 1.2))
end
if self.ActiveAttachments.md_csgo_silencer_rifle then
	self.EffectiveRange = ((self.EffectiveRange * 0.85))
end
if self.ActiveAttachments.cw_akimbo then
	self.ViewModelOffsetPos = Vector(-0.5, 5, 0.5)
	self.ViewModelOffsetAng = Angle(0, 0, -20)
	self.ViewModelOffsetPos2 = Vector(0.5, 5, 0.5)
	self.ViewModelOffsetAng2 = Angle(0, 0, 20)
end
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