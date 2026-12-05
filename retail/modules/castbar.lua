local LSM = LibStub("LibSharedMedia-3.0")

local interruptSpells = {
    [1766]   = true, -- Kick (Rogue)
    [2139]   = true, -- Counterspell (Mage)
    [6552]   = true, -- Pummel (Warrior)
    [19647]  = true, -- Spell Lock (Warlock)
    [47528]  = true, -- Mind Freeze (Death Knight)
    [57994]  = true, -- Wind Shear (Shaman)
    --[91802]  = true, -- Shambling Rush (Death Knight)
    [96231]  = true, -- Rebuke (Paladin)
    [106839] = true, -- Skull Bash (Feral)
    [115781] = true, -- Optical Blast (Warlock)
    [116705] = true, -- Spear Hand Strike (Monk)
    [132409] = true, -- Spell Lock (Warlock)
    [119910] = true, -- Spell Lock (Warlock Pet)
    [89766]  = true, -- Axe Toss (Warlock Pet)
    [171138] = true, -- Shadow Lock (Warlock)
    [147362] = true, -- Countershot (Hunter)
    [183752] = true, -- Disrupt (Demon Hunter)
    [187707] = true, -- Muzzle (Hunter)
    [212619] = true, -- Call Felhunter (Warlock)
    --[231665] = true, -- Avengers Shield (Paladin)
    [351338] = true, -- Quell (Evoker)
    [97547]  = true, -- Solar Beam
    [78675]  = true, -- Solar Beam
    [15487]  = true, -- Silence
    --[47482]  = true, -- Leap (DK Transform)
}

-- Local variable to store the known interrupt spell ID
local playerKick = nil
local kickOnCooldown = false

-- Recheck interrupt spells when lock resummons/sacrifices pet
local petSummonSpells = {
    [30146]  = true, -- Summon Felguard (Demonology)
    [691]    = true, -- Summon Felhunter (for Spell Lock)
    [108503] = true, -- Grimoire of Sacrifice
}

local function GetInterruptSpell()
    for spellID, _ in pairs(interruptSpells) do
        if C_SpellBook.IsSpellInSpellBook(spellID, Enum.SpellBookSpellBank.Player, true) or (UnitExists("pet") and C_SpellBook.IsSpellInSpellBook(spellID, Enum.SpellBookSpellBank.Pet, true)) then
            return spellID
        end
    end
    return nil
end
BBP.GetInterruptSpell = GetInterruptSpell

function BBP.UpdateCastbarInterruptStatus()
    if not (BetterBlizzPlatesDB.castBarRecolorInterrupt and BetterBlizzPlatesDB.enableCastbarCustomization) then return end
    for _, namePlate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = namePlate.UnitFrame
        if frame and frame.castBar and frame.castBar:IsShown() then
            BBP.CustomizeCastbar(frame, frame.unit)
        end
    end
end

BBP.interruptIcon = CreateFrame("Frame")
BBP.interruptIcon.cooldown = CreateFrame("Cooldown", nil, BBP.interruptIcon, "CooldownFrameTemplate")
BBP.interruptIcon.cooldown:SetMinimumCountdownDuration(0)
BBP.interruptIcon.cooldown:HookScript("OnCooldownDone", function()
    kickOnCooldown = false
    BBP.interruptReady = true
    BBP.UpdateCastbarInterruptStatus()
end)

local function UpdateInterruptTracking()
    if not playerKick then
        playerKick = GetInterruptSpell()
    end
    if playerKick then
        if kickOnCooldown and not C_Spell.GetSpellCooldown(playerKick).isActive then
            kickOnCooldown = false
        end
        if kickOnCooldown then
            BBP.interruptIcon.cooldown:SetCooldownFromDurationObject(C_Spell.GetSpellCooldownDuration(playerKick, true))
        else
            BBP.interruptIcon.cooldown:Clear()
        end
        BBP.interruptReady = not kickOnCooldown
    else
        BBP.interruptReady = nil
    end
end

local UnitCastingInfo = UnitCastingInfo
local UnitChannelInfo = UnitChannelInfo
local UnitIsFriend = UnitIsFriend
local UnitIsPlayer = UnitIsPlayer
local UnitIsUnit = UnitIsUnit
local UnitName = UnitName
local UnitReaction = UnitReaction

local useCustomCastbarTextureHooked = false
local classicFrames

local interruptedText = SPELL_FAILED_INTERRUPTED

local function BarHasCast(castBar)
    return castBar.casting or castBar.channeling or castBar.reverseChanneling
end

local CastStopEvents = {
    UNIT_SPELLCAST_STOP             = true,
    UNIT_SPELLCAST_CHANNEL_STOP     = true,
    UNIT_SPELLCAST_INTERRUPTED      = true,
    UNIT_SPELLCAST_EMPOWER_STOP     = true,
}

local CastStartEvents = {
    UNIT_SPELLCAST_START            = true,
    UNIT_SPELLCAST_CHANNEL_START    = true,
    UNIT_SPELLCAST_EMPOWER_START    = true,
}

local function OnPetEvent(self, event, unit, _, spellID)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if not petSummonSpells[spellID] then return end
    end
    if BetterBlizzPlatesDB.castBarRecolorInterrupt and BetterBlizzPlatesDB.enableCastbarCustomization then
        C_Timer.After(0.1, function()
            playerKick = GetInterruptSpell()
            UpdateInterruptTracking()
            BBP.UpdateCastbarInterruptStatus()
        end)
    end
end

local interruptSpellUpdate = CreateFrame("Frame")
interruptSpellUpdate:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
interruptSpellUpdate:RegisterEvent("TRAIT_CONFIG_UPDATED")
interruptSpellUpdate:RegisterEvent("PLAYER_TALENT_UPDATE")
interruptSpellUpdate:SetScript("OnEvent", OnPetEvent)

local cooldownFrame = CreateFrame("Frame")
cooldownFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
cooldownFrame:RegisterEvent("SPELL_UPDATE_USABLE")
cooldownFrame:SetScript("OnEvent", function(self, event, spellID, baseSpellID)
    if event == "SPELL_UPDATE_COOLDOWN" then
        if not playerKick or (spellID ~= playerKick and baseSpellID ~= playerKick) then return end
        local info = C_Spell.GetSpellCooldown(playerKick)
        if info.isActive and not info.isOnGCD then
            kickOnCooldown = true
        end
        UpdateInterruptTracking()
        BBP.UpdateCastbarInterruptStatus()
    else
        local oldInterruptStatus = BBP.interruptReady
        UpdateInterruptTracking()
        if oldInterruptStatus ~= BBP.interruptReady then
            BBP.UpdateCastbarInterruptStatus()
        end
    end
end)

C_Timer.After(1, function()
    playerKick = GetInterruptSpell()
    if playerKick then
        UpdateInterruptTracking()
    end
end)

function BBP.UpdateCastbarTextPosition(castBar)
    local db = BetterBlizzPlatesDB
    local frame = castBar:GetParent():GetParent()
    local castBarTextJustify = db.castBarTextJustify or "CENTER"
    local span = db.castBarTextOffsetIcon and castBar.bbpTextSpan or castBar
    castBar.Text:ClearAllPoints()
    if db.moveCastBarText then
        local width = 0
        if not db.castBarFullTextWidth then
            local barWidth = span:GetWidth()
            if issecretvalue(barWidth) then
                barWidth = span.lastKnownWidth or (span == castBar and frame.lastKnownCastbarWidth)
            else
                span.lastKnownWidth = barWidth
            end
            width = barWidth or 0
        end
        castBar.Text:SetWidth(width)
        castBar.Text:SetPoint(db.castBarTextAnchor or "CENTER", span, db.castBarTextRelativeAnchor or "CENTER", BBP.CastbarSetting(frame, "castBarTextXPos") or 0, BBP.CastbarSetting(frame, "castBarTextYPos") or 0)
    elseif db.castBarFullTextWidth then
        castBar.Text:SetWidth(0)
        castBar.Text:SetPoint("TOPLEFT", span, "TOPLEFT", -70, 0)
        castBar.Text:SetPoint("BOTTOMRIGHT", span, "BOTTOMRIGHT", 70, 0)
    else
        castBar.Text:SetWidth(0)
        castBar.Text:SetPoint("TOPLEFT", span, "TOPLEFT", castBarTextJustify == "LEFT" and 4 or -2, 0)
        castBar.Text:SetPoint("BOTTOMRIGHT", span, "BOTTOMRIGHT", castBarTextJustify == "RIGHT" and -4 or 2, 0)
    end
    castBar.Text:SetJustifyH(castBarTextJustify)
    castBar.Text:SetWordWrap(db.castBarFullTextWidth and true or false)

    local targetName = castBar.CastTargetNameText
    if targetName and not castBar.classicStyleCastBar then
        if db.castTargetNameNoTruncate then
            targetName:ClearAllPoints()
            targetName:SetPoint("RIGHT", castBar, "RIGHT", -4, 0)
            castBar.bbpTargetNameMoved = true
        elseif castBar.bbpTargetNameMoved then
            targetName:ClearAllPoints()
            targetName:SetPoint("LEFT", castBar.Text, "RIGHT", 2, 0)
            targetName:SetPoint("RIGHT", castBar, "RIGHT", -4, 0)
            castBar.bbpTargetNameMoved = nil
        end
    end
end

function BBP.UpdateCastbarTextStyle(castBar)
    local db = BetterBlizzPlatesDB
    BBP.UpdateCastbarTextPosition(castBar)
    castBar.Text:SetScale(BBP.CastbarSetting(castBar:GetParent():GetParent(), "castBarTextScale") or 1)
    if db.useCustomFont then
        BBP.SetFontBasedOnOption(castBar.Text, 12, "OUTLINE")
    else
        castBar.Text:SetFont(castBar.Text:GetFont(), 12, "OUTLINE, SLUG")
    end
end

function BBP.UpdateAllCastbarTextPositions()
    if not BetterBlizzPlatesDB.enableCastbarCustomization then return end
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        if frame and not frame:IsForbidden() and frame.castBar and frame.unit ~= "player" then
            BBP.UpdateCastbarTextPosition(frame.castBar)
        end
    end
end

function BBP.UpdateCastbarBorderShieldTexture(castBar)
    local db = BetterBlizzPlatesDB
    if db.hideCastbarBorderShield then
        castBar.BorderShield:SetTexture(nil)
    elseif db.castBarDragonflightShield then
        castBar.BorderShield:SetTexture(nil)
        castBar.BorderShield:SetAtlas("ui-castingbar-shield")
    else
        castBar.BorderShield:SetAtlas("nameplates-InterruptShield")
    end
end

local castbarStyleHooked
function BBP.HookCastbarStyleAndAnchoring()
    if castbarStyleHooked then return end
    if not BetterBlizzPlatesDB.enableCastbarCustomization then return end
    if not NamePlateCastingBarMixin then return end
    castbarStyleHooked = true

    hooksecurefunc(NamePlateCastingBarMixin, "ApplyStyleAndAnchoring", function(self)
        if self:IsForbidden() then return end
        if not BetterBlizzPlatesDB.enableCastbarCustomization then return end
        local container = self:GetParent()
        local frame = container and container:GetParent()
        if frame and frame.unit == "player" then return end
        BBP.UpdateCastbarTextPosition(self)
        BBP.UpdateCastbarBorderShieldTexture(self)
    end)
end

-- Cast emphasis
local CASTBAR_GREY = {0.7, 0.7, 0.7, 1}
local CASTBAR_RED_COLOR = CreateColor(1, 0, 0, 1)
local CASTBAR_WHITE_COLOR = CreateColor(1, 1, 1, 1)

function BBP.UpdateCastbarNonIntOverlay(castBar, notInterruptible, active)
    local db = BetterBlizzPlatesDB
    local nonIntTexture = db.useCustomCastbarTexture and db.customCastbarNonInterruptibleTexture ~= db.customCastbarTexture
        and LSM:Fetch(LSM.MediaType.STATUSBAR, db.customCastbarNonInterruptibleTexture)
    if nonIntTexture then
        if not castBar.bbpNonIntOverlay then
            castBar.bbpNonIntOverlay = castBar:CreateTexture(nil, "ARTWORK", nil, 1)
            castBar.bbpNonIntOverlay:SetAllPoints(castBar)
            castBar.bbpNonIntMask = castBar:CreateMaskTexture()
            castBar.bbpNonIntMask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            castBar.bbpNonIntOverlay:AddMaskTexture(castBar.bbpNonIntMask)
        end
        local overlay = castBar.bbpNonIntOverlay
        castBar.bbpNonIntMask:SetAllPoints(castBar:GetStatusBarTexture())
        overlay:SetTexture(nonIntTexture)
        overlay:SetDesaturated(true)
        overlay:SetVertexColor(unpack(db.castBarRecolor and db.castBarNoninterruptibleColor or CASTBAR_GREY))
        if notInterruptible ~= nil and active then
            overlay:SetAlphaFromBoolean(notInterruptible, 1, 0)
        else
            overlay:SetAlpha(0)
        end
    elseif castBar.bbpNonIntOverlay then
        castBar.bbpNonIntOverlay:SetAlpha(0)
    end
end

local function IsKickNotReady(unit)
    return BetterBlizzPlatesDB.castBarRecolorInterrupt and BBP.interruptReady == false and UnitCanAttack("player", unit)
end

local function ApplyKickNotReadyColor(castBar)
    local db = BetterBlizzPlatesDB
    local castBarTexture = castBar:GetStatusBarTexture()
    local notInterruptible = castBar.bbpNotInterruptible
    local notReadyColor = CreateColor(unpack(db.castBarNoInterruptColor or CASTBAR_GREY))
    local nonIntColor = CASTBAR_WHITE_COLOR
    if db.castBarRecolor or db.useCustomCastbarTexture then
        castBarTexture:SetDesaturated(true)
        nonIntColor = CreateColor(unpack(db.castBarRecolor and db.castBarNoninterruptibleColor or CASTBAR_GREY))
    end
    if notInterruptible ~= nil then
        castBarTexture:SetVertexColorFromBoolean(notInterruptible, nonIntColor, notReadyColor)
    else
        castBarTexture:SetVertexColor(notReadyColor:GetRGBA())
    end
end

function BBP.KeepKickColor(castBar)
    local unit = castBar.unit
    if not unit or unit == "player" or not BetterBlizzPlatesDB.enableCastbarCustomization then return end
    if castBar.stoppedCast and not castBar.bbpChannelDone then return end
    if IsKickNotReady(unit) then
        ApplyKickNotReadyColor(castBar)
    end
end

function BBP.CustomizeCastbar(frame, unitToken, event)
    local db = BetterBlizzPlatesDB
    local enableCastbarCustomization = db.enableCastbarCustomization
    if not enableCastbarCustomization then return end
    if unitToken == "player" then return end

    local castBar = frame.castBar
    if not castBar then return end
    if castBar:IsForbidden() then return end

    -- if frame.ogParent then
    --     frame:SetParent(frame.ogParent)
    --     frame.ogParent = nil
    -- end

    local showCastBarIconWhenNoninterruptible = db.showCastBarIconWhenNoninterruptible
    local castBarIconScale = BBP.CastbarSetting(frame, "castBarIconScale")
    --local borderShieldSize = showCastBarIconWhenNoninterruptible and (castBarIconScale + 0.45) or castBarIconScale
    local castBarTexture = castBar:GetStatusBarTexture()
    local castBarRecolor = db.castBarRecolor
    local castBarHeight = BBP.CastbarSetting(frame, "castBarHeight")
    local castBarTextScale = BBP.CastbarSetting(frame, "castBarTextScale")
    local castBarCastColor = db.castBarCastColor
    local castBarNonInterruptibleColor = db.castBarNoninterruptibleColor
    local castBarChanneledColor = db.castBarChanneledColor
    local useCustomCastbarTexture = db.useCustomCastbarTexture
    local hideCastbarText = db.hideCastbarText
    local hideCastbarIcon = db.hideCastbarIcon
    local castBarIconPixelBorder = db.castBarIconPixelBorder
    local castBarPixelBorder = db.castBarPixelBorder
    local isAttackable = UnitCanAttack("player", unitToken)
    local kickNotReady = IsKickNotReady(unitToken)

    if not castBarRecolor then
        if castBarTexture then
            castBarTexture:SetDesaturated(false)
        end
    end

    if event == "UNIT_SPELLCAST_CHANNEL_START" or event == "UNIT_SPELLCAST_START" then
        if not classicFrames then
            castBar:SetStatusBarColor(1,1,1)
        end
    end

    local spellName, spellID, notInterruptible, empoweredCast
    local casting, channeling
    local _

    if frame.castbarEmphasisActive then
        BBP.CompactUnitFrame_UpdateHealthColor(frame)
        castBar:SetHeight(castBarHeight)
        frame.CastBarsContainer:SetHeight(castBarHeight)
        castBar.Icon:SetScale(castBarIconScale)
        if frame.castBarIconFrame then
            frame.castBarIconFrame:SetScale(BBP.GetCastIconScale(frame))
        end
        castBar.Spark:SetSize(4, castBarHeight + 5)
        castBar.Text:SetScale(castBarTextScale)
        --castBar.BorderShield:SetScale(borderShieldSize)
        --frame:GetParent():SetParent(WorldFrame)
        frame.castbarEmphasisActive = false
        frame.emphasizedCast = nil
    end

    if castBar.emphasisColored then
        castBar.emphasisColored = nil
        if castBarTexture then
            castBarTexture:SetDesaturated(false)
        end
        castBar:SetStatusBarColor(1,1,1)
    end

    if castBarPixelBorder then
        BBP.SetupBorderOnFrame(castBar)
        if castBar.bbpBorderColor then
            BBP.ApplyCastbarBorderColor(castBar)
        end
        if not BBP.UsesClassicCastbar() then
            frame.castBar.CastTargetIndicator:SetParent(frame.castBar.borders)
            frame.castBar.CastTargetIndicator:SetDrawLayer("OVERLAY", 6)
        end
        castBar.ImportantCastIndicator:SetParent(frame.castBar.borders)
        --castBar.ImportantCastFlashAnim:SetParent(frame.castBar.borders)
    end
    if castBarIconPixelBorder then
        if not castBar.adjustedIcon then
            BBP.SetupMidnightCastbarIcon(frame)
            frame.castBarIconFrame.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            BBP.SetupBorderOnFrame(frame.castBarIconFrame.Icon)
            castBar.bbpIconBorder = frame.castBarIconFrame.Icon
            if castBar.bbpBorderColor then
                BBP.ApplyCastbarBorderColor(castBar)
            end
            frame.castBarIconFrame.Icon:HookScript("OnShow", function()
                frame.castBarIconFrame.Icon.borders:SetAlpha(1)
            end)
            frame.castBarIconFrame.Icon:HookScript("OnHide", function()
                frame.castBarIconFrame.Icon.borders:SetAlpha(0)
            end)

            hooksecurefunc(frame.castBar.Icon, "Hide", function(self)
                if frame:IsForbidden() then return end
                frame.castBarIconFrame.Icon:Hide()
                frame.castBarIconFrame.Icon.borders:SetAlpha(0)
            end)

            hooksecurefunc(frame.castBar.BorderShield, "SetShown", function(self, shown)
                if frame:IsForbidden() then return end
                if BBP.UsesClassicCastbar() then
                    frame.castBarIconFrame.Icon.borders:SetAlpha(1)
                    return
                end
                frame.castBarIconFrame.Icon.borders:SetAlphaFromBoolean(shown, 0, 1)
            end)
            castBar.adjustedIcon = true
        end
    end

    BBP.UpdateCastbarTextPosition(castBar)

    if castBar.casting then
        _, _, _, _, _, _, _, notInterruptible = UnitCastingInfo(unitToken)
        casting = true
        if castBarRecolor then
            if castBarTexture then
                if notInterruptible ~= nil then
                    castBarTexture:SetDesaturated(true)
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        CreateColor(unpack(castBarNonInterruptibleColor)),
                        CreateColor(unpack(castBarCastColor))
                    )
                else
                    castBarTexture:SetDesaturated(false)
                    castBarTexture:SetVertexColor(unpack(castBarCastColor))
                end
            end
        end
    elseif castBar.channeling then
        _, _, _, _, _, _, notInterruptible = UnitChannelInfo(unitToken)
        if empoweredCast then
            casting = true
            channeling= false
        else
            casting = false
            channeling = true
        end
        if castBarRecolor then
            if castBarTexture then
                if notInterruptible ~= nil then
                    castBarTexture:SetDesaturated(true)
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        CreateColor(unpack(castBarNonInterruptibleColor)),
                        CreateColor(unpack(castBarChanneledColor))
                    )
                else
                    castBarTexture:SetDesaturated(false)
                    castBarTexture:SetVertexColor(unpack(castBarChanneledColor))
                end
            end
        end
    end

    if notInterruptible ~= nil then
        castBar.bbpNotInterruptible = notInterruptible
    end

    if useCustomCastbarTexture then
        local textureName = BetterBlizzPlatesDB.customCastbarTexture
        local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
        castBar:SetStatusBarTexture(texturePath)
        if castBarTexture then
            castBarTexture:SetDesaturated(true)
        end
    end

    if db.useCustomCastbarBGTexture then
        local bgTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, db.customCastbarBGTexture)
        local bgColor = db.castBarBackgroundColor
        castBar.Background:SetDesaturated(true)
        castBar.Background:SetTexture(bgTexture)
        castBar.Background:SetAllPoints(castBar)
        if db.redBgCastColor then
            if notInterruptible ~= nil then
                castBar.Background:SetVertexColorFromBoolean(
                    notInterruptible,
                    CASTBAR_RED_COLOR,
                    CreateColor(unpack(bgColor))
                )
            else
                castBar.Background:SetVertexColor(1, 0, 0, 1)
            end
        else
            castBar.Background:SetVertexColor(unpack(bgColor))
        end
    end

    if castBarRecolor or useCustomCastbarTexture then
        if castBarTexture then
            castBarTexture:SetDesaturated(true)
            if kickNotReady then
                ApplyKickNotReadyColor(castBar)
            elseif castBar.channeling then
                if notInterruptible ~= nil then
                    local unIntColor = castBarRecolor and castBarNonInterruptibleColor or CASTBAR_GREY
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        CreateColor(unpack(unIntColor)),
                        CreateColor(unpack(castBarChanneledColor))
                    )
                else
                    castBarTexture:SetVertexColor(unpack(castBarChanneledColor))
                end
            elseif castBar.casting then
                if notInterruptible ~= nil then
                    local unIntColor = castBarRecolor and castBarNonInterruptibleColor or CASTBAR_GREY
                    castBarTexture:SetVertexColorFromBoolean(
                        notInterruptible,
                        CreateColor(unpack(unIntColor)),
                        CreateColor(unpack(castBarCastColor))
                    )
                else
                    castBarTexture:SetVertexColor(unpack(castBarCastColor))
                end
            else
                castBarTexture:SetVertexColor(unpack(castBarCastColor))
            end
        end
        if castBar.stoppedCast and not (castBar.casting or castBar.channeling) and not (kickNotReady and castBar.bbpChannelDone) then
            castBarTexture:SetDesaturated(false)
            castBar:SetStatusBarColor(1, 0, 0, 1)
        end
    else
        if castBarTexture then
            if kickNotReady then
                ApplyKickNotReadyColor(castBar)
            else
                castBarTexture:SetVertexColor(1,1,1)
            end
        end
        if castBar.stoppedCast and not (castBar.casting or castBar.channeling) and not (kickNotReady and castBar.bbpChannelDone) then
            if castBarTexture then
                castBarTexture:SetDesaturated(false)
            end
            castBar:SetStatusBarColor(1, 1, 1, 1)
        end
    end

    BBP.UpdateCastbarNonIntOverlay(castBar, notInterruptible, castBar.casting or castBar.channeling)
    BBP.UpdateKickSoon(castBar, kickNotReady and (castBar.casting or castBar.channeling), notInterruptible)

    local useCustomFont = BetterBlizzPlatesDB.useCustomFont
    if useCustomFont then
        BBP.SetFontBasedOnOption(castBar.Text, 12, "OUTLINE")
    else
        local f = castBar.Text:GetFont()
        castBar.Text:SetFont(f, 12, "OUTLINE, SLUG")
    end

    local hideText
    if hideCastbarText then
        if not UnitIsPlayer(unitToken) then
            hideText = db.hideCastbarTextNpcs
        elseif isAttackable then
            hideText = db.hideCastbarTextEnemies
        else
            hideText = db.hideCastbarTextFriendly
        end
        if hideText and not db.hideCastbarTextInt and (castBar.wasKicked or event == "UNIT_SPELLCAST_INTERRUPTED") then
            hideText = false
        end
    end
    castBar.Text:SetAlpha(hideText and 0 or 1)


    if db.hideNameDuringCast then
        if (casting or channeling) then
            frame.castHiddenName = true
            -- frame.name:SetText("")
            frame.name:SetAlpha(0)
            if frame.specNameText then
                -- frame.specNameText:SetText("")
                frame.specNameText:SetAlpha(0)
            end
        end

        if not castBar.hideNameWhileCasting then
            hooksecurefunc(castBar, "Hide", function(self)
                if frame:IsForbidden() or not self.unit then return end
                if frame.castHiddenName then
                    frame.castHiddenName = nil
                    -- CompactUnitFrame_UpdateName(frame)
                    frame.name:SetAlpha(1)
                    if frame.specNameText then
                        frame.specNameText:SetAlpha(1)
                    end

                    BBP.ConsolidatedUpdateName(frame)
                end
            end)
            castBar.hideNameWhileCasting = true
        end

    end

    BBP.UpdateCastbarBorderShieldTexture(castBar)

    castBar.Icon:SetScale(castBarIconScale)
    if frame.castBarIconFrame then
        frame.castBarIconFrame:SetScale(BBP.GetCastIconScale(frame))
    end
    --castBar.BorderShield:SetScale(borderShieldSize)
    castBar:SetHeight(castBarHeight)
    BBP.CreateCastbarContainer(frame)
    frame.CastBarsContainer:SetHeight(castBarHeight)
    castBar.Spark:SetSize(4, castBarHeight) --4 width, 5 height original
    castBar.Text:SetScale(castBarTextScale)

    if not hideCastbarIcon then
        if showCastBarIconWhenNoninterruptible and (casting or channeling) then
            castBar.BorderShield:SetDrawLayer("OVERLAY", 1)
            castBar.Icon:Show()
            if notInterruptible ~= nil then
                castBar.Icon:SetAlphaFromBoolean(notInterruptible, 1, 0)
            else
                castBar.Icon:SetAlpha(1)
            end
            castBar.Icon:SetDrawLayer("OVERLAY", 2)
        else
            if (casting or channeling) then
                if notInterruptible ~= nil and not BBP.UsesClassicCastbar() then
                    castBar.Icon:SetAlphaFromBoolean(notInterruptible, 0, 1)
                    if frame.castBarIconFrame then
                        frame.castBarIconFrame.Icon:SetAlphaFromBoolean(notInterruptible, 0, 1)
                        if frame.castBarIconFrame.Icon.borders then
                            frame.castBarIconFrame.Icon.borders:SetAlphaFromBoolean(notInterruptible, 0, 1)
                        end
                    end
                else
                    castBar.Icon:Show() --attempt to fix icon randomly not showing (blizz bug)
                    castBar.Icon:SetAlpha(1)
                    if frame.castBarIconFrame then
                        frame.castBarIconFrame.Icon:SetAlpha(1)
                        if frame.castBarIconFrame.Icon.borders then
                            frame.castBarIconFrame.Icon.borders:SetAlpha(1)
                        end
                    end
                end
            elseif not castBar:IsVisible() then
                castBar.Icon:Hide()
            end
        end
    else
        castBar.Icon:Hide()
        castBar.Icon:SetAlpha(0)
    end

    if castBar.oldParent then
        castBar:SetParent(castBar.oldParent)
        castBar:SetFrameStrata("MEDIUM")
        castBar.oldParent = nil
    end
end


-- Hide npcs from list
function BBP.HideCastbar(frame, unitToken)
    if not frame.castBar then return end
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or BBP.InitializeNameplateSettings(frame)
    local info = frame.BetterBlizzPlates.unitInfo or BBP.GetNameplateUnitInfo(frame)

    if not config.showCastbarIfTarget or BBP.needsUpdate then
        config.showCastbarIfTarget = BetterBlizzPlatesDB.showCastbarIfTarget
        config.hideCastbarWhitelistOn = BetterBlizzPlatesDB.hideCastbarWhitelistOn
        config.onlyShowInterruptableCasts = BetterBlizzPlatesDB.onlyShowInterruptableCasts
        config.hideNpcCastbar = BetterBlizzPlatesDB.hideNpcCastbar
        config.hideCastbarFriendly = BetterBlizzPlatesDB.hideCastbarFriendly
        config.hideCastbarEnemy = BetterBlizzPlatesDB.hideCastbarEnemy
    end

    local castBar = frame.castBar
    local spellName, spellID, notInterruptible, npcID, npcName
    local _

    if UnitCastingInfo(unitToken) then
        spellName, _, _, _, _, _, _, notInterruptible, spellID = UnitCastingInfo(unitToken)
    elseif UnitChannelInfo(unitToken) then
        spellName, _, _, _, _, _, notInterruptible, spellID = UnitChannelInfo(unitToken)
    end

    local isCasting = spellName

    local unitGUID = UnitGUID(unitToken)
    if unitGUID then
        npcID = select(6, strsplit("-", unitGUID))
        npcName = info and info.name
    end

    if config.showCastbarIfTarget and info and info.isTarget then
        -- castBar:Show()
        return
    end

    if config.onlyShowInterruptableCasts then
        if notInterruptible then
            castBar:Hide()
            return
        end
    end

    if (config.hideCastbarFriendly and info and info.isFriend) or (config.hideCastbarEnemy and info and not info.isFriend) then
        local hideCastbar = true
        if config.hideCastbarWhitelistOn then
            -- Whitelist logic
            local inWhitelist = false
            local hideCastbarWhitelist = BetterBlizzPlatesDB.hideCastbarWhitelist
            for _, entry in ipairs(hideCastbarWhitelist) do
                if (entry.name and spellName and strlower(entry.name) == strlower(spellName)) or
                    (entry.id and spellID and entry.id == spellID) or
                    (entry.id and npcID and entry.id == tonumber(npcID)) or
                    (entry.name and npcName and strlower(entry.name) == strlower(npcName)) then
                    inWhitelist = true
                    break
                end
            end

            if inWhitelist and isCasting then
                hideCastbar = false
            end
        end
        if hideCastbar then
            castBar:Hide()
            return
        end
    end

    if config.hideCastbarWhitelistOn then
        -- Check if the NPC is in the whitelist by ID, Name, spell ID, or spell Name (case-insensitive)
        local inWhitelist = false
        local hideCastbarWhitelist = BetterBlizzPlatesDB.hideCastbarWhitelist
        for _, entry in ipairs(hideCastbarWhitelist) do
            if (entry.name and spellName and strlower(entry.name) == strlower(spellName)) or
                (entry.id and spellID and entry.id == spellID) or
                (entry.id and npcID and entry.id == tonumber(npcID)) or
                (entry.name and npcName and strlower(entry.name) == strlower(npcName)) then
                inWhitelist = true
                break
            end
        end

        -- Show the castBar only if the NPC is in the whitelist and is currently casting
        if inWhitelist and isCasting then
            -- castBar:Show()
        else
            castBar:Hide()
        end
    else
        -- Check if the NPC is in the blacklist by ID, Name, spell ID, or spell Name (case-insensitive)
        local inList = false
        local hideCastbarList = BetterBlizzPlatesDB.hideCastbarList

        for _, entry in ipairs(hideCastbarList) do
            if (entry.name and spellName and strlower(entry.name) == strlower(spellName)) or
                (entry.id and spellID and entry.id == spellID) or
                (entry.id and npcID and entry.id == tonumber(npcID)) or
                (entry.name and npcName and strlower(entry.name) == strlower(npcName)) then
                inList = true
                break
            end
        end

        -- Check if the unit is currently casting and is not in the blacklist
        if isCasting and not inList then
            -- castBar:Show()
        else
            castBar:Hide()
        end
        if config.hideNpcCastbar then
            if info and not info.isPlayer then
                castBar:Hide()
            end
        end
    end
end

local bottomAnchors = {
    BOTTOMLEFT = true,
    BOTTOM = true,
    BOTTOMRIGHT = true,
}

local function GetCastbarTargetName(unit)
    local name = UnitSpellTargetName(unit)
    local class = UnitIsPlayer(unit .. "target") and UnitSpellTargetClass(unit)
    return name, class
end

local function GetColoredTargetString(name, class, unit)
    if not name then return nil end
    local color = BBP.GetTargetNameColor(unit)
    if not color and class then
        color = C_ClassColor.GetClassColor(class)
    end
    if color then
        return color:WrapTextInColorCode(name)
    end
    return name
end

local function GetCastbarTargetSuffix(unit)
    if not unit then return end
    if BetterBlizzPlatesDB.targetTextTestMode then
        local class = UnitClassBase("player")
        return GetColoredTargetString(GetUnitName("player"), class, "player")
    end
    if BetterBlizzPlatesDB.npTargetTextHideOnNpcs and not UnitIsPlayer(unit) then
        return
    end
    local name, class = GetCastbarTargetName(unit)
    if not name and BetterBlizzPlatesDB.targetTextAlwaysShow then
        local targetUnit = unit .. "target"
        if UnitExists(targetUnit) then
            name = UnitName(targetUnit)
            if UnitIsPlayer(targetUnit) then
                class = UnitClassBase(targetUnit)
            end
        end
    end
    return GetColoredTargetString(name, class, unit .. "target")
end

function BBP.UpdateCastbarSpellText(castBar, unit)
    if not castBar then return end
    if not BetterBlizzPlatesDB.showNameplateTargetText or not BetterBlizzPlatesDB.castbarTargetTextInsideBar then return end
    unit = unit or castBar.unit
    if not unit then return end
    if castBar.interruptedBy or castBar.wasKicked or castBar.stoppedCast then return end
    local spell = UnitCastingInfo(unit) or UnitChannelInfo(unit)
    if not spell then return end
    local coloredName = GetCastbarTargetSuffix(unit)
    if coloredName then
        castBar.Text:SetText(spell .. ": " .. coloredName)
    end
end

function BBP.CastbarTargetText(castBar)
    castBar:HookScript("OnEvent", function(self, event)
        if event and (CastStopEvents[event] or event == "UNIT_SPELLCAST_FAILED") then return end
        BBP.UpdateCastbarSpellText(self, self.unit)
    end)
end

function BBP.UpdateNameplateTargetText(frame, unit)
    if not unit then return end
    local db = BetterBlizzPlatesDB
    if not db.showNameplateTargetText then
        if frame.TargetText then frame.TargetText:SetText("") end
        return
    end

    if not frame.TargetText then
        frame.TargetText = BBP.OverlayFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        frame.TargetText:SetJustifyH("CENTER")
        frame.TargetText:SetTextColor(1, 1, 1)
        frame.TargetText:SetIgnoreParentScale(true)
    end

    if db.castbarTargetTextInsideBar then
        frame.TargetText:SetText("")
        return
    end

    if db.npTargetTextHideOnNpcs and not db.targetTextTestMode and not UnitIsPlayer(unit) then
        frame.TargetText:SetText("")
        return
    end

    local isFriend = not UnitCanAttack("player", unit)

    -- Test mode: show player's name as target on all nameplates
    if db.targetTextTestMode then
        local anchor, relativeAnchor, xPos, yPos, fontSize
        if isFriend then
            anchor = db.targetTextFriendlyAnchor or "TOP"
            relativeAnchor = db.targetTextFriendlyRelativeAnchor or anchor
            xPos = db.npTargetTextFriendlyXPos or 0
            yPos = (db.npTargetTextFriendlyYPos or 0) - 1
            fontSize = db.npTargetTextFriendlySize or db.npTargetTextSize or 12
        else
            anchor = db.targetTextAnchor or "TOP"
            relativeAnchor = db.targetTextRelativeAnchor or anchor
            xPos = db.npTargetTextXPos or 0
            yPos = (db.npTargetTextYPos or 0) - 1
            fontSize = db.npTargetTextSize or 12
        end
        local useCastbarAnchor = not db.targetTextStatic and bottomAnchors[relativeAnchor]
        local castBarVisible = frame.castBar and frame.castBar:IsShown() and not frame.hideCastInfo
        local anchorTo = (useCastbarAnchor and castBarVisible) and frame.castBar or frame.HealthBarsContainer
        frame.TargetText:SetParent((useCastbarAnchor and castBarVisible) and frame.castBar or (frame.bbpOverlay or frame.healthBar))

        local name = GetColoredTargetString(GetUnitName("player"), UnitClassBase("player"), "player")

        frame.TargetText:SetText(name)
        frame.TargetText:ClearAllPoints()
        frame.TargetText:SetPoint(anchor, anchorTo, relativeAnchor, xPos, yPos)
        BBP.SetNameFontBasedOnOption(frame.TargetText, fontSize)
        frame.TargetText:Show()
        return
    end

    if (isFriend and not db.targetTextFriendly) or (not isFriend and not db.targetTextEnemy) then
        frame.TargetText:SetText("")
        return
    end

    local anchor, relativeAnchor, xPos, yPos, fontSize
    if isFriend then
        anchor = db.targetTextFriendlyAnchor or "TOP"
        relativeAnchor = db.targetTextFriendlyRelativeAnchor or anchor
        xPos = db.npTargetTextFriendlyXPos or 0
        yPos = (db.npTargetTextFriendlyYPos or 0) - 1
        fontSize = db.npTargetTextFriendlySize or db.npTargetTextSize or 12
    else
        anchor = db.targetTextAnchor or "TOP"
        relativeAnchor = db.targetTextRelativeAnchor or anchor
        xPos = db.npTargetTextXPos or 0
        yPos = (db.npTargetTextYPos or 0) - 1
        fontSize = db.npTargetTextSize or 12
    end
    local useCastbarAnchor = not db.targetTextStatic and bottomAnchors[relativeAnchor]

    local isCasting = frame.castBar and (frame.castBar.casting or frame.castBar.channeling)
    local castBarVisible = isCasting and frame.castBar:IsShown() and not frame.hideCastInfo

    if castBarVisible then
        local name, class = GetCastbarTargetName(unit)
        if name then
            name = GetColoredTargetString(name, class, unit .. "target")

            local anchorTo = useCastbarAnchor and frame.castBar or frame.HealthBarsContainer
            frame.TargetText:SetParent(useCastbarAnchor and frame.castBar or (frame.bbpOverlay or frame.healthBar))
            frame.TargetText:SetText(name)
            frame.TargetText:ClearAllPoints()
            frame.TargetText:SetPoint(anchor, anchorTo, relativeAnchor, xPos, yPos)
            BBP.SetNameFontBasedOnOption(frame.TargetText, fontSize)
            frame.TargetText:Show()
            return
        end
    end

    if db.targetTextAlwaysShow then
        local targetUnit = unit .. "target"
        if UnitExists(targetUnit) then
            local name = UnitName(targetUnit)
            if name then
                name = GetColoredTargetString(name, UnitIsPlayer(targetUnit) and UnitClassBase(targetUnit), targetUnit)
                local anchorTo = (useCastbarAnchor and castBarVisible) and frame.castBar or frame.HealthBarsContainer
                frame.TargetText:SetParent((useCastbarAnchor and castBarVisible) and frame.castBar or (frame.bbpOverlay or frame.healthBar))
                frame.TargetText:SetText(name)
                frame.TargetText:ClearAllPoints()
                frame.TargetText:SetPoint(anchor, anchorTo, relativeAnchor, xPos, yPos)
                BBP.SetNameFontBasedOnOption(frame.TargetText, fontSize)
                frame.TargetText:Show()
                return
            end
        end
    end

    frame.TargetText:SetText("")
end

local targetTextEventFrame = CreateFrame("Frame")
function BBP.ToggleTargetTextAlwaysShow()
    if BetterBlizzPlatesDB.showNameplateTargetText and BetterBlizzPlatesDB.targetTextAlwaysShow then
        targetTextEventFrame:RegisterEvent("UNIT_TARGET")
        targetTextEventFrame:SetScript("OnEvent", function(_, _, unit)
            if not string.match(unit, "nameplate") then return end
            local np, frame = BBP.GetSafeNameplate(unit)
            if frame then
                BBP.UpdateNameplateTargetText(frame, unit)
            end
        end)
    else
        targetTextEventFrame:UnregisterEvent("UNIT_TARGET")
    end
end

local function StyleCastTimer(frame, timer)
    local db = BetterBlizzPlatesDB
    timer:ClearAllPoints()
    timer:SetPoint(db.castTimerAnchor or "LEFT", frame.castBar, db.castTimerRelativeAnchor or "RIGHT", BBP.CastbarSetting(frame, "castTimerXPos") or 5, BBP.CastbarSetting(frame, "castTimerYPos") or 0)
    BBP.SetFontBasedOnOption(timer, BBP.CastbarSetting(frame, "npCastTimerSize") or db.npTargetTextSize or 12, "OUTLINE, SLUG")
end

function BBP.CreateCastTimerFrame(castBar)
    local timerFrame = CreateFrame("Frame", nil, castBar)
    timerFrame:SetAllPoints(castBar)
    timerFrame:SetFrameStrata("HIGH")
    timerFrame:SetFrameLevel(castBar:GetFrameLevel() + 10)
    return timerFrame
end

function BBP.UpdateCastTimerStyle(frame)
    if frame.CastTimer then
        StyleCastTimer(frame, frame.CastTimer)
    end
    if frame.dummyTimer then
        StyleCastTimer(frame, frame.dummyTimer)
    end
end

function BBP.UpdateAllCastTimers()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        if frame and not frame:IsForbidden() and frame.castBar then
            BBP.UpdateCastTimerStyle(frame)
        end
    end
end

function BBP.UpdateCastTimer(frame, unit, restyle)
    frame.bbpCastTimerUnit = unit
    if not frame.CastTimerFrame then
        frame.CastTimerFrame = BBP.CreateCastTimerFrame(frame.castBar)
        frame.CastTimer = frame.CastTimerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        frame.CastTimer:SetTextColor(1, 1, 1)
        restyle = true
    end
    if restyle then
        BBP.UpdateCastTimerStyle(frame)
    end

    local duration = UnitCastingDuration(unit)
    if not duration then
        duration = UnitChannelDuration(unit)
    end

    if duration and frame and frame.healthBar and frame.healthBar:IsShown() and not frame.hideCastInfo then
        frame.CastTimerFrame:Show()
        frame.CastTimer:SetFormattedText("%.1f", duration:GetRemainingDuration())
        if not frame.bbpCastTimerRunning then
            if not frame.bbpCastTimerTick then
                frame.bbpCastTimerTick = function()
                    frame.bbpCastTimerRunning = nil
                    BBP.UpdateCastTimer(frame, frame.bbpCastTimerUnit)
                end
            end
            frame.bbpCastTimerRunning = true
            C_Timer.After(0.1, frame.bbpCastTimerTick)
        end
    else
        frame.bbpCastTimerRunning = nil
        frame.CastTimerFrame:Hide()
        frame.CastTimer:SetText("")
        if BetterBlizzPlatesDB.showNameplateTargetText and frame.unit then
            BBP.UpdateNameplateTargetText(frame, frame.unit)
        end
    end
end

-- Spellcast events
local castbarEventFrame = CreateFrame("Frame")
castbarEventFrame:SetScript("OnEvent", function(self, event, unitID)
    local timestamp, subevent, _, sourceGUID, sourceName, sourceFlags, sourceRaidFlags, destGUID, destName, destFlags, destRaidFlags = CombatLogGetCurrentEventInfo()
    if subevent == "SPELL_INTERRUPT" then

        local destUnit = UnitTokenFromGUID(destGUID)
        if string.match(destUnit or "", "nameplate") then
            local nameplate, frame = BBP.GetSafeNameplate(destUnit)
            if frame then
                if sourceName then
                    local name, server = strsplit("-", sourceName)
                    local colorStr = "ffFFFFFF"

                    if C_PlayerInfo.GUIDIsPlayer(sourceGUID) then
                        local localizedClass, class, localizedRace, englishRace, sex, _name, realm = GetPlayerInfoByGUID(sourceGUID)
                        colorStr = RAID_CLASS_COLORS[class].colorStr
                    end
                    frame.castBar.Text:SetText(string.format("|c%s[%s]|r", colorStr, name))
                    local useCustomCastbarTexture = BetterBlizzPlatesDB.useCustomCastbarTexture
                    local castBarTexture = frame.castBar:GetStatusBarTexture()
                    local castHighlighter = BetterBlizzPlatesDB.castBarInterruptHighlighter
                    if castBarTexture and not useCustomCastbarTexture and castHighlighter then
                        castBarTexture:SetDesaturated(false)
                        if not classicFrames then
                            frame.castBar:SetStatusBarColor(1,1,1)
                        end
                    end

                    local castbarQuickHide = BetterBlizzPlatesDB.castbarQuickHide
                    local castbarQuickHideAlways = castbarQuickHide and BetterBlizzPlatesDB.castbarQuickHideAlways
                    if (castbarQuickHide or BetterBlizzPlatesDB.hideCastbar) and not castbarQuickHideAlways then
                        local nameplateResourceUnderCastbar = BetterBlizzPlatesDB.nameplateResourceOnTarget == "1" and BetterBlizzPlatesDB.nameplateResourceUnderCastbar
                        frame.castBar:Show()

                        if nameplateResourceUnderCastbar and UnitIsUnit(destUnit, "target") then
                            BBP.UpdateNameplateResourcePositionForCasting(nameplate)
                        end

                        C_Timer.After(0.5, function()
                            if frame and frame.castBar and not BarHasCast(frame.castBar) then
                                frame.castBar:PlayFadeAnim()
                                if nameplateResourceUnderCastbar and UnitIsUnit(destUnit, "target") then
                                    BBP.UpdateNameplateResourcePositionForCasting(nameplate)
                                end
                            end
                        end)
                    end
                end
            end
        end
    end
end)

-- Event handler
local interruptCombatLog
local castbarOnUpdateHooked
function BBP.ToggleSpellCastEventRegistration()
    classicFrames = C_AddOns.IsAddOnLoaded("ClassicFrames")
    if not BetterBlizzPlatesDB.castbarEventsOn then
        if BetterBlizzPlatesDB.showNameplateCastbarTimer or BetterBlizzPlatesDB.showNameplateTargetText or BetterBlizzPlatesDB.enableCastbarCustomization or BetterBlizzPlatesDB.hideCastbar then
            if BetterBlizzPlatesDB.interruptedByIndicator and not interruptCombatLog then
                --castbarEventFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
                interruptCombatLog = true
            end

            BetterBlizzPlatesDB.castbarEventsOn = true
        end
    else
        if BetterBlizzPlatesDB.enableCastbarCustomization and BetterBlizzPlatesDB.interruptedByIndicator and not interruptCombatLog then
            --castbarEventFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
            interruptCombatLog = true
        else
            --castbarEventFrame:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
            interruptCombatLog = false
        end
        if not BetterBlizzPlatesDB.showNameplateCastbarTimer and not BetterBlizzPlatesDB.showNameplateTargetText and not BetterBlizzPlatesDB.enableCastbarCustomization and not BetterBlizzPlatesDB.hideCastbar then
            --castbarEventFrame:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")

            BetterBlizzPlatesDB.castbarEventsOn = false
            interruptCombatLog = false
        end
    end
    BBP.HookCastbarStyleAndAnchoring()
    if BetterBlizzPlatesDB.enableCastbarCustomization and BetterBlizzPlatesDB.castBarInterruptHighlighter and not castbarOnUpdateHooked then
        hooksecurefunc(CastingBarMixin, "OnUpdate", function(self, event, ...)
            if self.unit and self.unit:find("nameplate") then
                if self:IsForbidden() then return end
                local spellName, spellID, notInterruptible, endTime
                local castStart, castDuration
                local _
                local cast

                if UnitCastingInfo(self.unit) then
                    spellName, _, _, castStart, endTime, _, _, notInterruptible, spellID = UnitCastingInfo(self.unit)
                    castDuration = endTime - castStart
                    cast = true
                elseif UnitChannelInfo(self.unit) then
                    spellName, _, _, castStart, endTime, _, notInterruptible, _, spellID = UnitChannelInfo(self.unit)
                    castDuration = endTime - castStart
                end

                local castBar = self
                local interruptedCastbar = castBar.barType == "interrupted"
                if spellName and not interruptedCastbar and castDuration and not notInterruptible then
                    local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(self.unit)
                    if not isFriend then
                        local currentTime = GetTime() -- currentTime is in seconds
                        -- Convert startTime from milliseconds to seconds for these calculations
                        local castStartSeconds = castStart / 1000
                        local castEndSeconds = endTime / 1000
                        local currentCastTime = currentTime - castStartSeconds
                        local timeRemaining = castEndSeconds - currentTime

                        local db = BetterBlizzPlatesDB

                        -- Convert the start and end times from configuration to seconds for comparison
                        local highlightStartTime = db.castBarInterruptHighlighterStartTime
                        local highlightEndTime = db.castBarInterruptHighlighterEndTime

                        -- Check if the current cast time is within the specified start and end times
                        if currentCastTime <= highlightStartTime or timeRemaining <= highlightEndTime then
                            -- Highlight the cast bar
                            local color = db.castBarInterruptHighlighterInterruptRGB
                            if castBarTexture then
                                castBarTexture:SetDesaturated()
                            end
                            castBar:SetStatusBarColor(unpack(color)) -- Color for highlight (e.g., green)
                        else
                            local colorDontInterrupt = db.castBarInterruptHighlighterColorDontInterrupt
                            if colorDontInterrupt then
                                local color = db.castBarInterruptHighlighterDontInterruptRGB
                                if castBarTexture then
                                    castBarTexture:SetDesaturated()
                                end
                                castBar:SetStatusBarColor(unpack(color)) -- Color for no interrupt (e.g., red)
                            else
                                if castBarTexture then
                                    castBarTexture:SetDesaturated(false)
                                end
                                if not classicFrames then
                                    local castBarRecolor = db.castBarRecolor
                                    local useCustomCastbarTexture = db.useCustomCastbarTexture
                                    if castBarRecolor then
                                        if cast then
                                            castBar:SetStatusBarColor(unpack(db.castBarCastColor))
                                        else
                                            castBar:SetStatusBarColor(unpack(db.castBarChanneledColor))
                                        end
                                    elseif useCustomCastbarTexture then
                                        if cast then
                                            castBar:SetStatusBarColor(1,0.843,0.2)
                                        else
                                            castBar:SetStatusBarColor(0,1,0)
                                        end
                                    else
                                        castBar:SetStatusBarColor(1,1,1)
                                    end
                                end
                            end
                        end
                    end
                else
                    if interruptedCastbar then
                        if castBarTexture then
                            castBarTexture:SetDesaturated(false)
                        end
                        if not classicFrames then
                            local db = BetterBlizzPlatesDB
                            local castBarRecolor = db.castBarRecolor
                            local useCustomCastbarTexture = db.useCustomCastbarTexture
                            if castBarRecolor or useCustomCastbarTexture then
                                castBar:SetStatusBarColor(1,0,0)
                            else
                                castBar:SetStatusBarColor(1,1,1)
                            end
                        end
                    end
                end
            end
        end)
        castbarOnUpdateHooked = true
    end
end

local empowerEvents = {
    ["UNIT_SPELLCAST_EMPOWER_START"] = true,
    ["UNIT_SPELLCAST_EMPOWER_UPDATE"] = true,
    ["UNIT_SPELLCAST_EMPOWER_STOP"] = true,
}

local function HideChargeTiers(castBar)
    for _, child in ipairs({castBar:GetChildren()}) do
        if child.BasePip or (child.Normal and child.Disabled) then
            child:SetAlpha(0)
            castBar.empowerHidden = true
        end
    end
end

-- quickfix for now
function BBP.CastbarOnEvent(frame, event)
    local self = frame.castBar
    local nameplate = frame:GetParent()
    --if self.unit == "player" then return end
    local db = BetterBlizzPlatesDB
    local alwaysHideFriendlyCastbar = db.alwaysHideFriendlyCastbar
    local alwaysHideEnemyCastbar = db.alwaysHideEnemyCastbar
    local hideCastbar = db.hideCastbar
    local enableCastbarCustomization = db.enableCastbarCustomization
    local useCustomCastbarTexture = db.useCustomCastbarTexture
    local showNameplateTargetText = db.showNameplateTargetText
    local showNameplateCastbarTimer = db.showNameplateCastbarTimer

    BBP.CreateCastbarContainer(frame)

    if db.enableNpNonTargetAlpha and db.enableNpNonTargetAlphaFullAlphaCasting then
        if frame.BetterBlizzPlates then
            BBP.NameplateTargetAlpha(frame)
        end
    end

    if frame.hideCastbarOverride then
        frame.castBar:Hide()
        return
    end

    if alwaysHideFriendlyCastbar or alwaysHideEnemyCastbar or BBP.hideFriendlyCastbar then
        local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(self.unit)
        if ((alwaysHideFriendlyCastbar or BBP.hideFriendlyCastbar) and isFriend) or (alwaysHideEnemyCastbar and not isFriend) then
            local alwaysHideFriendlyCastbarShowTarget = db.alwaysHideFriendlyCastbarShowTarget
            local alwaysHideEnemyCastbarShowTarget = db.alwaysHideEnemyCastbarShowTarget
            if (alwaysHideFriendlyCastbarShowTarget and isFriend and UnitIsUnit("target", frame.unit)) or (alwaysHideEnemyCastbarShowTarget and not isFriend and UnitIsUnit("target", frame.unit)) then
                -- go thruugh
            else
                frame.castBar:Hide()
                return
            end
        end
    end

    if showNameplateCastbarTimer then
        BBP.UpdateCastTimer(frame, self.unit, true)
    end

    if showNameplateTargetText then
        BBP.UpdateNameplateTargetText(frame, self.unit)
        BBP.UpdateCastbarSpellText(self, self.unit)
    end

    if enableCastbarCustomization then
        if db.castbarAlwaysOnTop then
            if UnitIsUnit(frame.unit, "target") then
                frame.castBar:SetParent(BBP.OverlayFrameTarget)
            else
                frame.castBar:SetParent(BBP.OverlayFrame)
            end
            frame.castBar:SetFrameStrata("HIGH")
        end

        if not BetterBlizzPlatesDB.useCustomCastbarBGTexture and BetterBlizzPlatesDB.castBarPixelBorder then -- if castbar customization, but not 
            local sbt = frame.castBar:GetStatusBarTexture()
            if sbt then
                sbt:SetTexCoord(0.05, 0.95, 0.05, 0.95)
            end
            if frame.castBar.Background then
                local tex = frame.castBar.Background
                if tex then
                    frame.castBar.Background:SetTexCoord(0.05, 0.95, 0.05, 0.95)
                    frame.castBar.Background:ClearAllPoints()
                    frame.castBar.Background:SetAllPoints(frame.castBar)
                end
            end
        end

        BBP.CustomizeCastbar(frame, frame.unit, event)

        if not BBP.UnitTargetCastbarUpdate then --forget why i do this, maybe remove this bit?
            BBP.UnitTargetCastbarUpdate = CreateFrame("Frame")
            BBP.UnitTargetCastbarUpdate:RegisterEvent("UNIT_TARGET")
            BBP.UnitTargetCastbarUpdate:SetScript("OnEvent", function(_, _, unit)
                if string.match(unit, "arena") or string.match(unit, "boss") then return end
                local np, frame = BBP.GetSafeNameplate(unit)
                if frame and not UnitIsPlayer(unit) then
                    BBP.CustomizeCastbar(frame, frame.unit)
                end
            end)
        end

        if useCustomCastbarTexture then
            if not self.hooked then
                hooksecurefunc(self, "SetStatusBarTexture", function(self, texture)
                    if self.changing or self:IsForbidden() then return end
                    self.changing = true
                    local textureName = BetterBlizzPlatesDB.customCastbarTexture
                    local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
                    --local nonInterruptibleTextureName = BetterBlizzPlatesDB.customCastbarNonInterruptibleTexture
                    --local nonInterruptibleTexturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, nonInterruptibleTextureName)

                    -- if self.barType then
                    --     if self.barType == "uninterruptable" then
                    --         self:SetStatusBarTexture(nonInterruptibleTexturePath)
                    --     else
                    --         self:SetStatusBarTexture(texturePath)
                    --     end
                    -- else
                        self:SetStatusBarTexture(texturePath)
                    --end

                    self.changing = false
                end)

                self:HookScript("OnEvent", function()
                    if self:IsForbidden() then return end
                    --self.changing = true
                    local textureName = BetterBlizzPlatesDB.customCastbarTexture
                    local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
                    --local nonInterruptibleTextureName = BetterBlizzPlatesDB.customCastbarNonInterruptibleTexture
                    --local nonInterruptibleTexturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, nonInterruptibleTextureName)

                    -- if self.barType then
                    --     if self.barType == "uninterruptable" then
                    --         self:SetStatusBarTexture(nonInterruptibleTexturePath)
                    --     else
                    --         self:SetStatusBarTexture(texturePath)
                    --     end
                    -- else
                        self:SetStatusBarTexture(texturePath)
                    --end

                    --self.changing = false
                    --end)
                end)

                if self.Flash then
                    self.Flash:HookScript("OnShow", function(self)
                        if self:IsForbidden() then return end
                        self:SetAlpha(0)
                    end)
                end
                local castbar = self
                local borderShield = self.BorderShield

                if self.Icon then
                    -- hooksecurefunc(self.Icon, "SetPoint", function(self)
                    --     if self.changing or self:IsForbidden() then return end
                    --     self.changing = true
                    --     self:SetPoint("CENTER", castbar, "LEFT", BetterBlizzPlatesDB.castBarIconXPos,
                    --         BetterBlizzPlatesDB.castBarIconYPos)
                    --     borderShield:SetPoint("CENTER", self, "CENTER", 0, 0)
                    --     self.changing = false
                    -- end)
                end

                hooksecurefunc(frame.castBar, "PlayFinishAnim", function()
                    if frame.castBar:IsForbidden() then return end
                    local textureName = BetterBlizzPlatesDB.customCastbarTexture
                    local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
                    frame.castBar:SetStatusBarTexture(texturePath)
                    if frame.castBar.lastColor then
                        frame.castBar:SetStatusBarColor(unpack(frame.castBar.lastColor))
                    end
                    BBP.KeepKickColor(frame.castBar)
                end)
                self.hooked = true
            end
        end

        if BetterBlizzPlatesDB.normalCastbarForEmpoweredCasts then
            if empowerEvents[event] then
                if not self.empowerSpark then
                    self.empowerSpark = self:CreateTexture(nil, "OVERLAY")
                    self.empowerSpark:SetAtlas("UI-CastingBar-Pip")
                    self.empowerSpark:SetSize(6, 16)
                    self.empowerSpark:SetPoint("CENTER", self.Spark, "CENTER", 0, -4.5)
                    self.empowerSpark:Hide()
                end
                if not self.empowerHidden then
                    HideChargeTiers(self)
                end
                if not useCustomCastbarTexture then
                    self:SetStatusBarTexture("UI-CastingBar-Filling-Standard")
                end
                self.Spark:Hide()
                self.empowerSparkShown = true
                self.empowerSpark:Show()
            else
                if self.empowerSparkShown then
                    self.empowerSpark:Hide()
                    self.Spark:Show()
                    self.empowerSparkShown = false
                end
            end

        end

        if not self.hooked then
            local castbar = self
            local borderShield = self.BorderShield

            if self.Icon then
                -- hooksecurefunc(self.Icon, "SetPoint", function(self)
                --     if self.changing or self:IsForbidden() then return end
                --     self.changing = true
                --     self:SetPoint("CENTER", castbar, "LEFT", BetterBlizzPlatesDB.castBarIconXPos,
                --         BetterBlizzPlatesDB.castBarIconYPos)
                --     borderShield:SetPoint("CENTER", self, "CENTER", 0, 0)
                --     self.changing = false
                -- end)
            end
            self.hooked = true
        end

        if CastStopEvents[event] then
            local castbarQuickHide = BetterBlizzPlatesDB.castbarQuickHide
            --ResetCastbarAfterFadeout(frame, unitID)
            if event == "UNIT_SPELLCAST_INTERRUPTED" then
                local castBarRecolor = BetterBlizzPlatesDB.castBarRecolor
                local useCustomCastbarTexture = BetterBlizzPlatesDB.useCustomCastbarTexture
                if (castBarRecolor or useCustomCastbarTexture) and not (frame.castBar.casting or frame.castBar.channeling) then
                    frame.castBar:SetStatusBarColor(1, 0, 0)
                end
                if BetterBlizzPlatesDB.castBarInterruptHighlighter then
                    if not classicFrames then
                        frame.castBar:SetStatusBarColor(1, 1, 1)
                    end
                end
            end
            if frame.castHiddenName then
                frame.castHiddenName = nil
                frame.name:SetAlpha(1)
                -- CompactUnitFrame_UpdateName(frame)
                if frame.specNameText then
                    frame.specNameText:SetAlpha(1)
                end

                BBP.ConsolidatedUpdateName(frame)
            end
        end
    end

    if BetterBlizzPlatesDB.nameplateResourceUnderCastbar and not frame.bbpResourcePending then
        if not frame.bbpResourceRecheck then
            frame.bbpResourceRecheck = function()
                frame.bbpResourcePending = nil
                if frame.unit and UnitIsUnit("target", frame.unit) then
                    BBP.UpdateNameplateResourcePositionForCasting(frame:GetParent())
                end
            end
        end
        frame.bbpResourcePending = true
        C_Timer.After(0.6, frame.bbpResourceRecheck)
    end

    local lastColor = frame.castBar.lastColor or {}
    lastColor[1], lastColor[2], lastColor[3], lastColor[4] = frame.castBar:GetStatusBarColor()
    frame.castBar.lastColor = lastColor

    -- if hideCastbar then
    --     BBP.HideCastbar(frame, self.unit)
    -- end
end

local function ShowHiddenEnemyCastbar(castBar)
    local unit = castBar.unit
    if not unit or castBar:IsShown() or not castBar.showCastbar then return end
    if not UnitIsPlayer(unit) or not UnitCanAttack("player", unit) then return end
    local name, _, _, _, _, isTradeSkill = UnitCastingInfo(unit)
    if not name then
        name, _, _, _, _, isTradeSkill = UnitChannelInfo(unit)
    end
    if name and not isTradeSkill then
        castBar:Show()
    end
end

local function StopTradeSkillCast(castBar)
    if not castBar.bbpTradeSkill then return end
    castBar.bbpTradeSkill = nil
    if not BarHasCast(castBar) then
        castBar:Hide()
    end
end

local function StartTradeSkillCast(castBar, channel)
    local unit = castBar.unit
    if not unit or not BetterBlizzPlatesDB.showTradeSkillCasts or BarHasCast(castBar) or not castBar:ShouldShowCastBar() then return end
    local _, text, texture, isTradeSkill, duration, direction
    if channel then
        _, text, texture, _, _, isTradeSkill = UnitChannelInfo(unit)
        duration, direction = UnitChannelDuration(unit), Enum.StatusBarTimerDirection.RemainingTime
    else
        _, text, texture, _, _, isTradeSkill = UnitCastingInfo(unit)
        duration, direction = UnitCastingDuration(unit), Enum.StatusBarTimerDirection.ElapsedTime
    end
    if not isTradeSkill then return end
    castBar.bbpTradeSkill = unit
    local info = CastingBarTypeInfo[CastingBarType.ApplyingCrafting]
    if castBar.classicStyleCastBar then
        castBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        castBar:SetStatusBarColor(info.classicFillColor:GetRGB())
    else
        castBar:SetStatusBarTexture(info.filling)
        castBar:SetStatusBarColor(1, 1, 1)
    end
    castBar:SetTimerDuration(duration, Enum.StatusBarInterpolation.Immediate, direction)
    castBar.Text:SetText(text)
    castBar.Icon:SetTexture(texture)
    castBar.Icon:SetShown(castBar.showIcon)
    castBar.BorderShield:Hide()
    castBar:HideSpark()
    castBar:StopAnims()
    castBar:ApplyAlpha(1)
    castBar:Show()
end

local function HookTradeSkillUnit(castBar)
    hooksecurefunc(castBar, "SetUnit", function(self, unit)
        if self.bbpTradeSkill == unit then return end
        StopTradeSkillCast(self)
        if unit then
            StartTradeSkillCast(self, UnitChannelInfo(unit) ~= nil)
        end
    end)
end

function BBP.HookCastbarOnEvent(frame)
    if frame.hookedCastbarOnEvent then return end
    HookTradeSkillUnit(frame.castBar)
    hooksecurefunc(frame.castBar, "UpdateBarFillTexture", function(castBar, isFull)
        if isFull and not castBar:IsForbidden() then
            BBP.KeepKickColor(castBar)
        end
    end)
    frame.castBar:HookScript("OnEvent", function(castBar, event, eventUnit, castGUID, spellID, interruptedByOrCastBarID)
        if frame and not frame:IsForbidden() then
            if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
                StopTradeSkillCast(castBar)
                StartTradeSkillCast(castBar, event == "UNIT_SPELLCAST_CHANNEL_START")
            elseif CastStopEvents[event] then
                StopTradeSkillCast(castBar)
            end
            if CastStopEvents[event] then
                if event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
                    castBar.bbpChannelDone = event == "UNIT_SPELLCAST_CHANNEL_STOP" and interruptedByOrCastBarID == nil and (castBar.bbpChannelDone or not castBar.stoppedCast)
                    castBar.stoppedCast = true
                    if interruptedByOrCastBarID ~= nil then
                        castBar.wasKicked = true
                    end
                end
                if BetterBlizzPlatesDB.castbarQuickHide then
                    if (BetterBlizzPlatesDB.castbarQuickHideAlways or not (castBar.interruptedBy or castBar.wasKicked)) and not BarHasCast(castBar) then
                        castBar:Hide()
                    end
                end
            elseif CastStartEvents[event] then
                castBar.wasKicked = nil
                castBar.stoppedCast = nil
                castBar.bbpChannelDone = nil
                castBar.bbpNotInterruptible = nil
                ShowHiddenEnemyCastbar(castBar)
            end
            BBP.CastbarOnEvent(frame, event)
        end
    end)
    BBP.CastbarTargetText(frame.castBar)
    BBP.CastbarOnEvent(frame)
    frame.hookedCastbarOnEvent = true
end

-- Kick soon: purple fill plus a tick where the interrupt comes back, shown
-- while the interrupt is on cooldown but will be ready before the cast ends.
-- Cast and cooldown times can be secret, so Lua never compares them. The
-- comparison happens in StatusBar fills and the anchors that follow them.
do
    local REACH = 10000 -- far wider than any castbar
    local WHITE = "Interface\\Buttons\\WHITE8X8"
    local CLAMP = "CLAMPTOBLACKADDITIVE"

    local function InvisibleBar(parent)
        local bar = CreateFrame("StatusBar", nil, parent)
        bar:SetStatusBarTexture(WHITE)
        bar:GetStatusBarTexture():SetAlpha(0)
        return bar
    end

    local function NewMask(castBar)
        local mask = castBar:CreateMaskTexture()
        mask:SetTexture(WHITE, CLAMP, CLAMP)
        return mask
    end

    local function Build(castBar)
        local fill = castBar:GetStatusBarTexture()
        local kick = {}

        -- Purple sits on the castbar itself so the spell name, spark and borders
        -- stay on top. It is cut to Blizzard's fill and to the purple window.
        kick.purple = castBar:CreateTexture(nil, "ARTWORK", nil, 7)
        kick.purple:SetAllPoints(castBar)
        kick.purple:Hide()

        local fillMask = NewMask(castBar)
        fillMask:SetAllPoints(fill)
        kick.purple:AddMaskTexture(fillMask)

        -- magnifier runs from far left of the castbar to its right end. max = cast
        -- remaining, value = cooldown remaining. A StatusBar caps its fill at max,
        -- so the fill edge sits at the castbar's right end when the cooldown
        -- outlasts the cast, and far left of the castbar when it doesn't. The
        -- window runs from that edge to far right: it covers the whole castbar or
        -- sits right of it. No sizes are read, nameplate sizes are secret.
        kick.magnifier = InvisibleBar(castBar)
        kick.magnifier:SetPoint("TOPLEFT", castBar, "TOPLEFT", -REACH, 0)
        kick.magnifier:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT")

        local windowMask = NewMask(castBar)
        windowMask:SetPoint("TOPLEFT", kick.magnifier:GetStatusBarTexture(), "TOPRIGHT")
        windowMask:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", REACH, 0)
        kick.purple:AddMaskTexture(windowMask)

        -- Tick: elapsedBar fills up to now. chainBar spans now to the cast's end,
        -- max = cast remaining, value = cooldown remaining, so its fill ends at
        -- the moment the kick comes back.
        kick.elapsedBar = InvisibleBar(castBar)
        kick.elapsedBar:SetAllPoints(castBar)

        kick.chainBar = InvisibleBar(castBar)

        kick.tick = castBar:CreateTexture(nil, "ARTWORK", nil, 7)
        kick.tick:SetColorTexture(0, 1, 0)
        kick.tick:SetWidth(2)
        kick.tick:Hide()

        local barMask = NewMask(castBar)
        barMask:SetAllPoints(castBar)
        kick.tick:AddMaskTexture(barMask)

        if castBar.MaskTexture then
            kick.purple:AddMaskTexture(castBar.MaskTexture)
            kick.tick:AddMaskTexture(castBar.MaskTexture)
        end

        castBar.bbpKickSoon = kick
        return kick
    end

    local function Hide(castBar)
        local kick = castBar.bbpKickSoon
        if kick then
            kick.purple:Hide()
            kick.tick:Hide()
        end
    end

    function BBP.UpdateKickSoon(castBar, kickNotReady, notInterruptible)
        local unit = castBar.unit
        -- Empowered casts fill differently, leave them red.
        if not kickNotReady or notInterruptible == nil or not playerKick or not unit or castBar.reverseChanneling then
            Hide(castBar)
            return
        end

        local castDuration = UnitCastingDuration(unit)
        local isChannel = false
        if castDuration == nil then
            castDuration = UnitChannelDuration(unit)
            isChannel = true
        end
        local cd = C_Spell.GetSpellCooldownDuration(playerKick, true)
        if castDuration == nil or cd == nil then
            Hide(castBar)
            return
        end
        -- Clients with secret tags only let bars take tagged secrets, and cast
        -- and cooldown times aren't tagged. Secret times there leave it red.
        if Enum.SecretTag and (castDuration:HasSecretValues() or cd:HasSecretValues()) then
            Hide(castBar)
            return
        end

        local kick = castBar.bbpKickSoon or Build(castBar)
        local total = castDuration:GetTotalDuration()
        local remaining = castDuration:GetRemainingDuration()
        local cdRemaining = cd:GetRemainingDuration()

        local fill = castBar:GetStatusBarTexture()
        local atlas = fill:GetAtlas()
        if atlas then
            kick.purple:SetAtlas(atlas)
        else
            kick.purple:SetTexture(fill:GetTexture())
        end
        kick.purple:SetDesaturated(true)
        local color = BetterBlizzPlatesDB.castBarDelayedInterruptColor
        kick.purple:SetVertexColor(color[1], color[2], color[3])

        kick.magnifier:SetMinMaxValues(0, remaining)
        kick.magnifier:SetValue(cdRemaining)

        -- Casts fill left to right (value = elapsed), channels shrink right to left
        -- (value = remaining).
        local elapsedFill = kick.elapsedBar:GetStatusBarTexture()
        local chainBar = kick.chainBar
        kick.elapsedBar:SetMinMaxValues(0, total)
        chainBar:SetMinMaxValues(0, remaining)
        chainBar:SetValue(cdRemaining)
        chainBar:ClearAllPoints()
        kick.tick:ClearAllPoints()

        local chainFill = chainBar:GetStatusBarTexture()
        if isChannel then
            kick.elapsedBar:SetValue(remaining)
            chainBar:SetReverseFill(true)
            chainBar:SetPoint("TOPLEFT", castBar, "TOPLEFT")
            chainBar:SetPoint("BOTTOMRIGHT", elapsedFill, "BOTTOMRIGHT")
            kick.tick:SetPoint("TOPRIGHT", chainFill, "TOPLEFT")
            kick.tick:SetPoint("BOTTOMRIGHT", chainFill, "BOTTOMLEFT")
        else
            kick.elapsedBar:SetValue(castDuration:GetElapsedDuration())
            chainBar:SetReverseFill(false)
            chainBar:SetPoint("TOPLEFT", elapsedFill, "TOPRIGHT")
            chainBar:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT")
            kick.tick:SetPoint("TOPLEFT", chainFill, "TOPRIGHT")
            kick.tick:SetPoint("BOTTOMLEFT", chainFill, "BOTTOMRIGHT")
        end

        kick.purple:SetAlphaFromBoolean(notInterruptible, 0, 1)
        kick.tick:SetAlphaFromBoolean(notInterruptible, 0, 1)
        kick.purple:Show()
        kick.tick:Show()
    end
end
