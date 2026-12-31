-- various weapon stat related convenience functions

function SWEP:addStatModifiers(tbl)
	if tbl then
		-- loop through the table and modify multipliers
		for k, v in pairs(tbl) do
			if self[k] then
				self[k] = self[k] + v
			end
		end
	end
end

function SWEP:removeStatModifiers(tbl)
	if tbl then
		for k, v in pairs(tbl) do
			if self[k] then
				self[k] = self[k] - v
			end
		end
	end
end


function SWEP:recalculateDamage()
	if self.Damage_Orig and self.DamageMult then
		self.Damage = self.Damage_Orig * self.DamageMult
	end
end

function SWEP:recalculateRecoil()
	if self.Recoil_Orig and self.RecoilMult then
		self.Recoil = self.Recoil_Orig * self.RecoilMult
	end
end

function SWEP:recalculateFirerate()
	if self.FireDelay_Orig and self.FireDelayMult then
		self.FireDelay = self.FireDelay_Orig * self.FireDelayMult
	end
end

function SWEP:recalculateVelocitySensitivity()
	if self.VelocitySensitivity_Orig and self.VelocitySensitivityMult then
		self.VelocitySensitivity = self.VelocitySensitivity_Orig * self.VelocitySensitivityMult
	end
end

function SWEP:recalculateAimSpread()
	if self.AimSpread_Orig and self.AimSpreadMult then
		self.AimSpread = self.AimSpread_Orig * self.AimSpreadMult
	end
end

function SWEP:recalculateHipSpread()
	if self.HipSpread_Orig and self.HipSpreadMult then
		self.HipSpread = self.HipSpread_Orig * self.HipSpreadMult
	end
end

function SWEP:recalculateDeployTime()
	if self.DrawSpeed_Orig and self.DrawSpeedMult then
		self.DrawSpeed = self.DrawSpeed_Orig * self.DrawSpeedMult
	end
end

function SWEP:recalculateReloadSpeed()
	if self.ReloadSpeed_Orig and self.ReloadSpeedMult then
		self.ReloadSpeed = self.ReloadSpeed_Orig * self.ReloadSpeedMult
	end
end

function SWEP:recalculateMouseSens()
	if self.OverallMouseSens_Orig and self.OverallMouseSensMult then
		self.OverallMouseSens = self.OverallMouseSens_Orig * self.OverallMouseSensMult
	end
end

function SWEP:recalculateMaxSpreadInc()
	if self.MaxSpreadInc_Orig and self.MaxSpreadIncMult then
		self.MaxSpreadInc = self.MaxSpreadInc_Orig * self.MaxSpreadIncMult
	end
end

function SWEP:recalculateClumpSpread()
	if not self.ClumpSpread or not self.ClumpSpread_Orig or not self.ClumpSpreadMult then
		return
	end
	
	self.ClumpSpread = self.ClumpSpread_Orig * self.ClumpSpreadMult
end

function SWEP:recalculateStats()
	-- recalculates all stats
	self:recalculateDamage()
	self:recalculateRecoil()
	self:recalculateFirerate()
	self:recalculateVelocitySensitivity()
	self:recalculateAimSpread()
	self:recalculateHipSpread()
	self:recalculateDeployTime()
	self:recalculateReloadSpeed()
	self:recalculateClumpSpread()
	
	if CLIENT then
		self:recalculateMouseSens()
	end
	
	self:recalculateMaxSpreadInc()
end