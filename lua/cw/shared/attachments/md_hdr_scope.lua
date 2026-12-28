local att = {}
att.name = "md_hdr_scope"
att.displayName = "HDR 12x Sniper Scope"
att.displayNameShort = "HDR 12x"
att.aimPos = {"HDRScopePos", "HDRScopeAng"}
att.isSight = true
att.withoutRail = true
att.FOVModifier = 15
att.newTelescopicsFOV = true
att.adsViewKickMultiplier = 0.15
att.statModifiers = {}

if CLIENT then
    att.displayIcon = surface.GetTextureID("atts/cw_hdr_scope")
    att.description = {
        {t = "Provides 12x magnification.", c = CustomizableWeaponry.textColors.POSITIVE},
        {t = "Can Tac Stance. Double-tap use key to toggle.", c = CustomizableWeaponry.textColors.POSITIVE},
        {t = "Narrows peripheral vision.", c = CustomizableWeaponry.textColors.NEGATIVE}
    }
    local path = "models/weapons/mw/hdr/"
    local reticle = surface.GetTextureID(path .. "hdr_crosshair")
    att.zoomTextures = {{tex = reticle, offset = {0, 0}}}
    local lens = surface.GetTextureID("cw2/gui/lense")
    local cover = Material("cw2/gui/lense"):GetTexture("$basetexture")
    local lensPath = path .. "lense_rt"
    local rear = Material(lensPath)

   
    local function setLayers(vm, live)
        if not IsValid(vm) or vm.HDRFrontLens == live then return end
        vm:SetSubMaterial(1, live and lensPath or nil)
        vm:SetSubMaterial(5, nil)
        vm.HDRFrontLens = live
    end

    local cd = {x = 0, y = 0, fov = 2.4, drawviewmodel = false,
        drawhud = false, dopostprocess = false}

    function att:drawRenderTarget()
        if not self:canUseComplexTelescopics() or not self.ScopeRT then
            rear:SetTexture("$basetexture", cover)
            setLayers(self.CW_VM, false)
            self.HDRLensAlpha = nil
            return
        end

        local initial = self.HDRLensAlpha == nil
        local visible = self:canSeeThroughTelescopics(att.aimPos[1])
        local alpha = math.Approach(self.HDRLensAlpha or 0.5, visible and 0 or 1, FrameTime() * 5)
        self.HDRLensAlpha = alpha
        setLayers(self.CW_VM, true)

        local x, y = ScrW(), ScrH()
        local old = render.GetRenderTarget()
        local ang = self.Owner:EyeAngles() + self.Owner:GetPunchAngle()

        local roll = self.BlendAng.z - self.HDRScopeAng.z
        ang.r = self.ViewModelFlip and -roll or roll
        local size = self:getRenderTargetSize()
        cd.w, cd.h = size, size
        cd.angles = ang
        cd.origin = self.Owner:GetShootPos()

        render.SetRenderTarget(self.ScopeRT)
        render.SetViewPort(0, 0, size, size)
        if alpha < 1 or initial then
            render.RenderView(cd)
        end

        ang = self.Owner:EyeAngles()
        ang.p = ang.p + self.BlendAng.x
        ang.y = ang.y + self.BlendAng.y
        ang.r = ang.r + self.BlendAng.z
        local light = render.ComputeLighting(cd.origin, -ang:Forward())

        cam.Start2D()
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetTexture(reticle)
            surface.DrawTexturedRect(0, 0, size, size)
            surface.SetDrawColor(150 * light[1], 150 * light[2], 150 * light[3], 255 * alpha)
            surface.SetTexture(lens)
            surface.DrawTexturedRectRotated(size * 0.5, size * 0.5, size, size, 90)
        cam.End2D()
        render.SetViewPort(0, 0, x, y)
        render.SetRenderTarget(old)
        rear:SetTexture("$basetexture", self.ScopeRT)
    end

    function att:attachFunc()
        self:UpdateHDRScope(true)
        self.OverrideAimMouseSens = 0.32
        self.SimpleTelescopicsFOV = 18.92
        self.AimViewModelFOV = 50
        self.BlurOnAim = true
        self.ZoomTextures = att.zoomTextures
    end

    function att:detachFunc()
        self:UpdateHDRScope(false)
        self.OverrideAimMouseSens = nil
        self.SimpleTelescopicsFOV = nil
        self.AimViewModelFOV = self.AimViewModelFOV_Orig
        self.BlurOnAim = false
        self.ZoomTextures = nil
        self.renderTargetFunc = nil
        self.newTelescopicsFOV = nil
        setLayers(self.CW_VM, false)
        self.HDRLensAlpha = nil
        rear:SetTexture("$basetexture", cover)
    end
else
    function att:attachFunc()
        self:SetNWBool("CW_HDRScoped", true)
    end

    function att:detachFunc()
        self:SetNWBool("CW_HDRScoped", false)
    end
end

CustomizableWeaponry:registerAttachment(att)
