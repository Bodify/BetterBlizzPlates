local SPECS = {
    ["UI-HUD-CoolDownManager-Bar-BG"] = { margins = { 20, 14, 20, 22 }, density = 2, scale = BBP.isForever and 0.9 or nil, pad = BBP.isForever and { 0, 0, 0.5, 0 } or nil, layer = "BACKGROUND", extraW = 8, extraH = 9 },
    ["UI-HUD-CoolDownManager-Selected-yellow"] = { margins = { 12, 12, 12, 12 }, density = 2, layer = "OVERLAY", raised = true, classicGlow = true, extraW = 11, extraH = 9 },
    ["UI-HUD-Nameplates-Selected"] = { margins = { 12, 12, 12, 12 }, density = 2, scale = 0.95, pad = { -0.5, -0.5, -0.5, -0.5 }, tunable = true, layer = "OVERLAY", raised = true, extraW = 6, extraH = 7 },
}
local NO_PAD = { 0, 0, 0, 0 }
local BLANK = "Interface\\AddOns\\BetterBlizzPlates\\media\\masks\\blank.png"
local KEYS = { "bgTexture", "selectedBorder" }
local SELECTED_RAISE = 2
local PlaceCorners

local function BuildCoords(spec, atlas)
    local info = C_Texture.GetAtlasInfo(atlas)
    local l, r, t, b = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    local du = (r - l) / (info.width * spec.density)
    local dv = (b - t) / (info.height * spec.density)
    local m = spec.margins
    spec.coordsX = { l, l + m[1] * du, r - m[3] * du, r }
    spec.coordsY = { t, t + m[2] * dv, b - m[4] * dv, b }
    spec.file = info.file or info.filename
end

local function Unsnap(texture)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end

local function Known(v)
    if v == nil or issecretvalue(v) then return nil end
    return v
end

local function IsActive(slice)
    local db = BetterBlizzPlatesDB
    if not slice.atlasOk or db.classicRetailNameplates then return false end
    if db.classicNameplates then return slice.spec.classicGlow and db.classicNameplatesTargetGlow or false end
    return true
end

local function HidesBlizzardArt(slice)
    return slice.key == "bgTexture" and BetterBlizzPlatesDB.classicNameplates and not BetterBlizzPlatesDB.classicRetailNameplates
end

local function TargetTune(spec)
    local db = BetterBlizzPlatesDB
    if not spec.tunable or not db.changeNameplateBorderSize then return spec.scale or 1, 0 end
    return db.npMidnightTargetBorderSize - 0.05, db.npMidnightTargetBorderInset
end

local function Layout(slice, barW, barH)
    local spec, parts = slice.spec, slice.parts
    local m = spec.margins
    local kx = TargetTune(spec) / spec.density
    local ky = kx * (spec.cornerY or 1)
    local cornerW = (m[1] + m[3]) * kx
    local cornerH = (m[2] + m[4]) * ky
    if barW and barW + spec.extraW < cornerW then kx = kx * (barW + spec.extraW) / cornerW end
    if barH and barH + spec.extraH < cornerH then ky = ky * (barH + spec.extraH) / cornerH end
    parts[1]:SetSize(m[1] * kx, m[2] * ky)
    parts[3]:SetSize(m[3] * kx, m[2] * ky)
    parts[7]:SetSize(m[1] * kx, m[4] * ky)
    parts[9]:SetSize(m[3] * kx, m[4] * ky)
end

local function Clear(slice)
    if slice.cleared then return end
    slice.cleared = true
    slice.busy = true
    slice.tex:SetTexture(BLANK)
    slice.busy = nil
end

local function SyncState(slice)
    local tex = slice.tex
    if slice.spec.raised then
        local healthBar = slice.frame.HealthBarsContainer.healthBar
        healthBar.bbpBorderRaised:SetFrameLevel(healthBar:GetFrameLevel() + SELECTED_RAISE)
    end
    local shown = IsActive(slice) and slice.cleared and tex:IsShown()
    local own = tex.bbpColor
    local r, g, b, a
    if own then
        r, g, b, a = own[1], own[2], own[3], own[4]
    else
        r, g, b, a = tex:GetVertexColor()
    end
    local alpha = tex:GetAlpha()
    local desaturated = tex:IsDesaturated()
    for i = 1, 9 do
        local p = slice.parts[i]
        p:SetShown(shown)
        p:SetVertexColor(r, g, b, a)
        p:SetAlpha(alpha)
        p:SetDesaturated(desaturated)
    end
end

local function Refresh(slice)
    if IsActive(slice) then
        local frame = slice.frame
        local healthBar = frame.HealthBarsContainer.healthBar
        local barW = Known(healthBar:GetWidth()) or frame.lastKnownHpWidth
        local barH = Known(healthBar:GetHeight()) or frame.lastKnownHpHeight
        Clear(slice)
        Layout(slice, barW, barH)
        PlaceCorners(slice)
    elseif HidesBlizzardArt(slice) then
        Clear(slice)
    elseif slice.cleared then
        slice.busy = true
        slice.tex:SetAtlas(slice.atlas)
        slice.busy = nil
        slice.cleared = false
    end
    SyncState(slice)
end

local function RaisedHolder(healthBar)
    if not healthBar.bbpBorderRaised then
        local holder = CreateFrame("Frame", nil, healthBar)
        holder:SetAllPoints(healthBar)
        holder:SetFrameLevel(healthBar:GetFrameLevel() + SELECTED_RAISE)
        healthBar.bbpBorderRaised = holder
    end
    return healthBar.bbpBorderRaised
end

BBP.borderCustomRightPad = BBP.isForever and 0 or 0.5

local function AnchorCorners(parts, tex, l, t, r, b)
    parts[1]:ClearAllPoints()
    parts[3]:ClearAllPoints()
    parts[7]:ClearAllPoints()
    parts[9]:ClearAllPoints()
    parts[1]:SetPoint("TOPLEFT", tex, "TOPLEFT", l, -t)
    parts[3]:SetPoint("TOPRIGHT", tex, "TOPRIGHT", -r, -t)
    parts[7]:SetPoint("BOTTOMLEFT", tex, "BOTTOMLEFT", l, b)
    parts[9]:SetPoint("BOTTOMRIGHT", tex, "BOTTOMRIGHT", -r, b)
end

function PlaceCorners(slice)
    local l, t, r, b = unpack(slice.spec.pad or NO_PAD)
    local _, inset = TargetTune(slice.spec)
    l, t, r, b = l + inset, t + inset, r + inset + (slice.rightPad or 0), b + inset
    if slice.padL == l and slice.padT == t and slice.padR == r and slice.padB == b then return end
    slice.padL, slice.padT, slice.padR, slice.padB = l, t, r, b
    AnchorCorners(slice.parts, slice.tex, l, t, r, b)
end

local function CreateParts(healthBar, tex, spec, subLevel)
    local owner = spec.raised and RaisedHolder(healthBar) or healthBar
    local parts = {}
    for row = 1, 3 do
        for col = 1, 3 do
            local p = owner:CreateTexture(nil, spec.layer, nil, subLevel)
            Unsnap(p)
            p:SetTexture(spec.file)
            p:SetTexCoord(spec.coordsX[col], spec.coordsX[col + 1], spec.coordsY[row], spec.coordsY[row + 1])
            parts[#parts + 1] = p
        end
    end
    AnchorCorners(parts, tex, unpack(spec.pad or NO_PAD))
    parts[2]:SetPoint("TOPLEFT", parts[1], "TOPRIGHT")
    parts[2]:SetPoint("BOTTOMRIGHT", parts[3], "BOTTOMLEFT")
    parts[8]:SetPoint("TOPLEFT", parts[7], "TOPRIGHT")
    parts[8]:SetPoint("BOTTOMRIGHT", parts[9], "BOTTOMLEFT")
    parts[4]:SetPoint("TOPLEFT", parts[1], "BOTTOMLEFT")
    parts[4]:SetPoint("BOTTOMRIGHT", parts[7], "TOPRIGHT")
    parts[6]:SetPoint("TOPLEFT", parts[3], "BOTTOMLEFT")
    parts[6]:SetPoint("BOTTOMRIGHT", parts[9], "TOPRIGHT")
    parts[5]:SetPoint("TOPLEFT", parts[1], "BOTTOMRIGHT")
    parts[5]:SetPoint("BOTTOMRIGHT", parts[9], "TOPLEFT")
    return parts
end

function BBP.SetOwnBorderColor(tex, r, g, b, a)
    local own = tex.bbpColor or {}
    own[1], own[2], own[3], own[4] = r, g, b, a or 1
    tex.bbpColor = own
    tex:SetVertexColor(r, g, b, a)
end

function BBP.ClearOwnBorderColor(tex)
    if not tex.bbpColor then return end
    tex.bbpColor = nil
    tex:SetVertexColor(tex:GetVertexColor())
end

local function HookTexture(slice)
    local tex = slice.tex
    hooksecurefunc(tex, "SetAtlas", function(_, atlas)
        if slice.busy then return end
        slice.atlasOk = atlas == slice.atlas
        slice.cleared = false
        Refresh(slice)
    end)
    hooksecurefunc(tex, "SetTexture", function()
        if slice.busy then return end
        slice.atlasOk = nil
        slice.cleared = false
        if HidesBlizzardArt(slice) then Clear(slice) end
        SyncState(slice)
    end)
    local function Sync() SyncState(slice) end
    hooksecurefunc(tex, "SetVertexColor", Sync)
    hooksecurefunc(tex, "SetAlpha", Sync)
    hooksecurefunc(tex, "SetDesaturated", Sync)
    hooksecurefunc(tex, "Show", Sync)
    hooksecurefunc(tex, "Hide", Sync)
    hooksecurefunc(tex, "SetShown", Sync)
end

local FILL_ATLAS = "UI-HUD-CoolDownManager-Bar"
local FILL_TOP_CROP, FILL_RIGHT_CROP = 1, 1
local FILL_SIDE, FILL_TOP, FILL_BOTTOM = 8, 10 - FILL_TOP_CROP, 8
local FILL_SIDE_W = 4
local FILL_RIGHT_W = FILL_SIDE_W * (FILL_SIDE - FILL_RIGHT_CROP) / FILL_SIDE
local fillFile, fillXs, fillYs

local function BuildFillCoords()
    local info = C_Texture.GetAtlasInfo(FILL_ATLAS)
    local l, r, t, b = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    local du = (r - l) / (info.width * 2)
    local dv = (b - t) / (info.height * 2)
    fillXs = { l, l + FILL_SIDE * du, r - FILL_SIDE * du, r - FILL_RIGHT_CROP * du }
    fillYs = { t + FILL_TOP_CROP * dv, t + (FILL_TOP_CROP + FILL_TOP) * dv, b - FILL_BOTTOM * dv, b }
    fillFile = info.file or info.filename
end

local MASK_PATH = "Interface\\AddOns\\BetterBlizzPlates\\media\\masks\\npFillMask"
local MASK_W = 512
local MASK_PAD = 4
local CLIP_OVERHANG = 8
local CLIP_LEFT = 256

local function CreateFill(healthBar)
    if not fillFile then BuildFillCoords() end
    local clip = healthBar:CreateMaskTexture()
    Unsnap(clip)
    clip:SetTexture(MASK_PATH .. "R.png")
    clip:SetTextureSliceMargins(1, 6, 6, 6)
    clip:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
    local fill = { pieces = {}, clip = clip }
    for row = 1, 3 do
        for col = 1, 3 do
            local p = healthBar:CreateTexture(nil, "ARTWORK", nil, 0)
            p:SetTexture(fillFile)
            p:SetTexCoord(fillXs[col], fillXs[col + 1], fillYs[row], fillYs[row + 1])
            p:AddMaskTexture(clip)
            p:Hide()
            fill.pieces[#fill.pieces + 1] = p
        end
    end
    local pc = fill.pieces
    pc[1]:SetPoint("TOPLEFT", healthBar, "TOPLEFT")
    pc[3]:SetPoint("TOPRIGHT", healthBar, "TOPRIGHT")
    pc[7]:SetPoint("BOTTOMLEFT", healthBar, "BOTTOMLEFT")
    pc[9]:SetPoint("BOTTOMRIGHT", healthBar, "BOTTOMRIGHT")
    pc[2]:SetPoint("TOPLEFT", pc[1], "TOPRIGHT")
    pc[2]:SetPoint("BOTTOMRIGHT", pc[3], "BOTTOMLEFT")
    pc[8]:SetPoint("TOPLEFT", pc[7], "TOPRIGHT")
    pc[8]:SetPoint("BOTTOMRIGHT", pc[9], "BOTTOMLEFT")
    pc[4]:SetPoint("TOPLEFT", pc[1], "BOTTOMLEFT")
    pc[4]:SetPoint("BOTTOMRIGHT", pc[7], "TOPRIGHT")
    pc[6]:SetPoint("TOPLEFT", pc[3], "BOTTOMLEFT")
    pc[6]:SetPoint("BOTTOMRIGHT", pc[9], "TOPRIGHT")
    pc[5]:SetPoint("TOPLEFT", pc[1], "BOTTOMRIGHT")
    pc[5]:SetPoint("BOTTOMRIGHT", pc[9], "TOPLEFT")
    return fill
end

local function AnchorFill(fill, healthBar, tex)
    local clip = fill.clip
    clip:ClearAllPoints()
    clip:SetPoint("TOPLEFT", healthBar, "TOPLEFT", -CLIP_LEFT, CLIP_OVERHANG + MASK_PAD)
    clip:SetPoint("BOTTOMRIGHT", tex, "BOTTOMRIGHT", MASK_PAD, -CLIP_OVERHANG - MASK_PAD)
    fill.tex = tex
end

local MASK_INSETS = BBP.isForever and { 0.25, 0, -0.5, 0.5 } or { 0.8, 0, 0.8, 1.4 }

local function PlaceRightMask(healthBar)
    local masks = healthBar.bbpMidnightMasks
    if not masks then return end
    local _, t, r, b = unpack(MASK_INSETS)
    if not healthBar.bbpFill.on then r = MASK_INSETS[1] end
    if masks.rightInset == r then return end
    masks.rightInset = r
    local right = masks[2]
    right:ClearAllPoints()
    right:SetPoint("TOPRIGHT", masks.container, "TOPRIGHT", MASK_PAD - r, MASK_PAD - t)
    right:SetPoint("BOTTOMRIGHT", masks.container, "BOTTOMRIGHT", MASK_PAD - r, b - MASK_PAD)
end

local function AddMasks(healthBar, tex)
    local masks = healthBar.bbpMidnightMasks
    if not masks then return end
    for _, mask in ipairs(masks) do
        local present
        for i = 1, tex:GetNumMaskTextures() do
            if tex:GetMaskTexture(i) == mask then present = true end
        end
        if not present then tex:AddMaskTexture(mask) end
    end
end

local function MaskFill(healthBar)
    local fill = healthBar.bbpFill
    if not fill or fill.masked or not healthBar.bbpMidnightMasks then return end
    for _, p in ipairs(fill.pieces) do AddMasks(healthBar, p) end
    fill.masked = true
end

local function ColorFill(fill, r, g, b)
    for _, p in ipairs(fill.pieces) do p:SetVertexColor(r, g, b, 1) end
end

local function GetsCustomTexture(frame)
    if BBP.GetIndicatorBarTexture(frame) then return true end
    local db = BetterBlizzPlatesDB
    if not db.useCustomTextureForBars then return false end
    local info = frame.BetterBlizzPlates.unitInfo
    if not info then return false end
    if info.isEnemy or info.isNeutral then return db.useCustomTextureForEnemy end
    return info.isFriend and db.useCustomTextureForFriendly
end

local function RefreshFill(frame)
    local healthBar = frame.healthBar
    local fill = healthBar.bbpFill
    local tex = healthBar:GetStatusBarTexture()
    local on = tex:GetAtlas() == FILL_ATLAS and not BetterBlizzPlatesDB.fixNpTextures and not GetsCustomTexture(frame)
    AddMasks(healthBar, tex)
    if on then
        if fill.tex ~= tex then AnchorFill(fill, healthBar, tex) end
        local barH = Known(healthBar:GetHeight()) or frame.lastKnownHpHeight
        local k = barH and math.min(1, barH / ((FILL_TOP + FILL_BOTTOM) / 2)) or 1
        local p = fill.pieces
        p[1]:SetSize(FILL_SIDE_W, FILL_TOP / 2 * k)
        p[3]:SetSize(FILL_RIGHT_W, FILL_TOP / 2 * k)
        p[7]:SetSize(FILL_SIDE_W, FILL_BOTTOM / 2 * k)
        p[9]:SetSize(FILL_RIGHT_W, FILL_BOTTOM / 2 * k)
        ColorFill(fill, tex:GetVertexColor())
        MaskFill(healthBar)
        for i = 1, 9 do p[i]:Show() end
        tex:SetAlpha(0)
        fill.hidden = tex
    else
        tex:ClearTextureSlice()
        for _, p in ipairs(fill.pieces) do p:Hide() end
        fill.on = false
        local r, g, b, a = healthBar:GetStatusBarColor()
        if fill.hidden or (not issecretvalue(a) and a == 0 and not frame.executeHidHealthBar) then
            healthBar:SetStatusBarColor(r, g, b, 1)
        end
        fill.hidden = nil
        Unsnap(tex)
    end
    fill.on = on
    PlaceRightMask(healthBar)
    local first = healthBar.bbpBorderSlices and healthBar.bbpBorderSlices[1]
    if first and first.tex == healthBar.bgTexture then
        first.rightPad = on and 0 or BBP.borderCustomRightPad
        PlaceCorners(first)
    end
end

local function SetupFill(frame, healthBar)
    local fill = CreateFill(healthBar)
    healthBar.bbpFill = fill
    local function Refresh() RefreshFill(frame) end
    hooksecurefunc(healthBar, "SetStatusBarTexture", Refresh)
    local tex = healthBar:GetStatusBarTexture()
    hooksecurefunc(tex, "SetAtlas", Refresh)
    hooksecurefunc(tex, "SetTexture", Refresh)
    hooksecurefunc(healthBar, "SetStatusBarColor", function(self, r, g, b)
        if not fill.on then return end
        ColorFill(fill, r, g, b)
        self:GetStatusBarTexture():SetAlpha(0)
    end)
end

local function Setup(frame, healthBar)
    local slices = {}
    for _, key in ipairs(KEYS) do
        local tex = healthBar[key]
        local atlas = tex:GetAtlas()
        local spec = SPECS[atlas]
        if spec then
            if not spec.coordsX then BuildCoords(spec, atlas) end
            local slice = { key = key, spec = spec, atlas = atlas, tex = tex, frame = frame, atlasOk = true, cleared = false }
            slice.parts = CreateParts(healthBar, tex, spec)
            HookTexture(slice)
            slices[#slices + 1] = slice
        end
    end
    SetupFill(frame, healthBar)
    healthBar:HookScript("OnSizeChanged", function()
        for _, slice in ipairs(slices) do
            if IsActive(slice) then Refresh(slice) end
        end
        RefreshFill(frame)
    end)
    return slices
end

function BBP.FitMidnightBorder(frame)
    local healthBar = frame.HealthBarsContainer.healthBar
    if not healthBar.bbpBorderSlices then
        healthBar.bbpBorderSlices = Setup(frame, healthBar)
    end
    for _, slice in ipairs(healthBar.bbpBorderSlices) do
        Refresh(slice)
    end
    RefreshFill(frame)
end

local function CreateSideMask(healthBar, side, l, t, r, b)
    local mask = healthBar:CreateMaskTexture()
    Unsnap(mask)
    mask:SetTexture(MASK_PATH .. side .. ".png")
    mask:SetTextureSliceMargins(l, t, r, b)
    mask:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
    mask:SetWidth(MASK_W)
    return mask
end

function BBP.ApplyMidnightMask(frame, targetTexture)
    local healthBar = frame.healthBar
    if not healthBar.bbpMidnightMasks then
        local container = frame.HealthBarsContainer
        local l, t, _, b = unpack(MASK_INSETS)
        local left = CreateSideMask(healthBar, "L", 6, 6, 1, 6)
        left:SetPoint("TOPLEFT", container, "TOPLEFT", l - MASK_PAD, MASK_PAD - t)
        left:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", l - MASK_PAD, b - MASK_PAD)
        local right = CreateSideMask(healthBar, "R", 1, 6, 6, 6)
        healthBar.bbpMidnightMasks = { left, right, container = container }
        PlaceRightMask(healthBar)
        MaskFill(healthBar)
        local overlay = healthBar.deselectedOverlay
        overlay:ClearAllPoints()
        overlay:SetPoint("TOPLEFT", container, "TOPLEFT", -MASK_PAD, 1)
        overlay:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", MASK_PAD, -1)
        AddMasks(healthBar, overlay)
    end
    AddMasks(healthBar, targetTexture)
end

local CAST_ATLAS = "UI-HUD-CoolDownManager-Bar-BG"
BBP.CASTBAR_BORDER_GAP = 4
BBP.CASTBAR_BORDER_EXTEND = 1.5
local CAST_BG_ATLAS = "ui-castingbar-background"

function BBP.UsesCastbarBorder()
    local db = BetterBlizzPlatesDB
    return db.enableCastbarCustomization and db.castBarBorder and not db.classicCastbar
        and not db.classicNameplates and not db.classicRetailNameplates and true or false
end

local function CastMaskTargets(castBar)
    return castBar:GetStatusBarTexture(), castBar.Background
end

local function SetCastMasks(castBar, on)
    local masks = castBar.bbpMidnightMasks
    for _, tex in ipairs({ CastMaskTargets(castBar) }) do
        if on then
            AddMasks(castBar, tex)
        else
            for _, mask in ipairs(masks) do
                for i = 1, tex:GetNumMaskTextures() do
                    if tex:GetMaskTexture(i) == mask then
                        tex:RemoveMaskTexture(mask)
                        break
                    end
                end
            end
        end
    end
end

local function CreateCastMasks(castBar)
    local inset = MASK_INSETS[1]
    local _, t, _, b = unpack(MASK_INSETS)
    local left = CreateSideMask(castBar, "L", 6, 6, 1, 6)
    left:SetPoint("TOPLEFT", castBar, "TOPLEFT", inset - MASK_PAD, MASK_PAD - t)
    left:SetPoint("BOTTOMLEFT", castBar, "BOTTOMLEFT", inset - MASK_PAD, b - MASK_PAD)
    local right = CreateSideMask(castBar, "R", 1, 6, 6, 6)
    local rightInset = inset + BBP.CASTBAR_BORDER_EXTEND
    right:SetPoint("TOPRIGHT", castBar, "TOPRIGHT", MASK_PAD - rightInset, MASK_PAD - t)
    right:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", MASK_PAD - rightInset, b - MASK_PAD)
    castBar.bbpMidnightMasks = { left, right }
end

local function SyncCastBackground(castBar, on)
    local bg = castBar.Background
    local atlas = bg:GetAtlas()
    local default = castBar.bbpDefaultBg or (atlas and atlas:lower() == CAST_BG_ATLAS)
    if on and default then
        if not castBar.bbpBgHidden then
            bg:SetAlpha(0)
            castBar.bbpBgHidden = true
        end
    elseif castBar.bbpBgHidden then
        bg:SetAlpha(1)
        castBar.bbpBgHidden = nil
    end
    if on and not default then bg:ClearTextureSlice() end
end

local function RefreshCastBorder(castBar)
    local slice = castBar.bbpBorderSlice
    local on = BBP.UsesCastbarBorder()
    if on then
        Layout(slice, Known(castBar:GetWidth()), Known(castBar:GetHeight()))
    end
    for i = 1, 9 do slice.parts[i]:SetShown(on) end
    SetCastMasks(castBar, on)
    SyncCastBackground(castBar, on)
end

local function SetupCastBorder(castBar)
    local spec = SPECS[CAST_ATLAS]
    if not spec.coordsX then BuildCoords(spec, CAST_ATLAS) end
    local anchor = castBar:CreateTexture(nil, "BACKGROUND")
    anchor:SetPoint("TOPLEFT", castBar, "TOPLEFT", -2, 3)
    anchor:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", 6 - BBP.CASTBAR_BORDER_EXTEND, -6)
    castBar.bbpBorderAnchor = anchor
    castBar.bbpBorderSlice = { spec = spec, parts = CreateParts(castBar, anchor, spec, -8) }
    CreateCastMasks(castBar)
    local function Remask()
        if not BBP.UsesCastbarBorder() then return end
        SetCastMasks(castBar, true)
        SyncCastBackground(castBar, true)
    end
    hooksecurefunc(castBar, "SetStatusBarTexture", Remask)
    hooksecurefunc(castBar.Background, "SetTexture", Remask)
    hooksecurefunc(castBar.Background, "SetAtlas", Remask)
    hooksecurefunc(castBar.Background, "SetColorTexture", Remask)
    castBar:HookScript("OnSizeChanged", function()
        if BBP.UsesCastbarBorder() then RefreshCastBorder(castBar) end
    end)
end

function BBP.UpdateCastbarBorder(frame)
    local castBar = frame.castBar
    if castBar:IsForbidden() then return end
    if not castBar.bbpBorderSlice then
        if not BBP.UsesCastbarBorder() then return end
        SetupCastBorder(castBar)
        BBP.ApplyCastbarBorderColor(castBar)
    end
    RefreshCastBorder(castBar)
end

function BBP.RefreshMidnightBorders()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        if frame.HealthBarsContainer.healthBar.bbpBorderSlices then BBP.FitMidnightBorder(frame) end
    end
end
