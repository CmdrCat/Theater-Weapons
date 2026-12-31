AddCSLuaFile()

if CLIENT then
	SWEP.DrawCrosshair = false
	SWEP.PrintName = "Extrema Ratio MK2.1"
	SWEP.CSMuzzleFlashes = true
	
	SWEP.DisableSprintViewSimulation = true
	
	SWEP.IconLetter = "j"
	killicon.AddFont("cw_extrema_ratio_official", "CW_KillIcons", SWEP.IconLetter, Color(255, 80, 0, 150))

	SWEP.CustomizePos = Vector(0, 0, 0)
	SWEP.CustomizeAng = Vector(10, 0, 0)

	SWEP.AttachmentModelsVM = {["md_bipod"] = {model = "models/wystan/attachments/bipod.mdl", pos = Vector(-0.048, 0.074, -3.084), angle = Angle(0, 180, 0), size = Vector(0.82, 0.82, 0.82), bone = "ExtremaRatioMk21"}}

	SWEP.CustomizationMenuScale = 0.02
end

SWEP.Animations = {
	slash_primary = {"midslash1", "midslash2"},
	slash_secondary = "stab",
	draw = "draw"
}

SWEP.Sounds = {
	midslash1 = {{time = 0.05, sound = "CW_KNIFE_SLASH"}},
	midslash2 = {{time = 0.05, sound = "CW_KNIFE_SLASH"}},
	stab = {{time = 0.1, sound = "CW_KNIFE_SLASH"}},
	draw = {{time = 0.1, sound = "CW_KNIFE_DRAW"}},
}

SWEP.DrawSpeed = 1.5
SWEP.isKnife = true
SWEP.Slot = 0
SWEP.SlotPos = 0
SWEP.Base = "cw_melee_base"
SWEP.Category = "TCW - Other"
SWEP.selectSortWeight = 3

SWEP.Author			= "Spy"
SWEP.Contact		= ""
SWEP.Purpose		= ""
SWEP.Instructions	= ""

SWEP.ViewModelFOV	= 70
SWEP.ViewModelFlip	= false
SWEP.ViewModel = "models/weapons/cw2_ex_ra.mdl"
SWEP.WorldModel = "models/weapons/w_knife_ct.mdl"

SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true

SWEP.Primary.ClipSize		= 0
SWEP.Primary.DefaultClip	= 0
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= ""

SWEP.PrimaryAttackDelay = 0.5
SWEP.SecondaryAttackDelay = 0.75

SWEP.PrimaryAttackDamage = {30, 35}
SWEP.SecondaryAttackDamage = {65, 70}

SWEP.PrimaryAttackRange = 50

SWEP.CanCustomize = true

SWEP.HolsterTime = 0.4
SWEP.DeployTime = 0.6

SWEP.PrimaryAttackImpactTime = 0.2
SWEP.PrimaryAttackDamageWindow = 0.15

SWEP.SecondaryAttackImpactTime = 0.2
SWEP.SecondaryAttackDamageWindow = 0.15

SWEP.PrimaryHitAABB = {
	Vector(-10, -5, -5),
	Vector(10, 5, 5)
}

SWEP.ForegripOverride_Orig = false

SWEP.ForegripOverridePos = {
	["bipod"] = {
	["CATRIG.RArmThumb1"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(-21.486, -30.693, 17.075)}}}

SWEP.Attachments = {[1] = {header = "Butt", offset = {150, -350}, atts = {"md_bipod"}}}

function SWEP:IndividualThink()
	self.BaseClass.IndividualThink(self)

	self.ForegripOverride = self.ForegripOverride_Orig
	if self.ActiveAttachments and self.ActiveAttachments.md_bipod then
		self.ForegripOverride = true
		self.ForegripParent = "bipod"
	end
end