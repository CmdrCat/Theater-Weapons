AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "CIGMA 2B Missile"
ENT.Spawnable = false
ENT.AdminOnly = false

ENT.BlastDamage = 1000
ENT.ImpactDamage = 200
ENT.ImpactForce = 12000
ENT.BlastRadius = 8 * 39.37
ENT.ArmingDistance = 9 * 39.37
ENT.ProximityRadius = 5 * 39.37
ENT.Lifetime = 17
ENT.Speed = 2850
ENT.TurnRate = 120

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Armed")
end

if CLIENT then
	function ENT:Draw()
		self:DrawModel()
	end
end