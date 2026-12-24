local cyan = Color(94, 231, 255)
local amber = Color(255, 197, 73)
local red = Color(255, 77, 57)
local white = Color(255, 255, 255)
local dark = Color(4, 16, 25, 210)

net.Receive("CW_SP_Tracks", function()
    local weapon, tracks = net.ReadEntity(), {}
    for i = 1, net.ReadUInt(4) do
        tracks[i] = {ent = net.ReadEntity(), progress = net.ReadFloat(), updated = net.ReadFloat(), rate = net.ReadFloat(),
            required = net.ReadUInt(2), spent = net.ReadUInt(2)}
    end
    if IsValid(weapon) then weapon.SPTracks = tracks end
end)

local function progressAt(t)
    return math.Clamp(t.progress + (CurTime() - t.updated) * t.rate, 0, t.required)
end

function SWEP:GetReadyTarget()
    if not self:TrackingEnabled() then return end
    for _, t in ipairs(self.SPTracks or {}) do
        if IsValid(t.ent) and progressAt(t) >= t.required then return t.ent end
    end
end

local function rect(x,y,w,h,color)
    surface.SetDrawColor(color)
    surface.DrawRect(math.floor(x), math.floor(y), math.floor(w), math.floor(h))
end

-- The vertical rails mark the tracking limits. The sloped tips extend
-- beyond the window so the top and bottom stay open around targets.
local dim = Color(74, 98, 112, 155)
local function drawFrame(x, y, w, h, tint, ammo)
    local step = math.Clamp(h * 0.135, 9, 15)
    local reach, rise = w * 0.43, h * 0.21
    local gap = math.Clamp(h * 0.067, 5, 10)
    local stroke = math.Clamp(math.floor(h / 65), 1, 3)
    for side = -1, 1, 2 do
        local rail = x + side*w
        local gauge = rail - side*12
        rect(rail-stroke/2, y-h, stroke, 2*h, tint)

        -- Six rounds on each side, with a longer center index.
        local rounds = side == -1 and ammo or ammo-6
        for i = 1, 6 do
            rect(gauge-2, y+(3.5-i)*step-1, 4, 2, i <= rounds and tint or dim)
        end
        rect(rail-side*w*0.29-5, y-1, 10, 2, tint)

        for sign = -1, 1, 2 do
            local base = y + sign*h
            local tx, ty = rail-side*reach, base+sign*rise
            surface.SetDrawColor(tint)
            for j = 0, stroke do
                surface.DrawLine(rail, base-sign*j, tx, ty-sign*j)
            end
            -- Inset parallel stripe, thickening toward the open end.
            local ax, ay = rail-side*reach*0.13, base+sign*(rise*0.13-gap)
            local bx, by = tx+side*gap*0.55, ty-sign*gap
            surface.DrawLine(ax, ay, bx, by)
            for j=1, stroke+1 do
                surface.DrawLine((ax+bx)/2, (ay+by)/2+sign*j, bx, by+sign*j)
            end
            surface.DrawLine(tx, ty, tx, ty-sign*(gap+2))
        end
    end
end



-- HUDPaint runs even when the target is carrying a different weapon.
local threats = {}
net.Receive("CW_SP_Warning", function()
    local id, percent = net.ReadUInt(16), net.ReadUInt(7)
    if percent > 100 then
        threats[id] = nil
    else
        threats[id] = {percent = percent, expires = CurTime() + 0.45}
    end
end)

hook.Add("HUDPaint", "CW_SP_IncomingLock", function()
    if not IsValid(LocalPlayer()) or not LocalPlayer():Alive() then
        table.Empty(threats)
        return
    end
    local highest = -1
    for id, threat in pairs(threats) do
        if CurTime() >= threat.expires then
            threats[id] = nil
        else
            highest = math.max(highest, threat.percent)
        end
    end
    if highest < 0 then return end
    local x, y = ScrW()/2, ScrH()*0.22
    local locked = highest >= 100
    local col = locked and red or amber
    -- Incoming lock: a closing pair of brackets and a progress bar.
    local span = 50 + (100-highest)*0.36
    rect(x-50,y-3,100,6,dark)
    rect(x-49,y-2,98*highest/100,4,col)
    for side = -1, 1, 2 do
        local edge = x + side*span
        rect(edge-1,y-8,2,16,col)
        rect(edge-(side == 1 and 7 or 0),y-8,7,2,col)
        rect(edge-(side == 1 and 7 or 0),y+6,7,2,col)
    end
end)

local reticle = Material("cw20_extras/reticle_circle_dot")
local reticleSize, reflexRed = 3.6, Color(255, 0, 0)

-- CW2 calls this after updating the viewmodel bones.
function SWEP:reticleFunc()
    if not self:isAiming() then
        if self.SPTracks and #self.SPTracks > 0 then
            local muzzle = self.CW_VM:GetAttachment(1)
            self.SPOrigin = muzzle and muzzle.Pos:ToScreen()
            self.SPOriginFrame = FrameNumber()
        end
        return
    end
    if not self:isReticleActive() then return end

    local diff = self:getDifferenceToAimPos(self.IronsightPos, self.IronsightAng, reticleSize)
    if diff <= 0.9 or diff >= 1.1 then return end

    local dist = math.Distance(1, 1, diff, diff)
    reflexRed.a = math.max(0, 1 - dist / 0.13) * 255
    local pos = EyePos() + self:getReticleAngles():Forward() * 100

    cam.IgnoreZ(true)
    render.SetMaterial(reticle)
    for i = 1, 2 do
        render.DrawSprite(pos, reticleSize, reticleSize, reflexRed)
    end
    cam.IgnoreZ(false)
end

local function drawLink(x, y, tx, ty, radius, col, locked)
    local dx, dy = tx-x, ty-y
    local distance = math.sqrt(dx*dx + dy*dy)
    if distance < radius + 4 then return end

    -- Start nearly vertical, then fan out toward the nearest edge of the ring.
    local cx, cy = x + dx*0.12, y + dy*0.78
    local vx, vy = tx-cx, ty-cy
    local length = math.sqrt(vx*vx + vy*vy)
    local stop = math.min(radius/length, 1)
    tx, ty = tx-vx*stop, ty-vy*stop
    local lastX, lastY = x, y
    surface.SetDrawColor(col.r, col.g, col.b, locked and 195 or 105)
    for i = 1, 20 do
        local t = i/20
        local u = 1-t
        local px = u*u*x + 2*u*t*cx + t*t*tx
        local py = u*u*y + 2*u*t*cy + t*t*ty
        surface.DrawLine(lastX, lastY, px, py)
        lastX, lastY = px, py
    end
end

function SWEP:DrawHUD()
    weapons.GetStored("cw_base").DrawHUD(self)
    if self.Owner ~= LocalPlayer() or self.Owner:ShouldDrawLocalPlayer() then return end
    local x,y = ScrW()/2, ScrH()/2
    local empty = self:Clip1() <= 0
    if empty then
        if self.dt.State ~= CW_IDLE or self.dt.Safe or self.dt.HolsterDelay ~= 0 then return end
    elseif not self:TrackingEnabled() then
        return
    end

    -- Project the same angular bounds as the server, including wide displays.
    local ang = EyeAngles()
    local edge = (EyePos() + ang:Forward()*100 + ang:Right()*100*math.tan(math.rad(self.TrackYaw))
        + ang:Up()*100*math.tan(math.rad(self.TrackPitch))):ToScreen()
    local w,h = math.abs(edge.x-x), math.abs(edge.y-y)
    -- Ignore any outstanding networked locks while the magazine is empty.
    if empty then
        drawFrame(x, y, w, h, white, 0)
        rect(x-2,y-2,4,4,dark)
        rect(x-1,y-1,2,2,white)
        return
    end
    local ready, waiting = 0, 0
    local origin = self.SPOrigin
    local mx, my = x, ScrH()*0.83
    if origin and origin.visible and FrameNumber() - self.SPOriginFrame <= 1 then
        mx, my = origin.x, origin.y
    end
    for _, t in ipairs(self.SPTracks or {}) do
        if IsValid(t.ent) and t.ent:Health() > 0 then
            local p = self:SmartAimPoint(t.ent):ToScreen()
            if p.visible and math.abs(p.x-x) <= w+4 and math.abs(p.y-y) <= h+4 then
                local progress = progressAt(t)
                local locked = progress >= t.required
                local col = locked and red or amber
                local r = math.Clamp(h * 0.105, 9, 18) + (1-progress/t.required)*8
                if locked then ready = ready + t.required - t.spent else waiting = waiting + 1 end
                drawLink(mx, my, p.x, p.y, r, col, locked)
                surface.DrawCircle(p.x, p.y, r+1, dark)
                surface.DrawCircle(p.x, p.y, r, col)
                rect(p.x-2,p.y-2,4,4,col)
                local left = p.x - t.required*4 + 1
                for j = 1,t.required do
                    local ox = left+(j-1)*8
                    rect(ox-1,p.y+r+3,8,4,dark)
                    if j > t.spent then
                        rect(ox,p.y+r+4,6*math.Clamp(progress-j+1,0,1),2,col)
                    end
                end
            end
        end
    end

    local tint = ready > 0 and red or (waiting > 0 and amber or cyan)
    drawFrame(x, y, w, h, tint, self:Clip1())
    rect(x-2,y-2,4,4,dark)
    rect(x-1,y-1,2,2,white)
end
