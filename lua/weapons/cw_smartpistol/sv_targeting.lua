util.AddNetworkString("CW_SP_Tracks")

util.AddNetworkString("CW_SP_Warning")

local function warn(wep, track, percent)
    if not IsValid(track.ent) or not track.ent:IsPlayer() then return end
    net.Start("CW_SP_Warning")
    net.WriteUInt(wep:EntIndex(), 16)
    net.WriteUInt(percent, 7) -- 101 clears this weapon's warning.
    net.Send(track.ent)
end

local function eligible(owner, ent)
    if not IsValid(ent) or ent == owner or ent:Health() <= 0 or ent:GetNoDraw() then return false end
    if ent:IsPlayer() then
        if not ent:Alive() or ent:GetObserverMode() ~= OBS_MODE_NONE then return false end
        if GAMEMODE.TeamBased and owner:Team() == ent:Team() then return false end
        return hook.Run("PlayerShouldTakeDamage", ent, owner) ~= false
    end
    if ent:IsNPC() then return ent:Disposition(owner) ~= D_LI end
    return ent:IsNextBot()
end

local function ready(track, now)
    return track.progress + (now - track.updated) * track.rate >= track.required
end

local function score(wep, owner, ent, origin, view)
    if not eligible(owner, ent) then return end
    local point = wep:SmartAimPoint(ent)
    local delta = point - origin
    if delta:LengthSqr() > wep.TrackRange ^ 2 then return end
    local depth = delta:Dot(view:Forward())
    if depth <= 0 then return end
    local x = delta:Dot(view:Right()) / (depth * math.tan(math.rad(wep.TrackYaw)))
    local y = delta:Dot(view:Up()) / (depth * math.tan(math.rad(wep.TrackPitch)))
    if math.abs(x) > 1 or math.abs(y) > 1 then return end
    local offset = x*x + y*y
    local distance = math.sqrt(delta:LengthSqr()) / wep.TrackRange
    local seconds = wep.LockSeconds * (1 + wep.LockRangePenalty * distance
        + wep.LockEdgePenalty * math.sqrt(offset))
    return offset, 1 / seconds, point
end

local function visible(owner, ent, point)
    local tr = util.TraceLine({start = owner:GetShootPos(), endpos = point,
        mask = MASK_SHOT, filter = owner})
    return tr.Entity == ent
end

-- Only send target identities to the wielder. Progress animates from server times.
function SWEP:SyncTracks()
    net.Start("CW_SP_Tracks")
    net.WriteEntity(self)
    net.WriteUInt(#self.SPTracks, 4)
    for _, track in ipairs(self.SPTracks) do
        net.WriteEntity(track.ent)
        net.WriteFloat(track.progress)
        net.WriteFloat(track.updated)
        net.WriteFloat(track.rate)
        net.WriteUInt(track.required, 2)
        net.WriteUInt(track.spent, 2)
    end
    net.Send(self:GetOwner())
end

local function resetTracks(wep)
    for _, t in ipairs(wep.SPTracks or {}) do warn(wep, t, 101) end
    wep.SPTracks = {}
    wep:SyncTracks()
end

function SWEP:IndividualThink()
    local owner, now = self:GetOwner(), CurTime()
    if not IsValid(owner) or not owner:IsPlayer() then return end
    if self.SPOwner ~= owner or now - (self.SPLastThink or 0) > 0.25 then
        self.SPNextScan, self.SPOwner = 0, owner
        resetTracks(self)
    end
    self.SPLastThink = now
    if not self:TrackingEnabled() then
        if #self.SPTracks > 0 then
            resetTracks(self)
        end
        return
    end
    if now < self.SPNextScan then return end
    self.SPNextScan = now + 0.05
    local origin, view = owner:GetShootPos(), owner:EyeAngles()
    local kept, changed = {}, false
    for i = #self.SPTracks, 1, -1 do
        local t = self.SPTracks[i]
        -- A completed lock belongs to the target, not its last visible position.
        if ready(t, now) and eligible(owner, t.ent) then
            if t.progress < t.required then
                t.progress, t.updated, t.rate = t.required, now, 0
                changed = true
            end
            kept[t.ent] = true
        else
            local _, rate, point = score(self, owner, t.ent, origin, view)
            if rate and visible(owner, t.ent, point) then
                t.progress = math.min(t.required, t.progress + (now - t.updated) * t.rate)
                t.updated, t.rate = now, rate
                kept[t.ent] = true
            else
                warn(self, t, 101)
                table.remove(self.SPTracks, i)
            end
            changed = true
        end
    end
    if #self.SPTracks < self.LockSlots then
        local choices = {}
        -- Include the window corners plus a margin for head-to-body offsets.
        local dx = math.tan(math.rad(self.TrackYaw))
        local dy = math.tan(math.rad(self.TrackPitch))
        local cone = math.cos(math.atan(math.sqrt(dx*dx + dy*dy)) + math.rad(2))
        for _, ent in ipairs(ents.FindInCone(origin, view:Forward(), self.TrackRange, cone)) do
            if not kept[ent] then
                local weight, rate, point = score(self, owner, ent, origin, view)
                if weight then choices[#choices+1] = {ent = ent, weight = weight, rate = rate, point = point} end
            end
        end
        table.sort(choices, function(a,b) return a.weight < b.weight end)
        for _, candidate in ipairs(choices) do
            local ent = candidate.ent
            if visible(owner, ent, candidate.point) then
                self.SPTracks[#self.SPTracks+1] = {ent = ent, updated = now, rate = candidate.rate, progress = 0, spent = 0,
                    required = ent:IsPlayer() and 3 or (ent:Health() > self.Damage and 2 or 1)}
                changed = true
                if #self.SPTracks >= self.LockSlots then break end
            end
        end
    end
    for _, t in ipairs(self.SPTracks) do
        if t.ent:IsPlayer() and (not t.nextWarning or now >= t.nextWarning or t.progress < t.required or not t.confirmed) then
            t.confirmed = t.progress >= t.required
            warn(self, t, math.floor(100 * t.progress / t.required))
            t.nextWarning = now + 0.2
        end
    end
    if changed then self:SyncTracks() end
end

function SWEP:GetReadyTarget()
    if not self:TrackingEnabled() or not self.SPTracks or self.SPOwner ~= self:GetOwner() then return end
    local owner = self:GetOwner()
    for i, t in ipairs(self.SPTracks) do
        if ready(t, CurTime()) and eligible(owner, t.ent) then
            self.SPSelected = i
            return t.ent, self:SmartAimPoint(t.ent)
        end
    end
end

function SWEP:ConsumeLock()
    local t = self.SPTracks[self.SPSelected]
    t.spent = t.spent + 1
    if t.spent >= t.required then
        warn(self, t, 101)
        table.remove(self.SPTracks, self.SPSelected)
    end
    self:SyncTracks()
end
