local L = BBP.L
local LSM = LibStub("LibSharedMedia-3.0")

BBP.previousTargetNameplate = nil
BBP.previousFocusNameplate = nil

local function GetRotationForAnchor(anchorPoint)
    local rotation = 0 -- Default rotation

    if anchorPoint == "TOP" then
        rotation = math.rad(180)
    elseif anchorPoint == "BOTTOM" then
        rotation = math.rad(0)
    elseif anchorPoint == "LEFT" then
        rotation = math.rad(-90)
    elseif anchorPoint == "RIGHT" then
        rotation = math.rad(90)
    elseif anchorPoint == "TOPLEFT" then
        rotation = math.rad(225)
    elseif anchorPoint == "TOPRIGHT" then
        rotation = math.rad(-225)
    elseif anchorPoint == "BOTTOMLEFT" then
        rotation = math.rad(-45)
    elseif anchorPoint == "BOTTOMRIGHT" then
        rotation = math.rad(45)
    end

    return rotation
end

local mirroredAnchors = {
    TOP = "BOTTOM",
    BOTTOM = "TOP",
    LEFT = "RIGHT",
    RIGHT = "LEFT",
    TOPLEFT = "BOTTOMRIGHT",
    TOPRIGHT = "BOTTOMLEFT",
    BOTTOMLEFT = "TOPRIGHT",
    BOTTOMRIGHT = "TOPLEFT",
}

local rightSideAnchors = {
    RIGHT = true,
    TOPRIGHT = true,
    BOTTOMRIGHT = true,
}

local anchorAxis = {
    TOP         = { h =  0, v =  1 },
    BOTTOM      = { h =  0, v = -1 },
    LEFT        = { h = -1, v =  0 },
    RIGHT       = { h =  1, v =  0 },
    TOPLEFT     = { h = -1, v =  1 },
    TOPRIGHT    = { h =  1, v =  1 },
    BOTTOMLEFT  = { h = -1, v = -1 },
    BOTTOMRIGHT = { h =  1, v = -1 },
}

local function GetMirroredOffsets(anchorPoint, mirrorAnchor, xPos, yPos)
    local from, to = anchorAxis[anchorPoint], anchorAxis[mirrorAnchor]
    if not from or not to then return -xPos, -yPos end
    return (from.h ~= to.h) and -xPos or xPos, (from.v ~= to.v) and -yPos or yPos
end

local NAME_PAD = 4

local function GetNamePad(anchorPoint)
    local axis = anchorAxis[anchorPoint]
    return axis and axis.h * NAME_PAD or 0
end

local function GetPlateOverlay(frame)
    if not frame.bbpPlateOverlay then
        frame.bbpPlateOverlay = CreateFrame("Frame", nil, frame)
        frame.bbpPlateOverlay:SetFrameStrata("DIALOG")
        frame.bbpPlateOverlay:SetFrameLevel(9000)
    end
    return frame.bbpPlateOverlay
end

local function UpdateNameTextBox(frame)
    local name, box = frame.name, frame.bbpNameTextBox
    local justify = name:GetJustifyH()
    local ignoreParent = name:IsIgnoringParentScale()
    box:SetFont(name:GetFont())
    box:SetIgnoreParentScale(not ignoreParent)
    box:SetScale(name:GetScale())
    box:SetIgnoreParentScale(ignoreParent)
    box:SetText(name:GetText())
    box:ClearAllPoints()
    box:SetPoint(justify, name, justify)
end

function BBP.GetNameTextBox(frame)
    if not frame.bbpNameTextBox then
        local box = GetPlateOverlay(frame):CreateFontString(nil, "OVERLAY")
        box:SetAlpha(0)
        frame.bbpNameTextBox = box
        hooksecurefunc(frame.name, "SetText", function(_, text)
            box:SetText(text)
        end)
    end
    UpdateNameTextBox(frame)
    return frame.bbpNameTextBox
end

local function UsesNameAnchor(frame, config)
    return (frame.name and (config.targetIndicatorAnchorToName or frame.bbpHideHp or frame:IsShowOnlyName())) and true or false
end

local function GetTargetIndicatorAnchor(frame, anchorPoint, onName)
    if onName then
        return BBP.GetNameTextBox(frame)
    end
    if rightSideAnchors[anchorPoint] then
        return BBP.GetLevelRowAnchor(frame)
    end
    return BBP.GetLevelSpanAnchor(frame, anchorPoint)
end

local targetIndicatorTextures = {
    { key = "default",         atlas = "Navigation-Tracked-Arrow",                    size = {14, 9},    points = "UP" },
    { key = "uiWorldMapArrow", atlas = "UI-WorldMapArrow",                            size = {10, 9},    points = "UP" },
    { key = "adventures",      atlas = "Adventures-Target-Indicator",                 size = {53, 56},   points = "DOWN" },
    { key = "azerite",         atlas = "Azerite-PointingArrow",                       size = {62, 44},   points = "DOWN" },
    { key = "bagsGreenArrow",  atlas = "bags-greenarrow",                             size = {20, 22},   points = "UP" },
    { key = "shopArrow",       atlas = "shop-header-arrow-pressed",                   size = {24, 21},   points = "LEFT" },
    { key = "requiredArrow",   atlas = "charactercreate-icon-requiredarrow",          size = {40, 35},   points = "DOWN" },
    { key = "offscreen",       atlas = "common-icon-offscreen",                       size = {200, 200}, points = "LEFT" },
    { key = "helpTip",         atlas = "ItemUpgrade_HelpTipArrow",                    size = {28, 28},   points = "RIGHT" },
    { key = "delveArrow",      atlas = "UI-Journeys-Delve-Arrow-Small-Left-pressed",  size = {25, 30},   points = "LEFT" },
    { key = "levelUp",         atlas = "LevelUp-Icon-Arrow",                          size = {30, 34},   points = "UP" },
    { key = "characterSelect", atlas = "glues-characterSelect-icon-arrowDown",        size = {32, 32},   points = "DOWN" },
    { key = "corpseArrow",     atlas = "UI-HUD-Minimap-Arrow-Corpse",                 size = {29, 29},   points = "UP" },
    { key = "questPin",        atlas = "UI-QuestPoiImportant-QuestNumber-SuperTracked", size = {32, 36}, points = "DOWN" },
}
local pointRotations = {
    UP = 0,
    DOWN = 180,
    LEFT = -90,
    RIGHT = 90,
}

local maxIconSize = 14
local previewIconSize = 16

local targetIndicatorTextureByKey = {}
BBP.targetIndicatorTextures = {}
for _, entry in ipairs(targetIndicatorTextures) do
    if not entry.atlas or C_Texture.GetAtlasInfo(entry.atlas) then
        local degrees = pointRotations[entry.points] or 0
        local width, height = entry.size[1], entry.size[2]
        if degrees == 90 or degrees == -90 then
            width, height = height, width
        end
        local scale = math.min(1, maxIconSize / math.max(width, height))
        entry.rotation = math.rad(degrees)
        entry.width = width * scale
        entry.height = height * scale
        targetIndicatorTextureByKey[entry.key] = entry
        table.insert(BBP.targetIndicatorTextures, entry)
    end
end

function BBP.GetTargetIndicatorTexture()
    return targetIndicatorTextureByKey[BetterBlizzPlatesDB.targetIndicatorIcon]
        or targetIndicatorTextureByKey.default
        or BBP.targetIndicatorTextures[1]
end

local targetIndicatorNames
local function TargetIndicatorName(entry)
    if not targetIndicatorNames then
        targetIndicatorNames = {
            default = L["Default"],
            uiWorldMapArrow = L["Target_Icon_Map_Arrow"],
            adventures = L["Target_Icon_Adventures"],
            azerite = L["Target_Icon_Azerite"],
            bagsGreenArrow = L["Target_Icon_Green_Arrow"],
            shopArrow = L["Target_Icon_Shop_Arrow"],
            requiredArrow = L["Target_Icon_Required_Arrow"],
            offscreen = L["Target_Icon_Offscreen"],
            helpTip = L["Target_Icon_Help_Tip"],
            delveArrow = L["Target_Icon_Delve_Arrow"],
            levelUp = L["Target_Icon_Level_Up"],
            characterSelect = L["Target_Icon_Char_Select"],
            corpseArrow = L["Target_Icon_Corpse_Arrow"],
            questPin = L["Target_Icon_Quest_Pin"],
        }
    end
    return targetIndicatorNames[entry.key] or entry.key
end

function BBP.GetTargetIndicatorIconText(entry)
    local scale = previewIconSize / math.max(entry.size[1], entry.size[2])
    local w = math.floor(entry.size[1] * scale + 0.5)
    local h = math.floor(entry.size[2] * scale + 0.5)
    if entry.atlas then
        return "|A:"..entry.atlas..":"..h..":"..w.."|a "..TargetIndicatorName(entry)
    end
    return "|T"..entry.file..":"..h..":"..w.."|t "..TargetIndicatorName(entry)
end

local function ApplyTargetIndicatorTexture(texture, entry)
    if entry.atlas then
        texture:SetAtlas(entry.atlas)
    else
        texture:SetTexture(entry.file)
    end
    texture:SetSize(entry.width, entry.height)
end

local function ApplyTargetIndicatorColor(texture, config)
    if config.targetIndicatorRecolor then
        texture:SetDesaturated(true)
        texture:SetVertexColor(unpack(config.targetIndicatorRGB or {1, 1, 1}))
    else
        texture:SetDesaturated(false)
        texture:SetVertexColor(1, 1, 1)
    end
end

function BBP.GetIndicatorBarTexture(frame)
    local db = BetterBlizzPlatesDB
    local unit = frame.unit
    if db.targetIndicator and db.targetIndicatorChangeTexture and unit and UnitIsUnit(unit, "target") then
        return LSM:Fetch(LSM.MediaType.STATUSBAR, db.targetIndicatorTexture), "target"
    end
    local isFocus = db.focusTargetIndicator and db.focusTargetIndicatorChangeTexture and (db.focusTargetIndicatorTestMode or (unit and UnitIsUnit(unit, "focus")))
    if db.healerIndicator and db.healerIndicatorChangeTexture and frame.bbpHealerTextured and (db.healerIndicatorTextureOverFocus or not isFocus) then
        return LSM:Fetch(LSM.MediaType.STATUSBAR, db.healerIndicatorTexture), "healer"
    end
    if isFocus then
        return LSM:Fetch(LSM.MediaType.STATUSBAR, db.focusTargetIndicatorTexture), "focus"
    end
end

function BBP.ApplyIndicatorBarTexture(frame)
    local texture, source = BBP.GetIndicatorBarTexture(frame)
    local mask = frame.HealthBarsContainer and frame.HealthBarsContainer.healthBar and frame.HealthBarsContainer.healthBar.MaskTexture
    if texture then
        if mask and not BetterBlizzPlatesDB.classicRetailNameplates then
            frame.bbpMaskForceShow = true
            mask:Show()
        end
        frame.healthBar:SetStatusBarTexture(texture)
    else
        frame.bbpMaskForceShow = nil
        BBP.ApplyCustomTextureToNameplate(frame)
    end
    BBP.UpdateHealerBarOverlay(frame, source)
end

local function ShowsOnReaction(info, config)
    if info.isFriend then return config.targetIndicatorShowFriendly end
    return config.targetIndicatorShowEnemy
end

local function NameHidden(frame)
    if not frame.nameHidden then return false end
    if frame.classIndicatorHideName then return true end
    return not (BetterBlizzPlatesDB.hideNameShowTarget and UnitIsUnit(frame.unit, "target"))
end

local function TargetIndicatorWanted(frame, config, info)
    return not config.targetIndicatorHideIcon and not frame.isMurloc and ShowsOnReaction(info, config)
        and not (frame.targetIndicator.bbpOnName and NameHidden(frame))
end

function BBP.RefreshTargetIndicatorShown(frame)
    local indicator = frame.targetIndicator
    if not indicator or not BetterBlizzPlatesDB.targetIndicator or not frame.unit then return end
    local info = frame.BetterBlizzPlates.unitInfo
    if not info then return end
    local config = frame.BetterBlizzPlates.config
    local show = UnitIsUnit(frame.unit, "target") and TargetIndicatorWanted(frame, config, info)
    indicator:SetShown(show)
    if config.targetIndicatorDouble and frame.targetIndicatorMirror then
        frame.targetIndicatorMirror:SetShown(show)
    end
end

function BBP.PlaceTargetIndicator(frame)
    local config = frame.BetterBlizzPlates.config
    local indicator = frame.targetIndicator
    local onName = UsesNameAnchor(frame, config)
    if indicator.bbpOnName == onName then
        if onName then UpdateNameTextBox(frame) end
        return
    end
    indicator.bbpOnName = onName
    indicator:ClearAllPoints()
    indicator:SetPoint("CENTER", GetTargetIndicatorAnchor(frame, config.targetIndicatorAnchor, onName), config.targetIndicatorAnchor, config.targetIndicatorXPos + (onName and GetNamePad(config.targetIndicatorAnchor) or 0), config.targetIndicatorYPos)
    local mirror = frame.targetIndicatorMirror
    if config.targetIndicatorDouble and mirror then
        local mirrorAnchor = mirroredAnchors[config.targetIndicatorAnchor] or config.targetIndicatorAnchor
        local mirrorXPos, mirrorYPos = GetMirroredOffsets(config.targetIndicatorAnchor, mirrorAnchor, config.targetIndicatorXPos, config.targetIndicatorYPos)
        mirror:ClearAllPoints()
        mirror:SetPoint("CENTER", GetTargetIndicatorAnchor(frame, mirrorAnchor, onName), mirrorAnchor, mirrorXPos + (onName and GetNamePad(mirrorAnchor) or 0), mirrorYPos)
    end
end

-- Target Indicator
function BBP.TargetIndicator(frame)
    --if not frame or not frame.unit then return end
    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo or BBP.GetNameplateUnitInfo(frame)

    -- Initialize
    if not frame.targetIndicator then
        frame.targetIndicator = GetPlateOverlay(frame):CreateTexture(nil, "OVERLAY", nil, -1)
        frame.targetIndicator:Hide()
        frame.targetIndicator:SetDrawLayer("OVERLAY", 7)
        frame.targetIndicator:SetVertexColor(1,1,1)
    end

    if not config.targetIndicatorInitialized or BBP.needsUpdate then
        config.targetIndicatorAnchor = BetterBlizzPlatesDB.targetIndicatorAnchor
        config.targetIndicatorAnchorToName = BetterBlizzPlatesDB.targetIndicatorAnchorToName
        config.targetIndicatorXPos = BetterBlizzPlatesDB.targetIndicatorXPos
        config.targetIndicatorYPos = BetterBlizzPlatesDB.targetIndicatorYPos
        config.targetIndicatorScale = BetterBlizzPlatesDB.targetIndicatorScale

        config.targetIndicatorHideIcon = BetterBlizzPlatesDB.targetIndicatorHideIcon
        config.targetIndicatorShowEnemy = BetterBlizzPlatesDB.targetIndicatorShowEnemy
        config.targetIndicatorShowFriendly = BetterBlizzPlatesDB.targetIndicatorShowFriendly
        config.targetIndicatorColorNameplate = BetterBlizzPlatesDB.targetIndicatorColorNameplate
        config.targetIndicatorColorName = BetterBlizzPlatesDB.targetIndicatorColorName
        config.targetIndicatorDouble = BetterBlizzPlatesDB.targetIndicatorDouble
        config.targetIndicatorIcon = BBP.GetTargetIndicatorTexture()
        config.targetIndicatorRecolor = BetterBlizzPlatesDB.targetIndicatorRecolor
        config.targetIndicatorRGB = BetterBlizzPlatesDB.targetIndicatorRGB
        config.targetIndicatorRotation = GetRotationForAnchor(config.targetIndicatorAnchor) + config.targetIndicatorIcon.rotation
        config.targetIndicatorColorNameplateRGB = BetterBlizzPlatesDB.targetIndicatorColorNameplateRGB
        config.targetIndicatorChangeTexture = BetterBlizzPlatesDB.targetIndicatorChangeTexture
        if config.targetIndicatorChangeTexture then
            local targetIndicatorTexture = BetterBlizzPlatesDB.targetIndicatorTexture
            config.targetIndicatorTextureLSM = LSM:Fetch(LSM.MediaType.STATUSBAR, targetIndicatorTexture)
        end

        ApplyTargetIndicatorTexture(frame.targetIndicator, config.targetIndicatorIcon)
        ApplyTargetIndicatorColor(frame.targetIndicator, config)
        frame.targetIndicator.bbpOnName = nil
        frame.targetIndicator:SetScale( config.targetIndicatorScale)
        frame.targetIndicator:SetRotation(config.targetIndicatorRotation)

        if config.targetIndicatorDouble then
            if not frame.targetIndicatorMirror then
                frame.targetIndicatorMirror = GetPlateOverlay(frame):CreateTexture(nil, "OVERLAY", nil, -1)
                frame.targetIndicatorMirror:Hide()
                frame.targetIndicatorMirror:SetDrawLayer("OVERLAY", 7)
                frame.targetIndicatorMirror:SetVertexColor(1,1,1)
            end
            local mirrorAnchor = mirroredAnchors[config.targetIndicatorAnchor] or config.targetIndicatorAnchor
            ApplyTargetIndicatorTexture(frame.targetIndicatorMirror, config.targetIndicatorIcon)
            ApplyTargetIndicatorColor(frame.targetIndicatorMirror, config)
            frame.targetIndicatorMirror:SetScale(config.targetIndicatorScale)
            frame.targetIndicatorMirror:SetRotation(GetRotationForAnchor(mirrorAnchor) + config.targetIndicatorIcon.rotation)
        elseif frame.targetIndicatorMirror then
            frame.targetIndicatorMirror:Hide()
        end

        config.targetIndicatorInitialized = true
    end
    BBP.PlaceTargetIndicator(frame)

    if info and info.isSelf then
        BBP.ApplyCustomTextureToNameplate(frame)
        if frame.targetIndicator then
            frame.targetIndicator:Hide()
        end
        if frame.targetIndicatorMirror then
            frame.targetIndicatorMirror:Hide()
        end
        --return
    end

    -- Show or hide Target Indicator
    if UnitIsUnit(frame.unit, "target") then
        local showIcon = TargetIndicatorWanted(frame, config, info)
        frame.targetIndicator:SetShown(showIcon)
        if config.targetIndicatorDouble and frame.targetIndicatorMirror then
            frame.targetIndicatorMirror:SetShown(showIcon)
        end
        if config.targetIndicatorChangeTexture then
            BBP.ApplyIndicatorBarTexture(frame)
        end
        local shouldColorize = config.targetIndicatorColorNameplate or config.targetIndicatorColorName
        local color
        if shouldColorize then
            color = BetterBlizzPlatesDB.targetIndicatorColorNameplateRGB
        end
        if config.targetIndicatorColorNameplate then
            frame.healthBar:SetStatusBarColor(unpack(color))
        end
        if config.targetIndicatorColorName then
            frame.name:SetVertexColor(unpack(color))
        end
    else
        frame.targetIndicator:Hide()
        if frame.targetIndicatorMirror then
            frame.targetIndicatorMirror:Hide()
        end
        if config.targetIndicatorChangeTexture then
            BBP.ApplyIndicatorBarTexture(frame)
        end
    end
    BBP.FollowHealthName(frame)
end

-- Focus Target Indicator
function BBP.FocusTargetIndicator(frame)
    --if not frame or frame.unit then return end
    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo or BBP.GetNameplateUnitInfo(frame)

    if not config.focusTargetIndicatorInitialized or BBP.needsUpdate then
        config.focusTargetIndicatorTestMode = BetterBlizzPlatesDB.focusTargetIndicatorTestMode
        config.focusTargetIndicatorColorNameplateRGB = BetterBlizzPlatesDB.focusTargetIndicatorColorNameplateRGB

        config.focusTargetIndicatorInitialized = true
    end

    -- local textureName = BetterBlizzPlatesDB.customTexture
    -- local customTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)

    local changeTexture = BetterBlizzPlatesDB.focusTargetIndicatorChangeTexture
    local colorNp = BetterBlizzPlatesDB.focusTargetIndicatorColorNameplate
    local colorName = BetterBlizzPlatesDB.focusTargetIndicatorColorName

    -- if info.isSelf then
    --     BBP.ApplyCustomTextureToNameplate(frame)
    --     if frame.focusTargetIndicator then
    --         frame.focusTargetIndicator:Hide()
    --     end
    --     return
    -- end

    local anchorPoint = BetterBlizzPlatesDB.focusTargetIndicatorAnchor or "TOP"
    local xPos = BetterBlizzPlatesDB.focusTargetIndicatorXPos or 0
    local yPos = BetterBlizzPlatesDB.focusTargetIndicatorYPos or 0
    local dbScale = BetterBlizzPlatesDB.focusTargetIndicatorScale or 1
    --local useCustomTexture = BetterBlizzPlatesDB.useCustomTextureForBars

    -- Initialize
    if not frame.focusTargetIndicator then
        frame.focusTargetIndicator = frame.bbpOverlay:CreateTexture(nil, "OVERLAY")
        frame.focusTargetIndicator:SetSize(20, 20)
        frame.focusTargetIndicator:SetAtlas("Waypoint-MapPin-Untracked")
        frame.focusTargetIndicator:Hide()
        frame.focusTargetIndicator:SetDrawLayer("OVERLAY", 7)
        frame.focusTargetIndicator:SetVertexColor(1, 1, 1)
    end

    frame.focusTargetIndicator:SetPoint("CENTER", BBP.GetLevelSpanAnchor(frame, anchorPoint), anchorPoint, xPos, yPos)
    frame.focusTargetIndicator:SetScale(dbScale)

    -- Test mode
    if config.focusTargetIndicatorTestMode then
        frame.focusTargetIndicator:Show()
        BBP.ApplyIndicatorBarTexture(frame)
        if BetterBlizzPlatesDB.focusTargetIndicatorColorNameplate and not (BetterBlizzPlatesDB.focusTargetIndicatorColorNameplateNotPvP and BBP.isInPvP) then
            local color = BetterBlizzPlatesDB.focusTargetIndicatorColorNameplateRGB or {1, 1, 1}
            frame.healthBar:SetStatusBarColor(unpack(color))
        else
            BBP.CompactUnitFrame_UpdateHealthColor(frame)
        end
        return
    end

    if frame.unit and UnitIsUnit(frame.unit, "focus") then
        frame.focusTargetIndicator:Show()
        BBP.ApplyIndicatorBarTexture(frame)
        local shouldColorize = colorNp or colorName
        local color
        if shouldColorize then
            color = BetterBlizzPlatesDB.focusTargetIndicatorColorNameplateRGB
        end
        if colorNp and not (BetterBlizzPlatesDB.focusTargetIndicatorColorNameplateNotPvP and BBP.isInPvP) then
            frame.healthBar:SetStatusBarColor(unpack(color))
        end
        if colorName then
            frame.name:SetVertexColor(unpack(color))
        end
    else
        frame.focusTargetIndicator:Hide()
        if changeTexture then
            BBP.ApplyIndicatorBarTexture(frame)
        end
        if colorName then
            BBP.ClassColorAndScaleNames(frame)
        end
    end
    BBP.FollowHealthName(frame)
end

function BBP.ColorTargetNameplate(frame)
    local color = BetterBlizzPlatesDB.targetIndicatorColorNameplateRGB

    if frame == BBP.currentTargetNameplate then
        frame.healthBar:SetStatusBarColor(unpack(color))
    end
end

local nameplateResourceHooked
local nameplateResourceOnTarget
local nameplateShowSelf
local nameplateResourceUnderCastbar
local nameplateResourceUnderCastbarEventFrame

local classResourceYOffsets = {
    PALADIN = 4,
    DEATHKNIGHT = -3,
    MAGE = -4,
    MONK = -4,
    DRUID = -4,
    ROGUE = -4,
    WARLOCK = 0,
    EVOKER = -1,
    SHAMAN = 6,
    HUNTER = 6,
}

local classResourceXOffsets = {
    WARLOCK = -2,
}

local FOREVER_COMBO_NAMEPLATE_Y = 11

local classResourcePrdYOffsets = {
    SHAMAN = -1,
    HUNTER = -1,
    ROGUE = -1,
    DRUID = 1,
}
local playerClass = UnitClassBase("player")
local prdClassFrame = prdClassFrame or PersonalResourceDisplayFrame.classFrame

local function UsesComboTargetBar()
    return BBP.ComboPointTargetBarActive and BBP.ComboPointTargetBarActive() or false
end

local function ResolveClassFrame()
    if UsesComboTargetBar() then
        prdClassFrame = BBP.ComboPointBar
    else
        prdClassFrame = PersonalResourceDisplayFrame.classFrame
    end
    return prdClassFrame
end

local function BBFOwnsPrdResource()
    if not (BetterBlizzFramesDB and BetterBlizzFramesDB.prdResourceAdjust) then return false end
    return not UsesComboTargetBar()
end

local function RepositionClassFrame(point, relativeTo, relativePoint, xOfs, yOfs)
    if not ResolveClassFrame() then return end
    if prdClassFrame.bbpChanging  then return end

    if playerClass == "ROGUE" then
        local maxComboPoints = RogueComboPointBarFrame and RogueComboPointBarFrame.maxUsablePoints
        if maxComboPoints == 7 then
            xOfs = xOfs + 20
        elseif maxComboPoints == 6 then
            xOfs = xOfs + 10
        end
    end

    if prdClassFrame.bbpForeverComboBar then
        if not BBP.UpdateComboPointBarParent(relativeTo) then
            yOfs = yOfs + FOREVER_COMBO_NAMEPLATE_Y
        end
    end

    prdClassFrame.bbpChanging = true
    prdClassFrame:ClearAllPoints()
    PixelUtil.SetPoint(prdClassFrame, point, relativeTo, relativePoint, xOfs, yOfs)
    prdClassFrame.bbpChanging = false
end

local function GetPRDClassFrameAnchor(userYPos)
    local prd = PersonalResourceDisplayFrame
    local padding = prd:GetBarPadding()
    local yOffset = (prd.ClassFrameContainer and prd.ClassFrameContainer.yOffset) or 0
    local classOffset = classResourcePrdYOffsets[playerClass] or 0
    local y = yOffset - padding + (userYPos or 0) + classOffset + 10

    if prd.AlternatePowerBar:IsShown() then
        return "TOP", prd.AlternatePowerBar, "BOTTOM", y
    elseif not prd.hidePower then
        return "TOP", prd.PowerBar, "BOTTOM", y
    elseif not prd.hideHealth then
        return "TOP", prd.HealthBarsContainer, "BOTTOM", y
    else
        return "TOP", prd, "TOP", yOffset + (userYPos or 0) + classOffset
    end
end

if PersonalResourceDisplayFrame.UpdateAdditionalBarAnchors then
    hooksecurefunc(PersonalResourceDisplayFrame, "UpdateAdditionalBarAnchors", function()
        BBP.TargetResourceUpdater()
    end)
end


function BBP.UpdateNameplateResourcePositionForCasting(nameplate, bypass)
    if BBFOwnsPrdResource() then return end
    if not ResolveClassFrame() then return end

    local enabled = BetterBlizzPlatesDB.nameplateResourceOnTarget and (BetterBlizzPlatesDB.nameplateResourceOnTarget == "1" or BetterBlizzPlatesDB.nameplateResourceOnTarget == true)

    if not enabled then
        return
    end

    if nameplate and nameplate.UnitFrame and nameplate.driverFrame then
        local yOffset = BetterBlizzPlatesDB.nameplateResourceYPos
        local xPos = BetterBlizzPlatesDB.nameplateResourceXPos or 0
        local isCasting = UnitCastingInfo("target") or UnitChannelInfo("target")
        local classOffset = classResourceYOffsets[playerClass] or 0
        xPos = xPos + (classResourceXOffsets[playerClass] or 0)
        local castAnchor = nameplate.UnitFrame.castBar
        if BBP.UsesClassicCastbar() and nameplate.UnitFrame.CastBarsContainer then
            castAnchor = nameplate.UnitFrame.CastBarsContainer
        end

        -- Adjust position based on casting state and setting
        if bypass then
            RepositionClassFrame("TOP", BBP.GetLevelSpanAnchor(nameplate.UnitFrame, "BOTTOM"), "BOTTOM", xPos, yOffset + classOffset)
        elseif isCasting then
            RepositionClassFrame("TOP", castAnchor, "BOTTOM", xPos, yOffset + classOffset)
        else
            if not nameplate.UnitFrame.castBar:IsShown() then
                RepositionClassFrame("TOP", BBP.GetLevelSpanAnchor(nameplate.UnitFrame, "BOTTOM"), "BOTTOM", xPos, yOffset + classOffset)
            else
                RepositionClassFrame("TOP", castAnchor, "BOTTOM", xPos, yOffset + classOffset)
            end
        end
    end
end

function BBP.TargetResourceUpdater()
    if BetterBlizzPlatesDB.disablePrdMovement then return end
    if BBFOwnsPrdResource() then return end
    nameplateResourceOnTarget = (BetterBlizzPlatesDB.nameplateResourceOnTarget == "1" or BetterBlizzPlatesDB.nameplateResourceOnTarget == true)
    nameplateShowSelf = GetCVarBool("nameplateShowSelf") and not nameplateResourceOnTarget
    nameplateResourceUnderCastbar = BetterBlizzPlatesDB.nameplateResourceUnderCastbar and nameplateResourceOnTarget

    if UsesComboTargetBar() and not (BetterBlizzFramesDB and BetterBlizzFramesDB.prdResourceAdjust) then
        local blizzardBar = PersonalResourceDisplayFrame.classFrame
        if blizzardBar and not blizzardBar:IsForbidden() then
            blizzardBar:SetAlpha(1)
            BBP.HideResourceFrames()
        end
    end

    if not ResolveClassFrame() then return end
    -- Safe check this
    --prdClassFrame:SetScript("OnShow", function()end)

    if not nameplateResourceHooked then
        -- hooksecurefunc(prdClassFrame, "SetPoint", function(self)
        --     BBP.TargetResourceUpdater()
        -- end)
        nameplateResourceHooked = true
    end

    if nameplateResourceOnTarget then
        local nameplateForTarget = C_NamePlate.GetNamePlateForUnit("target")
        if nameplateForTarget then
            prdClassFrame:SetAlpha(1)
            local nameplateResourceScale = BetterBlizzPlatesDB.nameplateResourceScale or 1
            prdClassFrame:SetScale(nameplateResourceScale)

            if BetterBlizzPlatesDB.hideResourceOnFriend then
                if not UnitCanAttack(nameplateForTarget.UnitFrame.unit, "player") then
                    prdClassFrame:SetAlpha(0)
                    return
                else
                    prdClassFrame:SetAlpha(1)
                end
            end

            if BetterBlizzPlatesDB.changeResourceStrata then
                prdClassFrame:SetFrameStrata("DIALOG")
            end

            if nameplateResourceUnderCastbar then
                BBP.UpdateNameplateResourcePositionForCasting(nameplateForTarget)
            else
                RepositionClassFrame("BOTTOM", BBP.GetLevelSpanAnchor(nameplateForTarget.UnitFrame, "TOP"), "TOP", BetterBlizzPlatesDB.nameplateResourceXPos, BetterBlizzPlatesDB.nameplateResourceYPos + 30)
            end
        else
            if BetterBlizzPlatesDB.nameplateResourceOnTargetAndNoTargetOnSelf and not UsesComboTargetBar() then
                if PersonalResourceDisplayFrame then
                    local hideResource = BetterBlizzPlatesDB.hideResourceFrame
                    local nameplateResourceScale = BetterBlizzPlatesDB.nameplateResourceScale or 0.7
                    prdClassFrame:SetScale(nameplateResourceScale)

                    if BetterBlizzPlatesDB.changeResourceStrata then
                        prdClassFrame:SetFrameStrata("DIALOG")
                    end

                    prdClassFrame:SetAlpha(hideResource and 0 or 1)
                    local point, relativeTo, relativePoint, finalY = GetPRDClassFrameAnchor(BetterBlizzPlatesDB.nameplateResourceYPos)
                    RepositionClassFrame(point, relativeTo, relativePoint, BetterBlizzPlatesDB.nameplateResourceXPos or 0, finalY)
                else
                    prdClassFrame:SetAlpha(0)
                end
            else
                prdClassFrame:SetAlpha(0)
            end
        end
    elseif nameplateShowSelf then
        if PersonalResourceDisplayFrame then
            local hideResource = BetterBlizzPlatesDB.hideResourceFrame
            local nameplateResourceScale = BetterBlizzPlatesDB.nameplateResourceScale or 0.7
            prdClassFrame:SetScale(nameplateResourceScale)

            if BetterBlizzPlatesDB.changeResourceStrata then
                prdClassFrame:SetFrameStrata("DIALOG")
            end

            prdClassFrame:SetAlpha(hideResource and 0 or 1)
            local point, relativeTo, relativePoint, finalY = GetPRDClassFrameAnchor(BetterBlizzPlatesDB.nameplateResourceYPos)
            RepositionClassFrame(point, relativeTo, relativePoint, BetterBlizzPlatesDB.nameplateResourceXPos or 0, finalY)
        else
            prdClassFrame:SetAlpha(0)
        end
    else
        prdClassFrame:SetAlpha(0)
    end
end





-- Function to handle event registration and updates
function BBP.RegisterTargetCastingEvents()
    if BetterBlizzPlatesDB.disablePrdMovement then return end
    nameplateResourceUnderCastbar = BetterBlizzPlatesDB.nameplateResourceUnderCastbar
    nameplateResourceOnTarget = BetterBlizzPlatesDB.nameplateResourceOnTarget == "1" or BetterBlizzPlatesDB.nameplateResourceOnTarget == true

    if not nameplateResourceUnderCastbarEventFrame then
        nameplateResourceUnderCastbarEventFrame = CreateFrame("Frame")
    end

    -- Always unregister all events first to ensure a clean state
    nameplateResourceUnderCastbarEventFrame:UnregisterAllEvents()

    if nameplateResourceUnderCastbar and nameplateResourceOnTarget then
        -- Register events if both conditions are met
        nameplateResourceUnderCastbarEventFrame:RegisterUnitEvent("UNIT_SPELLCAST_START", "target")
        nameplateResourceUnderCastbarEventFrame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "target")
        nameplateResourceUnderCastbarEventFrame:RegisterUnitEvent("UNIT_SPELLCAST_EMPOWER_START", "target")
        nameplateResourceUnderCastbarEventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
        nameplateResourceUnderCastbarEventFrame:SetScript("OnEvent", function(_, event, unit)
            local nameplate = C_NamePlate.GetNamePlateForUnit("target")
            if nameplate then
                BBP.UpdateNameplateResourcePositionForCasting(nameplate)
            end
        end)
    else
        return
    end

    local nameplateForTarget = C_NamePlate.GetNamePlateForUnit("target")
    if not prdClassFrame then return end

    if nameplateForTarget then
        if nameplateResourceUnderCastbar then
            BBP.UpdateNameplateResourcePositionForCasting(nameplateForTarget)
        elseif nameplateResourceOnTarget then
            RepositionClassFrame("BOTTOM", BBP.GetLevelSpanAnchor(nameplateForTarget.UnitFrame, "TOP"), "TOP", BetterBlizzPlatesDB.nameplateResourceXPos, BetterBlizzPlatesDB.nameplateResourceYPos)
        end
    end
end


























function BBP.FadeAllButTargetNameplates()
    for _, namePlate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = namePlate.UnitFrame
        local config = frame.BetterBlizzPlates.config or BBP.InitializeNameplateSettings(frame)

        local unit = frame.unit
        local isPlayer = false--UnitIsUnit(unit, "player")
        local isTarget = UnitIsUnit(unit, "target")
        local isFocus = UnitIsUnit(unit, "focus")

        local shouldFade = true

        if isPlayer or (isTarget and not config.enableNpNonTargetAlpha) or (isFocus and config.enableNpNonFocusAlpha) then
            shouldFade = false
        end

        if shouldFade then
            frame:SetAlpha(config.fadeOutNPCsAlpha)
        else
            frame:SetAlpha(1)
        end
    end
end

function BBP.UnfadeAllNameplates()
    for _, namePlate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = namePlate.UnitFrame
        local config = frame.BetterBlizzPlates.config or BBP.InitializeNameplateSettings(frame)
        if not config.enableNpNonTargetAlpha then
            frame:SetAlpha(1)
        end
    end
end

local function NameplateTargetAlphaAllNps()
    for _, namePlate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = namePlate.UnitFrame
        BBP.NameplateTargetAlpha(frame)
    end
end

local PlayerTargetChanged = CreateFrame("Frame")
PlayerTargetChanged:RegisterEvent("PLAYER_TARGET_CHANGED")
PlayerTargetChanged:SetScript("OnEvent", function(self, event)
    local targetNameplate, frame = BBP.GetSafeNameplate("target")
    local db = BetterBlizzPlatesDB
    BBP.currentTargetNameplate = nil

    BBP.TargetResourceUpdater()

    -- LAST TARGET NAMEPLATE
    if BBP.previousTargetNameplate then
        local frame = BBP.previousTargetNameplate
        if frame.unit then
            local config = frame.BetterBlizzPlates.config
            local info = frame.BetterBlizzPlates.unitInfo
            frame.BetterBlizzPlates.unitInfo = BBP.GetNameplateUnitInfo(frame)

            if config.healthNumbers and config.healthNumbersTargetOnly then
                BBP.HealthNumbers(frame)
            end

            if db.changeNameplateBorderSize then
                BBP.ChangeHealthbarBorderSize(frame)
            end

            if frame.BBPmouseoverTex and db.keepNpShadowTargetHighlighted then
                frame.BBPmouseoverTex:SetVertexColor(0, 0, 0, 1)
            end

            -- if db.castbarAlwaysOnTop and db.enableCastbarCustomization then
            --     frame.castBar:SetParent(BBP.OverlayFrame)
            -- end

            -- info.isTarget = false
            -- info.wasTarget = true

            -- Reset nameplate color
            if config.totemIndicator or
            config.targetIndicatorColorNameplate or
            config.focusTargetIndicatorColorNameplate or
            config.auraColor or config.colorNPC then
                BBP.CompactUnitFrame_UpdateHealthColor(frame)
            end

            if config.classicNameplates then
                if config.changeNameplateBorderColor then
                    BBP.ColorNameplateBorder(frame)
                end
            end

            BBP.ColorPreMidnightBorder(frame)

            local selectedBorder = frame.HealthBarsContainer and frame.HealthBarsContainer.healthBar and frame.HealthBarsContainer.healthBar.selectedBorder
            if selectedBorder and not db.classicRetailNameplates and not config.classicNameplates then
                if config.changeNameplateBorderColor then
                    BBP.ColorNameplateBorder(frame)
                    BBP.ColorTargetHighlightBorder(frame)
                end
            end

            if db.friendlyHideHealthBar and not db.friendlyHideHealthBarOnTarget then
                BBP.HideFriendlyHealthbar(frame)
            end

            if config.targetIndicator then
                BBP.TargetIndicator(frame)
            end
            --if config.focusTargetIndicator then BBP.FocusTargetIndicator(frame, true) end
            if config.fadeOutNPC then
                BBP.FadeOutNPCs(frame)
                if config.fadeAllButTarget then
                    BBP.UnfadeAllNameplates()
                end
            end
            if config.hideNPC then BBP.HideNPCs(frame, BBP.previousTargetNameplate:GetParent()) end
            if config.partyPointer then BBP.PartyPointer(frame) end

            if config.classIndicator then
                if frame.classIndicator then
                    if (config.classIndicatorHighlight or config.classIndicatorHighlightColor) then
                        if frame.classIndicator and frame.classIndicator.highlightSelect then
                            frame.classIndicator.highlightSelect:Hide()
                            frame.classIndicator.border:Show()
                        end
                    end
                    if frame.classIndicator.border and frame.classIndicator.border.circle then
                        if frame.classIndicator.bg then
                            frame.classIndicator.bg:SetSize(36, 36)
                        end
                    end
                end
            end

            if db.friendlyHideHealthBar and not db.friendlyHideHealthBarOnTarget then
                BBP.HideFriendlyHealthbar(frame)
            end

            if config.petIndicatorHideSecondaryPets then
                BBP.PetIndicator(frame)
            end

            if db.friendlyHideOtherPets or frame.bbpHiddenOtherPet then
                BBP.HideOtherPet(frame)
            end

            if db.executeIndicator then
                if frame.executeIndicatorTexture then
                    frame.executeIndicatorTexture:SetColorTexture(0, 0, 0, 1)
                end

                if db.executeIndicatorTargetOnly or db.executeIndicatorInRangeColor then
                    BBP.ExecuteIndicator(frame)
                end
            end

            if db.hpEndLine then BBP.HpBarEndLine(frame) end

            BBP.ToggleNameplateAuras(frame)
            BBP.TargetNameplateAuraSize(frame)
        end

        BBP.previousTargetNameplate = nil
    end

    -- CURRENT TARGET NAMEPLATE
    if frame then
        BBP.currentTargetNameplate = frame
        local config = frame.BetterBlizzPlates.config
        --local info = frame.BetterBlizzPlates.unitInfo
        frame.BetterBlizzPlates.unitInfo = BBP.GetNameplateUnitInfo(frame)
        local info = frame.BetterBlizzPlates.unitInfo
        --if not info then return end

        -- info.isTarget = true
        -- info.wasTarget = nil
        --if not UnitIsUnit(frame.unit, "player") then

        if db.executeIndicator then
            if frame.executeIndicatorTexture then
                frame.executeIndicatorTexture:SetColorTexture(unpack(db.npBorderTargetColorRGB))
            end
            if db.executeIndicatorTargetOnly or db.executeIndicatorInRangeColor then
                BBP.ExecuteIndicator(frame)
            end
        end

        -- if db.castbarAlwaysOnTop and db.enableCastbarCustomization then
        --     frame.castBar:SetParent(BBP.OverlayFrameTarget)
        -- end

        if db.changeNameplateBorderSize then
            BBP.ChangeHealthbarBorderSize(frame)
        end

        if frame.BBPmouseoverTex and db.keepNpShadowTargetHighlighted then
            frame.BBPmouseoverTex:SetVertexColor(1, 1, 1, 1)
        end

        BBP.ToggleNameplateAuras(frame)
        BBP.TargetNameplateAuraSize(frame)
        if config.targetIndicator then BBP.TargetIndicator(frame) end

        if config.classicNameplates then
            if config.changeNameplateBorderColor then
                BBP.ColorNameplateBorder(frame)
            end
        end

        BBP.ColorPreMidnightBorder(frame)

        local selectedBorder = frame.HealthBarsContainer and frame.HealthBarsContainer.healthBar and frame.HealthBarsContainer.healthBar.selectedBorder
        if selectedBorder and not db.classicRetailNameplates and not config.classicNameplates then
            if config.changeNameplateBorderColor then
                BBP.ColorNameplateBorder(frame)
                BBP.ColorTargetHighlightBorder(frame)
            end
        end

        if config.fadeOutNPC then
            BBP.FadeOutNPCs(frame)
            if config.fadeAllButTarget then
                BBP.FadeAllButTargetNameplates()
            end
        end
        --if config.enableNpNonTargetAlpha then NameplateTargetAlphaAllNps() end

        if config.healthNumbers and config.healthNumbersTargetOnly then
            BBP.HealthNumbers(frame)
        end


        local alwaysHideFriendlyCastbar = db.alwaysHideFriendlyCastbar
        local alwaysHideEnemyCastbar = db.alwaysHideEnemyCastbar
        if alwaysHideFriendlyCastbar or alwaysHideEnemyCastbar or BBP.hideFriendlyCastbar then
            local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction("target")
            if ((alwaysHideFriendlyCastbar or BBP.hideFriendlyCastbar) and isFriend) or (alwaysHideEnemyCastbar and not isFriend) then
                local alwaysHideFriendlyCastbarShowTarget = db.alwaysHideFriendlyCastbarShowTarget
                local alwaysHideEnemyCastbarShowTarget = db.alwaysHideEnemyCastbarShowTarget
                if (alwaysHideFriendlyCastbarShowTarget and isFriend) or (alwaysHideEnemyCastbarShowTarget and not isFriend) then
                    local castBar = frame.castBar
                    if castBar.casting or castBar.channeling or castBar.reverseChanneling then
                        castBar:Show()
                    end
                end
            end
        end



        if config.hideNPC then BBP.HideNPCs(frame, targetNameplate) end
        if config.partyPointer then BBP.PartyPointer(frame) end

        if db.friendlyHideHealthBar and not db.friendlyHideHealthBarOnTarget then
            BBP.HideFriendlyHealthbar(frame)
        end

        if (config.classIndicator and (config.classIndicatorHighlight or config.classIndicatorHighlightColor)) then BBP.ClassIndicatorTargetHighlight(frame) end

        if config.showCastbarIfTarget then BBP.HideCastbar(frame, frame.unit) end

        if config.petIndicatorHideSecondaryPets then
            BBP.PetIndicator(frame)
        end

        if db.friendlyHideOtherPets or frame.bbpHiddenOtherPet then
            BBP.HideOtherPet(frame)
        end

        if db.hpEndLine then BBP.HpBarEndLine(frame) end

        BBP.previousTargetNameplate = frame
    end

    if db.enableNpNonTargetAlpha then NameplateTargetAlphaAllNps() end
end)


-- Event listener for Focus Target Indicator
local PlayerFocusChanged = CreateFrame("Frame")
PlayerFocusChanged:RegisterEvent("PLAYER_FOCUS_CHANGED")
PlayerFocusChanged:SetScript("OnEvent", function(self, event)
    local focusNameplate, frame = BBP.GetSafeNameplate("focus")
    local db = BetterBlizzPlatesDB
    BBP.currentFocusNameplate = nil

    -- PREVIOUS FOCUS NAMEPLATE
    if BBP.previousFocusNameplate then
        local frame = BBP.previousFocusNameplate
        local config = frame.BetterBlizzPlates.config
        --local info = frame.BetterBlizzPlates.unitInfo
        frame.BetterBlizzPlates.unitInfo = BBP.GetNameplateUnitInfo(frame)
        --local info = frame.BetterBlizzPlates.unitInfo
        -- info.isFocus = false
        -- info.wasFocus = true
        if config.focusTargetIndicator then
            BBP.FocusTargetIndicator(frame)
            --BBP.ApplyCustomTextureToNameplate(frame)
        end
        BBP.CompactUnitFrame_UpdateHealthColor(frame)

        if config.classicNameplates then
            if config.changeNameplateBorderColor then
                BBP.ColorNameplateBorder(frame)
            end
        end

        BBP.ColorPreMidnightBorder(frame)

        local selectedBorder = frame.HealthBarsContainer and frame.HealthBarsContainer.healthBar and frame.HealthBarsContainer.healthBar.selectedBorder
        if selectedBorder and not db.classicRetailNameplates and not config.classicNameplates then
            if config.changeNameplateBorderColor then
                BBP.ColorNameplateBorder(frame)
                BBP.ColorTargetHighlightBorder(frame)
            end
        end

        if BetterBlizzPlatesDB.executeIndicator and BetterBlizzPlatesDB.executeIndicatorInRangeColor then
            BBP.ExecuteIndicator(frame)
        end

        BBP.previousFocusNameplate = nil
    end

    -- CURRENT FOCUS NAMEPLATE
    if frame then
        BBP.currentFocusNameplate = frame
        local config = frame.BetterBlizzPlates.config
        frame.BetterBlizzPlates.unitInfo = BBP.GetNameplateUnitInfo(frame)

        if config.fadeOutNPC and config.fadeAllButTarget and BetterBlizzPlatesDB.enableNpNonFocusAlpha then
            BBP.FadeAllButTargetNameplates()
        end
        -- local info = frame.BetterBlizzPlates.unitInfo
        -- info.isFocus = true
        -- info.wasFocus = nil
        --local info = frame.BetterBlizzPlates.unitInfo
        if config.focusTargetIndicator then BBP.FocusTargetIndicator(frame) end
        if BetterBlizzPlatesDB.executeIndicator and BetterBlizzPlatesDB.executeIndicatorInRangeColor then
            BBP.ExecuteIndicator(frame)
        end

        if config.classicNameplates then
            if config.changeNameplateBorderColor then
                BBP.ColorNameplateBorder(frame)
            end
        end

        BBP.ColorPreMidnightBorder(frame)

        local selectedBorder = frame.HealthBarsContainer and frame.HealthBarsContainer.healthBar and frame.HealthBarsContainer.healthBar.selectedBorder
        if selectedBorder and not db.classicRetailNameplates and not config.classicNameplates then
            if config.changeNameplateBorderColor then
                BBP.ColorNameplateBorder(frame)
                BBP.ColorTargetHighlightBorder(frame)
            end
        end

        BBP.previousFocusNameplate = frame
    end
    if BetterBlizzPlatesDB.enableNpNonTargetAlpha and BetterBlizzPlatesDB.enableNpNonFocusAlpha then NameplateTargetAlphaAllNps() end
end)


