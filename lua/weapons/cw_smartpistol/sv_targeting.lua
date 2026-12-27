util.AddNetworkString("CW_SP_Tracks")

util.AddNetworkString("CW_SP_Warning")
util.AddNetworkString("CW_SP_Cue")
resource.AddFile("sound/weapons/cw_smartpistol/lock.wav")
resource.AddFile("sound/weapons/cw_smartpistol/servo.wav")

-- Keep the first-person cues private and avoid stacking simultaneous locks.
local function playCue(wep, shot)
    if not shot then
        if wep.SPLastLockCue == CurTime() then return end
        wep.SPLastLockCue = CurTime()
    end
    net.Start("CW_SP_Cue")
    net.WriteBool(shot)
    net.Send(wep:GetOwner())
end

local function warn(wep, track, percent)
    if not IsValid(track.ent) or not track.ent:IsPlayer() then return end
    net.Start("CW_SP_Warning")
    net.WriteUInt(wep:EntIndex(), 16)
    net.WriteUInt(percent, 7) -- 101 clears this weapon's warning.
    net.Send(track.ent)
end

local function eligible(wep, owner, ent)
    if not IsValid(ent) or ent == owner or ent:GetNoDraw() or ent:GetColor().a == 0 then return false end
    if wep:IsSmartProjectile(ent) then return true end
    if ent:Health() <= 0 then return false end
    if ent:IsPlayer() then
        if not ent:Alive() or ent:GetObserverMode() ~= OBS_MODE_NONE then return false end
        if GAMEMODE.TeamBased and owner:Team() == ent:Team() then return false end
        return hook.Run("PlayerShouldTakeDamage", ent, owner) ~= false
    end
    if ent:IsNPC() then return ent:Disposition(owner) ~= D_LI end
    return ent:IsNextBot()
end

local function progress(track, now)
    return math.min(track.required, track.progress + (now - track.updated) * track.rate)
end

local function score(wep, owner, ent, origin, view)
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
    -- The engine supplies fractions in Titanfall. Interpolate the MP limits
    -- using distance and the projected distance from the crosshair here.
    local weight = (distance + math.sqrt(offset * 0.5)) * 0.5
    local low, high = wep.LockMin, wep.LockMax
    if not ent:IsPlayer() then low, high = wep.NPCLockMin, wep.NPCLockMax end
    local seconds = low + (high - low) * weight
    if wep:IsSmartProjectile(ent) and ent:GetOwner() == owner then seconds = seconds * 0.35 end
    return weight, 1 / seconds, point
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
        net.WriteUInt(track.required, 4)
        net.WriteUInt(track.spent, 4)
    end
    net.Send(self:GetOwner())
end

local function resetTracks(wep)
    for _, t in ipairs(wep.SPTracks or {}) do warn(wep, t, 101) end
    wep.SPTracks = {}
    wep.SPBurst, wep.SPNextTarget = nil, 0
    wep:SyncTracks()
end

-- Freeze only whole earned marks. Later acquisitions belong to the next burst.
local function storeBurst(wep, now)
    local remaining = math.min(wep:Clip1(), wep.MaxTargetedBurst)
    local queue = {}
    for _, t in ipairs(wep.SPTracks) do
        local rounds = math.min(remaining, math.floor(progress(t, now)) - t.spent)
        if rounds > 0 and eligible(wep, wep:GetOwner(), t.ent) then
            t.required = t.spent + rounds
            -- A shot can claim a mark between server scans.
            if t.required > math.floor(t.progress) then playCue(wep, false) end
            t.progress, t.updated, t.rate = t.required, now, 0
            queue[#queue+1] = t
            remaining = remaining - rounds
            if remaining == 0 then break end
        end
    end
    if #queue > 0 then wep.SPBurst = queue end
end

local function nextTrack(wep)
    local queue = wep.SPBurst
    while queue and queue[1] do
        local t = queue[1]
        if eligible(wep, wep:GetOwner(), t.ent) then return t end
        table.remove(queue, 1)
    end
    wep.SPBurst = nil
end

function SWEP:IndividualThink()
    local owner, now = self:GetOwner(), CurTime()
    if not IsValid(owner) or not owner:IsPlayer() then return end
    if self.SPOwner ~= owner or now - (self.SPLastThink or 0) > 0.25 then
        self.SPNextScan, self.SPOwner = 0, owner
        resetTracks(self)
    end
    self.SPLastThink = now
    if not self:TrackingEnabled() or not owner:Alive() or owner:GetActiveWeapon() ~= self then
        if #self.SPTracks > 0 or self.SPBurst then
            resetTracks(self)
        end
        return
    end
    -- CW2 handles ammo, animations and cooldowns for every follow-up shot.
    if self.SPBurst and now >= self:GetNextPrimaryFire() and nextTrack(self) then
        if owner:KeyDown(IN_USE) or owner:KeyDown(IN_RELOAD) then
            resetTracks(self)
            return
        end
        if not (self.Primary.Automatic and owner:KeyDown(IN_ATTACK)) then
            local before = self:Clip1()
            self:PrimaryAttack()
            -- A blocked CW2 shot must not retry after the trigger was released.
            if IsValid(self) and self:Clip1() == before then self.SPBurst = nil end
            return
        end
    end
    if now < self.SPNextScan then return end
    self.SPNextScan = now + 0.05
    local origin, view = owner:GetShootPos(), owner:EyeAngles()
    local kept, changed = {}, false
    for i = #self.SPTracks, 1, -1 do
        local t = self.SPTracks[i]
        local earned = progress(t, now)
        local valid = eligible(self, owner, t.ent)
        local newRate = 0
        if valid and earned < t.required then
            local _, rate, point = score(self, owner, t.ent, origin, view)
            if rate and visible(owner, t.ent, point) then
                newRate = rate
            else
                -- Cover cancels progress toward the next mark, never a completed hit.
                earned = math.floor(earned)
            end
        end
        if valid and (newRate > 0 or earned > t.spent) then
            kept[t.ent] = true
            if math.floor(earned) > math.floor(t.progress) then playCue(self, false) end
            if t.progress ~= earned or t.rate ~= newRate then
                t.progress, t.updated, t.rate = earned, now, newRate
                changed = true
            end
        else
            warn(self, t, 101)
            table.remove(self.SPTracks, i)
            changed = true
        end
    end
    if #self.SPTracks < self.LockSlots and now >= self.SPNextTarget then
        local choices = {}
        -- Include the window corners plus a margin for head-to-body offsets.
        local dx = math.tan(math.rad(self.TrackYaw))
        local dy = math.tan(math.rad(self.TrackPitch))
        local cone = math.cos(math.atan(math.sqrt(dx*dx + dy*dy)) + math.rad(2))
        for _, ent in ipairs(ents.FindInCone(origin, view:Forward(), self.TrackRange, cone)) do
            if not kept[ent] and eligible(self, owner, ent) then
                local weight, rate, point = score(self, owner, ent, origin, view)
                if weight then choices[#choices+1] = {ent = ent, weight = weight, rate = rate, point = point} end
            end
        end
        table.sort(choices, function(a,b) return a.weight < b.weight end)
        for _, candidate in ipairs(choices) do
            local ent = candidate.ent
            if visible(owner, ent, candidate.point) then
                local damagePerMark = self.Damage * (ent:IsPlayer() and 1 or 2)
                local marks = self:IsSmartProjectile(ent) and 1
                    or math.Clamp(math.ceil(ent:Health() / damagePerMark), 1, self.MaxTargetedBurst)
                self.SPTracks[#self.SPTracks+1] = {ent = ent, updated = now, rate = candidate.rate,
                    progress = 0, spent = 0, required = marks}
                self.SPNextTarget = now + self.NewTargetDelay
                changed = true
                break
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
    if not nextTrack(self) then storeBurst(self, CurTime()) end
    local t = nextTrack(self)
    if t then return t.ent, self:SmartAimPoint(t.ent) end
end

function SWEP:ConsumeLock()
    local t = self.SPBurst[1]
    playCue(self, true)
    t.spent = t.spent + 1
    if t.spent >= t.required then
        warn(self, t, 101)
        table.remove(self.SPBurst, 1)
        if #self.SPBurst == 0 then self.SPBurst = nil end
        for i, track in ipairs(self.SPTracks) do
            if track == t then table.remove(self.SPTracks, i) break end
        end
    end
    self:SyncTracks()
end
