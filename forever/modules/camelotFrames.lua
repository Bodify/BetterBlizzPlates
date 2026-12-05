local specInfo = C_SpecializationInfo

function BBP.GetSpecialization()
    if GetSpecialization then return GetSpecialization() end
    if specInfo and specInfo.GetSpecialization then return specInfo.GetSpecialization() end
    return nil
end

function BBP.GetSpecializationInfo(specIndex)
    if not specIndex then return nil end
    if GetSpecializationInfo then return GetSpecializationInfo(specIndex) end
    if specInfo and specInfo.GetSpecializationInfo then return specInfo.GetSpecializationInfo(specIndex) end
    return nil
end

function BBP.GetNumSpecializationsForClassID(classID)
    if GetNumSpecializationsForClassID then return GetNumSpecializationsForClassID(classID) end
    if specInfo and specInfo.GetNumSpecializationsForClassID then return specInfo.GetNumSpecializationsForClassID(classID) end
    return 0
end

function BBP.GetNumClasses()
    return (GetNumClasses and GetNumClasses()) or 13
end

local talentTreeRoles = {
    WARRIOR = { [3] = "TANK" },
    PALADIN = { [1] = "HEALER", [2] = "TANK" },
    PRIEST = { [1] = "HEALER", [2] = "HEALER" },
    DRUID = { [3] = "HEALER" },
    SHAMAN = { [3] = "HEALER" },
}

local function GetPlayerTalentConfigID()
    local specGroup = specInfo and specInfo.GetActiveSpecGroup and specInfo.GetActiveSpecGroup()
    local configID = specGroup and specInfo.GetCombatConfigIDForSpecGroup and specInfo.GetCombatConfigIDForSpecGroup(specGroup)
    if not configID and C_ClassTalents and C_ClassTalents.GetActiveConfigID then
        configID = C_ClassTalents.GetActiveConfigID()
    end
    return configID
end

local function ByOrderIndex(a, b)
    return (a.orderIndex or 0) < (b.orderIndex or 0)
end

function BBP.GetTalentRole()
    local roles = talentTreeRoles[UnitClassBase("player")]
    if not roles or not C_Traits or not C_Traits.GetGroupCurrencyInfo then return nil end
    local configID = GetPlayerTalentConfigID()
    local config = configID and C_Traits.GetConfigInfo(configID)
    local treeID = config and config.treeIDs and config.treeIDs[1]
    if not treeID then return nil end

    local okGroups, groups = pcall(C_Traits.GetGroupDisplayInfoByTreeID, treeID)
    if not okGroups or type(groups) ~= "table" or #groups == 0 then return nil end
    table.sort(groups, ByOrderIndex)

    local indexByGroup, groupIDs = {}, {}
    for i, info in ipairs(groups) do
        indexByGroup[info.groupID] = i
        groupIDs[i] = info.groupID
    end

    local okSpent, spentInfos = pcall(C_Traits.GetGroupCurrencyInfo, configID, groupIDs)
    if not okSpent or type(spentInfos) ~= "table" then return nil end

    local bestIndex, bestSpent, tied = nil, 0, false
    for _, info in ipairs(spentInfos) do
        local currency = info.currencyInfos and info.currencyInfos[1]
        local spent = currency and currency.spent or 0
        local index = indexByGroup[info.traitNodeGroupID]
        if index then
            if spent > bestSpent then
                bestIndex, bestSpent, tied = index, spent, false
            elseif spent == bestSpent and spent > 0 then
                tied = true
            end
        end
    end
    if not bestIndex or tied then return nil end
    return roles[bestIndex] or "DAMAGER"
end

local LEVEL_BADGE_X_OFFSET = 5
local LEVEL_BADGE_SHARED_X_OFFSET = 1.5
local BG_LEFT_OVERHANG, BG_RIGHT_OVERHANG = 2, 8.5
local TARGET_BORDER_TOP_DROP = 0.5
local NAME_RAISE = 1
local LEVEL_BADGE_NAME_GAP = 3
local CLASSIC_LEVEL_NAME_INSET = 3
local SIDE_LEVEL_WIDTH = 17
local SIDE_LEVEL_X_OFFSET = 4
local SIDE_LEVEL_HEIGHT = 16
local LEVEL_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
local LEVEL_TEXT_SIZE = 10
local LEVEL_SKULL_PER_FONT_SIZE = 1.6

local function GetLevelBadgeWidth(frame)
    if BetterBlizzPlatesDB.levelKeepSquare then
        return (BBP.GetHealthbarHeight(frame.unit) + 5) * BBP.LevelBadgeSquareRatio()
    end
    return NamePlateSetupOptions.playerLevelDiffWidth
end

local function KeepArtAlpha(texture, key, levelFrame)
    hooksecurefunc(texture, "SetVertexColor", function(self)
        local alpha = levelFrame[key]
        if alpha then self:SetAlpha(alpha) end
    end)
end

local function SetUpLevelBadgeArt(levelFrame)
    if levelFrame.bbpBadgeArtSetUp then return end
    levelFrame.bbpBadgeArtSetUp = true
    if levelFrame.playerLevelDiffIcon then KeepArtAlpha(levelFrame.playerLevelDiffIcon, "bbpArtAlpha", levelFrame) end
    if levelFrame.selectedBorder then KeepArtAlpha(levelFrame.selectedBorder, "bbpBorderAlpha", levelFrame) end
end

local function BarHidden(frame)
    return frame.HealthBarsContainer.alphaZero == true and not (frame.IsShowOnlyName and frame:IsShowOnlyName())
end

function BBP.SyncNameLevelScale(frame)
    local holder = frame.bbpNameLevel
    if not holder then return end
    local name = frame.name
    local ignore = name.bbpNameIgnoreParent or false
    local scale = name.bbpNameScale or 1
    if holder.bbpIgnoreParent == ignore and holder.bbpScale == scale then return end
    holder.bbpIgnoreParent, holder.bbpScale = ignore, scale
    holder:SetIgnoreParentScale(not ignore)
    holder:SetScale(scale)
    holder:SetIgnoreParentScale(ignore)
end

local function DefaultLook()
    local db = BetterBlizzPlatesDB
    return not (db.classicNameplates or db.classicRetailNameplates)
end

function BBP.EliteRingActive()
    local db = BetterBlizzPlatesDB
    return db.eliteDragonTweaks and db.levelFrameEliteIcon and true or false
end

function BBP.LevelSharesWidth()
    local db = BetterBlizzPlatesDB
    if db.classicRetailNameplates or db.hideLevelFrameBackground then return false end
    if db.classicNameplates then return db.levelShareWidthClassic end
    return db.levelShareWidth
end

local function UserHidesLevel(frame)
    local db = BetterBlizzPlatesDB
    if BBP.HideLevelForAll() then return true end
    local unit = frame and frame.unit
    if not unit then return false end
    if frame.classIndicatorHideName or frame.ppChange then return true end
    if db.hideMaxLevel and BBP.IsMaxLevel(unit) then return true end
    if BBP.IsFriendlyPet(unit) then return true end
    return BBP.HideLevelForUnit(unit)
end

function BBP.IsLevelHidden(frame)
    if frame and frame.bbpLevelOnName then return true end
    return UserHidesLevel(frame)
end

local function SideLevel()
    local db = BetterBlizzPlatesDB
    if db.classicNameplates then return false end
    return (db.classicRetailNameplates or db.hideLevelFrameBackground) and true or false
end

local function LevelOutsideHealthBar()
    return not BBP.LevelSharesWidth()
end

local function NameRowHealthText(frame)
    local healthBar = frame.HealthBarsContainer and frame.HealthBarsContainer.healthBar
    local text = healthBar and healthBar.Text
    if not text or not text.IsShown then return nil end
    local shown = text:IsShown()
    if issecretvalue(shown) or not shown then return nil end
    return text
end

local RestoreBlizzardLevelBadgeLayout

local function RefreshNameRow(frame, healthBar)
    local text = healthBar and healthBar.Text
    local shown = (text and text.IsShown and text:IsShown()) or false
    if issecretvalue(shown) then return end
    if healthBar.bbpNameRowShown == shown then return end
    healthBar.bbpNameRowShown = shown
    RestoreBlizzardLevelBadgeLayout(frame)
end

local function LevelBadgeGap()
    return BBP.LevelSharesWidth() and DefaultLook() and LEVEL_BADGE_SHARED_X_OFFSET or LEVEL_BADGE_X_OFFSET
end

local function PlaceLevelBadge(frame, levelFrame)
    local gap = LevelBadgeGap()
    if (levelFrame.bbpBadgeGap or LEVEL_BADGE_X_OFFSET) == gap then return end
    levelFrame.bbpBadgeGap = gap
    local healthBar = frame.HealthBarsContainer.healthBar
    levelFrame:ClearAllPoints()
    levelFrame:SetPoint("TOPLEFT", healthBar, "TOPRIGHT", gap, 3)
    levelFrame:SetPoint("BOTTOMLEFT", healthBar, "BOTTOMRIGHT", gap, -2)
end

function RestoreBlizzardLevelBadgeLayout(frame)
    local levelFrame = frame.PlayerLevelDiffFrame
    if not levelFrame or levelFrame:IsForbidden() or not frame.unit then return end
    levelFrame:SetWidth(GetLevelBadgeWidth(frame))
    PlaceLevelBadge(frame, levelFrame)
    BBP.UpdateTargetBorderSpan(frame)
    if BarHidden(frame) then return end
    local db = BetterBlizzPlatesDB

    local auraOffset = 5 + BBP.GetLevelSpace(frame)
    local auras = frame.AurasFrame
    if auras then
        if auras.CrowdControlListFrame then
            auras.CrowdControlListFrame:SetPoint("LEFT", frame.HealthBarsContainer, "RIGHT", auraOffset, 0)
        end
        if auras.LossOfControlFrame then
            auras.LossOfControlFrame:SetPoint("LEFT", frame.HealthBarsContainer, "RIGHT", auraOffset, 0)
        end
    end
    if db.classicRetailNameplates then return end

    local setupOptions = NamePlateSetupOptions
    local styles = NamePlateConstants and NamePlateConstants.NAME_ANCHOR_STYLES
    if not setupOptions or not styles or not frame.name then return end
    if frame.bbpHiddenBarName or (frame.IsShowOnlyName and frame:IsShowOnlyName()) then return end
    local style = setupOptions.unitNameAnchorStyle
    if style == styles.InsideHealthBar or style == styles.CenteredAboveHealthBar then return end

    local nameSpacing = (setupOptions.healthBarToNameAboveSpacing or 0) + NAME_RAISE
    local healthText = NameRowHealthText(frame)
    frame.name:ClearAllPoints()
    frame.name:SetPoint("BOTTOMLEFT", frame.HealthBarsContainer, "TOPLEFT", 0, nameSpacing)
    if healthText and not db.classicNameplates then
        frame.name:SetPoint("RIGHT", healthText, "LEFT", -2, 0)
        return
    end
    local span = BBP.GetLevelSpanAnchor(frame, "TOP")
    local inset = (db.classicNameplates and BBP.LevelSharesWidth() and BBP.GetLevelSpace(frame) > 0) and -CLASSIC_LEVEL_NAME_INSET or 0
    frame.name:SetPoint("BOTTOMRIGHT", span, "TOPRIGHT", inset, nameSpacing)
end

local function DisplayedLevelFrame(frame)
    if BBP.IsLevelHidden(frame) then return nil end
    local levelFrame = frame and frame.PlayerLevelDiffFrame
    if not levelFrame or levelFrame:IsForbidden() or not frame.unit then return nil end
    if not levelFrame:ShouldDisplay(frame.unit) then return nil end
    return levelFrame
end

local function LevelBadgeFrame(frame)
    if not DefaultLook() then return nil end
    return DisplayedLevelFrame(frame)
end

function BBP.GetLevelBadgeSpace(frame)
    if SideLevel() then
        if not DisplayedLevelFrame(frame) then return 0, 0 end
        return SIDE_LEVEL_X_OFFSET + SIDE_LEVEL_WIDTH, SIDE_LEVEL_X_OFFSET + SIDE_LEVEL_WIDTH / 2
    end
    if not LevelBadgeFrame(frame) then return 0, 0 end
    local width = GetLevelBadgeWidth(frame)
    local gap = LevelBadgeGap()
    return width + gap, gap + width / 2
end

local CLASSIC_LEVEL_SPACE = 17

local function ClassicLevelSpace(frame)
    local db = BetterBlizzPlatesDB
    return (db.classicNameplates and not (db.hideLevelFrameBackground or BBP.IsLevelHidden(frame))) and CLASSIC_LEVEL_SPACE or 0
end

local function ClassicGlowShown(frame)
    local db = BetterBlizzPlatesDB
    return db.classicNameplates and db.classicNameplatesTargetGlow and not BarHidden(frame)
end

local function ClassicGlowSpace(frame)
    if not ClassicGlowShown(frame) then return 0 end
    return ClassicLevelSpace(frame)
end

BBP.classicGlow = { top = 0.5, bottom = -0.5, left = 1, right = 3, rightShift = -1, gap = 4 }
local NO_GLOW_TUNE = { top = 0, bottom = 0, left = 0, right = 0, rightShift = 0 }

local function MergesTargetBorder(frame)
    if not BBP.LevelSharesWidth() or SideLevel() or BarHidden(frame) then return false end
    return LevelBadgeFrame(frame) ~= nil
end

BBP.levelBridge = { top = 3, bottom = -1.5, left = 0, outerLeft = -3, right = 4, classicRight = 0, u = 0.3 }

local function SyncLevelBridge(healthBar)
    local glow = healthBar.selectedBorder
    local r, g, b, a = glow:GetVertexColor()
    local alpha = glow:GetAlpha()
    local desaturated = glow:IsDesaturated()
    local shown = healthBar.bbpBridgeActive and glow:IsShown()
    for _, strip in ipairs(healthBar.bbpLevelBridge) do
        strip:SetDesaturated(desaturated)
        strip:SetVertexColor(r, g, b, a)
        strip:SetAlpha(alpha)
        strip:SetShown(shown)
    end
end

local function LevelBridge(healthBar)
    if healthBar.bbpLevelBridge then return healthBar.bbpLevelBridge end
    local strips = {}
    for i = 1, 3 do
        strips[i] = healthBar:CreateTexture(nil, "BACKGROUND", nil, -8)
    end
    healthBar.bbpLevelBridge = strips
    local glow = healthBar.selectedBorder
    local function Sync() SyncLevelBridge(healthBar) end
    hooksecurefunc(glow, "Show", Sync)
    hooksecurefunc(glow, "Hide", Sync)
    hooksecurefunc(glow, "SetShown", Sync)
    hooksecurefunc(glow, "SetVertexColor", Sync)
    hooksecurefunc(glow, "SetAlpha", Sync)
    hooksecurefunc(glow, "SetDesaturated", Sync)
    return strips
end

local function GlowEdgePiece(healthBar)
    for _, slice in ipairs(healthBar.bbpBorderSlices or {}) do
        if slice.tex == healthBar.selectedBorder then return slice.parts[4] end
    end
end

local function SetBridgeArt(healthBar, strips)
    local edge = GlowEdgePiece(healthBar)
    if not edge then return false end
    local left, top, _, _, _, _, right, bottom = edge:GetTexCoord()
    local u = left + (right - left) * BBP.levelBridge.u
    local v = (top + bottom) / 2
    for _, strip in ipairs(strips) do
        strip:SetTexture(edge:GetTexture())
        strip:SetTexCoord(u, u + 0.0001, v, v + 0.0001)
    end
    return true
end

local function PlaceBridge(healthBar, strips, right, glow)
    local tune = BBP.levelBridge
    local above, beside, below = strips[1], strips[2], strips[3]
    above:ClearAllPoints()
    above:SetPoint("TOPLEFT", healthBar, "TOPRIGHT", tune.outerLeft, tune.top - glow.top)
    above:SetPoint("BOTTOMRIGHT", healthBar, "TOPRIGHT", right, 0)
    beside:ClearAllPoints()
    beside:SetPoint("TOPLEFT", healthBar, "TOPRIGHT", tune.left, 0)
    beside:SetPoint("BOTTOMRIGHT", healthBar, "BOTTOMRIGHT", right, 0)
    below:ClearAllPoints()
    below:SetPoint("TOPLEFT", healthBar, "BOTTOMRIGHT", tune.outerLeft, 0)
    below:SetPoint("BOTTOMRIGHT", healthBar, "BOTTOMRIGHT", right, tune.bottom + glow.bottom)
end

local function SyncGlowSnap(frame, healthBar, classic)
    if healthBar.bbpGlowSnapped == classic then return end
    local border = frame.BetterBlizzPlates and frame.BetterBlizzPlates.bbpBorder
    if classic and not border then return end
    for _, slice in ipairs(healthBar.bbpBorderSlices or {}) do
        if slice.tex == healthBar.selectedBorder then
            local snap, bias = false, 0
            if classic then snap, bias = border.left:IsSnappingToPixelGrid(), border.left:GetTexelSnappingBias() end
            for _, part in ipairs(slice.parts) do
                part:SetSnapToPixelGrid(snap)
                part:SetTexelSnappingBias(bias)
            end
            healthBar.bbpGlowSnapped = classic
        end
    end
end

function BBP.UpdateTargetBorderSpan(frame)
    local healthBar = frame.HealthBarsContainer.healthBar
    local offsets = NamePlateConstants.SELECTED_BORDER_OFFSETS
    local x = offsets.bottomRightX
    local merged = MergesTargetBorder(frame)
    local classicSpace = not merged and ClassicGlowSpace(frame) or 0
    local bridged = merged or classicSpace > 0
    local space = merged and BBP.GetLevelBadgeSpace(frame) or classicSpace + BBP.levelBridge.classicRight
    local classicGlow = ClassicGlowShown(frame) and true or false
    SyncGlowSnap(frame, healthBar, classicGlow)
    local glow = classicGlow and BBP.classicGlow or NO_GLOW_TUNE
    if bridged then
        x = space + BG_LEFT_OVERHANG - offsets.topLeftX - BG_RIGHT_OVERHANG
    end
    x = x + (classicSpace > 0 and glow.right or -glow.left) + glow.rightShift
    healthBar.selectedBorder:SetPoint("TOPLEFT", healthBar.bgTexture, "TOPLEFT", offsets.topLeftX + glow.left, offsets.topLeftY - TARGET_BORDER_TOP_DROP - glow.top)
    healthBar.selectedBorder:SetPoint("BOTTOMRIGHT", healthBar.bgTexture, "BOTTOMRIGHT", x, offsets.bottomRightY + glow.bottom)
    if not bridged and not healthBar.bbpLevelBridge then return end
    local strips = LevelBridge(healthBar)
    healthBar.bbpBridgeActive = bridged and SetBridgeArt(healthBar, strips)
    if healthBar.bbpBridgeActive then PlaceBridge(healthBar, strips, merged and LevelBadgeGap() + BBP.levelBridge.right or BBP.classicGlow.gap, glow) end
    SyncLevelBridge(healthBar)
end

function BBP.GetLevelBarReserve(frame)
    if LevelOutsideHealthBar() then return 0 end
    return (BBP.GetLevelBadgeSpace(frame))
end

function BBP.GetLevelSpace(frame)
    return BBP.GetLevelBadgeSpace(frame) + ClassicLevelSpace(frame)
end

function BBP.UpdateLevelSpan(frame, space)
    local span = frame.bbpLevelSpan
    local healthBar = frame.HealthBarsContainer
    if not span or not healthBar then return end

    space = space or BBP.GetLevelSpace(frame)
    if LevelOutsideHealthBar() or frame.bbpLevelOnName then space = 0 end
    if span.bbpSpace == space then return end
    span.bbpSpace = space

    span:ClearAllPoints()
    span:SetPoint("TOPLEFT", healthBar, "TOPLEFT", 0, 0)
    span:SetPoint("BOTTOMRIGHT", healthBar, "BOTTOMRIGHT", space, 0)
end

local centeredAnchors = { TOP = true, BOTTOM = true, CENTER = true }

function BBP.GetLevelSpanAnchor(frame, anchorPoint)
    if not centeredAnchors[anchorPoint] or not frame.HealthBarsContainer then return frame.healthBar end
    if not frame.bbpLevelSpan then
        frame.bbpLevelSpan = CreateFrame("Frame", nil, frame)
        BBP.UpdateLevelSpan(frame)
    end
    return frame.bbpLevelSpan
end

local function RestoreBlizzardName(frame, setupOptions, styles)
    local name = frame.name
    local container = frame.HealthBarsContainer
    local style = setupOptions.unitNameAnchorStyle
    local spacing = (setupOptions.healthBarToNameAboveSpacing or 0) + NAME_RAISE
    local healthText = container.healthBar and container.healthBar.Text
    name:ClearAllPoints()
    if style == styles.InsideHealthBar then
        name:SetJustifyH("LEFT")
        name:SetPoint("LEFT", container, "LEFT", 4, 0)
        if healthText then
            name:SetPoint("RIGHT", healthText, "LEFT", -2, 0)
        else
            name:SetPoint("RIGHT", container, "RIGHT", -4, 0)
        end
    elseif style == styles.CenteredAboveHealthBar then
        name:SetJustifyH("CENTER")
        name:SetPoint("BOTTOM", container, "TOP", 0, spacing)
    else
        name:SetJustifyH(setupOptions.nameJustificationWhenAboveHealthBar or "LEFT")
        name:SetPoint("BOTTOMLEFT", container, "TOPLEFT", 0, spacing)
        name:SetPoint("BOTTOMRIGHT", container, "TOPRIGHT", 0, spacing)
        RestoreBlizzardLevelBadgeLayout(frame)
    end
end

local function BlizzardLevelAlpha(frame)
    local db = BetterBlizzPlatesDB
    if db.classicNameplates or SideLevel() or BBP.IsLevelHidden(frame) then return 0 end
    return 1
end

local function CopyNameFont(text, name)
    local fontObject = name:GetFontObject()
    if fontObject and text:GetFontObject() ~= fontObject then
        text:SetFontObject(fontObject)
    end
    local _, height = name:GetFont()
    height = height or LEVEL_TEXT_SIZE
    local _, objectHeight = text:GetFont()
    if not fontObject then
        local file, _, flags = name:GetFont()
        text:SetFont(file or LEVEL_TEXT_FONT, height, flags or "")
    elseif objectHeight ~= height then
        text:SetTextHeight(height)
    end
    text:SetShadowColor(name:GetShadowColor())
    text:SetShadowOffset(name:GetShadowOffset())
    return height
end

local function GetNameLevel(frame)
    local holder = frame.bbpNameLevel
    if holder then return holder end
    holder = CreateFrame("Frame", nil, frame)
    holder:SetSize(1, 1)
    holder.text = holder:CreateFontString(nil, "OVERLAY")
    holder.text:SetSmoothScaling(true)
    holder.text:SetPoint("LEFT", holder, "LEFT", 0, 0)
    holder.skull = holder:CreateTexture(nil, "OVERLAY")
    holder.skull:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
    holder.skull:SetPoint("LEFT", holder, "LEFT", 0, 0)
    frame.bbpNameLevel = holder
    return holder
end

local function UpdateNameLevel(frame)
    local levelFrame = frame.PlayerLevelDiffFrame
    local unit = frame.unit
    local shown = frame.bbpLevelOnName and not frame.nameHidden and not UserHidesLevel(frame)
        and not BBP.IsTotemUnit(unit) and not BBP.IsProbablyTotem(unit)
        and levelFrame and not levelFrame:IsForbidden() and levelFrame:ShouldDisplay(frame.unit) and true or false
    local holder = frame.bbpNameLevel
    if not shown then
        if holder then holder:Hide() end
        return false
    end
    holder = GetNameLevel(frame)
    local name = frame.name
    local parent = name:GetParent()
    if holder:GetParent() ~= parent then holder:SetParent(parent) end
    holder:SetFrameLevel(parent:GetFrameLevel() + 1)
    if not holder.bbpAnchored then
        holder.bbpAnchored = true
        holder:SetPoint("LEFT", name, "RIGHT", LEVEL_BADGE_NAME_GAP, 0)
    end
    BBP.SyncNameLevelScale(frame)
    local size = CopyNameFont(holder.text, name)
    holder.skull:SetSize(size * LEVEL_SKULL_PER_FONT_SIZE, size * LEVEL_SKULL_PER_FONT_SIZE)

    local level = BBP.GetNameplateLevel(frame.unit, true)
    if level <= 0 then
        holder.text:Hide()
        holder.skull:Show()
    else
        local color = BBP.GetNameplateLevelColor(frame, level)
        if color then holder.text:SetTextColor(color:GetRGB()) end
        holder.text:SetText(level)
        holder.text:Show()
        holder.skull:Hide()
    end
    holder:Show()
    return true
end

function BBP.UpdateHiddenBarName(frame)
    if frame:IsForbidden() or not frame.unit or not frame.name or not frame.HealthBarsContainer then return end
    local hidden = BarHidden(frame)
    frame.bbpLevelOnName = hidden
    BBP.UpdateDefaultRaidmarker(frame)
    local levelFrame = frame.PlayerLevelDiffFrame
    if levelFrame and not levelFrame:IsForbidden() then
        levelFrame:SetAlpha(BlizzardLevelAlpha(frame))
    end
    local levelOnName = UpdateNameLevel(frame)
    if not hidden or BetterBlizzPlatesDB.useFakeName then
        BBP.UpdateLevelSpan(frame)
    end
    if BetterBlizzPlatesDB.useFakeName then return end
    local setupOptions = NamePlateSetupOptions
    local styles = NamePlateConstants and NamePlateConstants.NAME_ANCHOR_STYLES
    if not setupOptions or not styles then return end

    local onlyName = frame.IsShowOnlyName and frame:IsShowOnlyName()
    if not hidden then
        if frame.bbpHiddenBarName then
            frame.bbpHiddenBarName = nil
            if not onlyName then
                RestoreBlizzardName(frame, setupOptions, styles)
            end
        end
        return
    end

    frame.bbpHiddenBarName = true
    local span = BBP.GetLevelSpanAnchor(frame, "CENTER")
    BBP.UpdateLevelSpan(frame)
    local name = frame.name
    name:ClearAllPoints()
    name:SetJustifyH("CENTER")
    if setupOptions.unitNameAnchorStyle == styles.InsideHealthBar then
        if levelOnName then
            name:SetPoint("CENTER", span, "CENTER", 0, 0)
        else
            name:SetPoint("LEFT", span, "LEFT", 4, 0)
            name:SetPoint("RIGHT", span, "RIGHT", -4, 0)
        end
    elseif levelOnName then
        name:SetPoint("BOTTOM", span, "TOP", 0, 2)
    else
        name:SetPoint("BOTTOMLEFT", span, "TOPLEFT", 4, 2)
        name:SetPoint("BOTTOMRIGHT", span, "TOPRIGHT", -4, 2)
    end
end

function BBP.SetHealthBarHidden(frame, hidden)
    local container = frame.HealthBarsContainer
    container:SetAlpha(hidden and 0 or 1)
    if container.alphaZero == hidden then return end
    container.alphaZero = hidden
    BBP.UpdateBlizzardLevelFrame(frame)
end

function BBP.UpdateLevelRow(frame, space)
    local row = frame.bbpLevelRow
    local healthBar = frame.HealthBarsContainer
    if not row or not healthBar then return end

    space = (space or BBP.GetLevelBadgeSpace(frame)) + ClassicLevelSpace(frame)
    if row.bbpSpace == space then return end
    row.bbpSpace = space

    row:ClearAllPoints()
    row:SetPoint("BOTTOMLEFT", healthBar, "BOTTOMLEFT", 0, 0)
    row:SetPoint("TOPRIGHT", healthBar, "TOPRIGHT", space, 0)
end

function BBP.GetLevelRowAnchor(frame)
    if not frame.HealthBarsContainer then return frame.healthBar end
    if not frame.bbpLevelRow then
        frame.bbpLevelRow = CreateFrame("Frame", nil, frame)
    end
    BBP.UpdateLevelRow(frame)
    return frame.bbpLevelRow
end

local function RefreshLevelBadgeSpace(frame)
    local space = BBP.GetLevelBadgeSpace(frame)
    local previous = frame.bbpLevelBadgeSpace
    frame.bbpLevelBadgeSpace = space
    BBP.UpdateLevelSpan(frame, space + ClassicLevelSpace(frame))
    BBP.UpdateLevelRow(frame, space)
    if previous == nil or previous == space then return end
    local nameplate = frame:GetParent()
    if not nameplate or nameplate.UnitFrame ~= frame then return end
    BBP.UpdateClickableArea(nameplate)
    BBP.UpdateStackingZone(nameplate)
end

function BBP.GetNameplateLevel(unit, effective)
    local getLevel = effective and UnitEffectiveLevel or UnitLevel
    local level = getLevel(unit)
    if not level then return level end
    if level > 0 and UnitCanAttack("player", unit) then
        local playerLevel = getLevel("player")
        if playerLevel and level >= playerLevel + 10 then
            return -1
        end
    end
    return level
end

function BBP.IsMaxLevel(unit)
    local level = UnitLevel(unit)
    return level and level >= GetMaxLevelForPlayerExpansion() or false
end

local ELITE_CLASSIFICATIONS = { elite = true, rareelite = true, worldboss = true, rare = true }
local SILVER_CLASSIFICATIONS = { rareelite = true, rare = true }
local ELITE_RING_LEVEL_X = 2
local ELITE_RING_HEALTHBAR_X = -8
local ELITE_RING_ATLAS = "Adventures-Ring-Gold-Dragon"
local ELITE_RING_ALT_ATLAS = "Adventure-Mission-Gold-Dragon"
local ELITE_RING_CLASSIC_X = 10.5
local ELITE_RING_Y = -1
local ELITE_RING_WIDTH = 38
local ELITE_RING_PADDING = 13

local function GetLevelOverlay(frame, levelFrame)
    local overlay = frame.bbpLevelOverlay
    if overlay then return overlay end
    overlay = CreateFrame("Frame", nil, levelFrame)
    overlay:SetAllPoints(levelFrame)
    overlay:SetFrameLevel(levelFrame:GetFrameLevel() + 1)
    overlay.placement = "badge"

    overlay.eliteRing = overlay:CreateTexture(nil, "ARTWORK")

    overlay.text = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    overlay.text:SetFont(BBP.LevelFont(LEVEL_TEXT_FONT), LEVEL_TEXT_SIZE)
    overlay.text:SetSmoothScaling(true)
    overlay.text:SetJustifyH("CENTER")
    overlay.text:SetPoint("CENTER", overlay, "CENTER", 0, 0)
    overlay.text:SetShadowColor(0, 0, 0, 1)
    overlay.text:SetShadowOffset(1, -1)

    overlay.skull = overlay:CreateTexture(nil, "OVERLAY")
    overlay.skull:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
    overlay.skull:SetPoint("CENTER", overlay, "CENTER", 0, 0)
    overlay.skull:SetSize(LEVEL_TEXT_SIZE * LEVEL_SKULL_PER_FONT_SIZE, LEVEL_TEXT_SIZE * LEVEL_SKULL_PER_FONT_SIZE)

    frame.bbpLevelOverlay = overlay
    return overlay
end

local function SetEliteRingAtlas(ring, atlas)
    if ring.bbpAtlas == atlas then return end
    ring.bbpAtlas = atlas
    local info = C_Texture.GetAtlasInfo(atlas)
    ring.atlasInfo = info
    if info then
        ring:SetTexture(info.file or info.filename)
    else
        ring:SetAtlas(atlas)
    end
end

local function UpdateLevelOverlayText(frame)
    local overlay = frame.bbpLevelOverlay
    local unit = frame.unit
    if not overlay or not unit then return end
    if not overlay.showText or (overlay.placement == "side" and not DisplayedLevelFrame(frame)) then
        overlay.text:Hide()
        overlay.skull:Hide()
        return
    end

    local level = BBP.GetNameplateLevel(unit, true)
    if level <= 0 then
        overlay.text:Hide()
        overlay.skull:Show()
        return
    end

    local color = BBP.GetNameplateLevelColor(frame, level)
    if color then
        overlay.text:SetTextColor(color:GetRGB())
    end
    overlay.text:SetText(level)
    overlay.text:Show()
    overlay.skull:Hide()
end

function BBP.GetNameplateLevelColor(frame, level)
    local unit = frame.unit
    if not unit or not UnitCanAttack("player", unit) then return UNIT_LEVEL_NON_ATTACKABLE end
    local levelFrame = frame.PlayerLevelDiffFrame
    if not levelFrame or not levelFrame.GetDifficultyColor then return nil end
    return levelFrame:GetDifficultyColor((level or UnitEffectiveLevel(unit)) - UnitEffectiveLevel("player"))
end

local levelDiffHooked
local function HookLevelDiffUpdates()
    if levelDiffHooked or not CompactUnitFrame_UpdatePlayerLevelDiff then return end
    levelDiffHooked = true
    hooksecurefunc("CompactUnitFrame_UpdatePlayerLevelDiff", function(frame)
        if not frame or frame:IsForbidden() then return end
        if frame.bbpLevelOverlay then UpdateLevelOverlayText(frame) end
        if frame.bbpNameLevel and frame.bbpNameLevel:IsShown() then UpdateNameLevel(frame) end
    end)
end

function BBP.CanMoveLevelText()
    local db = BetterBlizzPlatesDB
    if db.classicNameplates then return db.hideLevelFrameBackground and true or false end
    return (db.classicRetailNameplates or db.hideLevelFrameBackground) and true or false
end

local function LevelTextSideGap(relPoint)
    if relPoint:find("RIGHT") then return SIDE_LEVEL_X_OFFSET end
    if relPoint:find("LEFT") then return -SIDE_LEVEL_X_OFFSET end
    return 0
end

local function PlaceLevelText(frame, overlay, db)
    local moved = db.moveLevelText and overlay.showText and frame.HealthBarsContainer and true or false
    local size = moved and db.levelTextSize or LEVEL_TEXT_SIZE
    if size <= 0 then size = LEVEL_TEXT_SIZE end
    local point = moved and (db.levelTextAnchor or "LEFT") or "CENTER"
    local relPoint = moved and (db.levelTextRelativeAnchor or "RIGHT") or "CENTER"
    local x = moved and ((db.levelTextXPos or 0) + LevelTextSideGap(relPoint)) or 0
    local y = moved and (db.levelTextYPos or 0) or 0
    local relTo = moved and frame.HealthBarsContainer or overlay
    local font = BBP.LevelFont(LEVEL_TEXT_FONT)
    local npFont, outline = BBP.GetNameplateFont()
    outline = outline or "OUTLINE, SLUG"
    if db.classicRetailNameplates and not db.classicNameplates then
        font = npFont or font
    end
    if overlay.bbpTextSize ~= size or overlay.bbpFont ~= font or overlay.bbpOutline ~= outline then
        overlay.bbpTextSize = size
        overlay.bbpFont = font
        overlay.bbpOutline = outline
        overlay.text:SetFont(font, size, outline)
        overlay.skull:SetSize(size * LEVEL_SKULL_PER_FONT_SIZE, size * LEVEL_SKULL_PER_FONT_SIZE)
    end
    local layout = overlay.bbpTextLayout
    if layout and layout[1] == relTo and layout[2] == point and layout[3] == relPoint and layout[4] == x and layout[5] == y then return end
    overlay.bbpTextLayout = { relTo, point, relPoint, x, y }
    overlay.text:ClearAllPoints()
    overlay.text:SetPoint(point, relTo, relPoint, x, y)
    overlay.skull:ClearAllPoints()
    overlay.skull:SetPoint(point, relTo, relPoint, x, y)
end

local CLASSIC_LEVEL_TEXT_SIZE = 10

function BBP.PlaceClassicLevelText(frame)
    local classicLevel = frame and frame.ClassicLevelFrame
    if not classicLevel then return end
    local db = BetterBlizzPlatesDB
    local noBackground = db.hideLevelFrameBackground and true or false
    local moved = noBackground and db.moveLevelText and true or false
    local size = moved and db.levelTextSize or CLASSIC_LEVEL_TEXT_SIZE
    if size <= 0 then size = CLASSIC_LEVEL_TEXT_SIZE end
    local skullSize = moved and size * LEVEL_SKULL_PER_FONT_SIZE or 16
    local relTo = frame.HealthBarsContainer
    local textPoint, skullPoint, relPoint, textX, skullX, y
    if moved then
        textPoint = db.levelTextAnchor or "LEFT"
        skullPoint = textPoint
        relPoint = db.levelTextRelativeAnchor or "RIGHT"
        textX = (db.levelTextXPos or 0) + LevelTextSideGap(relPoint)
        skullX = textX
        y = db.levelTextYPos or 0
    else
        textPoint, skullPoint, relPoint, y = "CENTER", "LEFT", "RIGHT", 0
        textX = noBackground and 13 or 9.5
        skullX = noBackground and 4 or 2
    end
    local font = BBP.LevelFont(LEVEL_TEXT_FONT)
    local layout = classicLevel.bbpLayout
    if layout and layout[1] == textPoint and layout[2] == relPoint and layout[3] == textX and layout[4] == skullX and layout[5] == y and layout[6] == size and layout[7] == font then return end
    classicLevel.bbpLayout = { textPoint, relPoint, textX, skullX, y, size, font }
    classicLevel.text:SetFont(font, size, "OUTLINE, SLUG")
    classicLevel.text:ClearAllPoints()
    classicLevel.text:SetPoint(textPoint, relTo, relPoint, textX, y)
    classicLevel.skull:SetSize(skullSize, skullSize)
    classicLevel.skull:ClearAllPoints()
    classicLevel.skull:SetPoint(skullPoint, relTo, relPoint, skullX, y)
end

local function SyncBlizzardLevelFont(text, db)
    local height = NamePlateSetupOptions.levelFontHeight or LEVEL_TEXT_SIZE
    if db.levelFollowsNameFont then
        local font = BBP.LevelFont(LEVEL_TEXT_FONT)
        if text.bbpNameFont ~= font then
            text.bbpNameFont = font
            local _, _, flags = SystemFont_NamePlateLevel:GetFont()
            text:SetFont(font, height, flags or "")
            text:SetTextHeight(height)
        end
    elseif text.bbpNameFont then
        text.bbpNameFont = nil
        text:SetFontObject("SystemFont_NamePlateLevel")
        text:SetTextHeight(height)
    end
end

local function UpdateLevelOverlay(frame, levelFrame, db, levelHidden)
    local sideLevel = SideLevel() and frame.HealthBarsContainer and true or false
    local hideBackground = (db.hideLevelFrameBackground or sideLevel) and not levelHidden
    local ringOnHealthBar = levelHidden and frame.HealthBarsContainer and true or false
    local placement = (ringOnHealthBar and "ring") or (sideLevel and "side") or "badge"
    local showRing = false
    local classification
    if BBP.EliteRingActive() and (not levelHidden or ringOnHealthBar) and frame.unit then
        classification = UnitClassification(frame.unit)
        showRing = ELITE_CLASSIFICATIONS[classification] or false
    end

    local blizzardAlpha = hideBackground and 0 or 1
    levelFrame.bbpArtAlpha = blizzardAlpha
    levelFrame.bbpBorderAlpha = (db.hideTargetBorder or MergesTargetBorder(frame)) and 0 or blizzardAlpha
    if levelFrame.playerLevelDiffIcon then levelFrame.playerLevelDiffIcon:SetAlpha(blizzardAlpha) end
    if levelFrame.playerLevelDiffText then
        levelFrame.playerLevelDiffText:SetAlpha(blizzardAlpha)
        SyncBlizzardLevelFont(levelFrame.playerLevelDiffText, db)
        if not levelFrame.bbpSmoothText then
            levelFrame.bbpSmoothText = true
            levelFrame.playerLevelDiffText:SetSmoothScaling(true)
        end
    end
    if levelFrame.highLevelTexture then levelFrame.highLevelTexture:SetAlpha(blizzardAlpha) end
    if levelFrame.selectedBorder then levelFrame.selectedBorder:SetAlpha(levelFrame.bbpBorderAlpha) end

    if not hideBackground and not showRing and not frame.bbpLevelOverlay then return end

    HookLevelDiffUpdates()
    local overlay = GetLevelOverlay(frame, levelFrame)
    overlay.showText = hideBackground
    PlaceLevelText(frame, overlay, db)
    if overlay.placement ~= placement then
        overlay.placement = placement
        overlay:ClearAllPoints()
        if placement == "ring" then
            overlay:SetParent(frame.HealthBarsContainer)
            overlay:SetSize(20, 20)
            overlay:SetPoint("CENTER", frame.HealthBarsContainer, "RIGHT", 0, 0)
        elseif placement == "side" then
            overlay:SetParent(frame.HealthBarsContainer)
            overlay:SetSize(SIDE_LEVEL_WIDTH, SIDE_LEVEL_HEIGHT)
            overlay:SetPoint("LEFT", frame.HealthBarsContainer, "RIGHT", SIDE_LEVEL_X_OFFSET, 0)
        else
            overlay:SetParent(levelFrame)
            overlay:SetAllPoints(levelFrame)
        end
        overlay:SetFrameLevel(math.max(overlay:GetParent():GetFrameLevel(), levelFrame:GetFrameLevel()) + 1)
    end
    SetEliteRingAtlas(overlay.eliteRing, db.levelEliteIconRingTexture and ELITE_RING_ALT_ATLAS or ELITE_RING_ATLAS)
    overlay.eliteRing:SetShown(showRing)
    overlay.eliteRing:SetDesaturated(SILVER_CLASSIFICATIONS[classification] or false)
    local healthBar = frame.HealthBarsContainer
    if healthBar then
        local x
        local side = "RIGHT"
        if db.levelEliteIconLeftSide then
            side = "LEFT"
            x = -ELITE_RING_HEALTHBAR_X
        elseif BBP.IsLevelHidden(frame) then
            x = ELITE_RING_HEALTHBAR_X
        elseif db.classicNameplates then
            x = ELITE_RING_CLASSIC_X + (db.hideLevelFrameBackground and 2 or 0)
        else
            x = select(2, BBP.GetLevelBadgeSpace(frame)) + ELITE_RING_LEVEL_X
        end
        x = x + (db.levelEliteIconXPos or 0)
        local y = ELITE_RING_Y + (db.levelEliteIconYPos or 0)
        local padding = ELITE_RING_PADDING + (db.levelEliteIconHeight or 0) / 2
        local info = overlay.eliteRing.atlasInfo
        if info then
            if side == "LEFT" then
                overlay.eliteRing:SetTexCoord(info.rightTexCoord, info.leftTexCoord, info.topTexCoord, info.bottomTexCoord)
            else
                overlay.eliteRing:SetTexCoord(info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord)
            end
        end
        overlay.eliteRing:ClearAllPoints()
        overlay.eliteRing:SetPoint("TOP", healthBar, "TOP" .. side, x, y + padding)
        overlay.eliteRing:SetPoint("BOTTOM", healthBar, "BOTTOM" .. side, x, y - padding)
        overlay.eliteRing:SetWidth(ELITE_RING_WIDTH + (db.levelEliteIconWidth or 0))
    end
    UpdateLevelOverlayText(frame)
end

function BBP.UpdateAllLevelOverlays()
    local db = BetterBlizzPlatesDB
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        local levelFrame = frame and frame.PlayerLevelDiffFrame
        if levelFrame and not frame:IsForbidden() and not levelFrame:IsForbidden() then
            UpdateLevelOverlay(frame, levelFrame, db, BBP.IsLevelHidden(frame) or db.classicNameplates)
        end
        if frame and not frame:IsForbidden() then
            BBP.PlaceClassicLevelText(frame)
        end
    end
end

local function PlaceHealthText(frame)
    local healthBar = frame.HealthBarsContainer and frame.HealthBarsContainer.healthBar
    local leftText = healthBar and healthBar.LeftText
    if not leftText then return end
    if not healthBar.bbpSmoothText then
        healthBar.bbpSmoothText = true
        healthBar.Text:SetSmoothScaling(true)
        leftText:SetSmoothScaling(true)
        healthBar.RightText:SetSmoothScaling(true)
    end
    if frame:IsShowOnlyName() then return end
    local setupOptions = NamePlateSetupOptions
    local styles = NamePlateConstants.NAME_ANCHOR_STYLES
    if setupOptions.unitNameAnchorStyle == styles.AboveHealthBar and not setupOptions.healthTextInsideBarWhenNameAboveHealthBar then return end
    local y = (setupOptions.useClassicHealthBar and setupOptions.unitNameAnchorStyle == styles.CenteredAboveHealthBar) and -1 or -0.5
    leftText:ClearAllPoints()
    leftText:SetPoint("RIGHT", healthBar, "RIGHT", -4, y)
end

function BBP.UpdateBlizzardLevelFrame(frame)
    local levelFrame = frame and frame.PlayerLevelDiffFrame
    if not levelFrame or levelFrame:IsForbidden() then return end
    local db = BetterBlizzPlatesDB

    frame.bbpLevelOnName = frame.unit and BarHidden(frame) or false
    local levelHidden = BBP.IsLevelHidden(frame) or db.classicNameplates
    levelFrame:SetAlpha(BlizzardLevelAlpha(frame))
    SetUpLevelBadgeArt(levelFrame)

    if frame.HealthBarsContainer and not frame.bbpLevelFrameHooked then
        frame.bbpLevelFrameHooked = true
        HookLevelDiffUpdates()
        if frame.UpdateAnchors then
            hooksecurefunc(frame, "UpdateAnchors", function()
                PlaceHealthText(frame)
                RestoreBlizzardLevelBadgeLayout(frame)
                if frame.bbpHiddenBarName then BBP.UpdateHiddenBarName(frame) end
            end)
        end
        local healthBar = frame.HealthBarsContainer.healthBar
        if healthBar and healthBar.UpdateTextString then
            hooksecurefunc(healthBar, "UpdateTextString", function(self)
                RefreshNameRow(frame, self)
            end)
        end
    end
    PlaceHealthText(frame)
    RestoreBlizzardLevelBadgeLayout(frame)
    RefreshLevelBadgeSpace(frame)
    UpdateLevelOverlay(frame, levelFrame, db, levelHidden)
    BBP.UpdateHiddenBarName(frame)
end
