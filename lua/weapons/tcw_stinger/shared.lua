AddCSLuaFile()
AddCSLuaFile("sh_sounds.lua")
AddCSLuaFile("sh_soundscript.lua")
include("sh_sounds.lua")
include("sh_soundscript.lua")

CustomizableWeaponry.firemodes:registerFiremode("tcw_stinger_freefire", "FREE-FIRE", false, 0, 1)
CustomizableWeaponry.firemodes:registerFiremode("tcw_stinger_lockon", "LOCK-ON", false, 0, 1)
		
if CLIENT then
	SWEP.DrawCrosshair = false
	SWEP.PrintName = "FIM-92 Stinger"
	SWEP.CSMuzzleFlashes = true
	SWEP.UseHands = true
	
	SWEP.ZoomTextures = {{tex = surface.GetTextureID("zeron/reticles/stisaac_reticle"), offset = {0, 1}}}
	SWEP.SelectIcon = surface.GetTextureID("vgui/stinger")
	killicon.Add("tcw_stinger", "vgui/killicons/stinger", Color(255, 120, 40, 0))
	killicon.Add("tcw_stinger_missile", "vgui/killicons/stinger", Color(255, 120, 40, 0))
	SWEP.CrosshairParts = {left = true, right = true, upper = false, lower = true}

	SWEP.EffectiveRange_Orig = 970.25 * 39.37
	SWEP.DamageFallOff_Orig = 0

	SWEP.MuzzleEffect = "muzzleflash_ak47"
	SWEP.PosBasedMuz = false
	SWEP.SnapToGrip = true
	SWEP.SightWithRail = true

	SWEP.DrawTraditionalWorldModel = false
	
	SWEP.Shell = ""
	SWEP.ShellScale = .5
	SWEP.ShellDelay = 0
	SWEP.ShellOffsetMul = 1
	SWEP.ShellPosOffset = {x = 0, y = 0, z = 0}
	SWEP.ForeGripOffsetCycle_Draw = 0
	SWEP.ForeGripOffsetCycle_Reload = 0.8
	SWEP.ForeGripOffsetCycle_Reload_Empty = 0.75

	--SWEP.IronsightPos = Vector(0, 0, 0)
	--SWEP.IronsightAng = Vector(0, 0, 0)
	
	SWEP.IronsightPos = Vector(-2.43, -7.5, -2.76)
	SWEP.IronsightAng = Vector(0, 0, 0)
	
	SWEP.SprintPos = Vector(0, 0, 1)
	SWEP.SprintAng = Vector(-20, 0, 0)

	SWEP.ViewModelOffsetPos = Vector(0, 0, 0)
	SWEP.ViewModelOffsetAng = Angle(18, 0, 5)
	
	SWEP.AlternativePos = Vector(-1.2, 0.5, -0.2)
	SWEP.AlternativeAng = Vector(0, -.2, -2)
	
	SWEP.SwimPos = Vector(-2.3158, -1, -6)
	SWEP.SwimAng = Vector(-45.5789, 0, 11.3684)
	
	SWEP.PronePos = Vector(0, 0, -3.1579)
	SWEP.ProneAng = Vector(-2, 22.7368, -28.9474)

	SWEP.TacStancePos = Vector(-2.43, -7.5, 0)
	SWEP.TacStanceAng = Vector(0,0,0)

	SWEP.BackupSights = {["too_optic_tacstance"] = {[1] = Vector(-2.43, -7.5, -2.76), [2] = Vector(0,0,0)}}
	
	SWEP.MoveType = 1
	SWEP.ViewModelMovementScale = 1
	SWEP.DisableSprintViewSimulation = false
	
	SWEP.CustomizationMenuScale = 0.019

	SWEP.MaterialIndexPrimary = {0}
	SWEP.MaterialIndexSecondary = {1, 2, 3}
	
	
	SWEP.AttachmentModelsVM = {
		cigma_scope = {
			model = "models/zeron/att_t10_vm_p18_la_stisaac_rec_scope.mdl",
			bone = "tag_scope",
			rel = "",
			pos = Vector(-0, 1.2, -2.32),
			angle = Angle(0, -90, 0),
			size = Vector(1, 1, 1)
		}
	}

	SWEP.AttachmentModelsWM = {
		["tcw_ff15stinger"] = {
			model = "models/zeron/att_t10_vm_p18_la_stisaac_rec_scope.mdl",
			bone = "tag_scope",
			rel = "",
			pos = Vector(0, 0, 0),
			angle = Angle(0, 0, 0),
			size = Vector(1, 1, 1)
		}
	}
	
	SWEP.zoomLevels = {
		10
	}
	
	SWEP.simpleTelescopicsFOVRange = {
		10
	}
	
	SWEP.Trivia = {text = "One of the most recognizable anti-air missile launchers, the FIM-92 Stinger is highly effective, with a lengthy history to back it up.", x = -300, y = -500}

end

SWEP.MuzzleVelocity = 820

SWEP.LuaViewmodelRecoil = true
SWEP.LuaViewmodelRecoilOverride = true
SWEP.FullAimViewmodelRecoil = false
SWEP.CanRestOnObjects = true

SWEP.CustomizePos = Vector(-1, 0, 2)
SWEP.CustomizeAng = Vector(-25, 0, 0)

SWEP.CustomizationMenuOffset = Vector(-10, 5, -50) -- right, down, backwards

function SWEP:drawInteractionMenu()
    local frameTime = FrameTime()

    if self.dt.State == CW_CUSTOMIZE then
        self.CustomizeMenuAlpha = math.Approach(self.CustomizeMenuAlpha, 1, frameTime * 5)
    else
        self.CustomizeMenuAlpha = math.Approach(self.CustomizeMenuAlpha, 0, frameTime * 15)
    end

    if self.CustomizeMenuAlpha <= 0 then return end

    local muzzle = self:getMuzzlePosition()
    if not muzzle then return end

    local ang = EyeAngles()
    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), -90)
    ang:RotateAroundAxis(ang:Right(), -10)

    local offset = self.CustomizationMenuOffset
    local pos = muzzle.Pos
        + ang:Forward() * offset.x
        + ang:Right() * offset.y
        + ang:Up() * offset.z

    cam.Start3D2D(pos, ang, self.CustomizationMenuScale)
        cam.IgnoreZ(true)
        CustomizableWeaponry.interactionMenu.draw(self)
        cam.IgnoreZ(false)
    cam.End3D2D()
end

SWEP.Attachments = {

	[3] = {header = "Skins", offset = {100, 700}, atts = {"md_skinburger", "md_skincheckered", "md_skindonut", "md_skinmicrochip", "md_skinmosaic", "md_skinnoir","md_skinrunes", "md_skinyellowjacket"}},
	[1] = {header = "Signature Attachment", offset = {100,-350}, atts = {"tcw_ff15stinger", "tcw_stinger_starstreak"}},
	[2] = {header = "Stance", offset = {100, 200}, atts = {"too_optic_tacstance"}}
	}

SWEP.AttachmentDependencies = {
	["too_optic_tacstance"] = {"tcw_stinger_starstreak"}
}

SWEP.Animations = {
	fire = "fire",
	fire_aim = "fire_aim",
	reload = "reload",
	idle = "idle",
	draw = "draw",
	holster = "holster"
}

SWEP.SpeedDec = 60

SWEP.Slot = 4
SWEP.SlotPos = 0
SWEP.NormalHoldType = "rpg"
SWEP.RunHoldType = "passive"
SWEP.FireModes = {"single", "safe"}
SWEP.Base = "cw_base"
SWEP.Category = "TCW - Other"

SWEP.Author			= "speedonerd"
SWEP.Contact		= ""
SWEP.Purpose		= ""
SWEP.Instructions	= ""
SWEP.NearWallEnabled = true

SWEP.ViewModelFOV	= 65
SWEP.AimViewModelFOV = 65
SWEP.ViewModelFlip	= false
SWEP.ViewModel		= "models/zeron/v_stisaac.mdl"
SWEP.WorldModel		= "models/zeron/w_stisaac.mdl"
SWEP.WM				= "models/zeron/w_stisaac.mdl"
SWEP.WMPos = Vector(-3.7, -0.8, 5.5)
SWEP.WMAng = Vector(168, 90, 0)

SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true
SWEP.ReloadViewBobEnabled = false
SWEP.RVBPitchMod = 1.5
SWEP.RVBYawMod = 1.5
SWEP.RVBRollMod = 1

SWEP.Primary.ClipSize		= 1
SWEP.Primary.DefaultClip	= 3
SWEP.Primary.Automatic		= false
SWEP.Chamberable			= false

SWEP.Primary.Ammo			= "RPG_Round"

SWEP.FireMoveMod = 0
SWEP.FireDelay = 2.5
SWEP.FireSound = "STINGER_FIRE"
SWEP.Recoil = 0.025
SWEP.FOVPerShot = 0.15

SWEP.HipSpread = 0.03
SWEP.AimSpread = 0.002
SWEP.VelocitySensitivity = 0.75
SWEP.MaxSpreadInc = 0.045
SWEP.SpreadPerShot = 0.015
SWEP.SpreadCooldown = 0.15
SWEP.Shots = 1
SWEP.Damage = 200
SWEP.DeployTime = 0.9
SWEP.HolsterTime = 0.7

SWEP.ADSFireAnim = false
SWEP.BipodInstalled = false


--SWEP.RecoilToSpread = 0.25

SWEP.ReloadSpeed = 1
SWEP.ReloadTime = 3.25
SWEP.ReloadHalt = 4.43
SWEP.ReloadTime_Empty = 3.25
SWEP.ReloadHalt_Empty = 4.43
SWEP.ReloadOffsetPos = Vector(0, 0, -5)
SWEP.ReloadOffsetAng = Angle(0, 0, 0)
SWEP.SnapToIdlePostReload = false

if CLIENT then
	local STINGER_SCOPE_LENS_MATERIAL = "cw2/attachments/lens/rt"

	local function applyStingerScopeLens(wep)
		local scope = wep.AttachmentModelsVM and wep.AttachmentModelsVM.cigma_scope
		if not scope or not IsValid(scope.ent) then return end

		if scope.StingerLensEntity ~= scope.ent then
			scope.ent:SetSubMaterial(1, STINGER_SCOPE_LENS_MATERIAL)
			scope.StingerLensEntity = scope.ent
		end
	end

	function SWEP:canUseComplexTelescopics()
		return true
	end

	function SWEP:IndividualInitialize()
		self:setTelescopicsFOVRange(self.zoomLevels, self.simpleTelescopicsFOVRange)
		self:setAttachmentModelState("cigma_scope", true)
		applyStingerScopeLens(self)
		if IsValid(self.CW_VM) then
			for _, bodygroup in ipairs(self.CW_VM:GetBodyGroups()) do
				if bodygroup.name == "tag_iff" then
					self.CW_VM:SetBodygroup(bodygroup.id, 1)
					break
				end
			end
		end
		if IsValid(self.WMEnt) then
			for _, bodygroup in ipairs(self.WMEnt:GetBodyGroups()) do
				if bodygroup.name == "tag_iff" then
					self.WMEnt:SetBodygroup(bodygroup.id, 1)
					break
				end
			end
			for _, bodygroup in ipairs(self.WMEnt:GetBodyGroups()) do
				if bodygroup.name == "tag_scope" then
					self.WMEnt:SetBodygroup(bodygroup.id, 1)
					break
				end
			end
		end
		if not self.StingerReloadOffsetInitialized then
			self.StingerReloadOffsetInitialized = true
			local originalSendWeaponAnim = self.sendWeaponAnim
			self.sendWeaponAnim = function(wep, anim, speed, ...)
				originalSendWeaponAnim(wep, anim, speed, ...)

				if anim == "reload" or anim == "reload_empty" then
					local reloadTime = anim == "reload_empty" and wep.ReloadTime_Empty or wep.ReloadTime
					local animationSpeed = math.max(speed or wep.ReloadSpeed or 1, 0.01)
					local sequence = wep.Animations and wep.Animations[anim]
					local soundTable = wep.Sounds and wep.Sounds[sequence or (wep.Animations and wep.Animations.reload)]
					local soundTime = 0

					for _, soundData in ipairs(soundTable or {}) do
						soundTime = math.max(soundTime, soundData.time or 0)
					end

					wep.StingerReloadEnd = CurTime() + math.max(reloadTime or 0, soundTime) / animationSpeed
				end
			end

			local originalApplyOffsetToVM = self.applyOffsetToVM
			self.applyOffsetToVM = function(wep, ...)
				originalApplyOffsetToVM(wep, ...)

				if not IsValid(wep.CW_VM) then return end

				local frameTime = RealFrameTime()
				wep.StingerReloadOffsetCurrentPos = LerpVector(
					math.min(frameTime * 10, 1),
					wep.StingerReloadOffsetCurrentPos or Vector(0, 0, 0),
					wep.StingerReloadEnd and CurTime() < wep.StingerReloadEnd and wep.ReloadOffsetPos or Vector(0, 0, 0)
				)
				wep.StingerReloadOffsetCurrentAng = LerpAngle(
					math.min(frameTime * 10, 1),
					wep.StingerReloadOffsetCurrentAng or Angle(0, 0, 0),
					wep.StingerReloadEnd and CurTime() < wep.StingerReloadEnd and wep.ReloadOffsetAng or Angle(0, 0, 0)
				)

				local pos = wep.CW_VM:GetPos()
				local ang = wep.CW_VM:GetAngles()
				local eyeAngles = EyeAngles()
				local offset = wep.StingerReloadOffsetCurrentPos
				wep.CW_VM:SetPos(pos + eyeAngles:Forward() * offset.x + eyeAngles:Right() * offset.y + eyeAngles:Up() * offset.z)
				wep.CW_VM:SetAngles(ang + wep.StingerReloadOffsetCurrentAng)
			end
		end
	end
	
	local old, x, y, ang
	local reticle = surface.GetTextureID("zeron/reticles/stisaac_reticle")
	local reticleCenterX, reticleCenterY = 0.429, 0.404

	local lens = surface.GetTextureID("cw2/gui/lense")
	local lensMat = Material("cw2/gui/lense")
	local cd, alpha = {}, 0.5
	local Ini = true

	-- render target var setup
	cd.x = 0
	cd.y = 0
	cd.w = 512
	cd.h = 512
	cd.fov = 3
	cd.drawviewmodel = false
	cd.drawhud = false
	cd.dopostprocess = false

	function SWEP:RenderTargetFunc()
		applyStingerScopeLens(self)

		local complexTelescopics = self:canUseComplexTelescopics()
		
		-- if we don't have complex telescopics enabled, don't do anything complex, and just set the texture of the lens to a fallback 'lens' texture
		if not complexTelescopics then
			self.TSGlass:SetTexture("$basetexture", lensMat:GetTexture("$basetexture"))
			return
		end
		
		if self.dt.State == CW_AIMING then
			alpha = math.Approach(alpha, 0, FrameTime() * 5)
		else
			alpha = math.Approach(alpha, 1, FrameTime() * 5)
		end
		
		x, y = ScrW(), ScrH()
		old = render.GetRenderTarget()

		ang = self:getTelescopeAnglesNew()
		
		if self.ViewModelFlip then
			ang.r = -self.BlendAng.z
		else
			ang.r = self.BlendAng.z
		end

		local viewPitchAdjust = -0.85
		local viewYawAdjust = -0.89
		local viewRollAdjust = -9

		ang:RotateAroundAxis(ang:Right(), viewPitchAdjust)
		ang:RotateAroundAxis(ang:Up(), viewYawAdjust)
		ang:RotateAroundAxis(ang:Forward(), viewRollAdjust)
		
		--[[if not self.freeAimOn then
			ang:RotateAroundAxis(ang:Right(), self.RTAlign.right)
			ang:RotateAroundAxis(ang:Up(), self.RTAlign.up)
			ang:RotateAroundAxis(ang:Forward(), self.RTAlign.forward)
		end]]
		
		local size = self:getRenderTargetSize()

		cd.w = size
		cd.h = size
		cd.angles = ang
		
		local viewOffset = Vector(0, 0, 0) -- x = forward, y = right, z = up
		cd.origin = self.Owner:GetShootPos()
			+ ang:Forward() * viewOffset.x
			+ ang:Right() * viewOffset.y
			+ ang:Up() * viewOffset.z
		
		self:adjustTelescopicsFOV(cd)
		
		render.SetRenderTarget(self.ScopeRT)
		render.SetViewPort(0, 0, size, size)
			if alpha < 1 or Ini then
				render.RenderView(cd)
				Ini = false
			end
			
			ang = self.Owner:EyeAngles()
			ang.p = ang.p + self.BlendAng.x
			ang.y = ang.y + self.BlendAng.y
			ang.r = ang.r + self.BlendAng.z 
			ang = -ang:Forward()
			
			local light = render.ComputeLighting(self.Owner:GetShootPos(), ang)
			
			cam.Start2D()
				surface.SetDrawColor(255, 255, 255, 255)
				surface.SetTexture(reticle)
				local reticleAngle = -9
				surface.DrawTexturedRectRotated(size * reticleCenterX, size * reticleCenterY, size, size, reticleAngle)
				
				if alpha < 1 then
					self:drawLensShadow(size, size, nil, reticleCenterX, reticleCenterY)
				end
				
				surface.SetDrawColor(150 * light[1], 150 * light[2], 150 * light[3], 255 * alpha)
				surface.SetTexture(lens)
				surface.DrawTexturedRectRotated(size * 0.5, size * 0.5, size, size, 90)
			cam.End2D()
		render.SetViewPort(0, 0, x, y)
		render.SetRenderTarget(old)
		
		if self.TSGlass then
			self.TSGlass:SetTexture("$basetexture", self.ScopeRT)
		end
	end
end

function SWEP:fireAnimFunc()
	clip = self:Clip1()
	cycle = 0
	rate = 1
	anim = "safe"
	prefix = ""
	suffix = ""
	
	if self:isAiming() then
		suffix = suffix .. "_aim"
		cycle = self.ironFireAnimStartCycle
	end
	
	self:sendWeaponAnim(prefix .. "fire" .. suffix, rate, cycle)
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

local LOCK_TARGET_KEY = "TCWStingerLockTarget"
local LOCK_STATE_KEY = "TCWStingerLockState"

function SWEP:StopStingerTargetSounds()
	if not SERVER then return end

	if self.StingerTargetLockLoop then
		self.StingerTargetLockLoop:Stop()
		self.StingerTargetLockLoop = nil
	end

	self.StingerTargetLockGeneration = (self.StingerTargetLockGeneration or 0) + 1
	if IsValid(self.StingerTargetLockSoundTarget) then
		self.StingerTargetLockSoundTarget:StopSound("zeron/stinger/locked.wav")
	end
	self.StingerTargetLockSoundTarget = nil
end

function SWEP:StartStingerTargetLockLoop(target)
	self:StopStingerTargetSounds()
	if not IsValid(target) then return end

	self.StingerTargetLockSoundTarget = target
	local generation = self.StingerTargetLockGeneration
	local soundDuration = SoundDuration("zeron/stinger/locked.wav")
	local repeatDelay = math.max(soundDuration - 0.01, 0.01)

	local function playLockSound()
		if not IsValid(self) or self.StingerTargetLockGeneration ~= generation
			or not IsValid(target) or self.StingerLockTarget ~= target or not self.StingerLockFull then
			return
		end

		target:EmitSound("zeron/stinger/locked.wav", 100, 100, 0.8, CHAN_ITEM)
		timer.Simple(repeatDelay, playLockSound)
	end

	playLockSound()
end

function SWEP:ResetStingerLock()
	if not SERVER then return end

	self:StopStingerTargetSounds()
	self.StingerLockTarget = nil
	self._TheaterStingerTargetPart = nil
	self._TheaterStingerTargetPointLocal = nil
	self.NextStingerScan = nil
	self.StingerLockStarted = nil
	self.StingerLockFull = false
	self.StingerNextLockSound = nil
	if self:GetNW2Entity(LOCK_TARGET_KEY) ~= NULL then
		self:SetNW2Entity(LOCK_TARGET_KEY, NULL)
	end
	if self:GetNW2Bool(LOCK_STATE_KEY, false) then
		self:SetNW2Bool(LOCK_STATE_KEY, false)
	end
end

function SWEP:StopStingerLockedLoop()
	if not CLIENT then return end

	self.LockedSoundGeneration = (self.LockedSoundGeneration or 0) + 1
	self.LockedSoundLoading = false
	if IsValid(self.LockedSoundChannel) then
		self.LockedSoundChannel:Stop()
	end
	self.LockedSoundChannel = nil
end

function SWEP:UpdateStingerLockedLoop()
	if not CLIENT then return end

	local hasTarget = IsValid(self:GetNW2Entity(LOCK_TARGET_KEY))
	local isLocked = self:GetNW2Bool(LOCK_STATE_KEY, false) and hasTarget
	if not hasTarget then
		self:StopStingerLockedLoop()
		self.NextCheckSound = nil
		return
	end

	if not isLocked then
		self:StopStingerLockedLoop()
		local now = CurTime()
		if not self.NextCheckSound or now >= self.NextCheckSound then
			surface.PlaySound("zeron/stinger/check.wav")
			self.NextCheckSound = now + 0.55
		end
		return
	end

	self.NextCheckSound = nil
	if IsValid(self.LockedSoundChannel) or self.LockedSoundLoading then return end

	self.LockedSoundLoading = true
	self.LockedSoundGeneration = (self.LockedSoundGeneration or 0) + 1
	local generation = self.LockedSoundGeneration

	sound.PlayFile("sound/zeron/stinger/locked.wav", "noplay noblock", function(channel)
		if not IsValid(channel) then
			if IsValid(self) and self.LockedSoundGeneration == generation then
				self.LockedSoundLoading = false
			end
			return
		end

		if not IsValid(self) or self.LockedSoundGeneration ~= generation or not self:GetNW2Bool(LOCK_STATE_KEY, false) then
			channel:Stop()
			return
		end

		self.LockedSoundLoading = false
		self.LockedSoundChannel = channel
		channel:EnableLooping(true)
		channel:SetVolume(0.8)
		channel:Play()
	end)
end

function SWEP:UpdateStingerLock()
	if not SERVER then return end

	if self.ActiveAttachments and self.ActiveAttachments.tcw_stinger_starstreak then
		if self.StingerLockTarget or IsValid(self:GetNW2Entity(LOCK_TARGET_KEY))
			or self:GetNW2Bool(LOCK_STATE_KEY, false) then
			self:ResetStingerLock()
		end
		return
	end

	if self.ActiveAttachments and self.ActiveAttachments.tcw_ff15stinger
		and self.FireMode == "tcw_stinger_freefire" then
		self:ResetStingerLock()
		return
	end

	local owner = self:GetOwner()
	if not IsValid(owner) or self:Clip1() <= 0 or not self:isAiming() or not owner:KeyDown(IN_ATTACK2) then
		self:ResetStingerLock()
		return
	end

	local targeting = TCWStingerTargeting
	if not targeting then
		self:ResetStingerLock()
		return
	end

	local now = CurTime()
	local allowAdditionalTargets = self.ActiveAttachments and self.ActiveAttachments.tcw_ff15stinger
		and self.FireMode == "tcw_stinger_lockon"
	local target = self.StingerLockTarget
	if now >= (self.NextStingerScan or 0) then
		self.NextStingerScan = now + 0.25
		local aircraft, part, point = targeting.Find(self, allowAdditionalTargets)
		if IsValid(aircraft) and IsValid(part) and isvector(point) then
			target = aircraft
			self._TheaterStingerTargetPart = part
			self._TheaterStingerTargetPointLocal = part:WorldToLocal(point)
		else
			target = nil
		end
	end

	if not targeting.Valid(self, target, allowAdditionalTargets) then
		if self.StingerLockTarget then self:ResetStingerLock() end
		return
	end

	if target ~= self.StingerLockTarget then
		self:StopStingerTargetSounds()
		self.StingerLockTarget = target
		self.StingerLockStarted = now
		self.StingerLockFull = false
		self.StingerNextLockSound = 0
		self:SetNW2Entity(LOCK_TARGET_KEY, target)
		self:SetNW2Bool(LOCK_STATE_KEY, false)
	end

	if now - self.StingerLockStarted >= targeting.LockTime then
		if not self.StingerLockFull then
			self.StingerLockFull = true
			self:SetNW2Bool(LOCK_STATE_KEY, true)
			self:StartStingerTargetLockLoop(target)
		end
	elseif now >= self.StingerNextLockSound then
		target:EmitSound("zeron/stinger/check.wav", 100, 100, 0.8, CHAN_ITEM)
		self.StingerNextLockSound = now + 0.55
	end
end

function SWEP:UpdateStarstreakAssist()
	if not SERVER then return end

	local owner = self:GetOwner()
	local active = self.ActiveAttachments and self.ActiveAttachments.tcw_stinger_starstreak
		and IsValid(owner) and owner:GetActiveWeapon() == self and self:isAiming()
		and not owner:KeyDown(IN_SPEED) and self.dt.State ~= CW_RUNNING
		and not self.ReloadDelay and (not self.ShotgunReloadState or self.ShotgunReloadState == 0)
		and not self.dt.Safe
	local targeting = TCWStingerTargeting
	local now = CurTime()
	local target = self.StarstreakAssistTarget
	local part = self.StarstreakAssistPart
	local point = IsValid(part) and part:LocalToWorld(self.StarstreakAssistPointLocal or part:OBBCenter()) or nil

	if active and targeting then
		if now >= (self.NextStarstreakAssistScan or 0) then
			self.NextStarstreakAssistScan = now + 0.1
			local found, foundPart, foundPoint = targeting.Find(self)
			if IsValid(found) and IsValid(foundPart) and isvector(foundPoint) then
				self._TheaterStingerTargetPart = foundPart
				self._TheaterStingerTargetPointLocal = foundPart:WorldToLocal(foundPoint)
			end
			if IsValid(found) and IsValid(foundPart) and isvector(foundPoint)
				and targeting.Valid(self, found) then
				target, part, point = found, foundPart, foundPoint
			else
				target, part, point = nil, nil, nil
			end
		end

		if IsValid(target) and (not targeting.Valid(self, target)
			or targeting.Countermeasures(target)) then
			target, part, point = nil, nil, nil
		end
	else
		target, part, point = nil, nil, nil
	end

	self.StarstreakAssistTarget = IsValid(target) and target or nil
	self.StarstreakAssistPart = IsValid(part) and part or nil
	self.StarstreakAssistPointLocal = IsValid(part) and isvector(point) and part:WorldToLocal(point) or nil
	self:UpdateStarstreakInboundSound(self.StarstreakAssistTarget)

	if IsValid(self.StarstreakAssistTarget) then
		if now >= (self.NextStarstreakCheckSound or 0) then
			owner:EmitSound("zeron/stinger/check.wav", 100, 100, 0.8, CHAN_ITEM)
			self.StarstreakCheckSoundPlayer = owner
			self.NextStarstreakCheckSound = now + 0.2
		end
	else
		if IsValid(self.StarstreakCheckSoundPlayer) then
			self.StarstreakCheckSoundPlayer:StopSound("zeron/stinger/check.wav")
		end
		self.StarstreakCheckSoundPlayer = nil
		self.NextStarstreakCheckSound = nil
	end
end

function SWEP:UpdateStarstreakInboundSound(target)
	if not SERVER then return end
	if not IsValid(target) then target = nil end
	if self.StarstreakInboundSoundTarget == target then return end

	self.StarstreakInboundSoundGeneration = (self.StarstreakInboundSoundGeneration or 0) + 1
	if IsValid(self.StarstreakInboundSoundTarget) then
		self.StarstreakInboundSoundTarget:StopSound("zeron/stinger/inbound.wav")
	end

	self.StarstreakInboundSoundTarget = target
	if not target then return end

	local generation = self.StarstreakInboundSoundGeneration
	local function playInboundSound()
		if not IsValid(self) or self.StarstreakInboundSoundGeneration ~= generation
			or self.StarstreakInboundSoundTarget ~= target or not IsValid(target) then
			return
		end

		target:EmitSound("zeron/stinger/inbound.wav", 77, 100, 1, CHAN_ITEM)
		timer.Simple(1.006, playInboundSound)
	end

	playInboundSound()
end

function SWEP:PrimaryAttack()
	if SERVER then self:UpdateStingerLock() end
	local hasFF15Conversion = self.ActiveAttachments and self.ActiveAttachments.tcw_ff15stinger
	local isStarstreak = self.ActiveAttachments and self.ActiveAttachments.tcw_stinger_starstreak
	local isFreeFire = hasFF15Conversion and self.FireMode == "tcw_stinger_freefire"
	local isReducedDamageLockOn = hasFF15Conversion and self.FireMode == "tcw_stinger_lockon"
	local lockedTarget = self:GetNW2Entity(LOCK_TARGET_KEY)
	if (not isFreeFire and not isStarstreak and not self:isAiming())
		or (not isFreeFire and not isStarstreak
			and (not self:GetNW2Bool(LOCK_STATE_KEY, false) or not IsValid(lockedTarget))) then
		return
	end

	if not self:canFireWeapon(1) then
			return
	end
	
	--if self.Owner:KeyDown(IN_USE) then
		--self.Owner:EmitSound( "weapons/doipack/shared/snackbar1.wav", 75, math.random (75,125) )
		--self.Weapon:SetNextPrimaryFire( CurTime() + 1.45 )
		--local TauntSounds = {
		--"weapons/doipack/shared/snackbar1.wav",
		--"weapons/doipack/shared/snackbar2.wav",
		--"weapons/doipack/shared/snackbar3.wav",
		--"weapons/doipack/shared/snackbar4.wav"}
		--local random = math.random(1, #TauntSounds)  
		--self.Owner:EmitSound(TauntSounds[random]) 
		--if (!SERVER) then return end
		--	return
	--end

	if not self:canFireWeapon(2) then
		return
	end
	
	if self.dt.Safe then
		self:CycleFiremodes()
		return
	end
	
	if not self:canFireWeapon(3) then
		return
	end
	
	mag = self:Clip1()
	CT = CurTime()
	
	if mag == 0 then
		self:EmitSound("CW_EMPTY", 100, 100)
		self:SetNextPrimaryFire(CT + 0.25)
		return
	end
	
	if self.BurstAmount and self.BurstAmount > 0 then
		if self.dt.Shots >= self.BurstAmount then
			return
		end
		
		self.dt.Shots = self.dt.Shots + 1
	end
	
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	
	if IsFirstTimePredicted() then
		local muzzleData = EffectData()
		muzzleData:SetEntity(self)
		util.Effect("cw_muzzleflash", muzzleData)

		if self.dt.Suppressed then
			self:EmitSound(self.FireSoundSuppressed, 105, 100)
		else
			self:EmitSound(self.FireSound, 105, 100)
		end
		
		if self.fireAnimFunc then
			self:fireAnimFunc()
		else
			if self.dt.State == CW_AIMING then
				if self.ADSFireAnim then
					self:playFireAnim()
				end
			else
				self:playFireAnim()
			end
		end
	end
	
			-- apply a global delay after shooting, if there is one

	if SERVER then
		local owner = self:GetOwner()
		local eyeAngles = owner:EyeAngles()
		local forward = owner:GetAimVector()
		local launchPos = owner:GetShootPos() + forward * 35 + eyeAngles:Right() * 0.5 - eyeAngles:Up() * 2.5
		local missile = ents.Create("tcw_stinger_missile")

		if IsValid(missile) then
			missile:SetPos(launchPos)
			if isStarstreak then
				missile:SetAngles(forward:Angle())
			elseif isFreeFire then
				missile:SetAngles(forward:Angle())
			else
				missile:SetAngles((TCWStingerTargeting.TrackedPosition(self, lockedTarget) - launchPos):Angle())
			end
			missile:SetOwner(owner)
			missile:SetLauncher(self)
			if isStarstreak then
				missile:SetStarstreak(self, self.StarstreakBlastDamage, self.StarstreakImpactDamage, self.StarstreakSpeed)
			elseif isFreeFire then
				missile:SetFreeFire(true)
			end
			if not isFreeFire and not isStarstreak then
				missile:SetLockTarget(lockedTarget, self)
			end
			if isFreeFire then
				missile.BlastDamage = 215
				missile.BlastRadius = 9.5 * 39.37
			elseif isReducedDamageLockOn then
				missile.BlastDamage = 750
				missile.BlastRadius = 8 * 39.37
			end
			missile:Spawn()
			missile:Activate()
		end

		self:ResetStingerLock()
	end
	
	if isStarstreak then
		self:SetClip1(math.max(mag - 1, 0))
	else
		self:SetClip1(0)
	end
	local fireDelay = self.FireDelay or 0.05
	self:SetNextPrimaryFire(CurTime() + fireDelay)
	
	self.Owner:ViewPunch(Angle(-2, 0, 1))
	
	
end

function SWEP:Reload()
	local owner = self:GetOwner()
	if self.ActiveAttachments and self.ActiveAttachments.tcw_ff15stinger
		and IsValid(owner) and owner:KeyDown(IN_USE) and self.dt.State ~= CW_RUNNING then
		local now = CurTime()
		if now < (self.FF15ModeSwitchWait or 0) then
			return
		end

		local currentModeIndex = self.FireModes.last
		if currentModeIndex ~= 1 and currentModeIndex ~= 2 then
			currentModeIndex = self.FireMode == "tcw_stinger_lockon" and 2 or 1
		end
		local nextModeIndex = currentModeIndex == 1 and 2 or 1
		local mode = self.FireModes[nextModeIndex]
		self.FF15ModeSwitchWait = now + 0.3
		self.FireModes.last = nextModeIndex

		if IsFirstTimePredicted() then
			self:SelectFiremode(mode)
		end

		self:SetNextPrimaryFire(now + 0.25)
		self:SetNextSecondaryFire(now + 0.25)
		self.ReloadWait = now + 0.25
		return
	end

	return self.BaseClass.Reload(self)
end

function SWEP:IndividualThink()
	self.EffectiveRange = 970.25 * 39.37
	self.DamageFallOff = 0

	self.CrosshairParts = {left = true, right = true, upper = false, lower = true}
	self:UpdateStingerLock()
	self:UpdateStarstreakAssist()
	self:UpdateStingerLockedLoop()
end

function SWEP:OnRemove()
	self:ResetStingerLock()
	self:StopStingerLockedLoop()
	self:UpdateStarstreakInboundSound(nil)
end

function SWEP:Holster(wep)
	self:ResetStingerLock()
	if CLIENT then
		self:StopStingerLockedLoop()
	end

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

/*/