local LSM = LibStub("LibSharedMedia-3.0")

local interruptSpells = {
    1766,  -- Kick (Rogue)
    2139,  -- Counterspell (Mage)
    6552,  -- Pummel (Warrior)
    19647, -- Spell Lock (Warlock)
    47528, -- Mind Freeze (Death Knight)
    57994, -- Wind Shear (Shaman)
    --91802, -- Shambling Rush (Death Knight)
    96231, -- Rebuke (Paladin)
    106839,-- Skull Bash (Feral)
    115781,-- Optical Blast (Warlock)
    116705,-- Spear Hand Strike (Monk)
    132409,-- Spell Lock (Warlock)
    119910,-- Spell Lock (Warlock Pet)
    89766, -- Axe Toss (Warlock Pet)
    171138,-- Shadow Lock (Warlock)
    147362,-- Countershot (Hunter)
    183752,-- Disrupt (Demon Hunter)
    34490, -- Silencing Shot (Hunter)
    187707,-- Muzzle (Hunter)
    212619,-- Call Felhunter (Warlock)
    --231665,-- Avengers Shield (Paladin)
    351338,-- Quell (Evoker)
    97547, -- Solar Beam
    78675, -- Solar Beam
    15487, -- Silence
    --47482, -- Leap (DK Transform)
}

-- Local variable to store the known interrupt spell ID
local knownInterruptSpellID = nil

-- Recheck interrupt spells when lock resummons/sacrifices pet
local petSummonSpells = {
    [30146] = true,  -- Summon Felguard (Demonology)
    [691]    = true,  -- Summon Felhunter (for Spell Lock)
    [108503] = true,  -- Grimoire of Sacrifice
}

-- Function to find and return the interrupt spell the player knows
local function GetInterruptSpell()
    for _, spellID in ipairs(interruptSpells) do
        if IsSpellKnownOrOverridesKnown(spellID) or (UnitExists("pet") and IsSpellKnownOrOverridesKnown(spellID, true)) or IsPlayerSpell(spellID) then
            knownInterruptSpellID = spellID
            petSummonSpells[spellID] = true
            return spellID
        elseif petSummonSpells[spellID] then
            petSummonSpells[spellID] = nil
        end
    end
    knownInterruptSpellID = nil
end
BBP.GetInterruptSpell = GetInterruptSpell

local IsSpellKnownOrOverridesKnown = IsSpellKnownOrOverridesKnown
local UnitCastingInfo = UnitCastingInfo
local UnitChannelInfo = UnitChannelInfo
local UnitIsFriend = UnitIsFriend
local UnitIsPlayer = UnitIsPlayer
local UnitIsUnit = UnitIsUnit
local UnitName = UnitName
local UnitReaction = UnitReaction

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

local useCustomCastbarTextureHooked = false
local classicFrames

local interruptedText = SPELL_FAILED_INTERRUPTED

local function OnEvent(self, event, unit, _, spellID)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if not petSummonSpells[spellID] then return end
    end
    if BetterBlizzPlatesDB.castBarRecolorInterrupt and BetterBlizzPlatesDB.enableCastbarCustomization then
        C_Timer.After(0.1, function()
            GetInterruptSpell()
            for _, namePlate in pairs(C_NamePlate.GetNamePlates()) do
                local frame = namePlate.UnitFrame
                BBP.CustomizeCastbar(frame, frame.unit)
            end
        end)
    end
end

local interruptSpellUpdate = CreateFrame("Frame")
if UnitClassBase("player") == "WARLOCK" then
    interruptSpellUpdate:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
end
interruptSpellUpdate:RegisterEvent("TRAIT_CONFIG_UPDATED")
interruptSpellUpdate:RegisterEvent("PLAYER_TALENT_UPDATE")
interruptSpellUpdate:SetScript("OnEvent", OnEvent)

local textureTable = {
    casting = "Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Filling-Standard.png",
    channeling = "Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Filling-Channel.png",
    uninterruptable = "Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Uninterruptable.png",
    interrupted = "Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Interrupted.png",
    default = "Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Filling-Standard.png",
}

local castColors = {
    casting = { 1.0, 0.7, 0.0 },         -- Orange (standard casting)
    channeling = { 0.0, 1.0, 0.0 },      -- Green (channeling)
    interrupted = { 1.0, 0.0, 0.0 },     -- Red (interrupted)
    --uninterruptable = { 0.7, 0.7, 0.7 }, -- Gray (uninterruptable) (classic bars have massive gray border, ignore gray color here)
    uninterruptable = { 1.0, 0.7, 0.0 },         -- Fallback to casting color
    default = { 1.0, 0.7, 0.0 },         -- Fallback to casting color
}
BBP.ClassicCastbarTextures = textureTable
BBP.ClassicCastColors = castColors

-- Castbar has a fade out animation after UNIT_SPELLCAST_STOP has triggered, reset castbar settings after this fadeout
local function ResetCastbarAfterFadeout(frame, unitToken)
    local enableCastbarCustomization = BetterBlizzPlatesDB.enableCastbarCustomization
    if not enableCastbarCustomization then return end

    if not (frame and (frame.CastBar or frame.castBar)) then return end
    if unitToken == "player" then return end

    local castBar = frame.CastBar or frame.castBar or frame.CastBarsContainer.castBar
    if castBar:IsForbidden() then return end

    C_Timer.After(0.5, function()
        if not castBar then return end
        local showCastBarIconWhenNoninterruptible = BetterBlizzPlatesDB.showCastBarIconWhenNoninterruptible
        local castBarIconScale = BetterBlizzPlatesDB.castBarIconScale
        local castBarHeight = BetterBlizzPlatesDB.castBarHeight
        local castBarTextScale = BetterBlizzPlatesDB.castBarTextScale
        local castBarEmphasisHealthbarColor = BetterBlizzPlatesDB.castBarEmphasisHealthbarColor

        local borderShieldSize = showCastBarIconWhenNoninterruptible and (castBarIconScale + 0.3) or castBarIconScale

        -- castBar:SetHeight(castBarHeight)
        -- castBar.Icon:SetScale(castBarIconScale)
        -- castBar.Spark:SetSize(4, castBarHeight + 5)
        -- castBar.Text:SetScale(castBarTextScale)
        -- castBar.BorderShield:SetScale(borderShieldSize)
        -- if (not castBar.casting and not castBar.channeling and not castBar.reverseChanneling) then
        --     castBar.BorderShield:Hide()
        -- end

        -- -- local castBarRecolor = BetterBlizzPlatesDB.castBarRecolor
        -- -- local useCustomCastbarTexture = BetterBlizzPlatesDB.useCustomCastbarTexture
        -- -- if (castBarRecolor or useCustomCastbarTexture) and castBar then
        -- --     castBar:SetStatusBarColor(1,0,0)
        -- -- end
        -- -- if BetterBlizzPlatesDB.castBarInterruptHighlighter then
        -- --     castBar:SetStatusBarColor(1,1,1)
        -- -- end

        -- if castBarEmphasisHealthbarColor then
        --     if not frame or frame:IsForbidden() then return end
        --     BBP.CompactUnitFrame_UpdateHealthColor(frame)
        -- end
    end)
end

function BBP.KeepKickColor(castBar)
    local db = BetterBlizzPlatesDB
    if not castBar.bbpKickColor or not db.castBarRecolorInterrupt or not db.enableCastbarCustomization then return end
    if castBar.barType == "interrupted" or (castBar.stoppedCast and not castBar.bbpChannelDone) then return end
    castBar:GetStatusBarTexture():SetDesaturated(true)
    castBar.colorActive = true
    castBar:SetStatusBarColor(unpack(castBar.bbpKickColor))
end

-- Cast emphasis
function BBP.CustomizeCastbar(frame, unitToken, event)
    local db = BetterBlizzPlatesDB
    local enableCastbarCustomization = db.enableCastbarCustomization
    if not enableCastbarCustomization then return end
    if unitToken == "player" then return end

    local castBar = frame.CastBar or frame.castBar or frame.CastBarsContainer.castBar
    if not castBar then return end
    if castBar:IsForbidden() then return end

    if not db.classicNameplates then
        if not frame.castBarIconFrame then
            frame.castBarIconFrame = CreateFrame("Frame", nil, frame.castBar)
            frame.castBarIconFrame:SetFrameStrata("HIGH")
            frame.castBarIconFrame:SetFrameLevel(frame.castBar:GetFrameLevel()+1)

            frame.castBarIconFrame.Icon = frame.castBarIconFrame:CreateTexture(nil, "OVERLAY", nil, 2)
            frame.castBarIconFrame.Icon:SetAllPoints(frame.castBarIconFrame)
            frame.castBarIconFrame.Icon:SetTexture(frame.castBar.Icon:GetTexture())
            frame.castBar.castBarIconFrame = frame.castBarIconFrame

            hooksecurefunc(frame.castBar.Icon, "SetTexture", function(self, tex)
                if frame:IsForbidden() then return end
                frame.castBarIconFrame.Icon:SetTexture(tex)
            end)
        end

        -- Keep castBarIconFrame position in sync with castBarIconXPos/YPos settings
        local iconXPos = db.castBarIconXPos or 0
        local iconYPos = db.castBarIconYPos or 0
        frame.castBarIconFrame:ClearAllPoints()
        frame.castBarIconFrame:SetPoint("CENTER", castBar, "LEFT", iconXPos, iconYPos)
    end

    -- if frame.ogParent then
    --     frame:SetParent(frame.ogParent)
    --     frame.ogParent = nil
    -- end

    local showCastBarIconWhenNoninterruptible = db.showCastBarIconWhenNoninterruptible
    local castBarIconScale = db.castBarIconScale
    --local borderShieldSize = castBarIconScale--showCastBarIconWhenNoninterruptible and (castBarIconScale * 1.2) or castBarIconScale
    local castBarTexture = castBar:GetStatusBarTexture()
    local castBarRecolor = db.castBarRecolor
    --local castBarDragonflightShield = db.castBarDragonflightShield
    local castBarHeight = db.castBarHeight
    local castBarTextScale = db.castBarTextScale
    local castBarCastColor = db.castBarCastColor
    local castBarNonInterruptibleColor = db.castBarNoninterruptibleColor
    local castBarChanneledColor = db.castBarChanneledColor
    local useCustomCastbarTexture = db.useCustomCastbarTexture
    local hideCastbarText = db.hideCastbarText
    local hideCastbarBorderShield = db.hideCastbarBorderShield
    local hideCastbarIcon = db.hideCastbarIcon
    local castBarIconPixelBorder = db.castBarIconPixelBorder
    local castBarPixelBorder = db.castBarPixelBorder

    if not castBarRecolor then
        if castBarTexture then
            castBarTexture:SetDesaturated(false)
        end
    end

    -- if event == "UNIT_SPELLCAST_CHANNEL_START" or event == "UNIT_SPELLCAST_START" then
    --     if not classicFrames then
    --         castBar:SetStatusBarColor(1,1,1)
    --     end
    -- end

    local spellName, spellID, notInterruptible, endTime, empoweredCast
    local casting, channeling
    local castStart, castDuration
    local _

    if frame.CastbarEmphasisActive then
        BBP.CompactUnitFrame_UpdateHealthColor(frame)
        castBar:SetHeight(castBarHeight)
        frame.CastBarsContainer:SetHeight(castBarHeight)
        castBar.Icon:SetScale(castBarIconScale)
        if frame.castBarIconFrame then
            frame.castBarIconFrame:SetScale(castBarIconScale)
        end
        if castBar.bbpClassicIcon then
            castBar.bbpClassicIcon:SetScale(castBarIconScale)
        end
        castBar.Spark:SetSize(4, castBarHeight + 5)
        castBar.Text:SetScale(castBarTextScale)
        --castBar.BorderShield:SetScale(borderShieldSize)
        frame.CastbarEmphasisActive = false
    end

    castBar.Text:SetScale(castBarTextScale)

    if castBarPixelBorder then
        BBP.SetupBorderOnFrame(castBar)
        if castBar.bbpBorderColor then
            BBP.ApplyCastbarBorderColor(castBar)
        end
    end
    if castBarIconPixelBorder then
        if not castBar.adjustedIcon then
            local iconTarget = frame.castBarIconFrame.Icon or frame.castBar.Icon
            if iconTarget then
                iconTarget:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                BBP.SetupBorderOnFrame(iconTarget)
                castBar.bbpIconBorder = iconTarget
                if castBar.bbpBorderColor then
                    BBP.ApplyCastbarBorderColor(castBar)
                end
            end
            castBar.adjustedIcon = true
        end
    end

    if UnitCastingInfo(unitToken) then
        casting = true
        spellName, _, _, castStart, endTime, _, _, notInterruptible, spellID = UnitCastingInfo(unitToken)
        castDuration = endTime - castStart
        if castBarRecolor then
            if castBarTexture then
                castBarTexture:SetDesaturated(true)
            end
            if not notInterruptible then
                castBar:SetStatusBarColor(unpack(castBarCastColor))
            else
                castBar:SetStatusBarColor(unpack(castBarNonInterruptibleColor))
            end
        end
    elseif UnitChannelInfo(unitToken) then
        spellName, _, _, castStart, endTime, _, notInterruptible, spellID, empoweredCast = UnitChannelInfo(unitToken)
        if empoweredCast then
            casting = true
            channeling= false
        else
            casting = false
            channeling = true
        end
        castDuration = endTime - castStart
        if castBarRecolor then
            if castBarTexture then
                castBarTexture:SetDesaturated(true)
            end
            if not notInterruptible then
                castBar:SetStatusBarColor(unpack(castBarChanneledColor))
            else
                castBar:SetStatusBarColor(unpack(castBarNonInterruptibleColor))
            end
        end
    end

    -- if useCustomCastbarTexture then
    --     local textureName = BetterBlizzPlatesDB.customCastbarTexture
    --     local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
    --     local bgTextureName = BetterBlizzPlatesDB.customCastbarBGTexture
    --     local bgTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, bgTextureName)
    --     local changeBgTexture = BetterBlizzPlatesDB.useCustomCastbarBGTexture
    --     castBar:SetStatusBarTexture(texturePath)
    --     if castBarTexture then
    --         castBarTexture:SetDesaturated(true)
    --         if changeBgTexture and castBar.Background then
    --             local bgColor = BetterBlizzPlatesDB.castBarBackgroundColor
    --             castBar.Background:SetDesaturated(true)
    --             castBar.Background:SetTexture(bgTexture)
    --             castBar.Background:SetAllPoints(castBar)
    --             if notInterruptible and BetterBlizzPlatesDB.redBgCastColor then
    --                 castBar.Background:SetVertexColor(1,0,0,1)
    --             else
    --                 castBar.Background:SetVertexColor(unpack(bgColor))
    --             end
    --         end
    --     end
    --     if not castBarRecolor then
    --         castBarTexture:SetDesaturated(true)
    --         if notInterruptible then
    --             castBar:SetStatusBarColor(unpack(castBarNonInterruptibleColor))
    --         elseif casting then
    --             if not frame.emphasizedCast then
    --                 castBar:SetStatusBarColor(unpack(castBarCastColor))
    --             end
    --         elseif channeling then
    --             if not frame.emphasizedCast then
    --                 castBar:SetStatusBarColor(unpack(castBarChanneledColor))
    --             end
    --         end
    --     end
    -- end

    local useCustomFont = BetterBlizzPlatesDB.useCustomFont
    if useCustomFont then
        BBP.SetFontBasedOnOption(castBar.Text, 12, "OUTLINE")
    else
        local f = castBar.Text:GetFont()
        castBar.Text:SetFont(f, 12, "OUTLINE, SLUG")
    end

    if hideCastbarText then
        local text = castBar.Text:GetText()
        -- First, check if 'text' is not nil and then check its content
        if db.hideCastbarTextInt then
            if not castBar.interruptedBy then
                castBar.Text:SetAlpha(0)
            end
        elseif text and (string.match(text, interruptedText) or string.match(text, "%b[]")) then
            -- If the text contains "Interrupted" or is within square brackets, ensure it's visible
            castBar.Text:SetAlpha(1)
        else
            -- For all other cases, including when 'text' is nil, hide the text
            castBar.Text:SetAlpha(0)
        end
    end


    if db.hideNameDuringCast then
        if (casting or channeling) then
            frame.castHiddenName = true
            frame.name:SetText("")
            if frame.specNameText then
                frame.specNameText:SetText("")
            end
        end

        if not castBar.hideNameWhileCasting then
            hooksecurefunc(castBar, "Hide", function(self)
                if frame:IsForbidden() or not self.unit then return end
                if frame.castHiddenName then
                    frame.castHiddenName = nil
                    CompactUnitFrame_UpdateName(frame)
                end
            end)
            castBar.hideNameWhileCasting = true
        end

    end

    if hideCastbarBorderShield then
        castBar.BorderShield:SetTexture(nil)
    else
        --castBar.BorderShield:SetTexture(nil)
        castBar.BorderShield:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Shield.png")
    -- else
    --     castBar.BorderShield:SetAtlas("nameplates-InterruptShield")
    end

    castBar.Icon:SetScale(castBarIconScale)
    if frame.castBarIconFrame then
        frame.castBarIconFrame:SetScale(castBarIconScale)
        castBar.BorderShield:SetParent(frame.castBarIconFrame)
    end
    if castBar.bbpClassicIcon then
        castBar.bbpClassicIcon:SetScale(castBarIconScale)
    end
    --castBar.BorderShield:SetScale(borderShieldSize)
    castBar:SetHeight(castBarHeight)
    frame.CastBarsContainer:SetHeight(castBarHeight)
    castBar.Spark:SetSize(4, castBarHeight) --4 width, 5 height original
    castBar.Text:SetScale(castBarTextScale)

    if not hideCastbarIcon then
        if showCastBarIconWhenNoninterruptible and notInterruptible then
            castBar.BorderShield:SetDrawLayer("OVERLAY", 5)
            castBar.Icon:Show()
            castBar.Icon:SetDrawLayer("OVERLAY", 6)
        else
            if (casting or channeling) and not notInterruptible then
                castBar.Icon:Show() --attempt to fix icon randomly not showing (blizz bug)
            elseif not castBar:IsVisible() then
                castBar.Icon:Hide()
            end
        end
    else
        castBar.Icon:Hide()
        castBar.Icon:SetAlpha(0)
    end

    if castBar.oldParent then
        --castBar:SetParent(castBar.oldParent)
        castBar:SetFrameStrata("MEDIUM")
        castBar.oldParent = nil
    end

    local function ApplyCastBarEmphasisSettings(castBar, castEmphasis, castBarTexture)
        local castBarEmphasisColor = db.castBarEmphasisColor
        local castBarEmphasisText = db.castBarEmphasisText
        local castBarEmphasisIcon = db.castBarEmphasisIcon
        local castBarEmphasisHeight = db.castBarEmphasisHeight
        local castBarEmphasisSpark = db.castBarEmphasisSpark
        --local castBarEmphasisTexture = db.castBarEmphasisTexture
        local castBarEmphasisHealthbarColor = db.castBarEmphasisHealthbarColor
        local castBarEmphasisTextScale = db.castBarEmphasisTextScale
        local castBarEmphasisIconScale = db.castBarEmphasisIconScale
        local castBarEmphasisHeightValue = db.castBarEmphasisHeightValue
        local castBarEmphasisSparkHeight = db.castBarEmphasisSparkHeight

        frame.CastbarEmphasisActive = true

        local r,g,b

        if db.castBarEmphasisSelfColor and UnitIsUnit(unitToken.."target", "player") and not UnitIsPlayer(frame.unit) and not BBP.isInPvP then
            r,g,b = unpack(db.castBarEmphasisSelfColorRGB)
        else
            r,g,b = castEmphasis.entryColors.text.r, castEmphasis.entryColors.text.g, castEmphasis.entryColors.text.b
        end

        if not castBar.oldParent then
            castBar.oldParent = castBar:GetParent()
            --castBar:SetParent(BBP.OverlayFrame)
            castBar:SetFrameStrata("HIGH")
        end

        if castBarEmphasisColor and castEmphasis.entryColors then
            if castBarTexture then
                castBarTexture:SetDesaturated(true)
            end
            castBar:SetStatusBarColor(r, g, b)
        end

        if castBarEmphasisText then
            castBar.Text:SetScale(castBarEmphasisTextScale)
        end

        if castBarEmphasisIcon then
            castBar.Icon:SetScale(castBarEmphasisIconScale)
            if frame.castBarIconFrame then
                frame.castBarIconFrame:SetScale(castBarEmphasisIconScale)
            end
            if castBar.bbpClassicIcon then
                castBar.bbpClassicIcon:SetScale(castBarEmphasisIconScale)
            end
            --castBar.BorderShield:SetScale(castBarEmphasisIconScale - 0.4)
        end

        if castBarEmphasisHeight then
            castBar:SetHeight(castBarEmphasisHeightValue)
            frame.CastBarsContainer:SetHeight(castBarEmphasisHeightValue)
            if not castBarEmphasisSpark then
                castBar.Spark:SetSize(4, castBarEmphasisHeightValue + 22)
            end
        end

        if castBarEmphasisSpark then
            castBar.Spark:SetSize(4, castBarEmphasisSparkHeight)
        end

        if castBarEmphasisHealthbarColor then
            if frame then
                frame.healthBar:SetStatusBarColor(r, g, b)
            end
        end

        -- if castBarEmphasisTexture then
        --     local textureName = db.customCastbarTexture
        --     local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
        --     castBarTexture:SetTexture(texturePath)
        -- end
    end

    local enableCastbarEmphasis = db.enableCastbarEmphasis
    local castBarEmphasisOnlyInterruptable = db.castBarEmphasisOnlyInterruptable
    local castEmphasisList = db.castEmphasisList
    local castBarRecolorInterrupt = db.castBarRecolorInterrupt
    local castBarNoInterruptColor = db.castBarNoInterruptColor
    local castBarDelayedInterruptColor = db.castBarDelayedInterruptColor

    if castBarRecolorInterrupt then
        if spellName or spellID then
            castBar.bbpKickColor = nil
            local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(unitToken)
            if not isFriend then
                --for _, interruptSpellIDx in ipairs(interruptSpellIDs) do
                if not knownInterruptSpellID then
                    GetInterruptSpell()
                end
                if knownInterruptSpellID then
                    local start, duration = GetSpellCooldown(knownInterruptSpellID)
                    local cooldownRemaining = start + duration - GetTime()
                    local castRemaining = (endTime / 1000) - GetTime()
                    local totalCastTime = (endTime / 1000) - (castStart / 1000)

                    if not notInterruptible then
                        if castBar.spark and castBar.spark:IsShown() then
                            castBar.spark:Hide()
                        end
                        if cooldownRemaining > 0 and cooldownRemaining > castRemaining then
                            if castBarTexture then
                                castBarTexture:SetDesaturated(true)
                            end
                            castBar.colorActive = true
                            castBar.bbpKickColor = castBarNoInterruptColor
                            castBar:SetStatusBarColor(unpack(castBarNoInterruptColor))
                        elseif cooldownRemaining > 0 and cooldownRemaining <= castRemaining then
                            if castBarTexture then
                                castBarTexture:SetDesaturated(true)
                            end
                            castBar.colorActive = true
                            castBar.bbpKickColor = castBarDelayedInterruptColor
                            castBar:SetStatusBarColor(unpack(castBarDelayedInterruptColor))

                            if cooldownRemaining < castRemaining then
                                if not castBar.spark then
                                    castBar.spark = castBar:CreateTexture(nil, "OVERLAY")
                                    castBar.spark:SetColorTexture(0, 1, 0, 1) -- Solid green color with full opacity
                                    castBar.spark:SetSize(2, castBar:GetHeight())
                                    --castBar.spark:SetBlendMode("ADD")
                                    --castBar.spark:SetVertexColor(0, 1, 0)
                                end

                                -- Calculate the interrupt percentage
                                local interruptPercent = (totalCastTime - castRemaining + cooldownRemaining) / totalCastTime

                                -- Adjust the spark position based on the percentage, reverse if channeling
                                local sparkPosition
                                if channeling then
                                    -- Channeling: reverse the direction, starting from the right
                                    sparkPosition = (1 - interruptPercent) * castBar:GetWidth()
                                else
                                    -- Casting: normal direction, from left to right
                                    sparkPosition = interruptPercent * castBar:GetWidth()
                                    if empoweredCast then
                                        sparkPosition = sparkPosition * 0.7 -- ? idk why but on empowered casts it needs to be roughly 30% to the left compared to cast/channel
                                    end
                                end

                                castBar.spark:SetPoint("CENTER", castBar, "LEFT", sparkPosition, 0)
                                castBar.spark:Show()

                                -- Schedule the color update for when the interrupt will be ready
                                C_Timer.After(cooldownRemaining, function()
                                    if castBar then
                                        castBar.bbpKickColor = nil
                                        if not castBarRecolor and not useCustomCastbarTexture then
                                            if castBarTexture then
                                                castBarTexture:SetDesaturated(false)
                                            end
                                            if not classicFrames then
                                                castBar:SetStatusBarColor(1, 1, 1)
                                            else
                                                local color = castColors[castBar.barType] or castColors.default
                                                castBar:SetStatusBarColor(unpack(color))
                                            end
                                        else
                                            if casting then
                                                castBar:SetStatusBarColor(unpack(castBarCastColor))
                                            elseif channeling then
                                                castBar:SetStatusBarColor(unpack(castBarChanneledColor))
                                            end
                                        end
                                        -- Hide the spark once the interrupt is ready
                                        if castBar.spark then
                                            castBar.spark:Hide()
                                        end
                                    end
                                end)
                            else
                                if castBar.spark then
                                    castBar.spark:Hide()
                                end
                            end
                        else
                            if not castBarRecolor and not useCustomCastbarTexture then
                                if castBarTexture then
                                    castBarTexture:SetDesaturated(false)
                                end
                                if not classicFrames then
                                    castBar:SetStatusBarColor(1, 1, 1)
                                else
                                    local color = castColors[castBar.barType] or castColors.default
                                    castBar:SetStatusBarColor(unpack(color))
                                end
                            else
                                if casting then
                                    castBar:SetStatusBarColor(unpack(castBarCastColor))
                                elseif channeling then
                                    castBar:SetStatusBarColor(unpack(castBarChanneledColor))
                                end
                            end
                            if castBar.spark then
                                castBar.spark:Hide()
                            end
                        end
                    end
                end
            end
        else
            BBP.KeepKickColor(castBar)
        end
    end

    if enableCastbarEmphasis then
        if spellName or spellID then
            local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(unitToken)
            if not isFriend then
                if castBarEmphasisOnlyInterruptable and notInterruptible then
                    -- Skip emphasizing non-kickable casts when configured to do so
                    return
                end

                for _, castEmphasis in ipairs(castEmphasisList) do
                    local isMatch
                    if castEmphasis.id then
                        isMatch = (spellID and castEmphasis.id == spellID)
                    elseif castEmphasis.name then
                        isMatch = (spellName and strlower(castEmphasis.name) == strlower(spellName))
                    end

                    if isMatch then
                        if castEmphasis.onMeOnly and not UnitIsPlayer(frame.unit) and not BBP.isInPvP then
                            if UnitIsUnit(unitToken.."target", "player") then
                                ApplyCastBarEmphasisSettings(castBar, castEmphasis, castBarTexture)
                                frame.emphasizedCast = castEmphasis
                            end
                        else
                            ApplyCastBarEmphasisSettings(castBar, castEmphasis, castBarTexture)
                            frame.emphasizedCast = castEmphasis
                        end
                        return
                    end

                    frame.emphasizedCast = nil
                end
            end
        end
    end
end


-- Hide npcs from list
function BBP.HideCastbar(frame, unitToken)
    local castBar = frame.CastBar or frame.castBar or frame.CastBarsContainer.castBar
    if not castBar then return end
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or BBP.InitializeNameplateSettings(frame)
    local info = frame.BetterBlizzPlates.unitInfo or BBP.GetNameplateUnitInfo(frame)

    castBar.hideThis = false

    if not config.showCastbarIfTarget or BBP.needsUpdate then
        config.showCastbarIfTarget = BetterBlizzPlatesDB.showCastbarIfTarget
        config.hideCastbarWhitelistOn = BetterBlizzPlatesDB.hideCastbarWhitelistOn
        config.onlyShowInterruptableCasts = BetterBlizzPlatesDB.onlyShowInterruptableCasts
        config.hideNpcCastbar = BetterBlizzPlatesDB.hideNpcCastbar
        config.hideCastbarFriendly = BetterBlizzPlatesDB.hideCastbarFriendly
        config.hideCastbarEnemy = BetterBlizzPlatesDB.hideCastbarEnemy
    end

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
            castBar.hideThis = true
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
            castBar.hideThis = true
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
            castBar.hideThis = true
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
            castBar.hideThis = true
            castBar:Hide()
        end
        if config.hideNpcCastbar then
            if info and not info.isPlayer then
                castBar.hideThis = true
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

local function GetColoredTargetString(name, class)
    if not name then return nil end
    if class then
        local color = BBP.GetClassColor(class)
        if color then
            return color:WrapTextInColorCode(name)
        end
    end
    return name
end

local function GetCastbarTargetSuffix(unit)
    if not unit then return end
    if BetterBlizzPlatesDB.targetTextTestMode then
        local class = UnitClassBase("player")
        return GetColoredTargetString(GetUnitName("player"), class)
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
    return GetColoredTargetString(name, class)
end

function BBP.SetCastbarSpellText(castBar, spellName, unit)
    if not spellName then return end
    if BetterBlizzPlatesDB.showNameplateTargetText and BetterBlizzPlatesDB.castbarTargetTextInsideBar then
        local coloredName = GetCastbarTargetSuffix(unit or castBar.unit)
        if coloredName then
            castBar.Text:SetText(spellName .. ": " .. coloredName)
            return
        end
    end
    castBar.Text:SetText(spellName)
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

-- Update text and color based on the target
function BBP.UpdateNameplateTargetText(frame, unit)
    if not unit then return end
    local db = BetterBlizzPlatesDB
    if not db.showNameplateTargetText then
        if frame.TargetText then frame.TargetText:SetText("") end
        return
    end
    local castBar = frame.CastBar or frame.castBar or frame.CastBarsContainer.castBar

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
        local castBarVisible = castBar and castBar:IsShown() and not frame.hideCastInfo
        local anchorTo = (useCastbarAnchor and castBarVisible) and castBar or frame.HealthBarsContainer
        frame.TargetText:SetParent((useCastbarAnchor and castBarVisible) and castBar or (frame.bbpOverlay or frame.healthBar))

        local name = GetUnitName("player")
        local class = UnitClassBase("player")
        if class then
            local color = BBP.GetClassColor(class)
            if color then
                name = color:WrapTextInColorCode(name)
            end
        end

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

    local isCasting = castBar and (castBar.casting or castBar.channeling)
    local castBarVisible = isCasting and castBar:IsShown() and not frame.hideCastInfo

    if castBarVisible then
        local name = UnitSpellTargetName(unit)
        if name then
            local class = UnitIsPlayer(unit .. "target") and UnitSpellTargetClass(unit)
            if class then
                local color = BBP.GetClassColor(class)
                if color then
                    name = color:WrapTextInColorCode(name)
                end
            end

            local anchorTo = useCastbarAnchor and castBar or frame.HealthBarsContainer
            frame.TargetText:SetParent(useCastbarAnchor and castBar or (frame.bbpOverlay or frame.healthBar))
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
                local class
                if UnitIsPlayer(targetUnit) then
                    class = UnitClassBase(targetUnit)
                end
                if class then
                    local color = BBP.GetClassColor(class)
                    if color then
                        name = color:WrapTextInColorCode(name)
                    end
                end
                local anchorTo = (useCastbarAnchor and castBarVisible) and castBar or frame.HealthBarsContainer
                frame.TargetText:SetParent((useCastbarAnchor and castBarVisible) and castBar or (frame.bbpOverlay or frame.healthBar))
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

function BBP.UpdateCastTimer(frame, unit)
    local castBar = frame.CastBar or frame.castBar or frame.CastBarsContainer.castBar
    if not frame.CastTimerFrame then
        frame.CastTimerFrame = CreateFrame("Frame", nil, castBar)
        frame.CastTimer = frame.CastTimerFrame:CreateFontString(nil, "BACKGROUND", "GameFontNormalSmall")
        --nameplate.CastTimer:SetPoint("LEFT", nameplate, "BOTTOMRIGHT", -10, 15)
        frame.CastTimer:SetPoint("LEFT", castBar, "RIGHT", 5, 0)
        local npTextSize = BetterBlizzPlatesDB.npCastTimerSize or BetterBlizzPlatesDB.npTargetTextSize
        BBP.SetFontBasedOnOption(frame.CastTimer, npTextSize or 12, "OUTLINE, SLUG")
        frame.CastTimer:SetTextColor(1, 1, 1)
    end

    local duration = UnitCastingDuration(unit)
    if not duration then
        duration = UnitChannelDuration(unit)
    end

    if duration and frame and frame.healthBar and frame.healthBar:IsShown() and not frame.hideCastInfo then
        frame.CastTimerFrame:Show()
        frame.CastTimer:SetText(string.format("%.1f", duration:GetRemainingDuration()))
        C_Timer.After(0.1, function()
            BBP.UpdateCastTimer(frame, unit)
        end)
    else
        frame.CastTimerFrame:Hide()
        frame.CastTimer:SetText("")
        if BetterBlizzPlatesDB.showNameplateTargetText and frame.unit then
            BBP.UpdateNameplateTargetText(frame, frame.unit)
        end
    end
end

local function UnitTokenFromGUIDClassic(guid)
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        if frame and frame.unit and UnitGUID(frame.unit) == guid then
            return frame.unit
        end
    end
    return nil
end

local UnitTokenFromGUID = UnitTokenFromGUID or UnitTokenFromGUIDClassic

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
                        colorStr = BBP.GetClassColor(class).colorStr
                    end
                    local interruptedByName = string.format("|c%s[%s]|r", colorStr, name)
                    local castBar = frame.CastBar or frame.castBar or frame.CastBarsContainer.castBar
                    castBar.interruptedBy = interruptedByName
                    castBar.Text:SetText(interruptedByName)
                    local useCustomCastbarTexture = BetterBlizzPlatesDB.useCustomCastbarTexture
                    local castBarTexture = castBar:GetStatusBarTexture()
                    local castHighlighter = BetterBlizzPlatesDB.castBarInterruptHighlighter
                    if castBarTexture and not useCustomCastbarTexture and castHighlighter then
                        castBarTexture:SetDesaturated(false)
                        if not classicFrames then
                            castBar:SetStatusBarColor(1,1,1)
                        else
                            local color = castColors[castBar.barType] or castColors.default
                            castBar:SetStatusBarColor(unpack(color))
                        end
                    end
                    if classicFrames then
                        castBar:SetStatusBarColor(1,0,0)
                    end

                    local castbarQuickHide = BetterBlizzPlatesDB.castbarQuickHide
                    local castbarQuickHideAlways = castbarQuickHide and BetterBlizzPlatesDB.castbarQuickHideAlways
                    if (castbarQuickHide or BetterBlizzPlatesDB.hideCastbar) and not castbarQuickHideAlways then
                        local nameplateResourceUnderCastbar = BetterBlizzPlatesDB.nameplateResourceOnTarget == "1" and BetterBlizzPlatesDB.nameplateResourceUnderCastbar
                        castBar:Show()

                        if nameplateResourceUnderCastbar and UnitIsUnit(destUnit, "target") then
                            BBP.UpdateNameplateResourcePositionForCasting(nameplate)
                        end

                        -- C_Timer.After(0.5, function()
                        --     if not UnitCastingInfo(destUnit) and not UnitChannelInfo(destUnit) then
                        --         if frame and castBar then
                        --             castBar:PlayFadeAnim()
                        --             if nameplateResourceUnderCastbar and UnitIsUnit(destUnit, "target") then
                        --                 BBP.UpdateNameplateResourcePositionForCasting(nameplate)
                        --             end
                        --         end
                        --     end
                        -- end)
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
    classicFrames = BetterBlizzPlatesDB.classicNameplates
    if not BetterBlizzPlatesDB.castbarEventsOn then
        if BetterBlizzPlatesDB.showNameplateCastbarTimer or BetterBlizzPlatesDB.showNameplateTargetText or BetterBlizzPlatesDB.enableCastbarCustomization or BetterBlizzPlatesDB.hideCastbar then
            if BetterBlizzPlatesDB.interruptedByIndicator and not interruptCombatLog then
                castbarEventFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
                interruptCombatLog = true
            end

            BetterBlizzPlatesDB.castbarEventsOn = true
        end
    else
        if BetterBlizzPlatesDB.enableCastbarCustomization and BetterBlizzPlatesDB.interruptedByIndicator and not interruptCombatLog then
            castbarEventFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
            interruptCombatLog = true
        else
            castbarEventFrame:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
            interruptCombatLog = false
        end
        if not BetterBlizzPlatesDB.showNameplateCastbarTimer and not BetterBlizzPlatesDB.showNameplateTargetText and not BetterBlizzPlatesDB.enableCastbarCustomization and not BetterBlizzPlatesDB.hideCastbar then
            castbarEventFrame:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")

            BetterBlizzPlatesDB.castbarEventsOn = false
            interruptCombatLog = false
        end
    end
    if BetterBlizzPlatesDB.enableCastbarCustomization and BetterBlizzPlatesDB.castBarInterruptHighlighter and not castbarOnUpdateHooked then
        hooksecurefunc(NamePlateCastingBarMixin, "OnUpdate", function(self, event, ...)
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
                            castBar.colorActive = true
                            castBar:SetStatusBarColor(unpack(color)) -- Color for highlight (e.g., green)
                        else
                            local colorDontInterrupt = db.castBarInterruptHighlighterColorDontInterrupt
                            if colorDontInterrupt then
                                local color = db.castBarInterruptHighlighterDontInterruptRGB
                                if castBarTexture then
                                    castBarTexture:SetDesaturated()
                                end
                                castBar.colorActive = true
                                castBar:SetStatusBarColor(unpack(color)) -- Color for no interrupt (e.g., red)
                            else
                                castBar.colorActive = false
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
                                else
                                    local color = castColors[castBar.barType] or castColors.default
                                    castBar:SetStatusBarColor(unpack(color))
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
                        else
                            local color = castColors[castBar.barType] or castColors.default
                            castBar:SetStatusBarColor(unpack(color))
                        end
                    end
                end
            end
        end)
        castbarOnUpdateHooked = true
    end
end

local function ClassicCastbarAdjustments(self, event, frame)
    local castBarTexture = self:GetStatusBarTexture()

    local texture = textureTable[self.barType] or textureTable.default
    if castBarTexture then
        castBarTexture:SetDrawLayer("BORDER", 0)
    end

    if BetterBlizzPlatesDB.castBarRecolor or BetterBlizzPlatesDB.useCustomCastbarTexture then
        if castBarTexture then
            castBarTexture:SetDesaturated(true)
        end
        if BetterBlizzPlatesDB.castBarRecolor and not BetterBlizzPlatesDB.useCustomCastbarTexture then
            self:SetStatusBarTexture(texture)
        end
        if not self.colorActive then
            if self.barType == "uninterruptable" then
                self:SetStatusBarColor(unpack(BetterBlizzPlatesDB.castBarNoninterruptibleColor))
            elseif self.barType == "casting" then
                self:SetStatusBarColor(unpack(BetterBlizzPlatesDB.castBarCastColor))
            elseif self.barType == "channeling" then
                self:SetStatusBarColor(unpack(BetterBlizzPlatesDB.castBarChanneledColor))
            elseif self.barType == "interrupted" then
                self:SetStatusBarColor(1,0,0)
            else
                --self.barType = nil
            end
        end
    else
        if not BetterBlizzPlatesDB.classicNameplates then
            self:SetStatusBarTexture(texture)
            if BetterBlizzPlatesDB.enableCastbarCustomization and not BetterBlizzPlatesDB.useCustomCastbarBGTexture and BetterBlizzPlatesDB.castBarPixelBorder then -- if castbar customization, but not 
                local sbt = self:GetStatusBarTexture()
                if sbt then
                    sbt:SetTexCoord(0.05, 0.95, 0.05, 0.95)
                end
                if self.bbpBackground then
                    local tex = self.bbpBackground
                    if tex then
                        self.bbpBackground:SetTexCoord(0.05, 0.95, 0.05, 0.95)
                    end
                end
            end
            if not self.colorActive then
                if castBarTexture then
                    castBarTexture:SetDesaturated(false)
                end
                self:SetStatusBarColor(1,1,1)
            end
        else
            local color = castColors[self.barType] or castColors.default
            if not self.colorActive then
                self:SetStatusBarColor(unpack(color))
            end
        end
    end

    if event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" or event == "UNIT_SPELLCAST_FAILED" then
        if not self.colorActive then
            if castBarTexture then
                castBarTexture:SetDesaturated(false)
            end
            if classicFrames then
                local color = castColors[self.barType] or castColors.default
                self:SetStatusBarColor(unpack(color))
            else
                self:SetStatusBarColor(1,1,1)
            end
        end
        --self.barType = "interrupted"
        if event == "UNIT_SPELLCAST_FAILED" then --only change text when its actually interrupted, "STOP" events proc on finished casts
            self.Text:SetText(interruptedText or "Interrupted")
        end
        return
    end

    if event == "UNIT_SPELLCAST_INTERRUPTED" then
        --self.barType = "interrupted"
        self.Text:SetText(interruptedText or "Interrupted")
    else
        --self.barType = nil
    -- elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
    --     self.barType = "interrupted"
    end

    if BetterBlizzPlatesDB.useCustomCastbarTexture then

        local textureName = BetterBlizzPlatesDB.customCastbarTexture
        local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
        local nonInterruptibleTextureName = BetterBlizzPlatesDB.customCastbarNonInterruptibleTexture
        local nonInterruptibleTexturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, nonInterruptibleTextureName)
        if self.barType == "uninterruptable" then
            texture = nonInterruptibleTexturePath
        else
            texture = texturePath
        end

        self:SetStatusBarTexture(texture)
        if castBarTexture then
            castBarTexture:SetDesaturated(true)
        end
    end

    if self.bbpBackground then
        if BetterBlizzPlatesDB.useCustomCastbarBGTexture then
            local bgTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, BetterBlizzPlatesDB.customCastbarBGTexture)
            local bgColor = BetterBlizzPlatesDB.castBarBackgroundColor
            self.bbpBackground:SetDesaturated(true)
            self.bbpBackground:SetTexture(bgTexture)
            self.bbpBackground:SetAllPoints(self)
            if self.notInterruptible and BetterBlizzPlatesDB.redBgCastColor then
                self.bbpBackground:SetVertexColor(1,0,0,1)
            else
                self.bbpBackground:SetVertexColor(unpack(bgColor))
            end
            self.bbpBgChanged = true
        elseif self.bbpBgChanged then
            self.bbpBackground:SetDesaturated(false)
            self.bbpBackground:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Background.png")
            self.bbpBackground:SetVertexColor(1,1,1,1)
            self.bbpBgChanged = nil
        end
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

local function SyncTradeSkillCast(castBar)
    local unit = castBar.unit
    if castBar.bbpTradeSkill == unit and BetterBlizzPlatesDB.showTradeSkillCasts then return end
    StopTradeSkillCast(castBar)
    if unit and BetterBlizzPlatesDB.showTradeSkillCasts then
        StartTradeSkillCast(castBar, UnitChannelInfo(unit) ~= nil)
    end
end

function BBP.HookCastbarOnEvent(frame)
    SyncTradeSkillCast(frame.castBar)
    if not frame.hookedCastbarOnEvent then
        hooksecurefunc(frame.castBar, "SetUnit", SyncTradeSkillCast)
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
                    castBar.bbpKickColor = nil
                    castBar.colorActive = false
                end
                BBP.CastbarOnEvent(frame, event)
            end
        end)
        BBP.CastbarTargetText(frame.castBar)
        frame.hookedCastbarOnEvent = true
    end
    BBP.CastbarOnEvent(frame)
end

function BBP.CastbarOnEvent(frame, event)
    if not frame then return end
    local unit = frame.unit
    local db = BetterBlizzPlatesDB
    local alwaysHideFriendlyCastbar = db.alwaysHideFriendlyCastbar
    local alwaysHideEnemyCastbar = db.alwaysHideEnemyCastbar
    local hideCastbar = db.hideCastbar
    local castBarRecolor = BetterBlizzPlatesDB.castBarRecolor
    local enableCastbarCustomization = db.enableCastbarCustomization
    local classicFrames = BetterBlizzPlatesDB.classicNameplates
    local useCustomCastbarTexture = db.useCustomCastbarTexture
    local showNameplateTargetText = db.showNameplateTargetText
    local showNameplateCastbarTimer = db.showNameplateCastbarTimer
    local castBar = frame.CastBar or frame.castBar or frame.CastBarsContainer.castBar
    castBar.recolor = castBarRecolor or (useCustomCastbarTexture and not BetterBlizzPlatesDB.classicNameplates)

    local name, notInterruptible
    local casting, channeling

    local castName, _, _, _, _, _, _, csNotInterruptible = UnitCastingInfo(unit)
    if castName then
        casting = true
        name = castName
        notInterruptible = csNotInterruptible
    else
        local channelName, _, _, _, _, _, chNotInterruptible = UnitChannelInfo(unit)
        if channelName then
            channeling= true
            name = channelName
            notInterruptible = chNotInterruptible
        end
    end

    if name then
        BBP.SetCastbarSpellText(castBar, name, unit)
    end
    castBar.notInterruptible = notInterruptible or false

    if db.castBarFullTextWidth then
        castBar.Text:SetWidth(castBar:GetWidth() + 250)
    else
        castBar.Text:SetWidth(castBar:GetWidth() + 4)
    end
    if classicFrames then
        local color = castColors[castBar.barType] or castColors.default
        castBar:SetStatusBarColor(unpack(color))
    end

    if not enableCastbarCustomization then
        castBar.Icon:Show()
    end

    -- if notInterruptible then
    --     castBar.barType = "uninterruptable"
    -- elseif casting then
    --     castBar.barType = "casting"
    -- elseif channeling then
    --     castBar.barType = "channeling"
    -- elseif event == "UNIT_SPELLCAST_INTERRUPTED" then--or event == "UNIT_SPELLCAST_FAILED" then
    --     castBar.barType = "interrupted"
    -- else
    --     -- if frame.castBar.barType == "casting"
    --     -- frame.castBar.barType = "casting"
    --     --frame.castBar.barType = "finished"
    -- end

    ClassicCastbarAdjustments(castBar, event, frame)

    if not castBar.newHook then
        castBar.newHook = true

        -- Get rid off green color at end of finished cast etc
        hooksecurefunc(castBar, "SetStatusBarColor", function(self)
            if self.changing or self.colorActive then return end
            self.changing = true
            if self.recolor then
                if self.barType == "uninterruptable" then
                    self:SetStatusBarColor(unpack(BetterBlizzPlatesDB.castBarNoninterruptibleColor))
                elseif self.barType == "casting" then
                    self:SetStatusBarColor(unpack(BetterBlizzPlatesDB.castBarCastColor))
                elseif self.barType == "channeling" then
                    self:SetStatusBarColor(unpack(BetterBlizzPlatesDB.castBarChanneledColor))
                elseif self.barType == "interrupted" then
                    self:SetStatusBarColor(1,0,0)
                elseif self.barType == "finished" then
                    self:SetStatusBarColor(0,1,0)
                else
                    self:SetStatusBarColor(unpack(BetterBlizzPlatesDB.castBarCastColor))
                end
            else
                if classicFrames then
                    local color = castColors[self.barType] or castColors.default
                    self:SetStatusBarColor(unpack(color))
                else
                    self:SetStatusBarColor(1,1,1)
                end
            end
            self.changing = false
        end)

        hooksecurefunc(frame.castBar, "PlayFinishAnim", function(self)
            if frame.castBar:IsForbidden() then return end
            if BetterBlizzPlatesDB.useCustomCastbarTexture then
                local textureName = BetterBlizzPlatesDB.customCastbarTexture
                local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
                frame.castBar:SetStatusBarTexture(texturePath)
                if frame.castBar.lastColor then
                    frame.castBar:SetStatusBarColor(unpack(frame.castBar.lastColor))
                end
            else
                ClassicCastbarAdjustments(self, self.updateEvent, frame)
            end
        end)

    end

    -- local cb = frame.castBar
    -- if classicFrames then
    --     if cb.barType == "uninterruptable" then
    --         cb:SetStatusBarColor(0.7, 0.7, 0.7, 1)
    --     elseif cb.casting then
    --         cb:SetStatusBarColor(1, 0.7, 0, 1)
    --     elseif cb.channeling then
    --         cb:SetStatusBarColor(0.0, 1.0, 0.0)
    --     else
    --         cb:SetStatusBarColor(1, 0.7, 0, 1)
    --     end
    -- end

    castBar.colorActive = false
    if castBar.casting or castBar.channeling then
        castBar.interruptedBy = nil
    end

    if not castBar.hideHooked and (frame.hideCastbarOverride or alwaysHideFriendlyCastbar or alwaysHideEnemyCastbar or BBP.hideFriendlyCastbar) then
        castBar.hideHooked = true
        hooksecurefunc(castBar, "SetShown", function(self)
            if frame:IsForbidden() then return end
            if not frame.unit then return end
            if frame.hideCastbarOverride then self:Hide() end
            local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(frame.unit)
            if ((BetterBlizzPlatesDB.alwaysHideFriendlyCastbar or BBP.hideFriendlyCastbar) and isFriend) or (BetterBlizzPlatesDB.alwaysHideEnemyCastbar and not isFriend) then
                local alwaysHideFriendlyCastbarShowTarget = BetterBlizzPlatesDB.alwaysHideFriendlyCastbarShowTarget
                local alwaysHideEnemyCastbarShowTarget = BetterBlizzPlatesDB.alwaysHideEnemyCastbarShowTarget
                if (alwaysHideFriendlyCastbarShowTarget and isFriend and UnitIsUnit("target", frame.unit)) or (alwaysHideEnemyCastbarShowTarget and not isFriend and UnitIsUnit("target", frame.unit)) then
                    -- go thruugh
                else
                    self:Hide()
                end
            end
        end)
        hooksecurefunc(castBar, "Show", function(self)
            if frame:IsForbidden() then return end
            if not frame.unit then return end
            if frame.hideCastbarOverride then self:Hide() end
            local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(frame.unit)
            if ((BetterBlizzPlatesDB.alwaysHideFriendlyCastbar or BBP.hideFriendlyCastbar) and isFriend) or (BetterBlizzPlatesDB.alwaysHideEnemyCastbar and not isFriend) then
                local alwaysHideFriendlyCastbarShowTarget = BetterBlizzPlatesDB.alwaysHideFriendlyCastbarShowTarget
                local alwaysHideEnemyCastbarShowTarget = BetterBlizzPlatesDB.alwaysHideEnemyCastbarShowTarget
                if (alwaysHideFriendlyCastbarShowTarget and isFriend and UnitIsUnit("target", frame.unit)) or (alwaysHideEnemyCastbarShowTarget and not isFriend and UnitIsUnit("target", frame.unit)) then
                    -- go thruugh
                else
                    self:Hide()
                end
            end
        end)
    end


    if frame.hideCastbarOverride then
        castBar:Hide()
        return
    end

    if alwaysHideFriendlyCastbar or alwaysHideEnemyCastbar or BBP.hideFriendlyCastbar then
        local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(unit)
        if ((alwaysHideFriendlyCastbar or BBP.hideFriendlyCastbar) and isFriend) or (alwaysHideEnemyCastbar and not isFriend) then
            local alwaysHideFriendlyCastbarShowTarget = db.alwaysHideFriendlyCastbarShowTarget
            local alwaysHideEnemyCastbarShowTarget = db.alwaysHideEnemyCastbarShowTarget
            if (alwaysHideFriendlyCastbarShowTarget and isFriend and UnitIsUnit("target", unit)) or (alwaysHideEnemyCastbarShowTarget and not isFriend and UnitIsUnit("target", unit)) then
                -- go thruugh
            else
                castBar:Hide()
                return
            end
        end
    end

    if showNameplateCastbarTimer then
        BBP.UpdateCastTimer(frame, unit)
    end

    if showNameplateTargetText then
        BBP.UpdateNameplateTargetText(frame, unit)
    end

    if enableCastbarCustomization then

        if db.castbarAlwaysOnTop then
            if UnitIsUnit(frame.unit, "target") then
                frame.castBar:SetParent(BBP.OverlayFrameTarget)
            else
                frame.castBar:SetParent(BBP.OverlayFrame)
            end
            castBar:SetFrameStrata("HIGH")
        end

        BBP.CustomizeCastbar(frame, unit, event)

        --  if useCustomCastbarTexture and not useCustomCastbarTextureHooked then
        --     if not castBar.hooked then
        --         hooksecurefunc(castBar, "SetStatusBarTexture", function(self, texture)
        --             if self.changing or self:IsForbidden() then return end
        --             self.changing = true
        --             local textureName = BetterBlizzPlatesDB.customCastbarTexture
        --             local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
        --             local nonInterruptibleTextureName = BetterBlizzPlatesDB.customCastbarNonInterruptibleTexture
        --             local nonInterruptibleTexturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, nonInterruptibleTextureName)

        --             if self.barType then
        --                 if self.barType == "uninterruptable" then
        --                     self:SetStatusBarTexture(nonInterruptibleTexturePath)
        --                 else
        --                     self:SetStatusBarTexture(texturePath)
        --                 end
        --             else
        --                 self:SetStatusBarTexture(texturePath)
        --             end

        --             self.changing = false
        --         end)

        --         castBar:HookScript("OnEvent", function(self)
        --             if self:IsForbidden() then return end
        --             --self.changing = true
        --             local textureName = BetterBlizzPlatesDB.customCastbarTexture
        --             local texturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, textureName)
        --             local nonInterruptibleTextureName = BetterBlizzPlatesDB.customCastbarNonInterruptibleTexture
        --             local nonInterruptibleTexturePath = LSM:Fetch(LSM.MediaType.STATUSBAR, nonInterruptibleTextureName)

        --             if self.barType then
        --                 if self.barType == "uninterruptable" then
        --                     self:SetStatusBarTexture(nonInterruptibleTexturePath)
        --                 else
        --                     self:SetStatusBarTexture(texturePath)
        --                 end
        --             else
        --                 self:SetStatusBarTexture(texturePath)
        --             end

        --             --self.changing = false
        --         --end)
        --         end)

        --         if castBar.Flash then
        --             castBar.Flash:HookScript("OnShow", function(self)
        --                 if self:IsForbidden() then return end
        --                 self:SetAlpha(0)
        --             end)
        --         end
        --         local borderShield = castBar.BorderShield

        --         if castBar.Icon then
        --             hooksecurefunc(castBar.Icon, "SetPoint", function(self)
        --                 if self.changing or self:IsForbidden() then return end
        --                 self.changing = true
        --                 self:SetPoint("CENTER", castBar, "LEFT", BetterBlizzPlatesDB.castBarIconXPos, BetterBlizzPlatesDB.castBarIconYPos)
        --                 borderShield:SetPoint("CENTER", self, "CENTER", 0, 0)
        --                 self.changing = false
        --             end)
        --         end
        --         castBar.hooked = true
        --     end
        --     useCustomCastbarTextureHooked = true
        -- end

        -- if not castBar.hooked then
        --     local borderShield = frame.castBar.BorderShield

        --     if castBar.Icon then
        --         hooksecurefunc(castBar.Icon, "SetPoint", function(self)
        --             if self.changing or self:IsForbidden() then return end
        --             self.changing = true
        --             self:SetPoint("CENTER", castBar, "LEFT", BetterBlizzPlatesDB.castBarIconXPos, BetterBlizzPlatesDB.castBarIconYPos)
        --             borderShield:SetPoint("CENTER", self, "CENTER", 0, 0)
        --             self.changing = false
        --         end)
        --     end
        --     castBar.hooked = true
        -- end

        if event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" or event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_EMPOWER_STOP" then
            local castbarQuickHide = BetterBlizzPlatesDB.castbarQuickHide
            --ResetCastbarAfterFadeout(frame, unitID)
            -- if event =="UNIT_SPELLCAST_INTERRUPTED" then
            --     local castBarRecolor = BetterBlizzPlatesDB.castBarRecolor
            --     local useCustomCastbarTexture = BetterBlizzPlatesDB.useCustomCastbarTexture
            --     if (castBarRecolor or useCustomCastbarTexture) or classicFrames then
            --         castBar:SetStatusBarColor(1,0,0)
            --     end
            --     castBar.Text:SetText(castBar.interruptedBy or interruptedText)
            --     if BetterBlizzPlatesDB.castBarInterruptHighlighter then
            --         if not classicFrames then
            --             castBar:SetStatusBarColor(1,1,1)
            --         end
            --     end
            -- end
            if castbarQuickHide then
                if castBar.interruptedBy and not BetterBlizzPlatesDB.castbarQuickHideAlways then
                    castBar:Show()
                elseif not BarHasCast(castBar) then
                    castBar:Hide()
                end
                -- if BetterBlizzPlatesDB.nameplateResourceUnderCastbar then
                --     if UnitIsUnit(unit, "target") then
                --         BBP.UpdateNameplateResourcePositionForCasting(nameplate, true)
                --     end
                -- end
            end
            if frame.castHiddenName then
                frame.castHiddenName = nil
                CompactUnitFrame_UpdateName(frame)
            end
        end
    end

    if BetterBlizzPlatesDB.nameplateResourceUnderCastbar then
        C_Timer.After(0.6, function()
            if frame and frame.unit then
                if UnitIsUnit(frame.unit, "target") then
                    BBP.UpdateNameplateResourcePositionForCasting(nameplate)
                end
            end
        end)
    end

    if hideCastbar then
        BBP.HideCastbar(frame, unit)
    end

    frame.castBar.lastColor = {frame.castBar:GetStatusBarColor()}
end

-- -- 
hooksecurefunc(NamePlateCastingBarMixin, "ApplyStyleAndAnchoring", function(self)
    if self:IsForbidden() then return end
    if BetterBlizzPlatesDB.castBarFullTextWidth then
        self.Text:SetPoint("TOPLEFT", self, "TOPLEFT", -70, 0)
        self.Text:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", 70, 0)
    else
        self.Text:SetPoint("TOPLEFT", self, "TOPLEFT", -2, 0)
        self.Text:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", 2, 0)
    end
    if BetterBlizzPlatesDB.classicNameplates then return end
    if BetterBlizzPlatesDB.hideCastbarBorderShield then
        self.BorderShield:SetTexture(nil)
    else
        self.BorderShield:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Shield.png")
    end
    self.BorderShield:SetSize(31,31)
    self.BorderShield:ClearAllPoints()
    local iconAnchor = self.castBarIconFrame or self.Icon
    self.BorderShield:SetPoint("CENTER", iconAnchor, "CENTER", 0, -1)
    self.BorderShield:SetDrawLayer("OVERLAY", 5)
    if self.castBarIconFrame then
        self.BorderShield:SetParent(self.castBarIconFrame)
    end
end)


-- -- function CastingBarMixin:SetLook(look)
-- -- 	self.look = look;
-- -- 	local modernStyle = not self.classicStyleCastBar;
-- -- if ( look == "CLASSIC" ) then

hooksecurefunc(CastingBarMixin, "SetLook", function(self)
    if self:IsForbidden() then return end
    if BetterBlizzPlatesDB.classicNameplates then return end
    if BetterBlizzPlatesDB.hideCastbarBorderShield then
        self.BorderShield:SetTexture(nil)
    else
        self.BorderShield:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\blizzTex\\UI-CastingBar-Shield.png")
    end
    self.BorderShield:SetSize(31,31)
    self.BorderShield:ClearAllPoints()
    local iconAnchor = self:GetParent().castBarIconFrame or self.Icon
    self.BorderShield:SetPoint("CENTER", iconAnchor, "CENTER", 0, -1)
    self.BorderShield:SetDrawLayer("OVERLAY", 5)
    if self.castBarIconFrame then
        self.BorderShield:SetParent(self.castBarIconFrame)
    end
end)