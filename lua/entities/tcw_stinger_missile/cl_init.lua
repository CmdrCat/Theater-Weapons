include("shared.lua")

function ENT:Initialize()
	self.Emitter = ParticleEmitter(self:GetPos())
end

function ENT:Think()
	if not self:GetArmed() then return end

	local particle = self.Emitter:Add("particle/smokesprites_000" .. math.random(1, 9), self:GetPos())
	if particle then
		particle:SetStartSize(8)
		particle:SetEndSize(12)
		particle:SetStartAlpha(192)
		particle:SetEndAlpha(0)
		particle:SetDieTime(1)
		particle:SetRoll(math.random(0, 360))
		particle:SetRollDelta(0.01)
		particle:SetColor(255, 255, 255)
		particle:SetLighting(false)
		particle:SetVelocity(VectorRand() * 25)
	end
end

function ENT:OnRemove()
	if self.Emitter then
		self.Emitter:Finish()
	end
end