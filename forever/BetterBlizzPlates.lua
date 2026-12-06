-- I did not know what a variable was when I started. I know a little bit more now and I am so sorry.

local L = BBP.L
local LSM = LibStub("LibSharedMedia-3.0")
LSM:Register("statusbar", "Blizzard DF", [[Interface\TargetingFrame\UI-TargetingFrame-BarFill]])
LSM:Register("statusbar", "Dragonflight (BBP)", [[Interface\Addons\BetterBlizzPlates\media\barTextures\DragonflightTexture]])
LSM:Register("statusbar", "Dragonflight HD (BBP)", [[Interface\Addons\BetterBlizzPlates\media\barTextures\DragonflightTextureHD]])
LSM:Register("statusbar", "Shattered DF (BBP)", [[Interface\Addons\BetterBlizzPlates\media\barTextures\focusTexture]])
LSM:Register("statusbar", "Checkered (BBP)", [[Interface\Addons\BetterBlizzPlates\media\barTextures\targetTexture]])
LSM:Register("statusbar", "Smooth", [[Interface\Addons\BetterBlizzPlates\media\barTextures\smooth]])
LSM:Register("statusbar", "Blizzard Retail Bar", [[Interface\AddOns\BetterBlizzPlates\media\barTextures\BlizzardRetailBar]])
LSM:Register("statusbar", "Blizzard Retail Bar Crop", [[Interface\AddOns\BetterBlizzPlates\media\barTextures\BlizzardRetailBarCrop]])
LSM:Register("statusbar", "Blizzard Retail Bar Crop 2", [[Interface\AddOns\BetterBlizzPlates\media\barTextures\BlizzardRetailBarCrop2]])
LSM:Register("statusbar", "Minimalist", [[Interface\Addons\BetterBlizzPlates\media\barTextures\Minimalist]])
local allLocales = LSM.LOCALE_BIT_western+LSM.LOCALE_BIT_ruRU+LSM.LOCALE_BIT_zhCN+LSM.LOCALE_BIT_zhTW+LSM.LOCALE_BIT_koKR
LSM:Register("font", "Yanone (BBP)", [[Interface\Addons\BetterBlizzPlates\media\fonts\YanoneKaffeesatz-Medium.ttf]], allLocales)
LSM:Register("font", "Prototype", [[Interface\Addons\BetterBlizzPlates\media\fonts\Prototype.ttf]], allLocales)
LSM:Register("font", "PT Sans Narrow Bold", [[Interface\Addons\BetterBlizzPlates\media\fonts\PTSansNarrow-Bold.ttf]], allLocales)

local addonVersion = "1.00" --too afraid to to touch for now
local addonUpdates = C_AddOns.GetAddOnMetadata("BetterBlizzPlates", "Version")
local sendUpdate = false
BBP.VersionNumber = addonUpdates
local _, playerClass
local playerClassColor
BBP.hiddenFrame = CreateFrame("Frame")
BBP.hiddenFrame:Hide()

local UnitName = UnitName
local UnitIsUnit = UnitIsUnit
local UnitIsPlayer = UnitIsPlayer
local UnitGUID = UnitGUID
local UnitClassBase = UnitClassBase
local UnitReaction = UnitReaction
local InCombatLockdown = InCombatLockdown
local IsInInstance = IsInInstance
local IsActiveBattlefieldArena = IsActiveBattlefieldArena
local prdClassFrame = prdClassFrame or PersonalResourceDisplayFrame.classFrame

-- Cached font settings (populated by CacheFontSettings)
local cachedFont
local cachedLargeSizePlus1
local cachedLargeSize
local cachedNameSizePlus1
local cachedNameSize
local cachedOutlinedSizePlus1
local cachedOutlinedSize
local cachedLargeOutline
local cachedNameOutline
local cachedOutlinedOutline
local cachedActiveNameOutline

BBP.variablesLoaded = false
BBP.OverlayFrame = CreateFrame("Frame", nil, WorldFrame)
BBP.OverlayFrameTarget = CreateFrame("Frame", nil, WorldFrame)
-- BBP.OverlayFrame:SetFrameStrata("DIALOG")
-- BBP.OverlayFrame:SetFrameLevel(50000)
local ClickAreaFramePool = CreateFramePool("Frame")
local NameplateClickAreas = {}
local ClickStackPreviews = {}

local defaultSettings = {
    guiFontEnabled = false,
    guiFontSize = 12,
    version = addonVersion,
    updates = "empty",
    wasOnLoadingScreen = true,
    setCVarAcrossAllCharacters = true,
    -- General
    stackingHorizontalOffset  = 0,
    stackingVerticalOffset = 0,
    stackingVerticalAdjustmentOffset = 0,
    nameplateBoxHeight = 55,
    testBoxesOpacity = 1,
    enemyCastbarExtraWidth = 0,
    friendlyCastbarExtraWidth = 0,
    spacingBetweenCastAndHealthbar = 0,
    castBarXPos = 0,
    nameplateOverlapH = 1,
    nameplateOverlapV = 1,
    nameplateMotionSpeed = 0.025,
    removeRealmNames = false,
    hideTargetHighlight = false,
    hideTargetBorder = false,
    nameplateShowEnemyMinus = nil,
    enemyNameplateHealthbarHeight = nil,
    fadeOutNPC = false,
    hideNPC = false,
    hideNPCWhitelistOn = false,
    hideNPCArenaOnly = false,
    hideNPCHideSecondaryPets = true,
    hideNPCSecondaryShowMurloc = true,
    hideNPCHideOthersPets = true,
    colorNPC = false,
    colorNPCName = false,
    colorNPCNeutralHpCombatOnly = false,
    colorNPCNeutralNameCombatOnly = false,
    raidmarkIndicator = false,
    raidmarkIndicatorScale = 1,
    raidmarkIndicatorAnchor = "TOP",
    raidmarkIndicatorXPos = 0,
    raidmarkIndicatorYPos = 0,
    customTexture = "Dragonflight (BBP)",
    customTextureFriendly = "Dragonflight (BBP)",
    customTextureSelf = "Solid",
    customTextureSelfMana = "Solid",
    customFont = "Yanone (BBP)",
    nameplateResourceScale = 1,
    nameplateResourceOnTarget = true,
    darkModeNameplateColor = 0.2,
    fakeNameXPos = 0,
    fakeNameYPos = 0,
    fakeNameFriendlyXPos = 0,
    fakeNameFriendlyYPos = 0,
    fakeNameAnchor = "BOTTOM",
    fakeNameAnchorRelative = "TOP",
    fakeNameAnchorFriendly = "BOTTOM",
    fakeNameAnchorRelativeFriendly = "TOP",
    fakeNameScaleWithParent = false,
    fakeNameRaiseStrata = false,
    fakeNameMaxWidth = 250,
    guildNameColorRGB = {0, 1, 0},
    guildNameEnemyColorRGB = {1, 0, 0},
    npcTitleColorRGB = {1, 0.85, 0},
    npcTitleScale = 1,
    npcTitleUnderName = false,
    npcTitleUnderNameNoMove = false,
    friendIndicatorScale = 1,
    friendIndicatorFriend = true,
    friendIndicatorGuild = true,
    friendIndicatorRecentAlly = false,
    hideNpcMurlocScale = 1,
    hideNpcMurlocYPos = 0,
    partyPointerWidth = 36,
    changeHealthbarHeight = false,
    hpHeightEnemy = 4 * 2.7,--tonumber(GetCVar("NamePlateVerticalScale")),
    hpHeightFriendly = 4 * 2.7,--tonumber(GetCVar("NamePlateVerticalScale")),
    hpHeightSelf = 4 * 2.7,--tonumber(GetCVar("NamePlateVerticalScale")),
    hpHeightSelfMana = 4 * 2.7,--tonumber(GetCVar("NamePlateVerticalScale")),
    classicCastbar = false,
    castBarBorder = false,
    hideLevelFrame = false,
    hideMaxLevel = false,
    levelFollowsNameFont = true,
    levelShareWidth = false,
    levelShareWidthClassic = true,
    classicNameplatesTargetGlow = false,
    preMidnightSecondBorder = false,
    preMidnightSecondBorderGap = 1,
    levelKeepSquare = false,
    hideLevelFrameBackground = false,
    levelFrameEliteIcon = false,
    eliteDragonTweaks = false,
    moveLevelText = false,
    levelTextAnchor = "LEFT",
    levelTextRelativeAnchor = "RIGHT",
    levelTextXPos = 0,
    levelTextYPos = 0,
    levelTextSize = 10,
    levelEliteIconWidth = 0,
    levelEliteIconHeight = 0,
    levelEliteIconXPos = 0,
    levelEliteIconYPos = 0,
    levelEliteIconLeftSide = false,
    levelEliteIconRingTexture = false,
    normalEliteIconWidth = 0,
    normalEliteIconHeight = 0,
    normalEliteIconXPos = 0,
    normalEliteIconYPos = 0,
    foreverComboPoints = true,
    hideResourceOnFriend = true,
    personalBarPosition = 0.5,
    alwaysShowPurgeTexture = false,
    nameplateExtraClickHeight = 0,
    nameplateClickVerticalAdjustment = 0,
    nameplateVerticalPosition = 0,
    friendlyNameplateVerticalPosition = 0,
    nameplateHorizontalPosition = 0,

    nameplateShadowRGB = {0,0,0,1},
    nameplateShadowHighlightRGB = {1,1,1,1},
    --health numbers
    healthNumbersPlayers = true,
    healthNumbersNpcs = true,
    healthNumbers = false,
    healthNumbersAnchor = "CENTER",
    healthNumbersXPos = 0,
    healthNumbersYPos = 0,
    healthNumbersScale = 1,
    healthNumbersFontOutline = "THICKOUTLINE",
    healthNumbersUseMillions = true,
    healthNumbersJustify = "CENTER",
    nameplateBorderSize = 1,
    nameplateTargetBorderSize = 3,
    nameplatePersonalBorderSize = 1,
    tankFullAggroColorRGB = {0, 1, 0, 1},
    tankOffTankAggroColorRGB = {0, 0.95, 1, 1},
    tankLosingAggroColorRGB = {1, 0.47, 0, 1},
    tankNoAggroColorRGB = {1, 0, 0, 1},
    dpsOrHealFullAggroColorRGB = {1, 0, 0, 1},
    dpsOrHealNoAggroColorRGB = {0, 1, 0, 1},
    dpsOrHealGainingAggroColorRGB = {1, 0.47, 0, 1},
    threatColorRoleOnly = false,
    threatColorName = false,
    threatColorNameOnly = false,
    threatColorDpsGainingOnly = false,
    threatColorTankLosingOnly = false,
    threatPercent = false,
    threatPercentScale = 1,
    threatPercentXPos = 2,
    threatPercentYPos = 0,
    threatPercentAnchor = "RIGHT",
    threatColorRoleTank = true,
    threatColorRoleDps = false,
    threatColorRoleHeal = false,
    npBgColorRGB = {1, 1, 1, 1},
    smallPetsWidth = 20,
    smallPetsHeight = 6,
    interruptedByIndicator = true,
    -- Target Text
    showNameplateCastbarTimer = false,
    showNameplateTargetText = false,
    targetTextAlwaysShowPvP = true,
    targetTextAlwaysShowPvE = true,
    targetTextAlwaysShowWorld = true,
    targetTextEnemy = true,
    targetTextAnchor = "TOPRIGHT",
    targetTextRelativeAnchor = "BOTTOMRIGHT",
    npTargetTextXPos = 0,
    npTargetTextYPos = 0,
    npTargetTextSize = 8,
    targetTextFriendlyAnchor = "TOP",
    targetTextFriendlyRelativeAnchor = "BOTTOM",
    npTargetTextFriendlyXPos = 0,
    npTargetTextFriendlyYPos = 0,
    npTargetTextFriendlySize = 8,
    targetTextTestMode = false,
    targetTextStatic = false,
    -- Enemy
    forceClassColors = false,
    enemyClassColorName = false,
    enemyNameScale = 1,
    nameplateEnemyWidth = nil,
    nameplateEnemyHeight = nil,
    enemyHealthBarColorRGB = {1, 0, 0},
    enemyNeutralHealthBarColorRGB = {1, 1, 0},
    enemyHealthBarColorHostile = true,
    enemyHealthBarColorPetRGB = {1, 0.5, 0},
    enemyHealthBarColorNeutral = true,
    enemyColorNameRGB = {1, 0, 0},
    enemyNeutralColorNameRGB = {1, 1, 0},
    useCustomTextureForEnemy = true,
    -- Friendly
    friendlyNameplateClickthrough = false,
    friendlyClassColorName = false,
    friendlyNameScale = 1,
    friendlyHealthBarColorRGB = {96/255, 96/255, 1},
    friendlyHealthBarColorNpcRGB = {0, 1, 0},
    friendlyHealthBarColorRecentAllyRGB = {83/255, 201/255, 1},
    friendlyHealthBarColorPvPRGB = {0, 1, 0},
    friendlyHealthBarColorPartyRGB = {0.667, 0.667, 1},
    friendlyHealthBarColorMyPetRGB = {0, 1, 0},
    friendlyHealthBarColorPetRGB = {0, 1, 0},
    friendlyHealthBarColorFriendRGB = {83/255, 201/255, 1},
    friendlyHealthBarColorGuildRGB = {64/255, 1, 64/255},
    friendlyHealthBarColorOneRGB = {0, 1, 0},
    guildNameScale = 1,
    guildNameEnemyScale = 1,
    guildNamesFriendly = true,
    guildNamesEnemy = false,
    guildNameNoBrackets = false,
    guildNameUnderName = false,
    guildNameUnderNameNoMove = false,
    guildNameOutline = "OUTLINE",
    useCustomTextureForFriendly = true,
    -- Nameplate Border
    npBorderTargetColorRGB = {1, 1, 1, 1},
    npBorderEnemyColorRGB = {1, 0, 0, 1},
    npBorderFriendlyColorRGB = {0, 1, 0, 1},
    npBorderNeutralColorRGB = {1, 1, 0, 1},
    npBorderNpcColorRGB = {0, 0, 0, 1},
    npBorderNonTargetColorRGB = {0, 0, 0, 1},
    npBorderFocusColorRGB = {0, 0, 0, 1},
    colorCastbarBorder = true,
    npTargetHighlightBorder = false,
    npTargetHighlightTargetRGB = {1, 1, 1, 1},
    npTargetHighlightFocusRGB = {1, 0.49, 0.039, 1},
    -- Bg Indicator
    bgIndicatorAnchor = "BOTTOM",
    bgIndicatorScale = 1,
    bgIndicatorXPos = 0,
    bgIndicatorYPos = 0,
    bgIndicatorEnemyOnly = true,
    bgIndicatorShowOrbs = true,
    bgIndicatorShowFlags = true,
    -- Arena Indicator
    arenaIndicatorTestMode = false,
    arenaIDScale = 1,
    arenaSpecScale = 1,
    arenaIndicatorModeOff = false,
    arenaIndicatorModeOne = false,
    arenaIndicatorModeTwo = false,
    arenaIndicatorModeThree = false,
    arenaIndicatorModeFour = false,
    arenaIndicatorModeFive = false,
    arenaIndicatorBg = true,
    partyIDScale = 1,
    partySpecScale = 1,
    partyIndicatorModeOff = false,
    partyIndicatorModeOne = false,
    partyIndicatorModeTwo = false,
    partyIndicatorModeThree = false,
    partyIndicatorModeFour = false,
    partyIndicatorModeFive = false,
    arenaIdXPos = 0,
    arenaIdYPos = 0,
    arenaSpecXPos = 0,
    arenaSpecYPos = 0,
    arenaIdAnchor = "TOP",
    arenaSpecAnchor = "TOP",
    -- Absorb Indicator
    absorbIndicatorTestMode = false,
    absorbIndicator = false,
    absorbIndicatorEnemyOnly = false,
    absorbIndicatorOnPlayersOnly = true,
    absorbIndicatorScale = 1,
    absorbIndicatorXPos = 0,
    absorbIndicatorYPos = 0,
    absorbIndicatorAnchor = "LEFT",
    -- Combat Indicator
    combatIndicator = false,
    combatIndicatorSap = false,
    fixNpTextures = false,
    combatIndicatorEnemyOnly = false,
    combatIndicatorPlayersOnly = true,
    combatIndicatorArenaOnly = false,
    combatIndicatorScale = 1,
    combatIndicatorXPos = 0,
    combatIndicatorYPos = 0,
    combatIndicatorAnchor = "CENTER",
    -- HP Bar End Line
    hpEndLine = false,
    -- Execute Indicator
    executeIndicator = false,
    executeIndicatorTestMode = false,
    executeIndicatorAnchor = "LEFT",
    executeIndicatorScale = 1,
    executeIndicatorXPos = 0,
    executeIndicatorYPos = 0,
    executeIndicatorThreshold = 20,
    executeIndicatorAlwaysOn = false,
    executeIndicatorNotOnFullHp = false,
    executeIndicatorFriendly = false,
    executeIndicatorShowDecimal = true,
    executeIndicatorInRangeColorRGB = {0,1,0.8,1},
    executeSkull = false,
    executeSkullScale = 1,
    executeSkullXPos = 0,
    executeSkullYPos = 0,
    executeSkullAttachToHealth = true,
    executeSkullAttachToThreshold = false,
    executeSkullKeepIndicator = false,

    factionIndicatorEnemy = true,
    factionIndicatorAnchor = "LEFT",
    factionIndicatorXPos = 0,
    factionIndicatorYPos = 0,
    factionIndicatorScale = 1,
    factionIndicatorIconSet = 1,
    factionIndicatorOnlyPvPZone = true,
    -- Healer Indicator
    healerIndicator = false,
    healerIndicatorEnemyOnly = false,
    healerIndicatorScale = 1,
    healerIndicatorXPos = 0,
    healerIndicatorYPos = 0,
    healerIndicatorAnchor = "TOPRIGHT",
    healerIndicatorTestMode = false,
    healerIndicatorEnemyXPos = 0,
    healerIndicatorEnemyYPos = 0,
    healerIndicatorEnemyAnchor = "TOPRIGHT",
    healerIndicatorEnemyScale = 1,
    healerIndicatorColorEnemyHealthbar = false,
    healerIndicatorColorFriendlyHealthbar = false,
    healerIndicatorColorEnemyHealthbarRGB = {0, 1, 0},
    healerIndicatorColorFriendlyHealthbarRGB = {0, 1, 0},
    healerIndicatorChangeTexture = false,
    healerIndicatorTexture = "Dragonflight HD (BBP)",
    healerIndicatorTextureOverFocus = false,
    -- Class Icon
    classIndicator = false,
    classIndicatorCCAuras = true,
    classIndicatorXPos = 0,
    classIndicatorFriendlyXPos = 0,
    classIndicatorYPos = 0,
    classIndicatorFriendlyYPos = 0,
    classIndicatorAnchor = "TOP",
    classIndicatorFriendlyAnchor = "TOP",
    classIndicatorScale = 1,
    classIndicatorAlpha = 1,
    classIndicatorFriendlyScale = 1.45,
    --classIndicatorEnemy = true,
    classIndicatorFriendly = true,
    classIconColorBorder = true,
    classIndicatorHideRaidMarker = true,
    classIndicatorHighlight = true,
    --classIndicatorHighlightColor = true,
    --classIconAlwaysShowHealer = true,
    classIconAlwaysShowBgObj = true,
    classIndicatorBackground = true,
    --classIndicatorHideFriendlyHealthbar = true,
    --classIndicatorPinMode = true,
    classIconEnemyHealIcon = true,
    --classIconAlwaysShowTank = true,
    classIndicatorTank = true,
    classIndicatorHealer = true,
    classIndicatorBackgroundSize = 1,
    classIndicatorBackgroundRGB = {0,0,0,1},
    classIconHealerIconType = 2,
    classIndicatorShowPet = true,
    -- Party Pointer
    partyPointerXPos = 0,
    partyPointerYPos = 0,
    partyPointerScale = 1,
    partyPointerHealerScale = 1.3,
    partyPointerAnchor = "TOP",
    partyPointerClassColor = true,
    partyPointerHideRaidmarker = true,
    partyPointerHealerReplace = true,
    partyPointerShowPet = true,
    partyPointerTexture = 1,
    partyPointerCCAuras = true,
    partyPointerHighlightRGB = {1,0.71,0},
    partyPointerHighlightScale = 1,
    --partyPointerArenaOnly = true,
    -- Pet Indicator
    petIndicator = false,
    petIndicatorScale = 1,
    petIndicatorXPos = 0,
    petIndicatorYPos = 0,
    petIndicatorAnchor = "CENTER",
    petIndicatorTestMode = false,
    petIndicatorShowMurloc = true,
    petIndicatorHideSecondaryPets = true,
    -- Target Indicator
    targetIndicator = false,
    targetIndicatorScale = 1,
    targetIndicatorXPos = 0,
    targetIndicatorYPos = 0,
    targetIndicatorAnchor = "TOP",
    targetIndicatorTestMode = false,
    targetIndicatorShowEnemy = true,
    targetIndicatorShowFriendly = true,
    targetIndicatorColorNameplateRGB = {1, 0, 0.44},
    targetIndicatorRGB = {1, 0, 0.44},
    petIndicatorColorHealthbarRGB = {0.03,0.35,0},
    targetIndicatorTexture = "Checkered (BBP)",
    -- Focus Target Indicator
    focusTargetIndicator = false,
    focusTargetIndicatorScale = 1,
    focusTargetIndicatorXPos = 0,
    focusTargetIndicatorYPos = 0,
    focusTargetIndicatorAnchor = "TOPRIGHT",
    focusTargetIndicatorTestMode = false,
    focusTargetIndicatorColorNameplate = false,
    focusTargetIndicatorColorNameplateRGB = {1, 1, 1},
    focusTargetIndicatorTexture = "Shattered DF (BBP)",
    -- Totem Indicator
    totemIndicator = false,
    totemIndicatorColorName = true,
    totemIndicatorColorNameOthers = false,
    totemIndicatorColorHealthBar = true,
    totemIndicatorShowOtherIcons = true,
    totemIndicatorColorOtherHealthBars = true,
    totemIndicatorScale = 1,
    totemIndicatorXPos = 0,
    totemIndicatorYPos = 0,
    totemIndicatorAnchor = "TOP",
    totemIndicatorScaleUpImportant = false,
    totemIndicatorHideNameAndShiftIconDown = false,
    totemIndicatorTestMode = false,
    totemIndicatorEnemyOnly = true,
    totemIndicatorDefaultCooldownTextSize = 0.85,
    showTotemIndicatorCooldownSwipe = true,
    totemIndicatorHideCountdownNumbers = false,
    totemIndicatorHideAuras = false,
    totemIndicatorHideCastbar = false,
    totemIndicatorTotemColor = { 0.4, 0.34, 0.21 },
    totemIndicatorColorGrounding = { 1, 0, 1 },
    totemIndicatorColorCapacitor = { 1, 0.69, 0 },
    totemIndicatorColorPsyfiend = { 0.49, 0, 1 },
    totemIndicatorColorHealingStream = { 0, 1, 0.78 },
    totemIndicatorForeverHidden = {},
    -- totemIndicatorNpcList = {
    --     [59764] =   { name = "Healing Tide Totem", icon = C_Spell.GetSpellTexture(108280),              hideIcon = false, size = 30, duration = 10, color = {0, 1, 0.39}, important = true },
    --     [59712] =   { name = "Stone Bulwark Totem", icon = C_Spell.GetSpellTexture(108270),             hideIcon = false, size = 30, duration = 30, color = {0.98, 0.75, 0.17}, important = true },
    --     [5925] =    { name = "Grounding Totem", icon = C_Spell.GetSpellTexture(204336),                 hideIcon = false, size = 30, duration = 3,  color = {1, 0, 1}, important = true },
    --     [53006] =   { name = "Spirit Link Totem", icon = C_Spell.GetSpellTexture(98008),                hideIcon = false, size = 30, duration = 6,  color = {0, 1, 0.78}, important = true },
    --     [5913] =    { name = "Tremor Totem", icon = C_Spell.GetSpellTexture(8143),                      hideIcon = false, size = 30, duration = 13, color = {0.49, 0.9, 0.08}, important = true },
    --     [104818] =  { name = "Ancestral Protection Totem", icon = C_Spell.GetSpellTexture(207399),      hideIcon = false, size = 30, duration = 33, color = {0, 1, 0.78}, important = true },
    --     [61245] =   { name = "Capacitor Totem", icon = C_Spell.GetSpellTexture(192058),                 hideIcon = false, size = 30, duration = 2,  color = {1, 0.69, 0}, important = true },
    --     [105451] =  { name = "Counterstrike Totem", icon = C_Spell.GetSpellTexture(204331),             hideIcon = false, size = 30, duration = 15, color = {1, 0.27, 0.59}, important = true },
    --     [101398] =  { name = "Psyfiend", icon = C_Spell.GetSpellTexture(199824),                        hideIcon = false, size = 35, duration = 12, color = {0.49, 0, 1}, important = true },
    --     [225672] =  { name = "Shadow", icon = C_Spell.GetSpellTexture(8122),                            hideIcon = false, size = 35, duration = 4,  color = {0.78, 0.48, 1}, important = true },
    --     [100943] =  { name = "Earthen Wall Totem", icon = C_Spell.GetSpellTexture(198838),              hideIcon = false, size = 30, duration = 18, color = {0.78, 0.49, 0.35}, important = true },
    --     [135002] =  { name = "Tyrant", icon = C_Spell.GetSpellTexture(265187),                          hideIcon = false, size = 30, duration = 15, color = {1, 0.69, 0}, important = true },
    --     [114565] =  { name = "Guardian of the Forgotten Queen", icon = C_Spell.GetSpellTexture(228049), hideIcon = false, size = 30, duration = 10, color = {1, 0, 1}, important = true },
    --     [107024] =  { name = "Fel Lord", icon = C_Spell.GetSpellTexture(212459),                        hideIcon = false, size = 30, duration = 15, color = {1, 0.69, 0}, important = true },
    --     -- PvP Battleground Health Flags
    --     [14465] =   { name = "Alliance Battle Standard", icon = 132486,                                 hideIcon = false, size = 24, duration = nil, color = {0, 0.22, 1}, important = true },
    --     [14466] =   { name = "Horde Battle Standard", icon = 132485,                                    hideIcon = false, size = 24, duration = nil, color = {1, 0, 0}, important = true },
    --     -- Less important
    --     [89] =      { name = "Infernal", icon = C_Spell.GetSpellTexture(1122),                          hideIcon = false, size = 24, duration = 30, color = {1, 0.69, 0}, important = false },
    --     [196111] =  { name = "Pit Lord", icon = C_Spell.GetSpellTexture(138789),                        hideIcon = false, size = 24, duration = 10, color = {1, 0.69, 0}, important = false },
    --     [3527] =    { name = "Healing Stream Totem", icon = C_Spell.GetSpellTexture(5394),              hideIcon = false, size = 24, duration = 18, color = {0, 1, 0.78}, important = false },
    --     [78001] =   { name = "Cloudburst Totem", icon = C_Spell.GetSpellTexture(157153),                hideIcon = false, size = 24, duration = 15, color = {0, 1, 0.39}, important = false },
    --     [97285] =   { name = "Wind Rush Totem", icon = C_Spell.GetSpellTexture(192077),                 hideIcon = false, size = 24, duration = 18, color = {0.08, 0.82, 0.78}, important = false },
    --     [60561] =   { name = "Earthgrab Totem", icon = C_Spell.GetSpellTexture(51485),                  hideIcon = false, size = 24, duration = 30, color = {0.75, 0.31, 0.10}, important = false },
    --     [2630] =    { name = "Earthbind Totem", icon = C_Spell.GetSpellTexture(2484),                   hideIcon = false, size = 24, duration = 30, color = {0.78, 0.51, 0.39}, important = false },
    --     [105427] =  { name = "Totem of Wrath", icon = C_Spell.GetSpellTexture(204330),                  hideIcon = false, size = 24, duration = 15, color = {1, 0.27, 0.59}, important = false },
    --     [97369] =   { name = "Liquid Magma Totem", icon = C_Spell.GetSpellTexture(192222),              hideIcon = false, size = 24, duration = 6,  color = {1, 0.69, 0}, important = false },
    --     [62982] =   { name = "Mindbender", icon = C_Spell.GetSpellTexture(123040),                      hideIcon = false, size = 24, duration = 15, color = {1, 0.69, 0}, important = false },
    --     [19668] =   { name = "Shadowfiend", icon = C_Spell.GetSpellTexture(34433),                      hideIcon = false, size = 24, duration = 15, color = {1, 0.69, 0}, important = false },
    --     [179867] =  { name = "Static Field Totem", icon = C_Spell.GetSpellTexture(355580),              hideIcon = false, size = 24, duration = 6,  color = {0, 1, 0.78}, important = false },
    --     [194117] =  { name = "Stoneskin Totem", icon = C_Spell.GetSpellTexture(383017),                 hideIcon = false, size = 24, duration = 15, color = {0.78, 0.49, 0.35}, important = false },
    --     [5923] =    { name = "Poison Cleansing Totem", icon = C_Spell.GetSpellTexture(383013),          hideIcon = false, size = 24, duration = 9,  color = {0.49, 0.9, 0.08}, important = false },
    --     [194118] =  { name = "Tranquil Air Totem", icon = C_Spell.GetSpellTexture(383019),              hideIcon = false, size = 24, duration = 20, color = {0, 1, 0.78}, important = false },
    --     [225409] =  { name = "Surging Totem", icon = C_Spell.GetSpellTexture(444995),                   hideIcon = false, size = 24, duration = 24, color = {1, 0.36, 0}, important = false },
    --     [65282] =   { name = "Void Tendril", icon = C_Spell.GetSpellTexture(108920),                    hideIcon = false, size = 24, duration = 6,  color = {0.33, 0.35, 1}, important = false },
    --     [185800] =  { name = "Past Self", icon = C_Spell.GetSpellTexture(371869),                       hideIcon = false, size = 24, duration = 8,  color = {1, 0, 0}, important = false }
    -- },
    -- Quest Indicator
    questIndicator = false,
    questIndicatorScale = 1,
    questIndicatorXPos = 0,
    questIndicatorYPos = 0,
    questIndicatorAnchor = "LEFT",
    questIndicatorTestMode = false,
    questIndicatorColorNpc = false,
    questIndicatorColorName = false,
    questIndicatorColorNpcRGB = {1, 0.502, 0, 1},
    -- Font and texture
    customFontSizeEnabled = false,
    customFontSize = 12,
    useCustomFont = false,
    enableCustomFontOutline = true,
    customFontOutline = "THINOUTLINE",
    useCustomTextureForBars = false,
    -- Castbar
    enableCastbarCustomization = false,
    showCastBarIconWhenNoninterruptible = false,
    enableCastbarEmphasis = false,
    castBarEmphasisOnlyInterruptable = false,
    castBarEmphasisColor = false,
    castBarEmphasisIcon = false,
    castBarEmphasisText = false,
    castBarEmphasisHeight = false,
    castBarEmphasisIconScale = 2,
    castBarEmphasisTextScale = 2,
    castBarEmphasisHeightValue = 24,
    castBarEmphasisSparkHeight = 35,
    castBarEmphasisHealthbarColor = false,
    castBarDragonflightShield = true,
    castBarShieldAnchor = "LEFT",
    castBarShieldXPos = 0,
    castBarShieldYPos = 0,
    castBarShieldScale = 1,
    castBarIconScale = 1,
    hideCastbarTextEnemies = true,
    hideCastbarTextFriendly = true,
    hideCastbarTextNpcs = true,
    castBarIconAnchor = "LEFT",
    castBarIconXPos = 0,
    castBarIconYPos = 0,
    castBarTextScale = 1,
    moveCastBarText = false,
    castBarTextAnchor = "CENTER",
    castBarTextRelativeAnchor = "CENTER",
    castBarTextXPos = 0,
    castBarTextYPos = 0,
    castTimerAnchor = "LEFT",
    castTimerRelativeAnchor = "RIGHT",
    castTimerXPos = 5,
    castTimerYPos = 0,
    showCastbarIfTarget = false,
    castBarRecolor = false,
    castBarRecolorInterrupt = false,
    nameplateAuraDefensiveGlow = false,
    nameplateAuraDefensiveGlowRGB = {1, 0.662, 0.945, 1},
    nameplateAuraImportantGlow = false,
    nameplateAuraImportantGlowRGB = {0, 1, 0, 1},
    nameplateAuraCCGlow = false,
    nameplateAuraCCGlowRGB = {1, 0.874, 0, 1},
    nameplateAuraCCGlowDispelColor = false,
    nameplateAuraPandemicGlowRGB = {1, 0, 0, 1},
    nameplateAuraEnlargedGlowRGB = {1, 0.5, 0, 1},

    nameplateAuraEnlargedScale = 1,
    nameplateAuraEnlargedSquare = true,
    sortEnlargedAurasFirst = true,
    enlargeAllCC = true,
    enlargeAllImportantBuffs = true,

    auraTooltipSpellID = false,

    nameplateAuraBuffsOnNpcs = true,
    nameplateAuraBuffsOnEnemyPlayers = true,
    nameplateAuraBuffsOnFriendlyPlayers = true,
    nameplateAuraCCOnNpcs = true,
    nameplateAuraCCOnEnemyPlayers = true,
    nameplateAuraCCOnFriendlyPlayers = true,
    nameplateAuraBuffsBlizzardInPvE = false,
    nameplateAuraCCBlizzardInPvE = false,

    nameplateAuraMillisecondsBuffs = true,
    nameplateAuraMillisecondsCC = true,
    nameplateAuraMillisecondsDebuffs = false,
    castBarCastColor = {
        1,
		0.8431373238563538,
		0.2000000178813934,
	},
    castBarChanneledColor = {
        0.4862745404243469,
		1,
		0.294117659330368,
	},
    castBarNoninterruptibleColor = {
        0.4,
        0.4,
        0.4,
    },
    castBarNoInterruptColor = {
        1,
		0,
		0.01568627543747425,
	},
    castBarDelayedInterruptColor = {
        1,
		0.4784314036369324,
		0.9568628072738647,
	},
    castBarBackgroundColor = {0.33,0.33,0.33,1},
    -- Nameplate aura settings
    enableNameplateAuraCustomisation = true,
    maxAurasOnNameplate = 12,
    maxBuffsOnNameplate = 12,
    nameplateAuraRowAmount = 5,
    targetNameplateAuraScale = 1,
    nameplateAuraCountScale = 1,
    --nameplateAuraRowFriendlyAmount = 5,
    nameplateAuraHeightGap = 4,
    nameplateAuraWidthGap = 4,
    nameplateAurasYPos = 0,
    nameplateAurasXPos = 0,
    nameplateDebuffXPadding = 0,
    bbpDebuffPadding = 0,
    bbpAuraScale = 1,
    showDefaultCooldownNumbersOnNpAuras = true,
    defaultNpAuraCdSize = 0.7,
    bigNpAuraCdSize = 0.9,
    npAuraCdTextXPos = 0,
    npAuraCdTextYPos = 0,
    npAuraCdTextBigOnly = false,
    npAuraCdFont = "Yanone (BBP)",
    npAuraCdFontEnabled = false,
    npAuraStackFont = "Yanone (BBP)",
    npAuraStackFontEnabled = false,
    nameplateAuraBuffScale = 1,
    nameplateAuraDebuffScale = 1,
    npAuraDiseaseRGB = {1,0.53,0.14},
    npAuraOtherRGB = {0,0,0},
    npAuraCurseRGB = {0.47,0,0.78},
    npAuraBuffsRGB = {0,0.67,1},
    npAuraPoisonRGB = {0,0.52,0.031},
    npAuraMagicRGB = {0.13,0.44,1},


    otherNpBuffEnable = false,
    otherNpBuffFilterAll = false,
    otherNpBuffFilterImportantBuffs = false,
    otherNpBuffFilterDefensives = false,
    otherNpBuffFilterPurgeable = false,
    otherNpBuffFilterLessMinite = false,
    otherNpBuffPurgeGlow = false,
    otherNpBuffBlueBorder = false,
    otherNpBuffEmphasisedBorder = false,

    otherNpdeBuffEnable = true,
    otherNpdeBuffFilterAll = false,
    otherNpdeBuffFilterBlizzard = true,
    otherNpdeBuffFilterCC = false,
    otherNpdeBuffFilterWatchList = true,
    otherNpdeBuffFilterOnlyMe = false,
    otherNpdeBuffFilterLessMinite = false,
    otherNpdeBuffPandemicGlow = false,

    friendlyNpBuffEnable = false,
    friendlyNpBuffFilterAll = false,
    friendlyNpBuffFilterWatchList = false,
    friendlyNpBuffFilterLessMinite = false,
    friendlyNpBuffFilterImportantBuffs = false,
    friendlyNpBuffFilterDefensives = false,
    friendlyNpBuffFilterOnlyMe = true,
    friendlyNpBuffPurgeGlow = false,
    friendlyNpBuffBlueBorder = false,
    friendlyNpBuffEmphasisedBorder = false,

    friendlyNpdeBuffEnable = false,
    friendlyNpdeBuffFilterAll = false,
    friendlyNpdeBuffFilterBlizzard = false,
    friendlyNpdeBuffFilterLessMinite = false,
    friendlyNpdeBuffFilterCC = false,
    friendlyNpdeBuffFilterPurgeable = false,
    friendlyNpdeBuffFilterPurgeableAny = false,

    friendlyNpBuffFilterBlacklist = true,
    otherNpdeBuffFilterBlacklist = true,

    testAllEnabledFeatures = false,

    -- Default values for resets
    nameplateDefaultFriendlyWidth = 230,
    nameplateDefaultLargeFriendlyWidth = 230,
    nameplateDefaultFriendlyHeight = 45,
    nameplateDefaultLargeFriendlyHeight = 64.125,
    nameplateDefaultEnemyWidth = 230,
    nameplateDefaultLargeEnemyWidth = 230,
    nameplateDefaultEnemyHeight = 45,
    nameplateDefaultLargeEnemyHeight = 64.125,
    nameplateNonTargetAlpha = 0.5,
    enableNpNonTargetAlphaTargetOnly = true,

    -- Fade out NPCs
    fadeOutNPCsAlpha = 0.2,
    fadeOutNPCOnlyFadeSecondaryPets = true,
    friendlyHideOtherPets = false,
    friendlyHideOwnSecondaryPets = true,
    keepNameplatesHidden = false,
    showTradeSkillCasts = true,
    hideHealPrediction = false,
    hideHealPredictionPvE = false,
    castBarTextOffsetIcon = false,
    castTargetNameNoTruncate = false,

    -- defaultFadeOutNPCsList = {
    --     {name = "Hunter Pet (they all have same ID)", id = 165189, comment = ""},
    --     {name = "DK Pet", id = 26125, comment = ""},
    --     {name = "Magus(Army of the Dead)", id = 148797, comment = ""},
    --     {name = "Magus(Army of the Dead)", id = 163366, comment = ""},
    --     {name = "Army of the Dead", id = 24207, comment = ""},
    --     {name = "Felguard (Demo Pet)", id = 17252, comment = ""},
    --     {name = "Spirit Wolves (Enha Shaman)", id = 29264, comment = ""},
    --     {name = "Earth Elemental (Shaman)", id = 95072, comment = ""},
    --     {name = "Greater Fire Elemental (Shaman)", id = 95061, comment = ""},
    --     {name = "Greater Storm Elemental (Shaman)", id = 77936, comment = ""},
    --     {name = "Mirror Images (Mage)", id = 31216, comment = ""},
    --     {name = "Beast (Hunter)", id = 62005, comment = ""},

    --     {name = "Fenryr (Hunter)", id = 228224, comment = ""},
    --     {name = "Hati (Hunter)", id = 228226, comment = ""},
    --     {name = "Dark Hound (Hunter)", id = 228226, comment = ""},
    --     {name = "Monk SEF Image (Red)", id = 69791, comment = ""},
    --     {name = "Monk SEF Image (Green)", id = 69792, comment = ""},

    --     {name = "Vilefiend (Warlock)", id = 135816, comment = ""},
    --     {name = "Gloomhound (Warlock)", id = 226268, comment = ""},
    --     {name = "Charhound (Warlock)", id = 226269, comment = ""},
    --     {name = "Treant", id = 103822, comment = ""},
    --     {name = "Whitemane (DK)", id = 221633, comment = ""},
    --     {name = "Mograine (DK)", id = 221632, comment = ""},
    --     {name = "Nazgrim (DK)", id = 221634, comment = ""},
    --     {name = "Trollbane (DK)", id = 221635, comment = ""},
    --     {name = "Water Elemental (Mage)", id = 208441, comment = ""},

    --     {name = "Dire Basilisk (Hunter)", id = 105419, comment = ""},
    --     {name = "Void Tendril (Spriest)", id = 192337, comment = ""},
    --     {name = "Illidari Satyr", id = 136398, comment = ""},
    --     {name = "Darkhound", id = 136408, comment = ""},
    --     {name = "Void Terror", id = 136403, comment = ""},
    --     {name = "Treant", id = 54983, comment = ""},
    -- },
    -- hideNPCsList = {
    --     {name = "Mirror Images (Mage)", id = 31216, comment = ""},
    --     {name = "Wild Imp (Warlock)", id = 55659, comment = ""},
    --     {name = "Wild Imp (Warlock)", id = 143622, comment = ""},
    --     {name = "Spirit Wolves (Shaman)", id = 29264, comment = "", flags = {murloc = true}},
    --     {name = "Monk SEF Image (Red)", id = 69791, comment = "", flags = {murloc = true}},
    --     {name = "Monk SEF Image (Green)", id = 69792, comment = "", flags = {murloc = true}},
    --     {name = "Water Elemental (Mage)", id = 208441, comment = "", flags = {murloc = true}},
    -- },
    -- hideNPCsWhitelist = {
    --     {name = "Hunter Pet (they all have same ID)", id = 165189, comment = ""},
    --     {name = "Healing Tide Totem", id = 59764, comment = ""},
    --     {name = "Grounding Totem", id = 5925, comment = ""},
    --     {name = "Spirit Link Totem", id = 53006, comment = ""},
    --     {name = "Tremor Totem", id = 5913, comment = ""},
    --     {name = "Ancestral Protection Totem", id = 104818, comment = ""},
    --     {name = "War Banner", id = 119052, comment = ""},
    --     {name = "Capacitor Totem", id = 61245, comment = ""},
    --     {name = "Counterstrike Totem", id = 105451, comment = ""},
    --     {name = "Psyfiend (Spriest)", id = 101398, comment = ""},
    --     {name = "Earthen Wall Totem", id = 100943, comment = ""},
    --     {name = "Observer (Warlock)", id = 107100, comment = ""},
    --     {name = "Tyrant (Warlock)", id = 135002, comment = ""},
    --     {name = "Guardian Queen (prot pala)", id = 114565, comment = ""},
    --     {name = "Healing Stream Totem", id = 3527, comment = ""},
    --     {name = "Cloudburst Totem", id = 78001, comment = ""},
    --     {name = "Mana Tide Totem", id = 10467, comment = ""},
    --     {name = "Wind Rush Totem", id = 97285, comment = ""},
    --     {name = "Earthgrab Totem", id = 60561, comment = ""},
    --     {name = "Earthbind Totem", id = 2630, comment = ""},
    --     {name = "Totem of Wrath", id = 105427, comment = ""},
    --     {name = "Liquid Magma Totem", id = 97369, comment = ""},
    --     {name = "Mindbender", id = 62982, comment = ""},
    --     {name = "Static Field Totem", id = 179867, comment = ""},
    --     {name = "Stoneskin Totem", id = 194117, comment = ""},
    --     {name = "Poison Cleansing Totem", id = 5923, comment = ""},
    --     {name = "Tranquil Air Totem", id = 194118, comment = ""},
    --     {name = "Felguard (Demo Pet)", id = 17252, comment = ""},
    --     {name = "Felhunter (Warlock)", id = 417, comment = ""},
    --     {name = "Succubus (Warlock)", id = 1863, comment = ""},
    --     {name = "Infernal (Warlock)", id = 89, comment = ""},
    --     {name = "Stone Bulwark Totem", id = 59712, comment = ""},
    --     {name = "Shadow (Priest Re-Fear)", id = 225672, comment = ""},
    --     {name = "Voidwraith (Priest)", id = 224466, comment = ""},
    --     {name = "Shadowfiend", id = 19668, comment = ""},
    --     {name = "Surging Totem", id = 225409, comment = ""}
    -- },
    -- fadeOutNPCsWhitelist = {
    --     {name = "Hunter Pet (they all have same ID)", id = 165189, comment = ""},
    --     {name = "Healing Tide Totem", id = 59764, comment = ""},
    --     {name = "Grounding Totem", id = 5925, comment = ""},
    --     {name = "Spirit Link Totem", id = 53006, comment = ""},
    --     {name = "Tremor Totem", id = 5913, comment = ""},
    --     {name = "Ancestral Protection Totem", id = 104818, comment = ""},
    --     {name = "War Banner", id = 119052, comment = ""},
    --     {name = "Capacitor Totem", id = 61245, comment = ""},
    --     {name = "Counterstrike Totem", id = 105451, comment = ""},
    --     {name = "Psyfiend (Spriest)", id = 101398, comment = ""},
    --     {name = "Earthen Wall Totem", id = 100943, comment = ""},
    --     {name = "Observer (Warlock)", id = 107100, comment = ""},
    --     {name = "Tyrant (Warlock)", id = 135002, comment = ""},
    --     {name = "Guardian Queen (prot pala)", id = 114565, comment = ""},
    --     {name = "Healing Stream Totem", id = 3527, comment = ""},
    --     {name = "Cloudburst Totem", id = 78001, comment = ""},
    --     {name = "Mana Tide Totem", id = 10467, comment = ""},
    --     {name = "Wind Rush Totem", id = 97285, comment = ""},
    --     {name = "Earthgrab Totem", id = 60561, comment = ""},
    --     {name = "Earthbind Totem", id = 2630, comment = ""},
    --     {name = "Totem of Wrath", id = 105427, comment = ""},
    --     {name = "Liquid Magma Totem", id = 97369, comment = ""},
    --     {name = "Mindbender", id = 62982, comment = ""},
    --     {name = "Static Field Totem", id = 179867, comment = ""},
    --     {name = "Stoneskin Totem", id = 194117, comment = ""},
    --     {name = "Poison Cleansing Totem", id = 5923, comment = ""},
    --     {name = "Tranquil Air Totem", id = 194118, comment = ""},
    --     {name = "Felguard (Demo Pet)", id = 17252, comment = ""},
    --     {name = "Felhunter (Warlock)", id = 417, comment = ""},
    --     {name = "Succubus (Warlock)", id = 1863, comment = ""},
    --     {name = "Infernal (Warlock)", id = 89, comment = ""},
    --     {name = "Stone Bulwark Totem", id = 59712, comment = ""},
    --     {name = "Shadow (Priest Re-Fear)", id = 225672, comment = ""},
    --     {name = "Voidwraith (Priest)", id = 224466, comment = ""},
    --     {name = "Shadowfiend", id = 19668, comment = ""},
    --     {name = "Surging Totem", id = 225409, comment = ""}
    -- },

    --hideCastbarList = {},
    --hideCastbarWhitelist = {},
    --colorNpcList = {},
    auraWhitelist = {},
    auraBlacklist = {},
    --auraColorList = {},
    friendlyColorNameRGB = {96/255, 96/255, 1},
    friendlyColorNamePlayer = true,
    friendlyColorNameNpc = true,
    friendlyColorNameNpcRGB = {0, 1, 0},
    friendlyColorNameRecentAllyRGB = {83/255, 201/255, 1},
    friendlyColorNameMyPetRGB = {1, 1, 1},
    enemyColorNameHostile = true,
    enemyColorNameNeutral = true,
    enemyColorNamePetRGB = {1, 0.5, 0},
    friendlyHealthBarColorClass = false,
    friendlyColorNameClass = false,
    enemyHealthBarColorClass = false,
    enemyColorNameClass = false,
    classColorRowsMigrated = false,
    friendlyColorNamePetRGB = {1, 1, 1},
    friendlyColorNameFriendRGB = {83/255, 201/255, 1},
    friendlyColorNameGuildRGB = {64/255, 1, 64/255},
    friendlyColorNameOneRGB = {1, 1, 1},

    -- castEmphasisList = {
    --     {name = "Cyclone"},
    --     {name = "Polymorph"},
    --     {name = "Sleep Walk"},
    --     {name = "Fear"},
    --     {name = "Repentance"},
    --     {name = "Hex"},
    --     {name = "Ring of Frost"},
    --     {name = "Mass Polymorph"},
    --     {name = "Shadowfury"},
    --     {name = "Haymaker"},
    --     {name = "Mind Control"},
    --     {name = "Hibernate"},
    --     {name = "Scare Beast"},
    --     {name = "Lightning Lasso"},
    --     {name = "Song of Chi-Ji"},
    --     {name = "Ring of Fire"},
    -- },
    --castBarEmphasisSelfColorRGB = {1,0,0},

    -- NPC color defaults grouped
    -- NPC color defaults as separate entries (flat keys)
    npcColorBoss = {0.76, 0.6, 0.42, 1},
    npcColorMiniboss = {1, 0, 1, 1},
    npcColorCaster = {0, 0.749, 1, 1},
    npcColorMelee = {1, 0, 0, 1},
    npcColorTrivial = {0.37, 0.12, 0.1, 1},
    npcColorRareElite = {0.49, 1, 0.74, 1},
    npcColorMinus = {0.63, 0.28, 0.17, 1},

    castBarInterruptHighlighter = false,
    castBarInterruptHighlighterColorDontInterrupt = false,
    castBarInterruptHighlighterInterruptRGB = {0, 1, 0},
    castBarInterruptHighlighterDontInterruptRGB = {0, 0, 0},
    castBarInterruptHighlighterStartTime = 0.8,
    castBarInterruptHighlighterEndTime = 0.6,

    nameplateResourceXPos = 0,
    nameplateResourceYPos = 0,

    -- ghostAuras = {},



    -- Midnight new additions
    ccIconScale = 1.35,
    buffIconScale = 1.35,
    nameplateExtraClickWidth = 0,

    ccIconAnchor = "RIGHT",
    ccIconXPos = 0,
    ccIconYPos = 0,
    buffIconAnchor = "LEFT",
    buffIconXPos = 0,
    buffIconYPos = 0,

    combineBigAuraIcons = false,
    combinedBigIconAnchor = "RIGHT",
    moveNormalBuffs = false,
    moveNormalBuffsAnchor = "LEFT",
    moveNormalBuffsXPos = 0,
    moveNormalBuffsYPos = 0,
    nameplateAuraGrowDownwards = false,
    nameplateAuraCenterAlign = false,

    hideNameShowTarget = false,

    nameplateAuraSquare = true,
    nameplateAuraTaller = false,
    nameplateAuraPixelBorder = false,
    nameplateAurasEnemyCenteredBuffs = false,
    nameplateAurasEnemyCenteredDebuffs = false,
    nameplateAurasFriendlyCenteredBuffs = false,
    nameplateAurasFriendlyCenteredDebuffs = false,

    nameplateAuraBuffLimit = 3,
    ccIconLimit = 2,

    npAuraPurgeGlowColorEnabled = false,
    npAuraPurgeGlowRGB = {0.2, 0.6, 1, 1},

    npAuraShowStackText = true,
    npAuraStackTextXPos = 0,
    npAuraStackTextYPos = 0,
    npAuraStackTextAlign = "RIGHT",
    npAuraStackTextColor = {1, 1, 1, 1},

    nameplateAuraTimerColor = true,
    nameplateAuraTimerBaseColor = {1, 0.82, 0, 1},
    nameplateAuraTimerLowColor = {1, 0.1, 0.1, 1},
    nameplateAuraTimerLowThreshold = 6,
    nameplateAuraTimerHighColor = {1, 1, 1, 1},
    nameplateAuraTimerHighThreshold = 30,
    nameplateAuraHideLongDurationText = true,
    nameplateAuraUseBlizzardCdText = false,

    npAuraBleedRGB = {0.8, 0.1, 0.1},

    prdAurasEnabled = false,
    prdAuraScale = 1,
    prdAuraXPos = 0,
    prdAuraYPos = 0,
    prdAuraRowAmount = 6,
    prdAuraLimit = 6,
    prdBuffFilterBlacklist = true,
    prdBuffFilterWatchList = true,
    prdBuffFilterDefensives = true,
    prdBuffFilterImportantBuffs = true,
    prdBuffFilterLessMinite = false,
    prdBuffFilterOnlyMe = false,
    prdAuraAlign = "CENTER",

}
for key, value in pairs(BBP.visibilityRowDefaults) do
    defaultSettings[key] = value
end

local function MidnightDBClean()
    local settingsToNil = {
        "totemIndicatorList",
        "defaultFadeOutNPCsList",
        "hideNPCsWhitelist",
        "fadeOutNPCsWhitelist",
        "hideCastbarList",
        "hideCastbarWhitelist",
        "colorNpcList",
        "auraColorList",
        "castEmphasisList",
        "castBarEmphasisSelfColorRGB",
        "ghostAuras",
    }

    for _, setting in ipairs(settingsToNil) do
        BetterBlizzPlatesDB[setting] = nil
    end
end


local function TempClassicNpFix()
    BetterBlizzPlatesDB.nameplateEnemyWidth, BetterBlizzPlatesDB.nameplateEnemyHeight = 172.5, 65
    BetterBlizzPlatesDB.nameplateFriendlyWidth, BetterBlizzPlatesDB.nameplateFriendlyHeight = 172.5, 65
    BetterBlizzPlatesDB.nameplateSelfWidth, BetterBlizzPlatesDB.nameplateSelfHeight = 172.5, 65

    BetterBlizzPlatesDB.nameplateOverlapH = defaultSettings.nameplateOverlapH
    BetterBlizzPlatesDB.nameplateOverlapV = defaultSettings.nameplateOverlapV
    BetterBlizzPlatesDB.nameplateMotionSpeed = 0.025
    BetterBlizzPlatesDB.nameplateHorizontalScale = 1.4
    BetterBlizzPlatesDB.NamePlateVerticalScale = 2.7
    BetterBlizzPlatesDB.nameplateMinScale = 0.9
    BetterBlizzPlatesDB.nameplateMaxScale = 0.9
    BetterBlizzPlatesDB.nameplateSelectedScale = 1.2
    BetterBlizzPlatesDB.NamePlateClassificationScale = 1
    BetterBlizzPlatesDB.nameplateGlobalScale = 1
    BetterBlizzPlatesDB.nameplateLargerScale = 1.2
    BetterBlizzPlatesDB.nameplatePlayerLargerScale = 1.8
    --BetterBlizzPlatesDB.nameplateResourceOnTarget = "0"

    BetterBlizzPlatesDB.nameplateBoxHeight = 55

    BetterBlizzPlatesDB.nameplateMinAlphaDistance = 10
    BetterBlizzPlatesDB.nameplateMaxAlpha = 1.0
    BetterBlizzPlatesDB.nameplateMaxAlphaDistance = 40

    BBP.EnableHealthBarClassColors()

    BetterBlizzPlatesDB.enemyNameplateHealthbarHeight = 10.8
    BetterBlizzPlatesDB.castBarHeight = 18.8
    BetterBlizzPlatesDB.friendlyCastBarHeight = 18.8
    BetterBlizzPlatesDB.largeNameplates = true

    C_CVar.SetCVar("nameplateOverlapH", BetterBlizzPlatesDB.nameplateOverlapH)
    C_CVar.SetCVar("nameplateOverlapV", BetterBlizzPlatesDB.nameplateOverlapV)
    C_CVar.SetCVar("nameplateMotionSpeed", BetterBlizzPlatesDB.nameplateMotionSpeed)
    C_CVar.SetCVar("nameplateHorizontalScale", BetterBlizzPlatesDB.nameplateHorizontalScale)
    C_CVar.SetCVar("NamePlateVerticalScale", BetterBlizzPlatesDB.NamePlateVerticalScale)
    C_CVar.SetCVar("nameplateMinScale", BetterBlizzPlatesDB.nameplateMinScale)
    C_CVar.SetCVar("nameplateMaxScale", BetterBlizzPlatesDB.nameplateMaxScale)
    C_CVar.SetCVar("nameplateSelectedScale", BetterBlizzPlatesDB.nameplateSelectedScale)
    C_CVar.SetCVar("NamePlateClassificationScale", BetterBlizzPlatesDB.NamePlateClassificationScale)
    C_CVar.SetCVar("nameplateGlobalScale", BetterBlizzPlatesDB.nameplateGlobalScale)
    C_CVar.SetCVar("nameplateLargerScale", BetterBlizzPlatesDB.nameplateLargerScale)
    C_CVar.SetCVar("nameplatePlayerLargerScale", BetterBlizzPlatesDB.nameplatePlayerLargerScale)
    --C_CVar.SetCVar("nameplateResourceOnTarget", BetterBlizzPlatesDB.nameplateResourceOnTarget)
    C_CVar.SetCVar("nameplateMinAlphaDistance", BetterBlizzPlatesDB.nameplateMinAlphaDistance)
    C_CVar.SetCVar("nameplateMaxAlpha", BetterBlizzPlatesDB.nameplateMaxAlpha)
    C_CVar.SetCVar("nameplateMaxAlphaDistance", BetterBlizzPlatesDB.nameplateMaxAlphaDistance)
    C_CVar.SetCVar("nameplateShowClassColor", BetterBlizzPlatesDB.nameplateShowClassColor)
    C_CVar.SetCVar("nameplateShowFriendlyClassColor", BetterBlizzPlatesDB.nameplateShowFriendlyClassColor)
    C_CVar.SetCVar('nameplateShowOnlyNameForFriendlyPlayerUnits', "0")
end

BBP.friendlyCastbarKeys = {
    castBarHeight = "friendlyCastBarHeight",
    castBarIconScale = "friendlyCastBarIconScale",
    castBarIconXPos = "friendlyCastBarIconXPos",
    castBarIconYPos = "friendlyCastBarIconYPos",
    castBarXPos = "friendlyCastBarXPos",
    spacingBetweenCastAndHealthbar = "friendlySpacingBetweenCastAndHealthbar",
    castBarTextScale = "friendlyCastBarTextScale",
    castBarTextXPos = "friendlyCastBarTextXPos",
    castBarTextYPos = "friendlyCastBarTextYPos",
    npCastTimerSize = "friendlyCastTimerSize",
    castTimerXPos = "friendlyCastTimerXPos",
    castTimerYPos = "friendlyCastTimerYPos",
}

local function InitializeSavedVariables(isNewProfile)
    BBP.exportDefaults = CopyTable(defaultSettings)
    if not BetterBlizzPlatesDB then
        BetterBlizzPlatesDB = {}
    end

    if not BetterBlizzPlatesDB.castbarBgStandalone then
        if not BetterBlizzPlatesDB.useCustomCastbarTexture then
            BetterBlizzPlatesDB.useCustomCastbarBGTexture = false
        end
        BetterBlizzPlatesDB.castbarBgStandalone = true
    end

    BBP.MigrateLevelHideRows(false)

    if BetterBlizzPlatesDB.classicExport then
        TempClassicNpFix()
        BBP.ResetTotemList()
        BetterBlizzPlatesDB.classicExport = nil
        BBP.popupBuilders["BBP_EXPORT_MISMATCH"] = function() return {
            text = L["Popup_Youve_Imported_A_Classic_Profile_Into"],
            buttons = {
                {
                    text = L["Ok"],
                    onClick = function()
                        BetterBlizzPlatesDB.reopenOptions = true
                        ReloadUI()
                    end,
                },
            },
        } end
        BBP.ShowPopup("BBP_EXPORT_MISMATCH")
    end

    local db = BetterBlizzPlatesDB

    -- Check the stored version against the current addon version
    if not db.version or db.version ~= addonVersion then
        -- Perform database update here (if needed)
        if not db.fadeOutNPCsList then
            db.fadeOutNPCsList = defaultSettings.defaultFadeOutNPCsList
        else
            -- Check if any new NPC IDs need to be added to the user's list
            for _, defaultNPC in ipairs(defaultSettings.defaultFadeOutNPCsList) do
                local isFound = false
                for _, userNPC in ipairs(db.fadeOutNPCsList) do
                    if defaultNPC.id == userNPC.id then
                        isFound = true
                        break
                    end
                end
                if not isFound then
                    table.insert(db.fadeOutNPCsList, defaultNPC)
                end
            end
        end
        db.version = addonVersion
    end

    if not db.classIndicatorFriendlyYPos then
        db.classIndicatorFriendlyXPos = db.classIndicatorXPos
        db.classIndicatorFriendlyYPos = db.classIndicatorYPos
        db.classIndicatorFriendlyAnchor = db.classIndicatorAnchor
        db.classIndicatorFriendlyScale = db.classIndicatorScale
    end

    if db.fakeNameAnchorFriendly == nil then
        db.fakeNameAnchorFriendly = db.fakeNameAnchor
    end

    if db.fakeNameAnchorRelativeFriendly == nil then
        db.fakeNameAnchorRelativeFriendly = db.fakeNameAnchorRelative
    end

    if not db.healerIndicatorEnemyXPos then
        db.healerIndicatorEnemyXPos = db.healerIndicatorXPos
        db.healerIndicatorEnemyYPos = db.healerIndicatorYPos
        db.healerIndicatorEnemyAnchor = db.healerIndicatorAnchor
        db.healerIndicatorEnemyScale = db.healerIndicatorScale
    end

    if db.friendlyHealthBarColorPlayer == nil then
        db.friendlyHealthBarColorPlayer = db.friendlyHealthBarColor
        db.friendlyHealthBarColorNpc = db.friendlyHealthBarColor
    end

    if db.friendlyColorNameNpcRGB == nil and db.friendlyColorNameRGB then
        db.friendlyColorNameNpcRGB = CopyTable(db.friendlyColorNameRGB)
    end

    if db.friendlyHealthBarColorNpcRGB == nil and db.friendlyHealthBarColorRGB then
        db.friendlyHealthBarColorNpcRGB = CopyTable(db.friendlyHealthBarColorRGB)
    end

    if db.nameplateAuraRowFriendlyAmount == nil then
        db.nameplateAuraRowFriendlyAmount = db.nameplateAuraRowAmount or 5
    end

    if db.nameplateAurasYPos and db.nameplateAurasYPos ~= 0 then
        db.bbpDebuffPadding = (db.bbpDebuffPadding or 0) + db.nameplateAurasYPos
        db.nameplateAurasYPos = 0
    end

    if db.nameplateAurasXPos and db.nameplateAurasXPos ~= 0 then
        db.nameplateDebuffXPadding = (db.nameplateDebuffXPadding or 0) + db.nameplateAurasXPos
        db.nameplateAurasXPos = 0
    end

    if db.alwaysHideFriendlyCastbar == nil then
        db.alwaysHideFriendlyCastbar = db.hideFriendlyCastbar or false
    end

    if db.dpsOrHealTargetAggroColorRGB == nil then
        db.dpsOrHealTargetAggroColorRGB = db.dpsOrHealFullAggroColorRGB or {1, 0, 0, 1}
    end

    if not db.removeRealmNamesReset then
        db.removeRealmNamesReset = true
        db.removeRealmNames = nil
    end

    if db.npTargetHighlightBorder == nil and db.changeNameplateBorderColor and db.npBorderTargetColor then
        db.npTargetHighlightBorder = true
        db.npTargetHighlightTargetRGB = CopyTable(db.npBorderTargetColorRGB or {1, 1, 1, 1})
        db.npTargetHighlightFocusRGB = CopyTable(db.npBorderFocusColorRGB or {0, 0, 0, 1})
    end

    if isNewProfile then
        db.executeSkull = true
        db.arenaIndicatorModeOff = false
        db.arenaIndicatorModeFour = true
        db.partyIndicatorModeOff = true
    end

    if db.friendlyNameplateVerticalPosition == nil then
        db.friendlyNameplateVerticalPosition = db.nameplateVerticalPosition
    end

    if db.arenaNames == nil then
        db.arenaNames = false
        for _, mode in ipairs({ "One", "Two", "Three", "Four", "Five" }) do
            if db["arenaIndicatorMode" .. mode] or db["partyIndicatorMode" .. mode] then
                db.arenaNames = true
            end
        end
    end

    for key, defaultValue in pairs(defaultSettings) do
        if db[key] == nil then
            db[key] = defaultValue
        end
    end

    for key, friendlyKey in pairs(BBP.friendlyCastbarKeys) do
        if db[friendlyKey] == nil then
            db[friendlyKey] = db[key]
        end
    end

    BBP.InitNameplateToggles()
end

function BBP.ResetTotemList()
    BetterBlizzPlatesDB.totemIndicatorNpcList = {}
    BetterBlizzPlatesDB.totemIndicatorNpcList = defaultSettings.totemIndicatorNpcList
end

local NAMEPLATE_AURA_SETTINGS = {
    "enableNameplateAuraCustomisation",

    "otherNpBuffEnable",
    "otherNpBuffFilterImportantBuffs", "otherNpBuffFilterDefensives", "otherNpBuffFilterPurgeable",
    "otherNpBuffFilterPurgeableAny",
    "otherNpBuffFilterLessMinite", "otherNpBuffPurgeGlow",
    "otherNpdeBuffEnable", "otherNpdeBuffFilterBlacklist", "otherNpdeBuffFilterWatchList",
    "otherNpdeBuffFilterCC", "otherNpdeBuffFilterBlizzard", "otherNpdeBuffFilterLessMinite",
    "otherNpdeBuffFilterOnlyMe", "otherNpdeBuffPandemicGlow", "blizzardDefaultFilterOnlyMine",
    "friendlyNpBuffEnable", "friendlyNpBuffFilterBlacklist", "friendlyNpBuffFilterWatchList",
    "friendlyNpBuffFilterImportantBuffs", "friendlyNpBuffFilterDefensives",
    "friendlyNpBuffFilterPurgeable",
    "friendlyNpBuffFilterPurgeableAny",
    "friendlyNpBuffFilterLessMinite", "friendlyNpBuffFilterOnlyMe",
    "friendlyNpdeBuffEnable",
    "friendlyNpdeBuffFilterCC", "friendlyNpdeBuffFilterBlizzard",
    "friendlyNpdeBuffFilterPurgeable", "friendlyNpdeBuffFilterPurgeableAny",
    "friendlyNpdeBuffFilterLessMinite",

    "nameplateAuraDefensiveGlow", "nameplateAuraDefensiveGlowRGB",
    "nameplateAuraImportantGlow", "nameplateAuraImportantGlowRGB",
    "nameplateAuraCCGlow", "nameplateAuraCCGlowRGB", "nameplateAuraCCGlowDispelColor",
    "nameplateAuraPandemicGlowRGB", "alwaysShowPurgeTexture",
    "npAuraPurgeGlowColorEnabled", "npAuraPurgeGlowRGB",
    "nameplateAuraEnlargedGlowRGB",

    "nameplateAuraSquare", "nameplateAuraTaller", "nameplateAuraPixelBorder",
    "npColorAuraBorder",
    "nameplateAuraRightToLeft", "nameplateAuraGrowDownwards", "nameplateAuraCenterAlign",
    "nameplateAurasEnemyCenteredBuffs", "nameplateAurasEnemyCenteredDebuffs",
    "nameplateAurasFriendlyCenteredBuffs", "nameplateAurasFriendlyCenteredDebuffs",
    "otherNpBuffBlueBorder",
    "npAuraMagicRGB", "npAuraPoisonRGB", "npAuraCurseRGB", "npAuraDiseaseRGB",
    "npAuraBleedRGB", "npAuraOtherRGB", "npAuraBuffsRGB",
    "npAuraStackFont", "npAuraStackFontEnabled",
    "npAuraShowStackText", "npAuraStackTextXPos", "npAuraStackTextYPos",
    "npAuraStackTextAlign", "npAuraStackTextColor",
    "npAuraCdFont", "npAuraCdFontEnabled",

    "bbpAuraScale", "nameplateAuraDebuffScale", "nameplateAuraBuffScale",
    "nameplateAuraCountScale", "nameplateAuraWidthGap", "nameplateAuraHeightGap",
    "nameplateAuraRowAmount", "nameplateAuraRowFriendlyAmount",
    "maxAurasOnNameplate", "maxBuffsOnNameplate", "nameplateAuraBuffLimit", "ccIconLimit",
    "nameplateAurasXPos", "nameplateAurasYPos", "nameplateDebuffXPadding",
    "bbpDebuffPadding", "sortDurationAuras", "sortDurationAurasReverse",
    "targetNameplateAuraScaleEnabled", "targetNameplateAuraScale",
    "nameplateAuraEnlargedScale", "nameplateAuraEnlargedSquare",
    "sortEnlargedAurasFirst", "enlargeAllCC", "enlargeAllImportantBuffs",

    "nameplateAuraCCOnEnemyPlayers", "nameplateAuraCCOnFriendlyPlayers",
    "nameplateAuraCCOnNpcs", "nameplateAuraCCBlizzardInPvE",
    "ccIconScale", "ccIconXPos", "ccIconYPos", "ccIconAnchor",
    "nameplateAuraBuffsOnEnemyPlayers", "nameplateAuraBuffsOnFriendlyPlayers",
    "nameplateAuraBuffsOnNpcs", "nameplateAuraBuffsBlizzardInPvE",
    "buffIconScale", "buffIconXPos", "buffIconYPos", "buffIconAnchor",
    "combineBigAuraIcons", "combinedBigIconAnchor",
    "moveNormalBuffs", "moveNormalBuffsAnchor", "moveNormalBuffsXPos", "moveNormalBuffsYPos",

    "showDefaultCooldownNumbersOnNpAuras", "hideNpAuraSwipe",
    "nameplateAuraHideLongDurationText", "nameplateAuraUseBlizzardCdText",
    "nameplateAuraMillisecondsBuffs", "nameplateAuraMillisecondsCC", "nameplateAuraMillisecondsDebuffs",
    "nameplateAuraTimerColor", "nameplateAuraTimerBaseColor",
    "nameplateAuraTimerLowColor", "nameplateAuraTimerLowThreshold",
    "nameplateAuraTimerHighColor", "nameplateAuraTimerHighThreshold",
    "defaultNpAuraCdSize", "bigNpAuraCdSize", "npAuraCdTextBigOnly",
    "npAuraCdTextXPos", "npAuraCdTextYPos",

    "nameplateAuraPlayersOnly", "nameplateAuraPlayersOnlyShowTarget", "nameplateAuraTargetOnly",
    "hideNameplateAuraTooltip", "auraTooltipSpellID", "nameplateAuraTestMode",
    "prdAurasEnabled", "prdAuraScale", "prdAuraXPos", "prdAuraYPos",
    "prdAuraRowAmount", "prdAuraLimit",
    "prdBuffFilterBlacklist", "prdBuffFilterWatchList", "prdBuffFilterDefensives",
    "prdBuffFilterImportantBuffs", "prdBuffFilterLessMinite",
    "prdBuffFilterOnlyMe", "prdAuraAlign",
}

local AURA_LOOK_SETTINGS = {
    nameplateAuraSquare = true,
    nameplateAuraTaller = true,
    nameplateAuraPixelBorder = true,
    npColorAuraBorder = true,
    npAuraMagicRGB = true,
    npAuraPoisonRGB = true,
    npAuraCurseRGB = true,
    npAuraDiseaseRGB = true,
    npAuraBleedRGB = true,
    npAuraOtherRGB = true,
    npAuraBuffsRGB = true,
    npAuraStackFont = true,
    npAuraStackFontEnabled = true,
}

function BBP.ResetNameplateAuraSettings(keep)
    local db = BetterBlizzPlatesDB
    for _, key in ipairs(NAMEPLATE_AURA_SETTINGS) do
        if not (keep and keep[key]) then
            local default = defaultSettings[key]
            if type(default) == "table" then
                db[key] = CopyTable(default)
            else
                db[key] = default
            end
        end
    end
end

local cvarList = {
    "nameplateShowAll",
    "nameplateOverlapH",
    "nameplateOverlapV",
    "nameplateMotionSpeed",
    --"nameplateHorizontalScale",
    --"NamePlateVerticalScale",
    "nameplateSelectedScale",
    "nameplateMinScale",
    "nameplateMaxScale",
    --"NamePlateClassificationScale",
    --"nameplateGlobalScale",
    --"nameplateLargerScale",
    --"nameplatePlayerLargerScale",
    --"nameplateResourceOnTarget",
    "nameplateMinAlpha",
    "nameplateMinAlphaDistance",
    "nameplateMaxAlpha",
    "nameplateMaxAlphaDistance",
    "nameplateOccludedAlphaMult",
    --"nameplateMotion", -- MIDNIGHT: nameplateStackingTypes
    "nameplateShowClassColor",
    "nameplateShowFriendlyClassColor",
    "nameplateShowEnemyGuardians",
    "nameplateShowEnemyMinions",
    "nameplateShowEnemyMinus",
    "nameplateShowEnemyPets",
    "nameplateShowEnemyTotems",
    "nameplateShowFriendlyPlayerGuardians",
    "nameplateShowFriendlyPlayerMinions",
    "nameplateShowFriendlyPlayerPets",
    "nameplateShowFriendlyPlayerTotems",
    "nameplateShowFriendlyNpcs",
    "nameplateShowOnlyNameForFriendlyPlayerUnits",
    --"nameplateSelfTopInset",
    --"nameplateSelfBottomInset",
    --"nameplateSelfAlpha",
    -- Midnights
    "nameplateStyle",
    "nameplateAuraScale",
    "nameplateDebuffPadding",
    "nameplateSimplifiedScale",
}

local bitCVarList = {
    nameplateEnemyPlayerAuraDisplay = {
        Enum.NamePlateEnemyPlayerAuraDisplay.Buffs,
        Enum.NamePlateEnemyPlayerAuraDisplay.Debuffs,
        Enum.NamePlateEnemyPlayerAuraDisplay.LossOfControl,
    },
    nameplateEnemyNpcAuraDisplay = {
        Enum.NamePlateEnemyNpcAuraDisplay.Buffs,
        Enum.NamePlateEnemyNpcAuraDisplay.Debuffs,
        Enum.NamePlateEnemyNpcAuraDisplay.CrowdControl,
    },
    nameplateFriendlyPlayerAuraDisplay = {
        Enum.NamePlateFriendlyPlayerAuraDisplay.Buffs,
        Enum.NamePlateFriendlyPlayerAuraDisplay.Debuffs,
        Enum.NamePlateFriendlyPlayerAuraDisplay.LossOfControl,
    },
    nameplateInfoDisplay = {
        Enum.NamePlateInfoDisplay.CurrentHealthPercent,
        Enum.NamePlateInfoDisplay.CurrentHealthValue,
        Enum.NamePlateInfoDisplay.RarityIcon,
    },
    nameplateThreatDisplay = {
        Enum.NamePlateThreatDisplay.Progressive,
        Enum.NamePlateThreatDisplay.Flash,
        Enum.NamePlateThreatDisplay.HealthBarColor,
    },
    nameplateCastBarDisplay = {
        Enum.NamePlateCastBarDisplay.SpellName,
        Enum.NamePlateCastBarDisplay.SpellIcon,
        Enum.NamePlateCastBarDisplay.SpellTarget,
        Enum.NamePlateCastBarDisplay.HighlightImportantCasts,
        Enum.NamePlateCastBarDisplay.HighlightWhenCastTarget,
    },
    nameplateSimplifiedTypes = {
        Enum.NamePlateSimplifiedType.Minion,
        Enum.NamePlateSimplifiedType.MinusMob,
        Enum.NamePlateSimplifiedType.FriendlyPlayer,
        Enum.NamePlateSimplifiedType.FriendlyNpc,
    },
    nameplateStackingTypes = {
        Enum.NamePlateStackType.Enemy,
        Enum.NamePlateStackType.Friendly,
    },
}

BBP.bitCVarList = bitCVarList

function BBP.ResetNameplateCVars()
    local wasTracking = BBP.CVarTrackingDisabled
    BBP.CVarTrackingDisabled = true

    if BBPCVarBackupsDB then
        for cvar, value in pairs(BBPCVarBackupsDB) do
            if cvar ~= "bitfields" and type(value) ~= "table" then
                if cvar == "nameplateMinScale" or cvar == "nameplateMaxScale" then
                    value = 0.9
                end
                C_CVar.SetCVar(cvar, value)
                BetterBlizzPlatesDB[cvar] = value
            end
        end
    else
        for _, cvar in ipairs(cvarList) do
            local defaultValue = C_CVar.GetCVarDefault(cvar)
            if cvar == "nameplateMinScale" or cvar == "nameplateMaxScale" then
                defaultValue = 0.9
            end
            C_CVar.SetCVar(cvar, defaultValue)
            BetterBlizzPlatesDB[cvar] = defaultValue
        end
    end

    BBP.SyncNameplateTogglesFromLiveCVars()
    BBP.CVarTrackingDisabled = wasTracking

    if BBPCVarBackupsDB and BBPCVarBackupsDB.bitfields then
        for cvarName, indices in pairs(BBPCVarBackupsDB.bitfields) do
            for key, value in pairs(indices) do
                C_CVar.SetCVarBitfield(cvarName, tonumber(key), value)
            end
        end
        if BetterBlizzPlatesDB.bitfields then
            BetterBlizzPlatesDB.bitfields = CopyTable(BBPCVarBackupsDB.bitfields)
        end
    else
        for cvarName, indexList in pairs(bitCVarList) do
            for _, index in ipairs(indexList) do
                local defaultValue = BBP.GetPlayerNameplateBit(cvarName, index)
                if not BetterBlizzPlatesDB.bitfields then BetterBlizzPlatesDB.bitfields = {} end
                if not BetterBlizzPlatesDB.bitfields[cvarName] then BetterBlizzPlatesDB.bitfields[cvarName] = {} end
                BetterBlizzPlatesDB.bitfields[cvarName][tostring(index)] = defaultValue
            end
        end
    end

    BBP.ReassertBlizzardAuraCVars()
end

local function CVarDefaultOnLogout()
    if not BBPCVarBackupsDB then return end
    if InCombatLockdown() or BetterBlizzPlatesDB.disableCVarForceOnLogin then return end
    for cvar, value in pairs(BBPCVarBackupsDB) do
        if cvar ~= "nameplateStyle" and cvar ~= "bitfields" then -- Midnight style, skip for now
            C_CVar.SetCVar(cvar, value)
        end
    end

    if BBPCVarBackupsDB.bitfields then
        for cvarName, indices in pairs(BBPCVarBackupsDB.bitfields) do
            for key, value in pairs(indices) do
                C_CVar.SetCVarBitfield(cvarName, tonumber(key), value)
            end
        end
    end

end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGOUT")
frame:SetScript("OnEvent", function()
    BBP.CVarTrackingDisabled = true
    CVarDefaultOnLogout()
end)


local function CVarFetcher()
    if BBP.variablesLoaded then
        local _, plateHeight = C_NamePlate.GetNamePlateSize()
        BetterBlizzPlatesDB.nameplateEnemyHeight = plateHeight
        BetterBlizzPlatesDB.nameplateFriendlyHeight = plateHeight
        BetterBlizzPlatesDB.nameplateSelfHeight = plateHeight
        if not BetterBlizzPlatesDB.npDefaults2026 then
            BetterBlizzPlatesDB.nameplateEnemyWidth = 230
            BetterBlizzPlatesDB.nameplateFriendlyWidth = 230
            BetterBlizzPlatesDB.nameplateSelfWidth = 230
        end

        if not BBPCVarBackupsDB then
            BBPCVarBackupsDB = {}
        end

        for _, cvar in ipairs(cvarList) do
            local value = GetCVar(cvar)
            BBPCVarBackupsDB[cvar] = value
            if cvar == "nameplateMinScale" or cvar == "nameplateMaxScale" then
                value = 0.9
            end
            BetterBlizzPlatesDB[cvar] = value
        end

        if not BBPCVarBackupsDB.bitfields then
            BBPCVarBackupsDB.bitfields = {}
        end
        if not BetterBlizzPlatesDB.bitfields then
            BetterBlizzPlatesDB.bitfields = {}
        end
        for cvarName, indexList in pairs(bitCVarList) do
            if not BBPCVarBackupsDB.bitfields[cvarName] then
                BBPCVarBackupsDB.bitfields[cvarName] = {}
            end
            if not BetterBlizzPlatesDB.bitfields[cvarName] then
                BetterBlizzPlatesDB.bitfields[cvarName] = {}
            end
            for _, index in ipairs(indexList) do
                local currentValue = BBP.GetPlayerNameplateBit(cvarName, index)
                BBPCVarBackupsDB.bitfields[cvarName][tostring(index)] = currentValue
                BetterBlizzPlatesDB.bitfields[cvarName][tostring(index)] = currentValue
            end
        end

        if true then
            BetterBlizzPlatesDB.enemyNameplateHealthbarHeight = 10.8
            BetterBlizzPlatesDB.castBarHeight = 18.8
            BetterBlizzPlatesDB.friendlyCastBarHeight = 18.8
            BetterBlizzPlatesDB.largeNameplates = true
        else
            BetterBlizzPlatesDB.enemyNameplateHealthbarHeight = 4
            BetterBlizzPlatesDB.castBarHeight = 8
            BetterBlizzPlatesDB.friendlyCastBarHeight = 8
            BetterBlizzPlatesDB.largeNameplates = false
        end

        if BetterBlizzPlatesDB.classColorRowsMigrated then
            BBP.PickupLiveClassColorCVars()
        end
    else
        C_Timer.After(1, function()
            CVarFetcher()
        end)
    end
end

function BBP.CVarAdditionFetcher()
    if not BBP.variablesLoaded then
        C_Timer.After(1, BBP.CVarAdditionFetcher)
        return
    end

    if not BBPCVarBackupsDB then
        BBPCVarBackupsDB = {}
    end

    local anyAdded = false

    for _, cvar in ipairs(cvarList) do
        local needsBackup = BBPCVarBackupsDB[cvar] == nil
        local needsDB = BetterBlizzPlatesDB[cvar] == nil

        if needsBackup or needsDB then
            local value = GetCVar(cvar)
            if value == nil then
                value = C_CVar.GetCVarDefault(cvar)
            end

            if needsBackup then
                BBPCVarBackupsDB[cvar] = value
            end

            local storeValue = value
            if cvar == "nameplateMinScale" or cvar == "nameplateMaxScale" then
                storeValue = 0.9
            end
            if needsDB then
                BetterBlizzPlatesDB[cvar] = storeValue
            end

            anyAdded = true
        end
    end

    if not BBPCVarBackupsDB.bitfields then
        BBPCVarBackupsDB.bitfields = {}
    end
    if not BetterBlizzPlatesDB.bitfields then
        BetterBlizzPlatesDB.bitfields = {}
    end
    for cvarName, indexList in pairs(bitCVarList) do
        if not BBPCVarBackupsDB.bitfields[cvarName] then
            BBPCVarBackupsDB.bitfields[cvarName] = {}
        end
        if not BetterBlizzPlatesDB.bitfields[cvarName] then
            BetterBlizzPlatesDB.bitfields[cvarName] = {}
        end
        for _, index in ipairs(indexList) do
            local key = tostring(index)
            local needsBackup = BBPCVarBackupsDB.bitfields[cvarName][key] == nil
            local needsDB = BetterBlizzPlatesDB.bitfields[cvarName][key] == nil

            if needsBackup or needsDB then
                local currentValue = BBP.GetPlayerNameplateBit(cvarName, index)
                if needsBackup then
                    BBPCVarBackupsDB.bitfields[cvarName][key] = currentValue
                end
                if needsDB then
                    BetterBlizzPlatesDB.bitfields[cvarName][key] = currentValue
                end
                anyAdded = true
            end
        end
    end

    return anyAdded
end

local function FetchAndSaveValuesOnFirstLogin()
    if BBP.variablesLoaded then
        BetterBlizzPlatesDB.hasNotOpenedSettings = true
        -- collect some cvars added at a later time
        if not BetterBlizzPlatesDB.nameplateMinAlpha or not BetterBlizzPlatesDB.nameplateShowFriendlyPlayerMinions or not BetterBlizzPlatesDB.nameplateSelfWidth or not BetterBlizzPlatesDB.nameplateResourceOnTarget then
            CVarFetcher()
        end

        if BetterBlizzPlatesDB.hasSaved then
            if BetterBlizzPlatesDB.sendResetMessage then
                BBP.Print(L["Print_Has_Been_Reset_If_You_Are"], true)
                BetterBlizzPlatesDB.sendResetMessage = nil
            elseif BetterBlizzPlatesDB.hasNotOpenedSettings then
                C_Timer.After(3, function()
                    BBP.Print(L["Print_First_Run_Thank_You_For_Trying"], true)
                end)
            end
            return
        end

        CVarFetcher()

        C_Timer.After(3, function()
            if not C_AddOns.IsAddOnLoaded("SkillCapped") then
                BBP.Print(L["Print_First_Run_Thank_You_For_Trying"], true)
            end
            BetterBlizzPlatesDB.hasSaved = true
        end)
    else
        C_Timer.After(1, function()
            FetchAndSaveValuesOnFirstLogin()
        end)
    end
end

local printedCVarMissing

function BBP.CVarsAreSaved()
    local db = BetterBlizzPlatesDB
    local missing = {}

    for _, key in ipairs(cvarList) do
        if db[key] == nil then
            table.insert(missing, key)
        end
    end

    for cvarName, indexList in pairs(bitCVarList) do
        if not db.bitfields or not db.bitfields[cvarName] then
            table.insert(missing, cvarName .. " (bitfield)")
        else
            for _, index in ipairs(indexList) do
                if db.bitfields[cvarName][tostring(index)] == nil then
                    table.insert(missing, cvarName .. "[" .. tostring(index) .. "]")
                end
            end
        end
    end

    if #missing > 0 then
        if not printedCVarMissing then
            printedCVarMissing = true
            C_Timer.After(7, function()
                print(L["Print_BBP_Missing_CVars"], table.concat(missing, ", "))
                print(L["Print_Contact_Bodify_On_Discord_With_Bug"])
            end)
        end
        BBP.CVarAdditionFetcher()
        return false
    else
        return true
    end
end


local function ResetNameplates()
    local width, height, boxHeight = BBP.BlizzardBarDefaults()
    if BetterBlizzPlatesDB.classicNameplates then width = 172 end
    if BetterBlizzPlatesDB.classicNameplates or BetterBlizzPlatesDB.classicRetailNameplates then height = 12 end
    BetterBlizzPlatesDB.lastNameplateSize = tonumber(C_CVar.GetCVar("nameplateSize"))
    BetterBlizzPlatesDB.nameplateGeneralWidth = width
    BetterBlizzPlatesDB.nameplateGeneralHpHeight = height
    BetterBlizzPlatesDB.nameplateBoxHeight = boxHeight
    BetterBlizzPlatesDB.nameplateEnemyWidth = width
    BetterBlizzPlatesDB.nameplateFriendlyWidth = width
    BetterBlizzPlatesDB.nameplateSelfWidth = 200

    BetterBlizzPlatesDB.nameplateOverlapH = defaultSettings.nameplateOverlapH
    BetterBlizzPlatesDB.nameplateOverlapV = defaultSettings.nameplateOverlapV
    BetterBlizzPlatesDB.nameplateMotionSpeed = 0.025
    BetterBlizzPlatesDB.nameplateHorizontalScale = 1.4
    BetterBlizzPlatesDB.NamePlateVerticalScale = 2.7
    BetterBlizzPlatesDB.nameplateMinScale = 0.9
    BetterBlizzPlatesDB.nameplateMaxScale = 0.9
    BetterBlizzPlatesDB.nameplateSelectedScale = 1.2
    BetterBlizzPlatesDB.NamePlateClassificationScale = 1
    BetterBlizzPlatesDB.nameplateGlobalScale = 1
    BetterBlizzPlatesDB.nameplateLargerScale = 1.2
    BetterBlizzPlatesDB.nameplatePlayerLargerScale = 1.8
    --BetterBlizzPlatesDB.nameplateResourceOnTarget = "0"

    BetterBlizzPlatesDB.nameplateMinAlpha = 0.6
    BetterBlizzPlatesDB.nameplateMinAlphaDistance = 10
    BetterBlizzPlatesDB.nameplateMaxAlpha = 1.0
    BetterBlizzPlatesDB.nameplateMaxAlphaDistance = 40
    BetterBlizzPlatesDB.nameplateOccludedAlphaMult = 0.4

    BBP.EnableHealthBarClassColors()

    BBP.InitNameplateToggles(true)

    BetterBlizzPlatesDB.enemyNameplateHealthbarHeight = 10.8
    BetterBlizzPlatesDB.castBarHeight = 18.8
    BetterBlizzPlatesDB.friendlyCastBarHeight = 18.8
    BetterBlizzPlatesDB.largeNameplates = true

    C_CVar.SetCVar("nameplateOverlapH", defaultSettings.nameplateOverlapH)
    C_CVar.SetCVar("nameplateOverlapV", defaultSettings.nameplateOverlapV)
    C_CVar.SetCVar("nameplateMotionSpeed", BetterBlizzPlatesDB.nameplateMotionSpeed)
    C_CVar.SetCVar("nameplateHorizontalScale", BetterBlizzPlatesDB.nameplateHorizontalScale)
    C_CVar.SetCVar("NamePlateVerticalScale", BetterBlizzPlatesDB.NamePlateVerticalScale)
    C_CVar.SetCVar("nameplateMinScale", BetterBlizzPlatesDB.nameplateMinScale)
    C_CVar.SetCVar("nameplateMaxScale", BetterBlizzPlatesDB.nameplateMaxScale)
    C_CVar.SetCVar("nameplateSelectedScale", BetterBlizzPlatesDB.nameplateSelectedScale)
    C_CVar.SetCVar("NamePlateClassificationScale", BetterBlizzPlatesDB.NamePlateClassificationScale)
    C_CVar.SetCVar("nameplateGlobalScale", BetterBlizzPlatesDB.nameplateGlobalScale)
    C_CVar.SetCVar("nameplateLargerScale", BetterBlizzPlatesDB.nameplateLargerScale)
    C_CVar.SetCVar("nameplatePlayerLargerScale", BetterBlizzPlatesDB.nameplatePlayerLargerScale)
    --C_CVar.SetCVar("nameplateResourceOnTarget", BetterBlizzPlatesDB.nameplateResourceOnTarget)
    C_CVar.SetCVar("nameplateMinAlpha", BetterBlizzPlatesDB.nameplateMinAlpha)
    C_CVar.SetCVar("nameplateMinAlphaDistance", BetterBlizzPlatesDB.nameplateMinAlphaDistance)
    C_CVar.SetCVar("nameplateMaxAlpha", BetterBlizzPlatesDB.nameplateMaxAlpha)
    C_CVar.SetCVar("nameplateMaxAlphaDistance", BetterBlizzPlatesDB.nameplateMaxAlphaDistance)
    C_CVar.SetCVar("nameplateOccludedAlphaMult", BetterBlizzPlatesDB.nameplateOccludedAlphaMult)
    BBP.UpdateNameplateToggles(true, true)
    C_CVar.SetCVar("nameplateShowClassColor", BetterBlizzPlatesDB.nameplateShowClassColor)
    C_CVar.SetCVar("nameplateShowFriendlyClassColor", BetterBlizzPlatesDB.nameplateShowFriendlyClassColor)
    C_CVar.SetCVar('nameplateShowOnlyNameForFriendlyPlayerUnits', "0")

    ReloadUI()
end

local function ResetBBP()
    BetterBlizzPlatesDB = {}

    local defaultStyle = tostring(Enum.NamePlateStyle and Enum.NamePlateStyle.Thin or 1)
    BetterBlizzPlatesDB.nameplateStyle = defaultStyle
    BetterBlizzPlatesDB.fixedNameplateStyle = true
    if not InCombatLockdown() then
        C_CVar.SetCVar("nameplateStyle", defaultStyle)
    end

    ResetNameplates()

    BetterBlizzPlatesDB.hasSaved = true
    BetterBlizzPlatesDB.updates = addonUpdates
    BetterBlizzPlatesDB.sendResetMessage = true
    BetterBlizzPlatesDB.reopenOptions = true

    ReloadUI()
end

BBP.popupBuilders["CONFIRM_RESET_BETTERBLIZZPLATESDB"] = function() return {
    text = L["Popup_Are_You_Sure_You_Want_To_2"],
    buttons = {
        {
            text = L["Confirm"],
            onClick = function()
                ResetBBP()
            end,
        },
        { text = L["Cancel"] },
    },
} end

BBP.popupBuilders["CONFIRM_FIX_NAMEPLATES_BBP"] = function() return {
    text = L["Popup_Are_You_Sure_You_Want_To_3"],
    buttons = {
        {
            text = L["Confirm"],
            onClick = function()
                ResetNameplates()
            end,
        },
        { text = L["Cancel"] },
    },
} end


BBP.popupBuilders["BETTERBLIZZPLATES_COMBAT_WARNING"] = function() return {
    text = L["Popup_Combat_Warning"],
    buttons = {
        { text = L["Okay"] },
    },
} end

-- Update message
local function SendUpdateMessage()
    if sendUpdate then
        if BetterBlizzPlatesDB.skipUpdateMsg or BBP.skippedUpdateMsg then
            BetterBlizzPlatesDB.skipUpdateMsg = nil
            BBP.skippedUpdateMsg = true
            return
        end
        if not BetterBlizzPlatesDB.scStart then
            C_Timer.After(7, function()
                --bbp news
                --PlaySoundFile(567439) --quest complete sfx
                --BBP.CreateUpdateMessageWindow()
                -- if db.petIndicator or db.hideNPC or db.enableNameplateAuraCustomisation then
                --     BBP.CreateUpdateMessageWindow()
                -- end
                -- if BetterBlizzPlatesDB.fadeAllButTarget then
                -- DEFAULT_CHAT_FRAME:AddMessage("|A:gmchat-icon-blizz:16:16|a Better|cff00c0ffBlizz|rPlates " .. addonUpdates .. ":")
                -- DEFAULT_CHAT_FRAME:AddMessage("|A:QuestNormal:16:16|a New:")
                -- DEFAULT_CHAT_FRAME:AddMessage("   - Nameplate Auras now have a \"Key Auras Positioning\" setting that works similar to BigDebuffs. This will be expanded on in the future. Also \"PvP Buffs\" and \"PvP CC\" filters.")
                -- BetterBlizzPlatesDB.fadeAllButTarget = nil
                -- end
                -- DEFAULT_CHAT_FRAME:AddMessage("|A:Professions-Crafting-Orders-Icon:16:16|a Bugfixes/Tweaks:")
                -- DEFAULT_CHAT_FRAME:AddMessage("   - Fix aura color module not working on buffs.")
                -- DEFAULT_CHAT_FRAME:AddMessage("   - Fix class icon module causing a lua error sometimes.")
                BBP.popupBuilders["BBP_NP_UPDATE"] = function() return {
                    text = L["Popup_Nameplate_Width_Height_Settings_Have_Got"],
                    buttons = {
                        { text = L["Ok"] },
                    },
                } end
                BBP.ShowPopup("BBP_NP_UPDATE")
            end)
        else
            BetterBlizzPlatesDB.scStart = nil
        end
    end
end

local function NewsUpdateMessage()
    BBP.Print(table.concat({
        "news:",
        "|A:QuestNormal:16:16|a New Settings:",
        "   - I changed up how nameplate aura filters work. I removed the \"All\" filter as a part of this.",
        "   - Anchor Nameplate Combopoints to bottom of healthbar/castbar (Blizzard CVar's).",
        "   - Hide nameplate auras on NPC's (Nameplate Auras).",
        "|A:Professions-Crafting-Orders-Icon:16:16|a Bugfixes:",
        "   - Fix \"Castbar Quick Hide\" setting.",
        "   - Fixed the \"Center auras\" fix... They should now work properly.",
        "|A:GarrisonTroops-Health:16:16|a Patreon link: " .. BBP.PATREON_LINK
    }, "\n"), true)
end

local function CheckForUpdate()
    if not BetterBlizzPlatesDB.hasSaved then
        BetterBlizzPlatesDB.updates = addonUpdates
        return
    end
    if not BetterBlizzPlatesDB.updates or BetterBlizzPlatesDB.updates ~= addonUpdates then
        SendUpdateMessage()
        BetterBlizzPlatesDB.updates = addonUpdates
    end
end


--##############################################################################################################################################
--##############################################################################################################################################
--##############################################################################################################################################
------------------------------------------------------------------------------------------------------
--- Functions
------------------------------------------------------------------------------------------------------

-- Ensure font flags string always contains SLUG
local function EnsureFontFlags(flags)
    if type(flags) ~= "string" or flags == "" then
        return "SLUG"
    end
    if not flags:find("SLUG") then
        return flags .. ", SLUG"
    end
    return flags
end

local function CacheFontSettings()
    local db = BetterBlizzPlatesDB
    local useCustomFont = db.useCustomFont
    local customOutline = useCustomFont and ((db.enableCustomFontOutline and db.customFontOutline) and (db.customFontOutline..", SLUG") or "SLUG") or nil
    local baseSize = (db.customFontSizeEnabled and db.customFontSize) or BBP.BlizzardFontHeight()

    if useCustomFont then
        cachedFont = LSM:Fetch(LSM.MediaType.FONT, db.customFont)
    else
        cachedFont = db.defaultNamePlateFont
    end

    local sizeOff = useCustomFont and 2 or 0
    local rawLargeSize = baseSize or db.defaultLargeFontSize
    local rawNameSize = baseSize or db.defaultFontSize
    local rawOutlinedSize = baseSize or db.defaultOutlinedFontSize

    cachedLargeSizePlus1 = rawLargeSize + 1 + sizeOff
    cachedLargeSize = rawLargeSize + sizeOff
    cachedNameSizePlus1 = rawNameSize + 1 + sizeOff
    cachedNameSize = rawNameSize + sizeOff
    cachedOutlinedSizePlus1 = rawOutlinedSize + 1 + sizeOff
    cachedOutlinedSize = rawOutlinedSize + sizeOff

    local npStyle = tonumber(C_CVar.GetCVar("nameplateStyle")) or 0
    local defaultOutline = (npStyle == 0 or npStyle == 2) and "OUTLINE" or ""

    cachedLargeOutline = EnsureFontFlags(customOutline or (db.disableDefaultBlizzardOutline and "SLUG") or EnsureFontFlags(db.defaultLargeNamePlateFontFlags ~= "" and db.defaultLargeNamePlateFontFlags or defaultOutline))
    cachedNameOutline = EnsureFontFlags(customOutline or (db.disableDefaultBlizzardOutline and "SLUG") or EnsureFontFlags(db.defaultNamePlateFontFlags ~= "" and db.defaultNamePlateFontFlags or defaultOutline))
    cachedOutlinedOutline = EnsureFontFlags(customOutline or (db.disableDefaultBlizzardOutline and "SLUG") or "OUTLINE")

    cachedActiveNameOutline = cachedOutlinedOutline
end
BBP.CacheFontSettings = CacheFontSettings

function BBP.LevelFont(default)
    return BetterBlizzPlatesDB.levelFollowsNameFont and cachedFont or default
end

function BBP.GetNameplateFont()
    return cachedFont, cachedActiveNameOutline
end

local function UpdateAllNpFonts()
    local font = cachedFont

    SystemFont_LargeNamePlate:SetFont(font, cachedLargeSizePlus1, cachedLargeOutline)
    SystemFont_NamePlate:SetFont(font, cachedNameSizePlus1, cachedNameOutline)
    SystemFont_NamePlate_Outlined:SetFont(font, cachedOutlinedSizePlus1, cachedOutlinedOutline)
    SystemFont_LargeNamePlateFixed:SetFont(font, cachedLargeSizePlus1, cachedLargeOutline)
    SystemFont_NamePlateFixed:SetFont(font, cachedNameSizePlus1, cachedNameOutline)

    BBP.SetFontOnFontObject(SystemFont_LargeNamePlate, font, cachedLargeSize, cachedLargeOutline)
    BBP.SetFontOnFontObject(SystemFont_NamePlate, font, cachedNameSize, cachedNameOutline)
    BBP.SetFontOnFontObject(SystemFont_NamePlate_Outlined, font, cachedOutlinedSize, cachedOutlinedOutline)
    BBP.SetFontOnFontObject(SystemFont_LargeNamePlateFixed, font, cachedLargeSize, cachedLargeOutline)
    BBP.SetFontOnFontObject(SystemFont_NamePlateFixed, font, cachedNameSize, cachedNameOutline)
end

local function BlizzardNpScale()
    local style = tonumber(C_CVar.GetCVar("nameplateStyle"))
    return style, NamePlateDriverFrame:GetNamePlateScale(style)
end

function BBP.BlizzardFontHeight()
    local style, scale = BlizzardNpScale()
    local base = style == Enum.NamePlateStyle.Classic and NamePlateConstants.CLASSIC_HEALTH_BAR_FONT_HEIGHT or NamePlateConstants.HEALTH_BAR_FONT_HEIGHT
    return base * scale.vertical
end

local function BaseBarHeight(style)
    local styles, const = Enum.NamePlateStyle, NamePlateConstants
    if style == styles.Classic then return const.CLASSIC_HEALTH_BAR_HEIGHT end
    if style == styles.Modern or style == styles.Block or style == styles.HealthFocus then return const.LARGE_HEALTH_BAR_HEIGHT end
    return const.SMALL_HEALTH_BAR_HEIGHT
end

function BBP.BlizzardBarDefaults()
    local style, scale = BlizzardNpScale()
    local inset = NamePlateConstants.HORIZONTAL_INSET * scale.horizontal
    local width = math.floor(NamePlateDriverFrame:GetNamePlateWidth(style, scale) - 2 * (inset - 8))
    return width, math.floor(BaseBarHeight(style) * scale.vertical * 2 + 0.5) / 2, math.floor(NamePlateDriverFrame:GetNamePlateHeight(style, scale) + 0.5)
end

function BBP.LevelBadgeSquareRatio()
    local style = tonumber(C_CVar.GetCVar("nameplateStyle"))
    local sizeOne = NamePlateConstants.NAME_PLATE_SCALES[1]
    return NamePlateConstants.LEVEL_INDICATOR_WIDTH * sizeOne.classification / (BaseBarHeight(style) * sizeOne.vertical + 5)
end

local function RefreshNpLook()
    BBP.ApplyNameplateWidth()
    BBP.needsUpdate = true
    BBP.RefreshAllNameplates()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        BBP.SetNameplateBarSizes(nameplate.UnitFrame)
        BBP.ClassColorAndScaleNames(nameplate.UnitFrame)
    end
end

function BBP.SetNewNpDefaults()
    local db = BetterBlizzPlatesDB
    db.lastNameplateSize = tonumber(C_CVar.GetCVar("nameplateSize"))
    local width, height, boxHeight = BBP.BlizzardBarDefaults()
    db.nameplateEnemyWidth, db.nameplateFriendlyWidth, db.nameplateGeneralHpHeight = width, width, height
    db.nameplateBoxHeight = boxHeight
    db.scaleNpNameWithParent = true
    db.enemyNameScale, db.friendlyNameScale = 1, 1
    db.levelShareWidth = false
    db.npDefaults2026 = true
end

function BBP.ApplyNewNpDefaults()
    BBP.SetNewNpDefaults()
    BBP.RefreshAllNameplatesLightVer()
    RefreshNpLook()
end

function BBP.KeepOldNpLook()
    local db = BetterBlizzPlatesDB
    db.lastNameplateSize = tonumber(C_CVar.GetCVar("nameplateSize"))
    if not (db.customFontSizeEnabled or db.skipAdjustingFixedFonts) then
        local sizeOff = db.useCustomFont and 2 or 0
        local ratio = (db.defaultFontSize + sizeOff) / (BBP.BlizzardFontHeight() + sizeOff)
        db.enemyNameScale = math.floor(db.enemyNameScale * ratio * 100 + 0.5) / 100
        db.friendlyNameScale = math.floor(db.friendlyNameScale * ratio * 100 + 0.5) / 100
    end
    db.levelShareWidth = true
    db.npDefaults2026 = true
    BBP.RefreshAllNameplatesLightVer()
    RefreshNpLook()
end

local function SizeScale(size, style)
    local scales = style == Enum.NamePlateStyle.Classic and NamePlateConstants.NAME_PLATE_SCALES_CLASSIC_STYLE or NamePlateConstants.NAME_PLATE_SCALES
    return scales[size] or scales[Enum.NamePlateSize.Medium]
end

local function ScaleSetting(db, key, factor)
    if db[key] then db[key] = db[key] * factor end
end

function BBP.FollowBlizzardSize()
    local db = BetterBlizzPlatesDB
    local size = tonumber(C_CVar.GetCVar("nameplateSize"))
    local old = db.lastNameplateSize
    db.lastNameplateSize = size
    if not old or old == size or not db.npDefaults2026 then return end
    local style = tonumber(C_CVar.GetCVar("nameplateStyle"))
    local from, to = SizeScale(old, style), SizeScale(size, style)
    local h, v = to.horizontal / from.horizontal, to.vertical / from.vertical
    ScaleSetting(db, "nameplateEnemyWidth", h)
    ScaleSetting(db, "nameplateFriendlyWidth", h)
    ScaleSetting(db, "nameplateGeneralHpHeight", v)
    ScaleSetting(db, "hpHeightEnemy", v)
    ScaleSetting(db, "hpHeightFriendly", v)
    ScaleSetting(db, "castBarHeight", v)
    ScaleSetting(db, "friendlyCastBarHeight", v)
    ScaleSetting(db, "nameplateBoxHeight", NamePlateDriverFrame:GetNamePlateHeight(style, to) / NamePlateDriverFrame:GetNamePlateHeight(style, from))
    if db.customFontSizeEnabled then
        ScaleSetting(db, "customFontSize", v)
        BBP.RefreshAllNameplatesLightVer()
    end
    BBP.RefreshSliders({
        nameplateEnemyWidth = true, nameplateFriendlyWidth = true, nameplateGeneralHpHeight = true,
        hpHeightEnemy = true, hpHeightFriendly = true, castBarHeight = true, friendlyCastBarHeight = true,
        nameplateBoxHeight = true, customFontSize = true,
    })
    RefreshNpLook()
end

function BBP.ApplyBlizzardFontSize()
    if not cachedFont then return end
    local db = BetterBlizzPlatesDB
    if db.customFontSizeEnabled or db.skipAdjustingFixedFonts then return end
    local oldSize = cachedNameSize
    CacheFontSettings()
    if cachedNameSize == oldSize then return end
    UpdateAllNpFonts()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        BBP.SetTextFont(frame.name, cachedFont, cachedNameSize, cachedActiveNameOutline)
        BBP.SetHealthTextFont(frame, cachedFont, cachedNameSize, cachedActiveNameOutline)
    end
end

function BBP.ReapplyNameFont(frame)
    if not cachedFont or BetterBlizzPlatesDB.skipAdjustingFixedFonts then return end
    BBP.SetTextFont(frame.name, cachedFont, cachedNameSize, cachedActiveNameOutline)
end

-- Checks if the unit is nameplate and legal
function BBP.IsLegalNameplateUnit(frame)
    if not (frame and frame.unit) then return end
    if not string.match(frame.unit, "nameplate") then return end
    if frame:IsForbidden() then return end
    return true
end

function BBP.WaitThen(func, delay)
    local function waitFunc()
        if BBP.variablesLoaded then
            func()
        else
            C_Timer.After(delay or 0.1, waitFunc)
        end
    end
    waitFunc()
end

function BBP.GetUnitReaction(unit)
    local reaction = UnitReaction(unit, "player")
    local isEnemy = false
    local isFriend = false
    local isNeutral = false

    if reaction then
        if reaction < 4 then
            isEnemy = true  -- Units with a reaction less than 4 are enemies
        elseif reaction == 4 then
            isNeutral = true  -- A reaction of 4 is neutral
        else
            isFriend = true  -- Reactions of 5 and above are friendly
        end
    end

    return isEnemy, isFriend, isNeutral
end

local function isFriend(unit)
    local reaction = UnitReaction(unit, "player")
    if reaction and reaction >= 5 then
        return true
    end
end
BBP.isFriend = isFriend

local function isEnemy(unit)
    local reaction = UnitReaction(unit, "player")
    if reaction and reaction <= 4 then
        return true
    end
end
BBP.isEnemy = isEnemy

local function isPlayerUnit(unit)
    if not unit then return false end
    if UnitIsPlayer(unit) then return true end
    if BBP.isInPvP and UnitIsNPCAsPlayer and UnitIsNPCAsPlayer(unit) then return true end
    return false
end
BBP.isPlayerUnit = isPlayerUnit

function BBP.UsesClassicCastbar()
    local db = BetterBlizzPlatesDB
    return db.classicCastbar and true or false
end

do
    local CAST_BG_ATLAS = "ui-castingbar-background"
    local castBgRight

    local function SetCastBgCorners(castBar, on)
        local bg = castBar.Background
        local mask = castBar.bbpBgCornerMask
        if on then
            if not mask then
                mask = castBar:CreateMaskTexture()
                mask:SetSnapToPixelGrid(false)
                mask:SetTexelSnappingBias(0)
                mask:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\masks\\npFillMaskR.png")
                mask:SetTextureSliceMargins(1, 6, 6, 6)
                mask:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
                mask:SetPoint("TOPLEFT", bg, "TOPLEFT", -4, 4)
                mask:SetPoint("BOTTOMRIGHT", bg, "BOTTOMRIGHT", 4, -4)
                castBar.bbpBgCornerMask = mask
            end
            if not castBar.bbpBgCornersOn then
                bg:AddMaskTexture(mask)
                castBar.bbpBgCornersOn = true
            end
        elseif castBar.bbpBgCornersOn then
            bg:RemoveMaskTexture(mask)
            castBar.bbpBgCornersOn = nil
        end
    end

    function BBP.ApplyDefaultCastBackground(castBar)
        if not castBar.bbpDefaultBg then
            SetCastBgCorners(castBar, false)
            return
        end
        local db = BetterBlizzPlatesDB
        if BBP.UsesClassicCastbar() or BBP.UsesCastbarBorder() or (db.enableCastbarCustomization and db.castBarPixelBorder) then
            SetCastBgCorners(castBar, false)
            if castBar.bbpBgCropped then
                castBar.bbpBgCropped = nil
                castBar.Background:SetAtlas(CAST_BG_ATLAS)
            end
            return
        end
        if not castBgRight then
            castBgRight = 1 - 1 / C_Texture.GetAtlasInfo(CAST_BG_ATLAS).width
        end
        local bg = castBar.Background
        bg:ClearAllPoints()
        bg:SetPoint("TOPLEFT", castBar, "TOPLEFT", 1, 0)
        bg:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", 1, 0)
        bg:SetTexCoord(0, castBgRight, 0, 1)
        castBar.bbpBgCropped = true
        SetCastBgCorners(castBar, true)
    end

    local function OnCastBackgroundAtlas(castBar, atlas)
        castBar.bbpDefaultBg = atlas:lower() == CAST_BG_ATLAS
        BBP.ApplyDefaultCastBackground(castBar)
    end

    local function OnCastBackgroundTexture(castBar)
        castBar.bbpDefaultBg = nil
        SetCastBgCorners(castBar, false)
        if castBar.bbpBgCropped then
            castBar.bbpBgCropped = nil
            castBar.Background:SetTexCoord(0, 1, 0, 1)
        end
    end

    function BBP.SetupDefaultCastBackground(castBar)
        if not castBar.bbpDefaultBgHooked then
            local bg = castBar.Background
            local atlas = bg:GetAtlas()
            castBar.bbpDefaultBg = atlas and atlas:lower() == CAST_BG_ATLAS
            hooksecurefunc(bg, "SetAtlas", function(_, name) OnCastBackgroundAtlas(castBar, name) end)
            hooksecurefunc(bg, "SetTexture", function() OnCastBackgroundTexture(castBar) end)
            hooksecurefunc(bg, "SetColorTexture", function() OnCastBackgroundTexture(castBar) end)
            castBar.bbpDefaultBgHooked = true
        end
        BBP.ApplyDefaultCastBackground(castBar)
    end
end

function BBP.IsCastIconHidden()
    local db = BetterBlizzPlatesDB
    return db.enableCastbarCustomization and db.hideCastbarIcon and true or false
end

function BBP.CastIconLayout()
    local db = BetterBlizzPlatesDB
    local iconRight = db.enableCastbarCustomization and db.anchorCastIconOnRight and true or false
    local iconHidden = BBP.IsCastIconHidden()
    if BBP.UsesClassicCastbar() then
        local noIconBorder = iconHidden or db.classicCastbarNoIconBorder and true or false
        local fullWidth = iconHidden or (noIconBorder and db.classicCastbarFullWidth) and true or false
        return iconRight, iconHidden, false, noIconBorder, fullWidth
    end
    local fit = not db.classicNameplates and db.fitCastIconLeftOfCast and not iconHidden and true or false
    return iconRight, iconHidden, fit, false, false
end

function BBP.CastIconSizeLocked()
    local _, _, fit = BBP.CastIconLayout()
    return fit
end

function BBP.CastbarSetting(frame, key)
    local db = BetterBlizzPlatesDB
    if frame.unit and not isEnemy(frame.unit) then
        local value = db[BBP.friendlyCastbarKeys[key]]
        if value ~= nil then return value end
    end
    return db[key]
end

function BBP.GetCastIconScale(frame)
    if BBP.CastIconSizeLocked() then return 1 end
    return BBP.CastbarSetting(frame, "castBarIconScale") or 1
end

local function GetCastbarHeight(frame)
    local setupOptions = NamePlateSetupOptions
    local customCastbar = BetterBlizzPlatesDB.enableCastbarCustomization
    if customCastbar then
        return BBP.CastbarSetting(frame, "castBarHeight")
    end
    if BBP.UsesClassicCastbar() then
        return 11
    end
    return setupOptions.castBarHeight
end
BBP.GetCastbarHeight = GetCastbarHeight

local function GetHealthbarHeight(unit)
    local hpHeight
    if BetterBlizzPlatesDB.changeHealthbarHeight then
        if unit then
            if isEnemy(unit) then
                hpHeight = BetterBlizzPlatesDB.hpHeightEnemy
            else
                hpHeight = BetterBlizzPlatesDB.hpHeightFriendly
            end
        else
            hpHeight = BetterBlizzPlatesDB.hpHeightEnemy
        end
    else
        hpHeight = BetterBlizzPlatesDB.nameplateGeneralHpHeight
    end
    return hpHeight
end
BBP.GetHealthbarHeight = GetHealthbarHeight


local function GetNameplateUnitInfo(frame, unit)
    local unit = unit or frame.unit or frame.displayedUnit
    if not unit then return end

    if not frame.BetterBlizzPlates.unitInfo then
        frame.BetterBlizzPlates.unitInfo = {}
    end
    local info = frame.BetterBlizzPlates.unitInfo

    info.name = UnitName(unit)
    info.isTarget = UnitIsUnit("target", unit)
    info.isFocus = UnitIsUnit("focus", unit)
    info.isPet = UnitIsUnit("pet", unit)
    info.isPlayer = UnitIsPlayer(unit)
    info.isNpcAsPlayer = not info.isPlayer and BBP.isInPvP and UnitIsNPCAsPlayer and UnitIsNPCAsPlayer(unit) or false
    info.isNpc = not info.isPlayer
    info.unitGUID = 0--UnitGUID(unit)
    info.class = info.isPlayer and UnitClassBase(unit) or nil
    info.reaction = UnitReaction(unit, "player")
    info.isEnemy = (info.reaction and info.reaction < 4)
    info.isNeutral = (info.reaction and info.reaction == 4)
    info.isFriend = (info.reaction and info.reaction >= 5)
    info.isFriendlyNpc = (info.isNpc and (info.isFriend or (info.isNeutral and not UnitCanAttack("player", unit)))) and true or false
    info.playerClass = playerClass

    return info
end
BBP.GetNameplateUnitInfo = GetNameplateUnitInfo



local function GetRPNameColor(unit)
    if not UnitExists(unit) then return end
    local characterID = TRP3_NameUtil and TRP3_NameUtil.GetQualifiedName(unit)
    if not characterID then return end
    local player = AddOn_TotalRP3 and AddOn_TotalRP3.Player and AddOn_TotalRP3.Player.CreateFromCharacterID(characterID)
    if player then
        local color = player:GetCustomColorForDisplay()
        if color then
            local r, g, b = color:GetRGB()
            return r, g, b
        end
    end
end

local function SetRPName(name, unit, rpNamesFirst, rpNamesLast)
    local fullName = TRP3_API.r.name(unit) or ""
    local firstRpName, lastRpName = fullName:match("^(%S+)%s*(.*)$")

    if rpNamesFirst and rpNamesLast then
        name:SetText(fullName)
    elseif rpNamesFirst then
        name:SetText(firstRpName or fullName)
    elseif rpNamesLast then
        name:SetText(lastRpName ~= "" and lastRpName or fullName)
    else
        name:SetText(fullName)
    end
end


-- If player was just on loading screen set wasOnLoadingScreen to true and skip running functions
local function LoadingScreenDetector(_, event)
    if event == "PLAYER_ENTERING_WORLD" or event == "LOADING_SCREEN_ENABLED" then
        BetterBlizzPlatesDB.wasOnLoadingScreen = true
    elseif event == "LOADING_SCREEN_DISABLED" or event == "PLAYER_LEAVING_WORLD" then
        C_Timer.After(2, function()
            BetterBlizzPlatesDB.wasOnLoadingScreen = false
        end)
    end
end

local LoadingScreenFrame = CreateFrame("Frame")
LoadingScreenFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
LoadingScreenFrame:RegisterEvent("PLAYER_LEAVING_WORLD")
LoadingScreenFrame:RegisterEvent("LOADING_SCREEN_ENABLED")
LoadingScreenFrame:RegisterEvent("LOADING_SCREEN_DISABLED")
LoadingScreenFrame:SetScript("OnEvent", LoadingScreenDetector)

-- Function to check combat and show popup if in combat
function BBP.checkCombatAndWarn()
    if InCombatLockdown() then
        if not BetterBlizzPlatesDB.wasOnLoadingScreen then
            if IsActiveBattlefieldArena() then
                return true -- Player is in combat but don't show the popup during arena
            else
                BBP.ShowPopup("BETTERBLIZZPLATES_COMBAT_WARNING")
                return true -- Player is in combat and outside of arena, so show the pop-up
            end
        end
        return true
    end
    return false -- Player is not in combat
end

local function TurnOffTestModes()
    local db = BetterBlizzPlatesDB
    db.absorbIndicatorTestMode = nil
    db.petIndicatorTestMode = nil
    db.healerIndicatorTestMode = nil
    db.arenaIndicatorTestMode = nil
    db.totemIndicatorTestMode = nil
    db.targetIndicatorTestMode = nil
    db.focusTargetIndicatorTestMode = nil
    db.questIndicatorTestMode = nil
    db.executeIndicatorTestMode = nil
    db.factionIndicatorTestMode = nil
    db.testAllEnabledFeatures = nil
    db.nameplateAuraTestMode = nil
    db.partyPointerTestMode = nil
    db.healthNumbersTestMode = nil
    db.bgIndicatorTestMode = nil
    db.targetTextTestMode = nil
    db.nameplateCastbarTestMode = nil
    db.threatPercentTestMode = nil
end

-- Extracts NPC ID from GUID
function BBP.GetNPCIDFromGUID(guid)
    return 0 --BBP.isMainline
    --return tonumber(guid:match("%-([0-9]+)%-%x+$"))
end

local C_NamePlate = C_NamePlate
local C_NamePlate_GetNamePlateForUnit = C_NamePlate.GetNamePlateForUnit
function BBP.GetNameplate(unit)
    return C_NamePlate.GetNamePlateForUnit(unit)
end

local unsafeUnits = {}
for i = 1, 40 do
    unsafeUnits["boss"..i] = true
    unsafeUnits["boss"..i.."target"] = true
    unsafeUnits["boss"..i.."targettarget"] = true
    unsafeUnits["raid"..i] = true
    unsafeUnits["raidpet"..i] = true
    unsafeUnits["raidpet"..i.."target"] = true
    unsafeUnits["raidpet"..i.."targettarget"] = true
    unsafeUnits["raid"..i.."target"] = true
    unsafeUnits["raid"..i.."targettarget"] = true
    unsafeUnits["nameplate"..i.."target"] = true
    unsafeUnits["nameplate"..i.."targettarget"] = true
end
for i = 1, 5 do
    unsafeUnits["party"..i] = true
    unsafeUnits["party"..i.."target"] = true
    unsafeUnits["party"..i.."targettarget"] = true
    unsafeUnits["partypet"..i] = true
    unsafeUnits["partypet"..i.."target"] = true
    unsafeUnits["partypet"..i.."targettarget"] = true
end
for i = 1, 5 do
    unsafeUnits["arena"..i] = true
    unsafeUnits["arena"..i.."target"] = true
    unsafeUnits["arena"..i.."targettarget"] = true
    unsafeUnits["arenapet"..i] = true
    unsafeUnits["arenapet"..i.."target"] = true
    unsafeUnits["arenapet"..i.."targettarget"] = true
end
unsafeUnits["targettarget"] = true
unsafeUnits["focustarget"] = true

function BBP.GetSafeNameplate(unit)
    if unsafeUnits[unit] then return end
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit, issecure())
    -- If there's no nameplate or the nameplate doesn't have a UnitFrame, return nils.
    if not nameplate or not nameplate.UnitFrame then return nil, nil end

    local frame = nameplate.UnitFrame
    -- If none of the above conditions are met, return both the nameplate and the frame.
    return nameplate, frame
end


-- is large nameplates enabled
function BBP.isLargeNameplatesEnabled()
    return true
end

function BBP.GetDefaultFadeOutNPCsList()
    return defaultSettings.defaultFadeOutNPCsList
end

local oppositeAnchors = {
    LEFT = "RIGHT",
    RIGHT = "LEFT",
    TOP = "BOTTOM",
    BOTTOM = "TOP",
    TOPLEFT = "BOTTOMRIGHT",
    TOPRIGHT = "BOTTOMLEFT",
    BOTTOMLEFT = "TOPRIGHT",
    BOTTOMRIGHT = "TOPLEFT",
}

function BBP.GetOppositeAnchor(anchor)
    return oppositeAnchors[anchor] or "CENTER"
end

--#################################################################################################
-- Set nameplate width
function BBP.ApplyNameplateWidth()
    if not BBP.checkCombatAndWarn() then
        local enemyWidth   = BetterBlizzPlatesDB.nameplateEnemyWidth or 230
        local friendlyWidth = BetterBlizzPlatesDB.nameplateFriendlyWidth or 230

        local widestBar = math.max(enemyWidth, friendlyWidth)--enemyWidth--math.max(enemyWidth, friendlyWidth) -- prefer friendly nameplates, idk if valid to consider friendly
        local healthBarHeight = BetterBlizzPlatesDB.nameplateBoxHeight or 55

        -- Set the nameplate size
        C_NamePlate.SetNamePlateSize(widestBar, healthBarHeight)

        if BetterBlizzPlatesDB.friendlyNameplateClickthrough then
            C_NamePlateManager.SetNamePlateHitTestInsets(Enum.NamePlateType.Friendly, 10000, 10000, 10000, 10000)
        else
            C_NamePlateManager.SetNamePlateHitTestInsets(Enum.NamePlateType.Friendly, 0, 0, 0, 0)
        end
        C_NamePlateManager.SetNamePlateHitTestInsets(Enum.NamePlateType.Enemy, 0, 0, 0, 0)
        BBP.UpdateAllClickableAreas()
    end
end

--/run C_NamePlate.SetNamePlateSize(172, 65)

local function AddPixelBorder(preview, r, g, b)
    local top    = preview:CreateTexture(nil, "OVERLAY", nil, 1)
    local bottom = preview:CreateTexture(nil, "OVERLAY", nil, 1)
    local left   = preview:CreateTexture(nil, "OVERLAY", nil, 1)
    local right  = preview:CreateTexture(nil, "OVERLAY", nil, 1)
    for _, t in ipairs({top, bottom, left, right}) do
        t:SetColorTexture(r, g, b, 1)
        t:SetIgnoreParentAlpha(true)
    end
    top:SetPoint("BOTTOMLEFT", preview, "TOPLEFT",  0,  0)
    top:SetPoint("BOTTOMRIGHT", preview, "TOPRIGHT", 0,  0)
    PixelUtil.SetHeight(top, 1, 1)
    bottom:SetPoint("TOPLEFT",  preview, "BOTTOMLEFT",  0, 0)
    bottom:SetPoint("TOPRIGHT", preview, "BOTTOMRIGHT", 0, 0)
    PixelUtil.SetHeight(bottom, 1, 1)
    left:SetPoint("TOPRIGHT",    preview, "TOPLEFT",    0,  0)
    left:SetPoint("BOTTOMRIGHT", preview, "BOTTOMLEFT", 0,  0)
    PixelUtil.SetWidth(left, 1, 1)
    right:SetPoint("TOPLEFT",    preview, "TOPRIGHT",    0, 0)
    right:SetPoint("BOTTOMLEFT", preview, "BOTTOMRIGHT", 0, 0)
    PixelUtil.SetWidth(right, 1, 1)
end

function BBP.SetTestBoxAlpha(preview, base)
    preview.bbpBaseAlpha = base
    preview:SetAlpha(base * BetterBlizzPlatesDB.testBoxesOpacity)
end

function BBP.UpdateTestBoxOpacity()
    for _, preview in ipairs(ClickStackPreviews) do
        if preview.bbpBaseAlpha then BBP.SetTestBoxAlpha(preview, preview.bbpBaseAlpha) end
    end
end

function BBP.AdjustSingleClickAndStackArea(nameplate, lastAdjusted)
    local frame = nameplate and nameplate.UnitFrame
    if not frame or frame:IsForbidden() then return end
    if not frame.bbpStackingZone then return end

    if not frame.bbpStackingZonePreview then
        local preview = CreateFrame("Frame", nil, frame)
        preview:SetFrameStrata("BACKGROUND")
        preview:SetAllPoints(frame.bbpStackingZone)
        local tex = preview:CreateTexture(nil, "BACKGROUND")
        tex:SetColorTexture(1, 0, 0, 1)
        tex:SetAllPoints(preview)
        preview.tex = tex
        AddPixelBorder(preview, 1, 0, 0)
        frame.bbpStackingZonePreview = preview
    end
    table.insert(ClickStackPreviews, frame.bbpStackingZonePreview)
    frame.bbpStackingZonePreview:Show()

    if not frame.bbpStackingSpacePreview then
        local preview = CreateFrame("Frame", nil, frame)
        preview:SetFrameStrata("BACKGROUND")
        preview:SetAllPoints(nameplate)
        local tex = preview:CreateTexture(nil, "BACKGROUND")
        tex:SetColorTexture(0, 0.4, 1, 1)
        tex:SetAllPoints(preview)
        preview.tex = tex
        AddPixelBorder(preview, 0, 0.4, 1)
        frame.bbpStackingSpacePreview = preview
    end
    table.insert(ClickStackPreviews, frame.bbpStackingSpacePreview)
    frame.bbpStackingSpacePreview:Show()

    BBP.SetTestBoxAlpha(frame.bbpStackingZonePreview, lastAdjusted == "space" and 0.35 or 0.6)
    BBP.SetTestBoxAlpha(frame.bbpStackingSpacePreview, lastAdjusted == "zone" and 0.35 or 0.6)

    BBP.UpdateClickableArea(nameplate)

    local clickableArea = NameplateClickAreas[nameplate:GetName()]
    if not clickableArea then return end

    if not clickableArea.clickableAreaOverlay then
        clickableArea.clickableAreaOverlay = clickableArea:CreateTexture(nil, "OVERLAY")
        clickableArea.clickableAreaOverlay:SetColorTexture(0, 1, 0, 0.4)
        clickableArea.clickableAreaOverlay:SetAllPoints()

        local mask = clickableArea:CreateMaskTexture()
        mask:SetTexture("interface\\masks\\squaremask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetPoint("TOPLEFT",     nameplate, "TOPLEFT",     0, 0)
        mask:SetPoint("BOTTOMRIGHT", nameplate, "BOTTOMRIGHT", 0, 0)
        clickableArea.clickableAreaOverlay:AddMaskTexture(mask)
    end
    table.insert(ClickStackPreviews, clickableArea.clickableAreaOverlay)
    BBP.SetTestBoxAlpha(clickableArea.clickableAreaOverlay, 1)

    clickableArea.clickableAreaOverlay:Show()
    nameplate.clickableAreaOverlay = clickableArea.clickableAreaOverlay
end

function BBP.AdjustAllCickAndStackAreas(lastAdjusted)
    BBP.ApplyNameplateWidth()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        BBP.AdjustSingleClickAndStackArea(nameplate, lastAdjusted)
        BBP.UpdateClickableArea(nameplate)
        BBP.SetNameplateBarSizes(frame)
        BBP.UpdateStackingZone(nameplate)
    end
end

function BBP.UpdateStackingZone(nameplate)
    local frame = nameplate.UnitFrame
    if not frame.bbpStackingZone then
        local zone = CreateFrame("Frame", nil, frame)
        zone:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", -1, 5)
        zone:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", 1, -1)
        local tex = zone:CreateTexture()
        tex:SetColorTexture(1, 0, 0, 0)
        tex:SetAllPoints(zone)
        frame.bbpStackingZone = zone
        frame.bbpStackingZone.tex = tex
    end
    local horizontalOffset = (BetterBlizzPlatesDB.stackingHorizontalOffset or 0)
    local verticalOffset = (BetterBlizzPlatesDB.stackingVerticalOffset or 0)
    local classicLevelAdjustment = BetterBlizzPlatesDB.classicNameplates and not BBP.IsLevelHidden(frame) and not BetterBlizzPlatesDB.hideLevelFrameBackground
    local stackingVerticalAdjustmentOffset = (BetterBlizzPlatesDB.stackingVerticalAdjustmentOffset or 0)
    frame.bbpStackingZone:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", -1 - horizontalOffset, (5 + verticalOffset) + stackingVerticalAdjustmentOffset)
    frame.bbpStackingZone:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", (1 + horizontalOffset) + (classicLevelAdjustment and 17 or 0) + BBP.GetLevelBadgeSpace(frame), (-1 - verticalOffset) + stackingVerticalAdjustmentOffset)
    nameplate:SetStackingBoundsFrame(frame.bbpStackingZone)
end

function BBP.UpdateClickableArea(nameplate)
    if not (nameplate and nameplate:CanChangeHitTestPoints()) then return end

    local frame = nameplate.UnitFrame

    local clickableArea = NameplateClickAreas[nameplate:GetName()]
    if not clickableArea then
        clickableArea = ClickAreaFramePool:Acquire()
        clickableArea:SetParent(nameplate)
        NameplateClickAreas[nameplate:GetName()] = clickableArea
    end

    clickableArea:Show()
    clickableArea:ClearAllPoints()

    local isClickthroughFriend = isFriend(frame.unit) and BetterBlizzPlatesDB.friendlyNameplateClickthrough
    local halfExtraWidth  = (BetterBlizzPlatesDB.nameplateExtraClickWidth or 0) / 2
    local halfExtraHeight = (BetterBlizzPlatesDB.nameplateExtraClickHeight or 0) / 2
    local halfVertAdj     = (BetterBlizzPlatesDB.nameplateClickVerticalAdjustment or 0) / 2
    local classicLevelAdjustment = BetterBlizzPlatesDB.classicNameplates and not BBP.IsLevelHidden(frame) and not BetterBlizzPlatesDB.hideLevelFrameBackground
    local levelBadgeSpace = BBP.GetLevelBadgeSpace(frame)
    local levelBadgeClickSpace = levelBadgeSpace > 0 and (levelBadgeSpace - 1) or 0

    if isClickthroughFriend then
        clickableArea:SetPoint("TOPLEFT",     frame.HealthBarsContainer, "CENTER", 0, 0)
        clickableArea:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "CENTER", 0, 0)
    else
        clickableArea:SetPoint("TOPLEFT",     frame.HealthBarsContainer, "TOPLEFT",     -9 - halfExtraWidth,  24 + halfExtraHeight + halfVertAdj)
        clickableArea:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT",  (9 + halfExtraWidth) + (classicLevelAdjustment and 16 or 0) + levelBadgeClickSpace,  -16 - halfExtraHeight + halfVertAdj)
    end

    nameplate:SetAllHitTestPoints(clickableArea)
end

function BBP.UpdateAllClickableAreas()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        if frame and not frame:IsForbidden() and frame.unit then
            BBP.UpdateClickableArea(nameplate)
        end
    end
end

--#################################################################################################
--  Remove realm names
function BBP.RemoveRealmName(frame)
    local name = UnitFullName(frame.unit)
    frame.name:SetText(name)
end


--#################################################################################################
function BBP.isFriendlistFriend(unit)
    local guid = UnitGUID(unit)
    if not guid or issecretvalue(guid) then return false end
    return C_FriendList.IsFriend(guid)
end

function BBP.isUnitGuildmate(unit)
    local guildName = GetGuildInfo(unit)
    local playerGuildName = GetGuildInfo("player")
    return guildName and playerGuildName and (guildName == playerGuildName)
end

function BBP.isUnitBNetFriend(unit)
    local guid = UnitGUID(unit)
    if not guid or issecretvalue(guid) then return false end
    return C_BattleNet.GetGameAccountInfoByGUID(guid) ~= nil
end

local function anonMode(frame, info)
    if info.isPlayer then
        local anonName = UnitClass(frame.unit)
        frame.name:SetText(anonName)
    end
end

local function pvpTitleMode(frame, info)
    if info.isPlayer then
        local pvpTitle = UnitPVPName(frame.unit)
        if pvpTitle then
            frame.name:SetText(pvpTitle)
        end
    end
end

local function InitializeNameplateSettings(frame)
    if not frame.BetterBlizzPlates then
        --frame.BetterBlizzPlates = CreateFrame("Frame")
        --frame.BetterBlizzPlates:SetAllPoints(frame)
        frame.BetterBlizzPlates = {}
    end
    if not frame.BetterBlizzPlates.config or BBP.needsUpdate then
        frame.BetterBlizzPlates.config = {
            enableNameplateAuraCustomisation = BetterBlizzPlatesDB.enableNameplateAuraCustomisation,
            enableCastbarCustomization = BetterBlizzPlatesDB.enableCastbarCustomization,
            questIndicator = BetterBlizzPlatesDB.questIndicatorTestMode or BetterBlizzPlatesDB.questIndicator,
            targetIndicator = BetterBlizzPlatesDB.targetIndicator,
            absorbIndicator = BetterBlizzPlatesDB.absorbIndicatorTestMode or BetterBlizzPlatesDB.absorbIndicator,
            totemIndicator = BetterBlizzPlatesDB.totemIndicator,
            arenaIndicators = (BetterBlizzPlatesDB.arenaNames and (not BetterBlizzPlatesDB.arenaIndicatorModeOff or not BetterBlizzPlatesDB.partyIndicatorModeOff)) or BetterBlizzPlatesDB.arenaIndicatorTestMode,
            executeIndicator = BetterBlizzPlatesDB.executeIndicator or BetterBlizzPlatesDB.executeIndicatorTestMode,
            fadeOutNPC = BetterBlizzPlatesDB.fadeOutNPC,
            hideNPC = BetterBlizzPlatesDB.hideNPC,
            colorNPC = BetterBlizzPlatesDB.colorNPC,
            colorNPCNeutralHpCombatOnly = BetterBlizzPlatesDB.colorNPCNeutralHpCombatOnly,
            colorNPCNeutralNameCombatOnly = BetterBlizzPlatesDB.colorNPCNeutralNameCombatOnly,
            friendlyHealthBarColor = BetterBlizzPlatesDB.friendlyHealthBarColor,
            enemyHealthBarColor = BetterBlizzPlatesDB.enemyHealthBarColor,
            petIndicator = BetterBlizzPlatesDB.petIndicator or BetterBlizzPlatesDB.petIndicatorTestMode,
            raidmarkIndicator = BetterBlizzPlatesDB.raidmarkIndicator,
            hideRaidmarkIndicator = BetterBlizzPlatesDB.hideRaidmarkIndicator,
            healerIndicator = BetterBlizzPlatesDB.healerIndicatorTestMode or BetterBlizzPlatesDB.healerIndicator,
            combatIndicator = BetterBlizzPlatesDB.combatIndicator,
            useCustomTextureForBars = BetterBlizzPlatesDB.useCustomTextureForBars,
            focusTargetIndicator = BetterBlizzPlatesDB.focusTargetIndicator or BetterBlizzPlatesDB.focusTargetIndicatorTestMode,
            friendlyHideHealthBar = BetterBlizzPlatesDB.friendlyHideHealthBar,
            classIndicator = BetterBlizzPlatesDB.classIndicator,
            auraColor = BetterBlizzPlatesDB.auraColor,
            friendIndicator = BetterBlizzPlatesDB.friendIndicator,
            changeNameplateBorderColor = BetterBlizzPlatesDB.changeNameplateBorderColor,
            --hideResourceOnFriend = BetterBlizzPlatesDB.hideResourceOnFriend,
            nameplateResourceUnderCastbar = BetterBlizzPlatesDB.nameplateResourceUnderCastbar,
            nameplateResourceOnTarget = BetterBlizzPlatesDB.nameplateResourceOnTarget,
            nameplateResourceDoNotRaiseAuras = BetterBlizzPlatesDB.nameplateResourceDoNotRaiseAuras,
            showGuildNames = BetterBlizzPlatesDB.showGuildNames,
            nameplateAuraPlayersOnly = BetterBlizzPlatesDB.nameplateAuraPlayersOnly,
            nameplateAuraPlayersOnlyShowTarget = BetterBlizzPlatesDB.nameplateAuraPlayersOnlyShowTarget,
            hideTargetHighlight = BetterBlizzPlatesDB.hideTargetHighlight,
            partyPointer = BetterBlizzPlatesDB.partyPointer or BetterBlizzPlatesDB.partyPointerTestMode,
            useFakeName = BetterBlizzPlatesDB.useFakeName,
            hideEnemyNameText = BetterBlizzPlatesDB.hideEnemyNameText,
            hideFriendlyNameText = BetterBlizzPlatesDB.hideFriendlyNameText,
            hideNameShowTarget = BetterBlizzPlatesDB.hideNameShowTarget,
            anonModeOn = BetterBlizzPlatesDB.anonMode,
            pvpTitleModeOn = BetterBlizzPlatesDB.pvpTitleMode,
            changeHealthbarHeight = BetterBlizzPlatesDB.changeHealthbarHeight,
            healthNumbers = BetterBlizzPlatesDB.healthNumbers or BetterBlizzPlatesDB.healthNumbersTestMode,
            changeNameplateBorderSize = BetterBlizzPlatesDB.changeNameplateBorderSize,
            nameplateBorderSize = BetterBlizzPlatesDB.nameplateBorderSize,
            nameplateTargetBorderSize = BetterBlizzPlatesDB.nameplateTargetBorderSize,
            nameplatePersonalBorderSize = BetterBlizzPlatesDB.nameplatePersonalBorderSize,
            showNpcTitle = BetterBlizzPlatesDB.showNpcTitle,
            enableNpNonTargetAlpha = BetterBlizzPlatesDB.enableNpNonTargetAlpha,
            enableNpNonFocusAlpha = BetterBlizzPlatesDB.enableNpNonFocusAlpha,
            targetHighlightFix = BetterBlizzPlatesDB.targetHighlightFix,
            bgIndicator = BetterBlizzPlatesDB.bgIndicator or BetterBlizzPlatesDB.bgIndicatorTestMode,
            arenaIndicatorBg = BetterBlizzPlatesDB.arenaIndicatorBg,
            classicNameplates = BetterBlizzPlatesDB.classicNameplates,
            hideLevelFrame = BetterBlizzPlatesDB.hideLevelFrame,
            smallPetsInPvP = BetterBlizzPlatesDB.smallPetsInPvP,
            smallPetsInPvPHeight = BetterBlizzPlatesDB.smallPetsInPvPHeight,
            hideEliteDragon = BetterBlizzPlatesDB.hideEliteDragon,
            personalBarTweaks = BetterBlizzPlatesDB.personalBarTweaks,
            hpEndLine = BetterBlizzPlatesDB.hpEndLine,
        }
        if frame.BetterBlizzPlates.config.changeHealthbarHeight then
            frame.BetterBlizzPlates.config.hpHeightEnemy = BetterBlizzPlatesDB.hpHeightEnemy
            frame.BetterBlizzPlates.config.hpHeightFriendly = BetterBlizzPlatesDB.hpHeightFriendly
            frame.BetterBlizzPlates.config.hpHeightSelf = BetterBlizzPlatesDB.hpHeightSelf
            frame.BetterBlizzPlates.config.hpHeightSelfMana = BetterBlizzPlatesDB.hpHeightSelfMana
        end
    end
    return frame.BetterBlizzPlates.config
end

--#################################################################################################
-- Set custom healthbar texture
local function applyExtraBarTexture(tex, setting)
    if not tex then return end
    if not tex.bbpTextureHooked then
        tex.bbpTextureHooked = true
        hooksecurefunc(tex, "SetTexture", function(self)
            if self.changingTexture then return end
            if self.bbpTexture then
                self.changingTexture = true
                self:SetTexture(self.bbpTexture)
                self.changingTexture = false
            end
        end)
    end
    tex.bbpTexture = setting
    tex.changingTexture = true
    tex:SetTexture(setting)
    tex.changingTexture = false
end

local function OverbarsReplacement(tex)
    if not tex then return end
    if not tex.bbpTextureHooked then
        tex.bbpTextureHooked = true
        hooksecurefunc(tex, "SetTexture", function(self)
            if self.changingTexture then return end
            if self.bbpTexture then
                self.changingTexture = true
                self:SetAtlas("UI-HUD-CoolDownManager-Bar")
                self.changingTexture = false
            end
        end)
    end
    tex.changingTexture = true
    tex:SetAtlas("UI-HUD-CoolDownManager-Bar")
    tex:SetTexCoord(0, 1, 0, 1)
    tex.changingTexture = false
end

local function RetextureDefaultOverbars()
    local frame = PersonalResourceDisplayFrame.HealthBarsContainer.healthBar
    OverbarsReplacement(frame.otherHealPrediction, setting)
    OverbarsReplacement(frame.myHealPrediction, setting)
    OverbarsReplacement(frame.totalAbsorb, setting)
    local frame = PersonalResourceDisplayFrame.PowerBar
    OverbarsReplacement(frame.ManaCostPredictionBar, setting)
end

--RetextureDefaultOverbars()

local function textureExtraBars(frame, setting)
    local extraBars = BetterBlizzPlatesDB.useCustomTextureForExtraBars
    if extraBars then
        applyExtraBarTexture(frame.otherHealPrediction, setting)
        applyExtraBarTexture(frame.myHealPrediction, setting)
        applyExtraBarTexture(frame.totalAbsorb, setting)
        applyExtraBarTexture(frame.ManaCostPredictionBar, setting)
        if frame.FeedbackFrame then
            applyExtraBarTexture(frame.FeedbackFrame.BarTexture, setting)
            applyExtraBarTexture(frame.FeedbackFrame.GainGlowTexture, setting)
            applyExtraBarTexture(frame.FeedbackFrame.LossGlowTexture, setting)
        end
        applyExtraBarTexture(frame.myHealAbsorb, setting)
        -- applyExtraBarTexture(frame.totalAbsorbOverlay, setting)
    end
end
BBP.textureExtraBars = textureExtraBars

function BBP.FixNpTextures(frame)
    if BetterBlizzPlatesDB.fixNpTextures then
        frame.healthBar:GetStatusBarTexture():ClearTextureSlice()
    end
end

function BBP.ApplyCustomTextureToNameplate(frame)
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    local info = frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)

    --if not info.useCustomTextureForBars then return end

    if not config.customTextureInitialized or BBP.needsUpdate then
        config.useCustomTextureForBars = BetterBlizzPlatesDB.useCustomTextureForBars
        config.useCustomTextureForEnemy = BetterBlizzPlatesDB.useCustomTextureForEnemy and config.useCustomTextureForBars
        config.useCustomTextureForFriendly = BetterBlizzPlatesDB.useCustomTextureForFriendly and config.useCustomTextureForBars
        config.useCustomTextureForSelf = BetterBlizzPlatesDB.useCustomTextureForSelf and config.useCustomTextureForBars
        config.useCustomTextureForSelfMana = BetterBlizzPlatesDB.useCustomTextureForSelfMana and config.useCustomTextureForBars
        config.useCustomTextureForExtraBars = BetterBlizzPlatesDB.useCustomTextureForExtraBars

        local customTexture = BetterBlizzPlatesDB.customTexture
        local customTextureFriendly = BetterBlizzPlatesDB.customTextureFriendly
        local customTextureSelf = BetterBlizzPlatesDB.customTextureSelf
        local customTextureSelfMana = BetterBlizzPlatesDB.customTextureSelfMana

        config.customTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, customTexture)
        config.customTextureFriendly = LSM:Fetch(LSM.MediaType.STATUSBAR, customTextureFriendly)
        config.customTextureSelf = LSM:Fetch(LSM.MediaType.STATUSBAR, customTextureSelf)
        config.customTextureSelfMana = LSM:Fetch(LSM.MediaType.STATUSBAR, customTextureSelfMana)

        config.customTextureInitialized = true
    end

    local defaultTex = ((not BetterBlizzPlatesDB.useCustomTextureForBars and BetterBlizzPlatesDB.classicRetailNameplates) and "Interface/TargetingFrame/UI-TargetingFrame-BarFill") or "UI-HUD-CoolDownManager-Bar"

    if not config.useCustomTextureForBars then
        frame.healthBar:SetStatusBarTexture(defaultTex)
        textureExtraBars(frame, config.customTextureFriendly)
        BBP.FixNpTextures(frame)
        return
    end

    if not info then return end

    --BBP.isMainline
    --if UnitIsUnit(frame.unit, "player") then
    if false then
        if (config.useCustomTextureForSelf or config.useCustomTextureForSelfMana) then
            if config.useCustomTextureForSelf then
                frame.healthBar:SetStatusBarTexture(config.customTextureSelf)
                textureExtraBars(frame, config.customTextureSelf)
            else
                frame.healthBar:SetStatusBarTexture(defaultTex)
                --textureExtraBars(frame, defaultTex)
            end
            if config.useCustomTextureForSelfMana then
                ClassNameplateManaBarFrame:SetStatusBarTexture(config.customTextureSelfMana)
                if ClassNameplateBrewmasterBarFrame then
                    ClassNameplateBrewmasterBarFrame:SetStatusBarTexture(config.customTextureSelfMana)
                end
            elseif BBP.needsUpdate then
                ClassNameplateManaBarFrame:SetStatusBarTexture(defaultTex)
            end
        elseif BBP.needsUpdate then
            frame.healthBar:SetStatusBarTexture(defaultTex)
            textureExtraBars(frame, defaultTex)
            ClassNameplateManaBarFrame:SetStatusBarTexture(defaultTex)
        else
            frame.healthBar:SetStatusBarTexture(defaultTex)
            textureExtraBars(frame, defaultTex)
        end
    elseif (info.isEnemy or info.isNeutral) then
        if config.useCustomTextureForEnemy then
            frame.healthBar:SetStatusBarTexture(config.customTexture)
            textureExtraBars(frame, config.customTexture)
        elseif BBP.needsUpdate then
            frame.healthBar:SetStatusBarTexture(defaultTex)
            textureExtraBars(frame, "Interface/TargetingFrame/UI-TargetingFrame-BarFill")
        end
    elseif info.isFriend then
        if config.useCustomTextureForFriendly then
            frame.healthBar:SetStatusBarTexture(config.customTextureFriendly)
            textureExtraBars(frame, config.customTextureFriendly)
        elseif BBP.needsUpdate then
            frame.healthBar:SetStatusBarTexture(defaultTex)
            textureExtraBars(frame, "Interface/TargetingFrame/UI-TargetingFrame-BarFill")
        else
            frame.healthBar:SetStatusBarTexture(defaultTex)
            textureExtraBars(frame, "Interface/TargetingFrame/UI-TargetingFrame-BarFill")
        end
    elseif BBP.needsUpdate then--or info.wasFocus or info.wasTarget then
        frame.healthBar:SetStatusBarTexture(defaultTex)
        textureExtraBars(frame, "Interface/TargetingFrame/UI-TargetingFrame-BarFill")
        if not config.useCustomTextureForSelfMana then
            ClassNameplateManaBarFrame:SetStatusBarTexture(defaultTex)
        end
    else
        frame.healthBar:SetStatusBarTexture(defaultTex)
        textureExtraBars(frame, "Interface/TargetingFrame/UI-TargetingFrame-BarFill")
    end

    BBP.FixNpTextures(frame)
end

--#################################################
function BBP.ChangeStrataOfResourceFrame()
    local playerClass = UnitClassBase("player")
    -- Table holding references to class-specific resource frames
    local resourceFrames = {
        ["WARLOCK"] = ClassNameplateBarWarlockFrame,
        ["DEATHKNIGHT"] = DeathKnightResourceOverlayFrame,
        ["PALADIN"] = ClassNameplateBarPaladinFrame,
        ["MONK"] = ClassNameplateBarWindwalkerMonkFrame,
        ["ROGUE"] = ClassNameplateBarRogueFrame,
        ["MAGE"] = ClassNameplateBarMageFrame,
        ["DRUID"] = ClassNameplateBarFeralDruidFrame,
    }
    local resourceFrame = resourceFrames[playerClass] or BBP.ComboPointBar
    if not resourceFrame or resourceFrame:IsForbidden() then return end

    resourceFrame:SetFrameStrata("HIGH")
end

local function ClassColorCVarEnabled(cvar)
    local value = BetterBlizzPlatesDB[cvar]
    if value == nil then
        return C_CVar.GetCVarBool(cvar)
    end
    return value == "1" or value == 1 or value == true
end

local function ClassColorPlayerNameplate(frame, force)
    if not BetterBlizzPlatesDB.forceClassColors and not force then return end
    if not isPlayerUnit(frame.unit) then return end

    if isEnemy(frame.unit) then
        if not ClassColorCVarEnabled("nameplateShowClassColor") then return end
    else
        if not ClassColorCVarEnabled("nameplateShowFriendlyClassColor") then return end
    end

    local class = UnitClassBase(frame.unit)
    local classColor = class and C_ClassColor.GetClassColor(class)
    if classColor then
        frame.healthBar:SetStatusBarColor(classColor.r, classColor.g, classColor.b)
        frame.needsRecolor = true
    end
end

--###############################################
local function ColorNameplateByReaction(frame)
    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo

    if not config.friendlyHealthBarColorInitalized or BBP.needsUpdate then
        config.friendlyHealthBarColor = BetterBlizzPlatesDB.friendlyHealthBarColor
        config.friendlyHealthBarColorRGB = BetterBlizzPlatesDB.friendlyHealthBarColorRGB
        config.friendlyHealthBarColorPlayer = BetterBlizzPlatesDB.friendlyHealthBarColorPlayer
        config.friendlyHealthBarColorNpc = BetterBlizzPlatesDB.friendlyHealthBarColorNpc
        config.friendlyHealthBarColorNpcRGB = BetterBlizzPlatesDB.friendlyHealthBarColorNpcRGB
        config.friendlyHealthBarColorClass = BetterBlizzPlatesDB.friendlyHealthBarColorClass
        config.enemyHealthBarColorClass = BetterBlizzPlatesDB.enemyHealthBarColorClass
        config.friendlyHealthBarColorMyPet = BetterBlizzPlatesDB.friendlyHealthBarColorMyPet
        config.friendlyHealthBarColorMyPetRGB = BetterBlizzPlatesDB.friendlyHealthBarColorMyPetRGB
        config.friendlyHealthBarColorPet = BetterBlizzPlatesDB.friendlyHealthBarColorPet
        config.friendlyHealthBarColorPetRGB = BetterBlizzPlatesDB.friendlyHealthBarColorPetRGB
        config.friendlyHealthBarColorOne = BetterBlizzPlatesDB.friendlyHealthBarColorOne
        config.friendlyHealthBarColorOneRGB = BetterBlizzPlatesDB.friendlyHealthBarColorOneRGB
        config.enemyHealthBarColor = BetterBlizzPlatesDB.enemyHealthBarColor
        config.enemyHealthBarColorNpcOnly = BetterBlizzPlatesDB.enemyHealthBarColorNpcOnly
        config.enemyHealthBarColorHostile = BetterBlizzPlatesDB.enemyHealthBarColorHostile
        config.enemyHealthBarColorPet = BetterBlizzPlatesDB.enemyHealthBarColorPet
        config.enemyHealthBarColorPetRGB = BetterBlizzPlatesDB.enemyHealthBarColorPetRGB
        config.enemyHealthBarColorNeutral = BetterBlizzPlatesDB.enemyHealthBarColorNeutral

        config.friendlyHealthBarColorInitalized = true
    end

    -- NPCs that are treated as players in PvP get class colored by Blizzard, so they have to
    -- follow the player rules here as well or the two keep overwriting each other.
    local isPlayer = info.isPlayer or info.isNpcAsPlayer

    if info.isSelf then
        if frame.needsRecolor then
            BBP.CompactUnitFrame_UpdateHealthColor(frame, true)
        end
        return
    elseif info.isFriend and config.friendlyHealthBarColor then
        local color
        if config.friendlyHealthBarColorOne then
            color = config.friendlyHealthBarColorOneRGB
        elseif info.isPet and config.friendlyHealthBarColorMyPet then
            color = config.friendlyHealthBarColorMyPetRGB
        elseif config.friendlyHealthBarColorPet and (info.isPet or UnitIsOtherPlayersPet(frame.unit)) then
            color = config.friendlyHealthBarColorPetRGB
        elseif isPlayer then
            color = info.isPlayer and BBP.GetFriendlyPlayerColor(frame.unit, "friendlyHealthBarColor")
            if not color and config.friendlyHealthBarColorPlayer and not config.friendlyHealthBarColorClass then
                color = config.friendlyHealthBarColorRGB
            end
        elseif config.friendlyHealthBarColorNpc then
            color = config.friendlyHealthBarColorNpcRGB
        end
        if color then
            frame.healthBar:SetStatusBarColor(unpack(color))
            frame.needsRecolor = true
        elseif frame.needsRecolor then
            BBP.CompactUnitFrame_UpdateHealthColor(frame, true)
        end
    elseif not info.isFriend and config.enemyHealthBarColor then
        -- Handling enemy health bars
        if not isPlayer or not (config.enemyHealthBarColorNpcOnly or config.enemyHealthBarColorClass) then
            if UnitIsTapDenied(frame.unit) then
                frame.healthBar:SetStatusBarColor(0.9,0.9,0.9)
                return
            end
            if config.enemyHealthBarColorPet and UnitIsOtherPlayersPet(frame.unit) then
                frame.healthBar:SetStatusBarColor(unpack(config.enemyHealthBarColorPetRGB))
                frame.needsRecolor = true
                return
            end
            if info.isNeutral then
                if not config.enemyHealthBarColorNeutral then return end
                config.enemyNeutralHealthBarColorRGB = BetterBlizzPlatesDB.enemyNeutralHealthBarColorRGB or {1, 0, 0}
                frame.healthBar:SetStatusBarColor(unpack(config.enemyNeutralHealthBarColorRGB))
                frame.needsRecolor = true
            else
                if not config.enemyHealthBarColorHostile then return end
                config.enemyHealthBarColorRGB = BetterBlizzPlatesDB.enemyHealthBarColorRGB or {1, 0, 0}
                frame.healthBar:SetStatusBarColor(unpack(config.enemyHealthBarColorRGB))
                frame.needsRecolor = true
            end
        end
    elseif frame.needsRecolor then
        BBP.CompactUnitFrame_UpdateHealthColor(frame, true)
    end
end

local function AdjustSmallPetHeight(frame)
    local heightKey = frame.bbpSmallPetWidthKey == "smallPetsSmallerWidth" and "smallPetsSmallerHeight" or "smallPetsHeight"
    frame.HealthBarsContainer:SetHeight(BetterBlizzPlatesDB[heightKey] or 6)
end

local function AdjustHealthBarHeight(frame)
    if frame:IsForbidden() then return end
    if not frame.unit then return end
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config
    if not config then return end

    if frame.isSmallPet and config.smallPetsInPvPHeight then
        AdjustSmallPetHeight(frame)
        return
    end

    if BetterBlizzPlatesDB.changeHealthbarHeight then
        if isEnemy(frame.unit) then
            frame.HealthBarsContainer:SetHeight(config.hpHeightEnemy or 11)
        elseif not isEnemy(frame.unit) then
            frame.HealthBarsContainer:SetHeight(config.hpHeightFriendly or 11)
        -- else
        --     frame.HealthBarsContainer:SetHeight(config.hpHeightSelf or 11)
        --     if ClassNameplateManaBarFrame then
        --         ClassNameplateManaBarFrame:SetHeight(config.hpHeightSelfMana or 11)
        --         ClassNameplateManaBarFrame.bbpHeight = config.hpHeightSelfMana

        --         if not ClassNameplateManaBarFrame.bbpHooked then
        --             hooksecurefunc(ClassNameplateManaBarFrame, "SetHeight", function(self)
        --                 if self.changing then return end
        --                 self.changing = true
        --                 self:SetHeight(self.bbpHeight or 11)
        --                 self.changing = false
        --             end)
        --             ClassNameplateManaBarFrame.bbpHooked = true
        --         end
        --     end
        end
    else
        frame.HealthBarsContainer:SetHeight(BetterBlizzPlatesDB.nameplateGeneralHpHeight or 16)
    end
end

--#################################################################################################
local function ResolveFontOption(specifiedSize, forcedOutline)
    local font, outline, currentSize
    local db = BetterBlizzPlatesDB
    local useCustomFont = db.useCustomFont

    if useCustomFont then
        local fontName = db.customFont
        local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
        local fontSize = db.defaultFontSize
        font = fontPath
        outline = forcedOutline or "THINOUTLINE, SLUG"
        currentSize = (specifiedSize + 2) or (fontSize + 3)
        -- if db.customFontShadowOff then
        --     namePlateObj:SetShadowColor(0, 0, 0, 0)
        -- else
        --     namePlateObj:SetShadowColor(0, 0, 0, 1)
        --     namePlateObj:SetShadowOffset(1, -1)
        -- end
    else
        local defaultNamePlateFontFlags = db.defaultNamePlateFontFlags
        local defaultFontSize = db.defaultFontSize
        font = db.defaultNamePlateFont
        outline = forcedOutline or defaultNamePlateFontFlags
        currentSize = specifiedSize or defaultFontSize
        -- namePlateObj:SetShadowColor(0, 0, 0, 1)
        -- namePlateObj:SetShadowOffset(1, -1)
    end

    if outline == "" then
        outline = "SLUG"
    elseif not outline:find("SLUG") then
        outline = outline .. ", SLUG"
    end

    return font, currentSize, outline
end

function BBP.SetFontBasedOnOption(namePlateObj, specifiedSize, forcedOutline)
    namePlateObj:SetFont(ResolveFontOption(specifiedSize, forcedOutline))
end

function BBP.SetNameFontBasedOnOption(namePlateObj, specifiedSize, forcedOutline)
    BBP.SetTextFont(namePlateObj, ResolveFontOption(specifiedSize, forcedOutline))
end

function BBP.FixZeroMotionSpeed()
    local db = BetterBlizzPlatesDB
    local value = C_CVar.GetCVar("nameplateMotionSpeed")
    if value == nil then return end
    local default = tonumber(C_CVar.GetCVarDefault("nameplateMotionSpeed")) or 0.025
    if tonumber(db.nameplateMotionSpeed) == 0 then
        db.nameplateMotionSpeed = default
    end
    if not db.fixedMotionSpeedPointOne then
        if tonumber(db.nameplateMotionSpeed) == 0.1 then
            db.nameplateMotionSpeed = default
            if tonumber(value) == 0.1 then
                C_CVar.SetCVar("nameplateMotionSpeed", default)
            end
        end
        db.fixedMotionSpeedPointOne = true
    end
    if tonumber(value) == 0 then
        C_CVar.SetCVar("nameplateMotionSpeed", default)
        if db.nameplateMotionSpeed ~= nil then
            db.nameplateMotionSpeed = default
        end
    end
end

--#################################################################################################
-- Set CVars that keep changing
local function SetCVarsOnLogin()
    if not BetterBlizzPlatesDB.fixedFriendlyClassColorName then
        if C_CVar.GetCVar("nameplateUseClassColorForFriendlyPlayerUnitNames") == "1" and not BetterBlizzPlatesDB.friendlyColorName then
            BetterBlizzPlatesDB.friendlyClassColorName = true
        end
        BetterBlizzPlatesDB.fixedFriendlyClassColorName = true
    end
    BBP.MigrateClassColorRows()
    BBP.MigrateVisibilityRows()
    BBP.UpdateVisibilityZone()
    BBP.UpdateVisibilityRosterEvents()
    BBP.SyncClassColorCVars(true)
    if BetterBlizzPlatesDB.skipCVarsPlater and C_AddOns.IsAddOnLoaded("Plater") then return end
    if C_AddOns.IsAddOnLoaded("Plater") and C_AddOns.IsAddOnLoaded("SkillCapped") then return end
    if BetterBlizzPlatesDB.hasSaved and not BetterBlizzPlatesDB.disableCVarForceOnLogin then
        C_CVar.SetCVar("nameplateOverlapH", BetterBlizzPlatesDB.nameplateOverlapH)
        C_CVar.SetCVar("nameplateOverlapV", BetterBlizzPlatesDB.nameplateOverlapV)
        if BetterBlizzPlatesDB.nameplateMotionSpeed then
            C_CVar.SetCVar("nameplateMotionSpeed", BetterBlizzPlatesDB.nameplateMotionSpeed)
        end
        C_CVar.SetCVar("NamePlateVerticalScale", BetterBlizzPlatesDB.NamePlateVerticalScale)
        C_CVar.SetCVar("nameplateSelectedScale", BetterBlizzPlatesDB.nameplateSelectedScale)
        C_CVar.SetCVar("nameplateMinScale", BetterBlizzPlatesDB.nameplateMinScale)
        C_CVar.SetCVar("nameplateMaxScale", BetterBlizzPlatesDB.nameplateMaxScale)
        C_CVar.SetCVar("nameplateMinAlpha", BetterBlizzPlatesDB.nameplateMinAlpha)
        C_CVar.SetCVar("nameplateMinAlphaDistance", BetterBlizzPlatesDB.nameplateMinAlphaDistance)
        C_CVar.SetCVar("nameplateMaxAlpha", BetterBlizzPlatesDB.nameplateMaxAlpha)
        C_CVar.SetCVar("nameplateMaxAlphaDistance", BetterBlizzPlatesDB.nameplateMaxAlphaDistance)
        C_CVar.SetCVar("nameplateOccludedAlphaMult", BetterBlizzPlatesDB.nameplateOccludedAlphaMult)
        C_CVar.SetCVar("nameplateGlobalScale", BetterBlizzPlatesDB.nameplateGlobalScale)
        --C_CVar.SetCVar("nameplateResourceOnTarget", (BetterBlizzPlatesDB.nameplateResourceOnTargetAndNoTargetOnSelf and 0) or BetterBlizzPlatesDB.nameplateResourceOnTarget)
        C_CVar.SetCVar("nameplateShowClassColor", BetterBlizzPlatesDB.nameplateShowClassColor)
        C_CVar.SetCVar("nameplateShowFriendlyClassColor", BetterBlizzPlatesDB.nameplateShowFriendlyClassColor)

        if BetterBlizzPlatesDB.nameplateSimplifiedScale then
            C_CVar.SetCVar("nameplateSimplifiedScale", BetterBlizzPlatesDB.nameplateSimplifiedScale)
        end

        if BetterBlizzPlatesDB.fixedNameplateStyle and BetterBlizzPlatesDB.nameplateStyle then
            C_CVar.SetCVar("nameplateStyle", BetterBlizzPlatesDB.nameplateStyle)
        end

        if not BetterBlizzPlatesDB.enableNameplateAuraCustomisation then
            if BetterBlizzPlatesDB.nameplateAuraScale then
                C_CVar.SetCVar("nameplateAuraScale", BetterBlizzPlatesDB.nameplateAuraScale)
            end

            if BetterBlizzPlatesDB.nameplateDebuffPadding then
                C_CVar.SetCVar("nameplateDebuffPadding", BetterBlizzPlatesDB.nameplateDebuffPadding)
            end
        end

        C_CVar.SetCVar(NamePlateConstants.SHOW_DEBUFFS_ON_FRIENDLY_CVAR, "0")

        if BetterBlizzPlatesDB.NamePlateVerticalScale then
            local verticalScale = tonumber(BetterBlizzPlatesDB.NamePlateVerticalScale)
            if verticalScale and verticalScale >= 2 then
                C_CVar.SetCVar("NamePlateHorizontalScale", 1.4)
            else
                C_CVar.SetCVar("NamePlateHorizontalScale", 1)
            end
        end

        C_CVar.SetCVar("nameplateUseClassColorForFriendlyPlayerUnitNames", BetterBlizzPlatesDB.friendlyClassColorName and "1" or "0")

        if BetterBlizzPlatesDB.forceShowTotemNames then
            C_CVar.SetCVar("UnitNameEnemyTotemName", "1")
        end

        if BetterBlizzPlatesDB.setCVarAcrossAllCharacters then
            if BetterBlizzPlatesDB.nameplateShowAll then
                C_CVar.SetCVar("nameplateShowAll", BetterBlizzPlatesDB.nameplateShowAll)
            end

        end

        if BetterBlizzPlatesDB.bitfields then
            for cvarName, indices in pairs(BetterBlizzPlatesDB.bitfields) do
                for key, value in pairs(indices) do
                    local index = tonumber(key)
                    if not BBP.IsSuppressedAuraBit(cvarName, index) then
                        C_CVar.SetCVarBitfield(cvarName, index, value)
                    end
                end
            end
        end

    end
end

--#################################################################################################
local function RebindPlateAuras(frame)
    if not frame or not frame.unit then return end
    if not BetterBlizzPlatesDB.enableNameplateAuraCustomisation then return end
    local info = frame.BetterBlizzPlates and frame.BetterBlizzPlates.unitInfo
    if not info then return end
    info.isTarget = UnitIsUnit(frame.unit, "target")
    BBP.BindNameplateAuras(frame.unit, frame, info)
end

function BBP.ToggleNameplateAuras(frame)
    if not (BetterBlizzPlatesDB.nameplateAuraPlayersOnly or BetterBlizzPlatesDB.nameplateAuraTargetOnly) then return end
    RebindPlateAuras(frame)
end

function BBP.TargetNameplateAuraSize(frame)
    if not BetterBlizzPlatesDB.targetNameplateAuraScaleEnabled then return end
    RebindPlateAuras(frame)
end

--#################################################################################################
local function ToggleNameplateBuffFrameVisibility(frame)
    local config = frame.BetterBlizzPlates.config
    if config.nameplateAuraPlayersOnly then
        BBP.SetNameplateAurasShown(frame, true)
    end
end

local function ToggleTargetNameplateHighlight(frame)
    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo
    frame.selectionHighlight:SetAlpha(config.hideTargetHighlight and 0 or BBP.HideHpAlpha(frame, 0.22))
    if config.targetHighlightFix then
        frame.selectionHighlight:SetAllPoints(frame.healthBar.barTexture)
        frame.selectionHighlight:SetParent(frame.healthBar)
    end
end

--#################################################################################################
-- Clickthrough nameplates function
hooksecurefunc(NamePlateAuraItemMixin, "SetAura", function(self)
    if self:IsForbidden() then return end
    self:SetMouseClickEnabled(false)
end)

-- function BBP.PersonalBarSettings()
--     local db = BetterBlizzPlatesDB
--     local function SetFrameAlpha(frame, shouldHide, hiddenVar)
--         if frame then
--             if shouldHide then
--                 frame:SetAlpha(0)
--                 BBP[hiddenVar] = true
--             elseif BBP[hiddenVar] then
--                 frame:SetAlpha(1)
--                 BBP[hiddenVar] = nil
--             end
--         end
--     end

--     local function SetBorderIgnoreParentAlpha(borderContainer, shouldIgnore)
--         if borderContainer then
--             for _, child in ipairs({borderContainer:GetChildren()}) do
--                 child:SetIgnoreParentAlpha(shouldIgnore)
--             end
--             for _, region in ipairs({borderContainer:GetRegions()}) do
--                 region:SetIgnoreParentAlpha(shouldIgnore)
--             end
--         end
--     end

--     if not PersonalResourceDisplayFrame then return end

--     -- Set border alpha behavior based on hide settings
--     SetBorderIgnoreParentAlpha(PersonalResourceDisplayFrame.PowerBar.Border, not db.hidePersonalBarManaFrame)
--     SetBorderIgnoreParentAlpha(PersonalResourceDisplayFrame.AlternatePowerBar.Border, not db.hidePersonalBarExtraFrame)

--     -- Handle Mana Bar
--     SetFrameAlpha(PersonalResourceDisplayFrame.PowerBar, db.hidePersonalBarManaFrame, "ClassNameplateManaBarFrameHidden")

--     -- Handle Extra Frames (Ebon Might and Brewmaster)
--     SetFrameAlpha(PersonalResourceDisplayFrame.AlternatePowerBar, db.hidePersonalBarExtraFrame, "ClassNameplateEbonMightBarFrameHidden")
--     SetFrameAlpha(PersonalResourceDisplayFrame.AlternatePowerBar, db.hidePersonalBarExtraFrame, "ClassNameplateBrewmasterBarFrameHidden")

--     -- Move AlternatePowerBar up when mana bar is hidden but alternate bar is visible
--     local altBar = PersonalResourceDisplayFrame.AlternatePowerBar
--     if altBar and db.hidePersonalBarManaFrame and not db.hidePersonalBarExtraFrame then
--         if not altBar.bbpSetPointHooked then
--             hooksecurefunc(altBar, "SetPoint", function(self)
--                 if self.bbpMovingPRD then return end
--                 if BBP.altBarMovedUp then
--                     self.bbpMovingPRD = true
--                     self:ClearAllPoints()
--                     self:SetPoint("TOP", PersonalResourceDisplayFrame.HealthBarsContainer, "BOTTOM", 0, 0)
--                     self.bbpMovingPRD = nil
--                 end
--             end)
--             altBar.bbpSetPointHooked = true
--         end

--         if db.hidePersonalBarManaFrame and not db.hidePersonalBarExtraFrame then
--             if not BBP.altBarMovedUp then
--                 BBP.altBarMovedUp = true
--                 altBar.bbpMovingPRD = true
--                 altBar:ClearAllPoints()
--                 altBar:SetPoint("TOP", PersonalResourceDisplayFrame.HealthBarsContainer, "BOTTOM", 0, 0)
--                 altBar.bbpMovingPRD = nil
--             end
--         elseif BBP.altBarMovedUp then
--             BBP.altBarMovedUp = nil
--             altBar.bbpMovingPRD = true
--             altBar:ClearAllPoints()
--             altBar:SetPoint("TOP", PersonalResourceDisplayFrame.HealthBarsContainer, "BOTTOM", 0, -15)
--             altBar.bbpMovingPRD = nil
--         end
--     end
--     ApplyPRDMasks()
-- end

--#################################################################################################
-- Class color and scale names
function BBP.ClassColorAndScaleNames(frame)
    if not frame.unit then return end
    local isPlayer = UnitIsPlayer(frame.unit)
    local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(frame.unit)
    local db = BetterBlizzPlatesDB
    local enemyScale = db.enemyNameScale
    local friendlyScale = db.friendlyNameScale
    local enemyColorName = db.enemyColorName
    local friendlyColorName = db.friendlyColorName
    local enemyClassColorName = db.enemyClassColorName
    local friendlyClassColorName = db.friendlyClassColorName

    local enemyNames = (isEnemy or isNeutral) and enemyColorName
    local followHealth = (isFriend and friendlyColorName and db.friendlyColorNameFollowHealthbar) or (enemyNames and db.enemyColorNameFollowHealthbar) or false
    frame.bbpNameFollowsHealth = followHealth
    local friendlyNameColor = isFriend and friendlyColorName and not followHealth and (db.friendlyColorNameOne and db.friendlyColorNameOneRGB or (isPlayer and BBP.GetFriendlyPlayerColor(frame.unit, "friendlyColorName") or not isPlayer and BBP.GetFriendlyPetColor(frame.unit, "friendlyColorName")))
    if followHealth then
        BBP.CopyHealthColorToName(frame)
    elseif friendlyNameColor then
        frame.name:SetVertexColor(unpack(friendlyNameColor))
    elseif enemyNames and not isPlayer and db.enemyColorNamePet and UnitIsOtherPlayersPet(frame.unit) then
        frame.name:SetVertexColor(unpack(db.enemyColorNamePetRGB))
    elseif isPlayer then
        if ((isEnemy or isNeutral) and enemyClassColorName) or (isFriend and friendlyClassColorName) then
            local class = UnitClassBase(frame.unit)
            local classColor = C_ClassColor.GetClassColor(class)
            frame.name:SetVertexColor(classColor.r, classColor.g, classColor.b)
        elseif (isEnemy or isNeutral) and enemyColorName then
            local color = BBP.GetEnemyNameColor(db, isEnemy, frame.unit)
            if color then frame.name:SetVertexColor(unpack(color)) end
        elseif isFriend and friendlyColorName and db.friendlyColorNamePlayer then
            frame.name:SetVertexColor(unpack(db.friendlyColorNameRGB))
        end
    elseif (isEnemy or isNeutral) and enemyColorName then
        local color = BBP.GetEnemyNameColor(db, isEnemy, frame.unit)
        if color then frame.name:SetVertexColor(unpack(color)) end
    elseif isFriend and friendlyColorName and db.friendlyColorNameNpc then
        frame.name:SetVertexColor(unpack(db.friendlyColorNameNpcRGB))
    end

    local scale = 1
    if isFriend then
        scale = friendlyScale or 1
    else
        scale = enemyScale or 1
    end
    local ignoreParent
    if db.useFakeName and db.fakeNameScaleWithParent then
        ignoreParent = false
    else
        ignoreParent = not db.scaleNpNameWithParent
    end
    local name = frame.name
    local healthText = frame.HealthBarsContainer.healthBar.TextString
    if name.bbpNameScale == scale and name.bbpNameIgnoreParent == ignoreParent
        and healthText.bbpNameScale == scale and healthText.bbpNameIgnoreParent == ignoreParent then
        return
    end
    name.bbpNameScale, name.bbpNameIgnoreParent = scale, ignoreParent
    healthText.bbpNameScale, healthText.bbpNameIgnoreParent = scale, ignoreParent
    -- 2xSetIgnoreParentScale fixes size jumping to wrong size when adjusting. Only done on a real change, every UpdateName (mouseover) made the name flicker.
    name:SetIgnoreParentScale(not ignoreParent)
    healthText:SetIgnoreParentScale(not ignoreParent)
    name:SetScale(scale)
    healthText:SetScale(scale)
    name:SetIgnoreParentScale(ignoreParent)
    healthText:SetIgnoreParentScale(ignoreParent)
    BBP.SyncNameLevelScale(frame)
end


--#################################################################################################
-- Dark Mode for Nameplate Resources
local function applySettings(frame, desaturate, colorValue, hook)
    if frame then
        if desaturate ~= nil and frame.SetDesaturated then
            frame:SetDesaturated(desaturate)
        end
        if frame.SetVertexColor then
            frame:SetVertexColor(colorValue, colorValue, colorValue)
            if hook then
                if not frame.bbpHooked then
                    frame.bbpHooked = true

                    hooksecurefunc(frame, "SetVertexColor", function(self)
                        if not self.changing then
                            self.changing = true
                            self:SetDesaturated(desaturate)
                            self:SetVertexColor(colorValue, colorValue, colorValue)
                            self.changing = false
                        end
                    end)
                end
            end
        end
    end
end

function BBP.HideResourceFrames()
    local db = BetterBlizzPlatesDB
    if not db.hideResourceFrame then return end

    local classIgnoreKeys = {
        DRUID      = "hideResourceFrameNoDruid",
        ROGUE      = "hideResourceFrameNoRogue",
        WARLOCK    = "hideResourceFrameNoWarlock",
        PALADIN    = "hideResourceFrameNoPaladin",
        DEATHKNIGHT = "hideResourceFrameNoDeathKnight",
        EVOKER     = "hideResourceFrameNoEvoker",
        MONK       = "hideResourceFrameNoMonk",
        MAGE       = "hideResourceFrameNoMage",
        SHAMAN     = "hideResourceFrameNoShaman",
        HUNTER     = "hideResourceFrameNoHunter",
    }

    local ignoreKey = classIgnoreKeys[playerClass]
    if ignoreKey and db[ignoreKey] then return end

    local resourceFrame = PersonalResourceDisplayFrame and PersonalResourceDisplayFrame.classFrame
    if resourceFrame then
        resourceFrame:SetAlpha(0)
    end
end


function BBP.DarkModeNameplateResources()
    local useDarkMode = BetterBlizzPlatesDB.darkModeNameplateResource
    if not useDarkMode and not BBP.npCombosColored then
        return
    end
    local darkModeNpSatVal = useDarkMode and true or false
    local vertexColor = useDarkMode and BetterBlizzPlatesDB.darkModeNameplateColor or 1
    local druidComboPoint = useDarkMode and (vertexColor + 0.2) or 1
    local druidComboPointActive = useDarkMode and (vertexColor + 0.1) or 1
    local actionBarColor = useDarkMode and (vertexColor + 0.15) or 1
    local rogueCombo = useDarkMode and (vertexColor + 0.45) or 1
    local rogueComboActive = useDarkMode and (vertexColor + 0.30) or 1
    local monkChi = useDarkMode and (vertexColor + 0.10) or 1


    local nameplateRunes = prdClassFrame
    if nameplateRunes and not nameplateRunes:IsForbidden() and playerClass == "DEATHKNIGHT" then
        local dkNpRunes = vertexColor or 1
        for i = 1, 6 do
            applySettings(nameplateRunes["Rune" .. i].BG_Active, darkModeNpSatVal, dkNpRunes)
            applySettings(nameplateRunes["Rune" .. i].BG_Inactive, darkModeNpSatVal, dkNpRunes)
        end
    end

    local soulShardsNameplate = prdClassFrame
    if soulShardsNameplate and not soulShardsNameplate:IsForbidden() and playerClass == "WARLOCK" then
        local soulShardNp = vertexColor or 1
        for _, v in pairs({soulShardsNameplate:GetChildren()}) do
            applySettings(v.Background, darkModeNpSatVal, soulShardNp)
        end
    end

    local comboBars = { (PersonalResourceDisplayFrame and PersonalResourceDisplayFrame.classFrame) or false, BBP.ComboPointBar or false }

    for _, druidComboPointsNameplate in ipairs(comboBars) do
        if druidComboPointsNameplate and not druidComboPointsNameplate:IsForbidden() and playerClass == "DRUID" then
            local druidComboPointNp = druidComboPoint or 1
            local druidComboPointActiveNp = druidComboPointActive or 1
            local rogueComboNp = rogueCombo or 1
            local rogueComboActiveNp = rogueComboActive or 1
            for _, v in pairs({druidComboPointsNameplate:GetChildren()}) do
                applySettings(v.BG_Inactive, darkModeNpSatVal, druidComboPointNp)
                applySettings(v.BG_Active, darkModeNpSatVal, druidComboPointActiveNp)
                applySettings(v.BGInactive, darkModeNpSatVal, rogueComboNp)
                applySettings(v.BGActive, darkModeNpSatVal, rogueComboActiveNp)
            end
        end
    end

    local mageArcaneChargesNameplate = prdClassFrame
    if mageArcaneChargesNameplate and not mageArcaneChargesNameplate:IsForbidden() and playerClass == "MAGE" then
        local mageChargeNp = actionBarColor or 1
        for _, v in pairs({mageArcaneChargesNameplate:GetChildren()}) do
            applySettings(v.ArcaneBG, darkModeNpSatVal, mageChargeNp)
            --applySettings(v.BG_Active, desaturationValue, druidComboPointActive)
        end
    end

    local monkChiPointsNameplate = prdClassFrame
    if monkChiPointsNameplate and not monkChiPointsNameplate:IsForbidden() and playerClass == "MONK" then
        local monkChiNp = monkChi or 1
        for _, v in pairs({monkChiPointsNameplate:GetChildren()}) do
            applySettings(v.Chi_BG, darkModeNpSatVal, monkChiNp)
            applySettings(v.Chi_BG_Active, darkModeNpSatVal, monkChiNp)
        end
    end

    for _, rogueComboPointsNameplate in ipairs(comboBars) do
        if rogueComboPointsNameplate and not rogueComboPointsNameplate:IsForbidden() and playerClass == "ROGUE" then
            local rogueComboNp = rogueCombo or 1
            local rogueComboActiveNp = rogueComboActive or 1
            for _, v in pairs({rogueComboPointsNameplate:GetChildren()}) do
                applySettings(v.BGInactive, darkModeNpSatVal, rogueComboNp)
                applySettings(v.BGActive, darkModeNpSatVal, rogueComboActiveNp)
            end
        end
    end

    local paladinHolyPowerNameplate = prdClassFrame
    if paladinHolyPowerNameplate and not paladinHolyPowerNameplate:IsForbidden() and playerClass == "PALADIN" then
        local palaPowerNp = vertexColor or 1
        applySettings(paladinHolyPowerNameplate.Background, darkModeNpSatVal, palaPowerNp)
        applySettings(paladinHolyPowerNameplate.ActiveTexture, darkModeNpSatVal, palaPowerNp)
    end

    local evokerEssencePointsNameplate = prdClassFrame
    if evokerEssencePointsNameplate and not evokerEssencePointsNameplate:IsForbidden() and playerClass == "EVOKER" then
        local evokerColorOne = monkChi or 1
        local evokerColorTwo = vertexColor or 1
        for _, v in pairs({evokerEssencePointsNameplate:GetChildren()}) do
            applySettings(v.EssenceFillDone.CircBG, darkModeNpSatVal, evokerColorOne)
            applySettings(v.EssenceFilling.EssenceBG, darkModeNpSatVal, evokerColorTwo)
            applySettings(v.EssenceEmpty.EssenceBG, darkModeNpSatVal, evokerColorTwo)
            applySettings(v.EssenceFillDone.CircBGActive, darkModeNpSatVal, evokerColorTwo)

            applySettings(v.EssenceDepleting.EssenceBG, darkModeNpSatVal, evokerColorTwo)
            applySettings(v.EssenceDepleting.CircBGActive, darkModeNpSatVal, evokerColorTwo)

            applySettings(v.EssenceFillDone.RimGlow, darkModeNpSatVal, evokerColorOne)
            applySettings(v.EssenceDepleting.RimGlow, darkModeNpSatVal, evokerColorOne)
        end
    end
    BBP.npCombosColored = useDarkMode or nil
end



--#################################################################################################
-- test all active functions
function BBP.ToggleTestAllEnabledFeatures()
    if BetterBlizzPlatesDB.wasOnLoadingScreen then return end
    if BetterBlizzPlatesDB.testAllEnabledFeatures then
        BetterBlizzPlatesDB.testAllEnabledFeatures = false
    else
        BetterBlizzPlatesDB.testAllEnabledFeatures = true
    end

end


function BBP.TestAllEnabledFeatures(option, value)
    if BetterBlizzPlatesDB.wasOnLoadingScreen then return end
    local featuresWithTestModes = {
        "absorbIndicator",
        "executeIndicator",
        "healerIndicator",
        "petIndicator",
        "targetIndicator",
        "focusTargetIndicator",
        "totemIndicator",
        "questIndicator",
        "partyPointer",
        "bgIndicator",
    }

    -- Iterate over all features and update their test modes
    for _, feature in ipairs(featuresWithTestModes) do
        if BetterBlizzPlatesDB[feature] then
            -- Construct the testMode key by appending "TestMode" to the feature name
            local testModeKey = feature .. "TestMode"
            BetterBlizzPlatesDB[testModeKey] = value
        end
    end
    -- Refresh all nameplates to apply the changes
    BBP.RefreshAllNameplates()
    BBP.ToggleTestAllEnabledFeatures()
end

--#################################################################################################
-- Reset slider to default value function
function BBP.ResetToDefaultWidth(slider, isFriendly, prd)
    if not BBP.checkCombatAndWarn() then
        slider:SetValue(prd and 200 or BetterBlizzPlatesDB.classicNameplates and 172 or (BBP.BlizzardBarDefaults()))
    end
end

--#################################################################################################
-- Reset to default CVar values
function BBP.ResetToDefaultScales(slider, targetType)
    -- Define default values
    local defaultSettings = {
        nameplateScale = 0.9,  -- This will be used for nameplateMinScale
        nameplateSelected = 1.2,
    }

    -- Set the slider's value to the default
    slider:SetValue(defaultSettings[targetType] or 1)

    if not BBP.checkCombatAndWarn() then
        if targetType == "nameplateScale" then
            -- Reset both nameplateMinScale and nameplateMaxScale based on their ratio
            local defaultMinScale = 0.9
            local defaultMaxScale = 0.9
            local defaultGlobalScale = 1
            BetterBlizzPlatesDB.nameplateMinScale = defaultMinScale
            BetterBlizzPlatesDB.nameplateMaxScale = defaultMaxScale
            BetterBlizzPlatesDB.nameplateGlobalScale = defaultGlobalScale
            C_CVar.SetCVar("nameplateMinScale", defaultMinScale)
            C_CVar.SetCVar("nameplateMaxScale", defaultMaxScale)
            C_CVar.SetCVar("nameplateGlobalScale", defaultGlobalScale)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateMinScale", defaultMinScale))
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateMaxScale", defaultMaxScale))
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateGlobalScale", "1"))
        elseif targetType == "nameplateSelected" then
            BetterBlizzPlatesDB.nameplateSelectedScale = defaultSettings[targetType]
            C_CVar.SetCVar("nameplateSelectedScale", defaultSettings[targetType])
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateSelectedScale", defaultSettings[targetType]))
        end
    end
end


function BBP.ResetToDefaultHeight(slider)
    if BBP.UsesClassicCastbar() then
        slider:SetValue(11)
        BetterBlizzPlatesDB.castBarHeight = 11
        BetterBlizzPlatesDB.friendlyCastBarHeight = 11
    elseif BBP.isLargeNameplatesEnabled() then
        slider:SetValue(18.8)
        BetterBlizzPlatesDB.castBarHeight = 18.8
        BetterBlizzPlatesDB.friendlyCastBarHeight = 18.8
    else
        slider:SetValue(8)
        BetterBlizzPlatesDB.castBarHeight = 8
        BetterBlizzPlatesDB.friendlyCastBarHeight = 8
    end
end

function BBP.ResetToDefaultValue(slider, element)
    if not BBP.checkCombatAndWarn() then
        if element == "nameplateOverlapH" then
            BetterBlizzPlatesDB.nameplateOverlapH = defaultSettings.nameplateOverlapH
            C_CVar.SetCVar("nameplateOverlapH", defaultSettings.nameplateOverlapH)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateOverlapH", defaultSettings.nameplateOverlapH))
        elseif element == "nameplateOverlapV" then
            BetterBlizzPlatesDB.nameplateOverlapV = defaultSettings.nameplateOverlapV
            C_CVar.SetCVar("nameplateOverlapV", defaultSettings.nameplateOverlapV)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateOverlapV", defaultSettings.nameplateOverlapV))
        elseif element == "nameplateMotionSpeed" then
            BetterBlizzPlatesDB.nameplateMotionSpeed = 0.025
            C_CVar.SetCVar("nameplateMotionSpeed", 0.025)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateMotionSpeed", "0.025"))
        elseif element == "nameplateMinAlpha" then
            BetterBlizzPlatesDB.nameplateMinAlpha = 0.6
            C_CVar.SetCVar("nameplateMinAlpha", 0.6)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateMinAlpha", "0.6"))
        elseif element == "nameplateMinAlphaDistance" then
            BetterBlizzPlatesDB.nameplateMinAlphaDistance = 10
            C_CVar.SetCVar("nameplateMinAlphaDistance", 10)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateMinAlphaDistance", "10"))
        elseif element == "nameplateMaxAlpha" then
            BetterBlizzPlatesDB.nameplateMaxAlpha = 1
            C_CVar.SetCVar("nameplateMaxAlpha", 1)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateMaxAlpha", "1"))
        elseif element == "nameplateMaxAlphaDistance" then
            BetterBlizzPlatesDB.nameplateMaxAlphaDistance = 40
            C_CVar.SetCVar("nameplateMaxAlphaDistance", 40)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateMaxAlphaDistance", "40"))
        elseif element == "nameplateOccludedAlphaMult" then
            BetterBlizzPlatesDB.nameplateOccludedAlphaMult = 0.4
            C_CVar.SetCVar("nameplateOccludedAlphaMult", 0.4)
            BBP.Print(string.format(L["Print_CVar_Set_To"], "nameplateOccludedAlphaMult", "0.4"))
        elseif element == "nameplateResourceScale" then
            BetterBlizzPlatesDB.nameplateResourceScale = 0.7
        elseif element == "nameplateResourceXPos" then
            BetterBlizzPlatesDB.nameplateResourceXPos = 0
        elseif element == "nameplateResourceYPos" then
            BetterBlizzPlatesDB.nameplateResourceYPos = 0
        elseif element == "hpHeightFriendly" then
            BetterBlizzPlatesDB.hpHeightFriendly = 4 * 2.7--tonumber(GetCVar("NamePlateVerticalScale"))
        elseif element == "hpHeightSelf" then
            BetterBlizzPlatesDB.hpHeightSelf = 4 * 2.7--tonumber(GetCVar("NamePlateVerticalScale"))
        elseif element == "hpHeightSelfMana" then
            BetterBlizzPlatesDB.hpHeightSelfMana = 4 * 2.7--tonumber(GetCVar("NamePlateVerticalScale"))
        elseif element == "hpHeightEnemy" then
            BetterBlizzPlatesDB.hpHeightEnemy = 4 * 2.7--tonumber(GetCVar("NamePlateVerticalScale"))
        elseif element == "stackingHorizontalOffset" then
            BetterBlizzPlatesDB.stackingHorizontalOffset = defaultSettings.stackingHorizontalOffset
        elseif element == "stackingVerticalOffset" then
            BetterBlizzPlatesDB.stackingVerticalOffset = defaultSettings.stackingVerticalOffset
        elseif element == "nameplateBoxHeight" then
            BetterBlizzPlatesDB.nameplateBoxHeight = select(3, BBP.BlizzardBarDefaults())
            BBP.ApplyNameplateWidth()
        elseif element == "stackingVerticalAdjustmentOffset" then
            BetterBlizzPlatesDB.stackingVerticalAdjustmentOffset = defaultSettings.stackingVerticalAdjustmentOffset
        elseif defaultSettings[element] ~= nil then
            BetterBlizzPlatesDB[element] = defaultSettings[element]
        end
        slider:SetValue(BetterBlizzPlatesDB[element])
    end
end

function BBP.ToggleAndPrintCVAR(cvarName)
    local currentValue = GetCVar(cvarName)
    local newValue = (currentValue == "1") and "0" or "1"

    C_CVar.SetCVar(cvarName, newValue)
    print(string.format(L["Print_CVar_Name_Set_To"], cvarName, newValue))
end

local mainPets = {
    [165189] = true, -- Hunter
    [26125] = true, -- DK Pet
    [17252] = true, -- Felguard Lock
    [417] = true, -- Felhunter Lock
    [416] = true, -- Imp Lock
    [1860] = true, -- VoidWalker Lock
    [1863] = true, -- Sayaad/Succubus Lock
}

local secondaryPets = {
    -- Death Knight
    [221633] = true, -- High Inquisitor Whitemane
    [221632] = true, -- Highlord Darion Mograine
    [221634] = true, -- Nazgrim
    [221635] = true, -- King Thoras Trollbane
    [149555] = true, -- Raise Abomination
    [163366] = true, -- Magus (Army of the Dead)

    -- Warlock
    [135816] = true, -- Vilefiend
    [226268] = true, -- Gloomhound
    [226269] = true, -- Charhound
    [136408] = true, -- Darkhound
    [136398] = true, -- Illidari Satyr
    [136403] = true, -- Void Terror
    [198757] = true, -- Void Lasher
    [224466] = true, -- Voidwraith
    [98035] = true, -- Dreadstalker
    [143622] = true, -- Wild Imp
    [55659] = true, -- Wild Imp (alternate)
    [228574] = true, -- Pit Lord
    [228576] = true, -- Mother of Chaos
    [217429] = true, -- Overfiend
    [225493] = true, -- Doomguard
    [89] = true, -- Infernal

    -- Mage
    --[31216] = true, -- Mirror Images

    -- Shaman
    [29264] = true, -- Spirit Wolves (Enhancement)
    [77936] = true, -- Greater Storm Elemental
    [95061] = true, -- Greater Fire Elemental

    -- Druid
    [54983] = true, -- Treant
    [103822] = true, -- Treant (alternative)

    -- -- Priest
    [62982] = true, -- Mindbender

    -- Hunter
    [105419] = true, -- Dire Basilisk
    [62005] = true, -- Beast
    [228224] = true, -- Fenryr
    [228226] = true, -- Hati
    [225190] = true, -- Dark Hound
    [217228] = true, -- Blood Beast
    [234018] = true, -- Bear Pack Leader
}
BBP.secondaryPets = secondaryPets

--##################################################################################################
-- Fade out npcs from list
function BBP.FadeOutNPCs(frame)
    if BBP.isMainline then return end
    local db = BetterBlizzPlatesDB
    local alpha = (db.enableNpNonTargetAlpha and (UnitIsUnit(frame.unit, "target") and 1 or db.nameplateNonTargetAlpha)) or (db.enableNpNonFocusAlpha and (UnitIsUnit(frame.unit, "focus") and 1 or db.nameplateNonTargetAlpha)) or 1
    frame:SetAlpha(alpha)
    frame.castBar:SetAlpha(alpha)
    frame.fadedNpc = nil

    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    local info = frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)
    if not info then return end

    if info.isPlayer or not info.unitGUID then return end

    if UnitIsUnit(frame.unit, "pet") then
        return
    end

    if db.fadeNPCPvPOnly and not BBP.isInPvP then
        return
    end

    local npcID = BBP.GetNPCIDFromGUID(info.unitGUID)
    local npcName = info.name

    if not config.fadeOutNPCsAlpha or BBP.needsUpdate then
        config.fadeOutNPCsAlpha = db.fadeOutNPCsAlpha
        --config.fadeAllButTarget = db.fadeAllButTarget
    end

    -- Handle fade out logic when target exists and fadeAllButTarget is enabled
    -- if config.fadeAllButTarget then
    --     if UnitExists("target") then
    --         if not info.isTarget and not info.isPlayer then
    --             frame:SetAlpha(config.fadeOutNPCsAlpha)
    --             frame.fadedNpc = true
    --         else
    --             frame:SetAlpha(1)
    --             frame.fadedNpc = nil
    --         end
    --     else
    --         frame:SetAlpha(1)
    --         frame.fadedNpc = nil
    --     end
    --     return
    -- end

    -- Convert npcName to lowercase for case-insensitive comparison
    local lowerCaseNpcName = strlower(npcName)

    -- Get the whitelist mode flag and appropriate NPC list
    local fadeOutNPCWhitelistOn = db.fadeOutNPCWhitelistOn
    local onlyFadeSecondaryPets = db.fadeOutNPCOnlyFadeSecondaryPets
    local npcListToCheck = fadeOutNPCWhitelistOn and db.fadeOutNPCsWhitelist or db.fadeOutNPCsList

    -- Check if the NPC is in the list by ID or name (case insensitive)
    local inList = false
    for _, npc in ipairs(npcListToCheck) do
        if npc.id == npcID or (npc.id and npc.id == npcID) then
            inList = true
            break
        elseif npc.name == npcName or strlower(npc.name) == lowerCaseNpcName then
            inList = true
            break
        end
    end

    -- Check if the unit is the current target
    if info.isTarget then
        frame:SetAlpha(alpha)
        frame.castBar:SetAlpha(alpha)
        frame.fadedNpc = nil
    elseif onlyFadeSecondaryPets and BBP.isInArena and mainPets[npcID] and info.isEnemy then
        local isFakePet = true
        for i = 1, 3 do
            if UnitIsUnit(frame.displayedUnit, "arenapet" .. i) then
                isFakePet = false
            end
        end
        if isFakePet then
            frame:SetAlpha(config.fadeOutNPCsAlpha)
            frame.castBar:SetAlpha(config.fadeOutNPCsAlpha)
            frame.fadedNpc = true
        end
    elseif onlyFadeSecondaryPets and secondaryPets[npcID] then
        frame:SetAlpha(config.fadeOutNPCsAlpha)
        frame.castBar:SetAlpha(config.fadeOutNPCsAlpha)
        frame.fadedNpc = true
    elseif fadeOutNPCWhitelistOn then
        -- If whitelist mode is on, fade out if not in the whitelist
        if inList then
            frame:SetAlpha(alpha)
            frame.castBar:SetAlpha(alpha)
            frame.fadedNpc = nil
        else
            frame:SetAlpha(config.fadeOutNPCsAlpha)
            frame.castBar:SetAlpha(config.fadeOutNPCsAlpha)
            frame.fadedNpc = true
        end
    else
        -- If not in whitelist mode, fade out if in the list
        if inList then
            frame:SetAlpha(config.fadeOutNPCsAlpha)
            frame.castBar:SetAlpha(config.fadeOutNPCsAlpha)
            frame.fadedNpc = true
        else
            frame:SetAlpha(alpha)
            frame.castBar:SetAlpha(alpha)
            frame.fadedNpc = nil
        end
    end
end

local function CreateCastbarContainer(frame)
    if frame.CastBarsContainer then
        frame.CastBarsContainer:SetHeight(GetCastbarHeight(frame))
        return
    end
    local castBarsContainer = CreateFrame("Frame", nil, frame)
    castBarsContainer:SetHeight(GetCastbarHeight(frame))
    -- castBarContainer:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    -- castBarContainer:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    -- castBarContainer:SetFrameLevel(frame.castBar:GetFrameLevel() - 1)
    frame.CastBarsContainer = castBarsContainer
    frame.CastBarsContainer.castBar = frame.castBar
end
BBP.CreateCastbarContainer = CreateCastbarContainer

local function SetNameplateBarSizes(frame)
    if frame:IsForbidden() or not frame.unit then return end
    local db = BetterBlizzPlatesDB
    CreateCastbarContainer(frame)

    local bbpClassic = db.classicNameplates
    local customCastbar = db.enableCastbarCustomization
    local bottomPos = (bbpClassic and 7.5 or 9) + (isEnemy(frame.unit) and db.nameplateVerticalPosition or db.friendlyNameplateVerticalPosition)
    local normalRightAnchor = not (bbpClassic and BBP.LevelSharesWidth() and not BBP.IsLevelHidden(frame))
    local levelBadgeSpace = BBP.GetLevelBarReserve(frame)
    local setupOptions = NamePlateSetupOptions
    --BBP.greenScreen(frame)
    frame.healthBar:ClearPoint("TOPLEFT")
    frame.healthBar:ClearPoint("BOTTOMRIGHT")
    frame.healthBar:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", 0, 0)
    frame.healthBar:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", 0, 0)

    local isEnemyUnit = isEnemy(frame.unit)
    local widthToUse = frame.bbpForcedWidth or (isEnemyUnit and ((db.nameplateEnemyWidth or 172.5)/2) or ((db.nameplateFriendlyWidth or 172.5)/2))
    local castbarExtraWidth = isEnemyUnit and (db.enemyCastbarExtraWidth or 0) or (db.friendlyCastbarExtraWidth or 0)
    local hpCastSpacing = BBP.CastbarSetting(frame, "spacingBetweenCastAndHealthbar") or 0
    if BBP.UsesCastbarBorder() then
        hpCastSpacing = hpCastSpacing - BBP.CASTBAR_BORDER_GAP
    end

    local classicCastbar = BBP.UsesClassicCastbar()
    local iconRight, _, fitIcon, _, classicFullWidth = BBP.CastIconLayout()
    local moveCastbarRight = 0
    local moveCastbarLeft = 0
    local castBarHeight = GetCastbarHeight(frame)
    local castBarXPos = BBP.CastbarSetting(frame, "castBarXPos") or 0
    local hpBotPos = castBarHeight + bottomPos + (bbpClassic and 5 or 2)
    local anchorCastbarIconRight = iconRight

    if classicCastbar and not classicFullWidth then
        if anchorCastbarIconRight then
            moveCastbarLeft = -17
        else
            moveCastbarRight = 17
        end
    end

    if frame.castBarIconFrame then
        frame.castBarIconFrame:ClearAllPoints()
        if classicCastbar then
            frame.castBarIconFrame:SetSize(14, 14)
            local iconX, iconY = 0, 0
            if customCastbar then
                iconX, iconY = BBP.CastbarSetting(frame, "castBarIconXPos") or 0, BBP.CastbarSetting(frame, "castBarIconYPos") or 0
            end
            if anchorCastbarIconRight then
                frame.castBarIconFrame:SetPoint("LEFT", frame.castBar, "RIGHT", 2 + iconX, iconY)
            else
                frame.castBarIconFrame:SetPoint("RIGHT", frame.castBar, "LEFT", iconX, iconY)
            end
            if not customCastbar then
                frame.castBar.Text:ClearAllPoints()
                frame.castBar.Text:SetPoint("TOPLEFT", frame.castBar, "TOPLEFT", 1.5, -0.5)
                frame.castBar.Text:SetPoint("BOTTOMRIGHT", frame.castBar, "BOTTOMRIGHT", 0, -0.5)
            end
        elseif fitIcon then
            -- RETAIL ONLY: Anchor Castbar Icon to the left (or right if anchorCastbarIconRight) of castbar
            if anchorCastbarIconRight then
                frame.castBarIconFrame:SetPoint("TOPRIGHT", frame.CastBarsContainer, "TOPRIGHT", 0, 0)
                frame.castBarIconFrame:SetPoint("BOTTOMRIGHT", frame.CastBarsContainer, "BOTTOMRIGHT", 0, 0)
                frame.castBarIconFrame:SetPoint("TOPLEFT", frame.CastBarsContainer.castBar, "TOPRIGHT", 0, 0)
                frame.castBarIconFrame:SetPoint("BOTTOMLEFT", frame.CastBarsContainer.castBar, "BOTTOMRIGHT", 0, 0)
                frame.castBarIconFrame:SetSize(castBarHeight, castBarHeight)
                if not customCastbar then
                    frame.castBar.BorderShield:SetSize(castBarHeight-2,castBarHeight)
                end
                moveCastbarLeft = -castBarHeight
            else
                frame.castBarIconFrame:SetPoint("TOPLEFT", frame.CastBarsContainer, "TOPLEFT", 0, 0)
                frame.castBarIconFrame:SetPoint("BOTTOMLEFT", frame.CastBarsContainer, "BOTTOMLEFT", 0, 0)
                frame.castBarIconFrame:SetPoint("TOPRIGHT", frame.CastBarsContainer.castBar, "TOPLEFT", 0, 0)
                frame.castBarIconFrame:SetPoint("BOTTOMRIGHT", frame.CastBarsContainer.castBar, "BOTTOMLEFT", 0, 0)
                frame.castBarIconFrame:SetSize(castBarHeight, castBarHeight)
                if not customCastbar then
                    frame.castBar.BorderShield:SetSize(castBarHeight-2,castBarHeight)
                end
                moveCastbarRight = castBarHeight
            end
        -- elseif not bbpClassic and db.fitCastIconLeftOfCastAndHp then
        --     -- RETAIL ONLY: Anchor Castbar Icon to the left of castbar and healthbar
        --     frame.castBarIconFrame.Icon:SetParent(frame.CastBarsContainer.castBar)
        --     frame.castBarIconFrame.Icon:ClearAllPoints()
        --     -- frame.castBarIconFrame.Icon:SetPoint("TOPRIGHT", frame.HealthBarsContainer, "TOPLEFT", -2, 0)
        --     -- frame.castBarIconFrame.Icon:SetPoint("BOTTOMRIGHT", frame.CastBarsContainer.castBar, "BOTTOMLEFT", -2, 0)
        --     -- if not customCastbar then
        --     --     frame.castBar.Text:ClearAllPoints()
        --     --     frame.castBar.Text:SetPoint("LEFT", frame.castBar, "LEFT", 2, 0)
        --     --     frame.castBar.Icon:SetSize(25,25)
        --     --     frame.castBar.BorderShield:SetSize(27,31)
        --     --     frame.castBar.BorderShield:SetAtlas("ui-castingbar-shield")
        --     -- end
        -- Went crazy. Height changes all the time and width doesnt. Need to do RunNextFrame but icon:GetHeight() can also be secret. Aids, idk.
        -- Height is also not cast+hp+anyoffsets. Height of icon can be lower than just the castbar height despite being anchored much higher and being taller.
        elseif customCastbar then
            -- Custom castbar icon size and position (retail fallback + classic)
            frame.castBarIconFrame:SetSize(14, 14)
            local xPos = BBP.CastbarSetting(frame, "castBarIconXPos") or 0
            local yPos = BBP.CastbarSetting(frame, "castBarIconYPos") or 0
            if anchorCastbarIconRight then
                frame.castBarIconFrame:SetPoint("CENTER", frame.castBar, "RIGHT", 2 + xPos, yPos)
            else
                frame.castBarIconFrame:SetPoint("CENTER", frame.castBar, "LEFT", -2 + xPos, yPos)
            end
        else
            -- Default Blizzard castbar icon position (retail fallback + classic)
            PixelUtil.SetSize(frame.castBarIconFrame, setupOptions.castIconWidth, setupOptions.castIconHeight)
            local iconUnder = setupOptions.spellNameInsideCastBar ~= true
            if iconUnder then
                frame.castBarIconFrame:SetPoint("TOPLEFT", frame.castBar, "BOTTOMLEFT", 0, 0)
            else
                frame.castBarIconFrame:SetPoint("LEFT", frame.castBar, "LEFT", 0, 0)
            end
            frame.castBar.Text:ClearAllPoints()
            frame.castBar.Text:SetPoint("LEFT", frame.castBarIconFrame, "RIGHT", 2, 0)
        end
    end

    frame.CastBarsContainer:ClearPoint("BOTTOMRIGHT")
    frame.CastBarsContainer:ClearPoint("BOTTOMLEFT")
    frame.CastBarsContainer.castBar:ClearAllPoints()
    if classicCastbar then
        frame.CastBarsContainer.castBar:SetPoint("TOPLEFT", frame.CastBarsContainer, "TOPLEFT", moveCastbarRight - 1.5, 1)
        frame.CastBarsContainer.castBar:SetPoint("BOTTOMRIGHT", frame.CastBarsContainer, "BOTTOMRIGHT", moveCastbarLeft, -1)
        frame.castBar.bbpInsetLeft = moveCastbarRight
        frame.castBar.bbpInsetRight = moveCastbarLeft
    else
        frame.CastBarsContainer.castBar:SetPoint("BOTTOMLEFT", frame.CastBarsContainer, "BOTTOMLEFT", moveCastbarRight, 0)
        frame.CastBarsContainer.castBar:SetPoint("BOTTOMRIGHT", frame.CastBarsContainer, "BOTTOMRIGHT", moveCastbarLeft + (BBP.UsesCastbarBorder() and BBP.CASTBAR_BORDER_EXTEND or 0), 0)
    end

    if frame.bbpForcedWidthUseOffsets then
        frame.CastBarsContainer:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", ((-widthToUse + 8) - castbarExtraWidth) + castBarXPos, bottomPos + hpCastSpacing)
        frame.CastBarsContainer:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", ((widthToUse + (moveCastbarRight and -8 or -8)) + castbarExtraWidth) + castBarXPos, bottomPos + hpCastSpacing)
        frame.HealthBarsContainer:ClearPoint("BOTTOMRIGHT")
        frame.HealthBarsContainer:ClearPoint("BOTTOMLEFT")
        frame.HealthBarsContainer:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", (-widthToUse + 8), hpBotPos)
        frame.HealthBarsContainer:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", (widthToUse + (normalRightAnchor and -8 or -25)) - levelBadgeSpace, hpBotPos)
    else
        frame.CastBarsContainer:SetPoint("BOTTOMLEFT", frame, "BOTTOM", ((-widthToUse + 8) - castbarExtraWidth) + castBarXPos, bottomPos + hpCastSpacing)
        frame.CastBarsContainer:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", ((widthToUse + (moveCastbarRight and -8 or -8)) + castbarExtraWidth) + castBarXPos, bottomPos + hpCastSpacing)
        frame.HealthBarsContainer:ClearPoint("BOTTOMRIGHT")
        frame.HealthBarsContainer:ClearPoint("BOTTOMLEFT")
        frame.HealthBarsContainer:SetPoint("BOTTOMLEFT", frame, "BOTTOM", (-widthToUse + 8), hpBotPos)
        frame.HealthBarsContainer:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", (widthToUse + (normalRightAnchor and -8 or -25)) - levelBadgeSpace, hpBotPos)
    end
    BBP.UpdateLevelSpan(frame, levelBadgeSpace + (normalRightAnchor and 0 or 17))
    local textSpan = fitIcon and frame.castBarIconFrame and frame.CastBarsContainer or nil
    if frame.castBar.bbpTextSpan ~= textSpan then
        frame.castBar.bbpTextSpan = textSpan
        if db.castBarTextOffsetIcon and db.enableCastbarCustomization then
            BBP.UpdateCastbarTextPosition(frame.castBar)
        end
    end
    if classicCastbar and frame.castBar.bbpCastBorder then
        BBP.LayoutClassicCastbar(frame)
    end
end
BBP.SetNameplateBarSizes = SetNameplateBarSizes

local function SetBarWidth(frame, width, useOffsets)
    frame.bbpForcedWidth = width + 10
    frame.bbpForcedWidthUseOffsets = useOffsets
    SetNameplateBarSizes(frame)
end

local function ShouldBeSmallPet(frame)
    if UnitIsPlayer(frame.unit) then
        return false
    end

    if UnitIsOtherPlayersPet(frame.unit) or UnitIsUnit(frame.unit, "pet") then
        return "smallPetsWidth"
    end

    if BetterBlizzPlatesDB.smallPetsInPvPIgnoreTotems and UnitIsMinion(frame.unit) and not UnitIsOtherPlayersPet(frame.unit) then
        return false
    end

    if BetterBlizzPlatesDB.smallPetsInPvPAllNPCs and BBP.isInPvP and not UnitIsPlayer(frame.unit) then
        if UnitIsMinion(frame.unit) then
            return "smallPetsSmallerWidth"
        else
            return "smallPetsWidth"
        end
    else
        if UnitIsMinion(frame.unit) then
            return "smallPetsSmallerWidth"
        end
    end

    return false
end

local function SmallPetsInPvP(frame)
    local config = frame.BetterBlizzPlates.config
    if not config.smallPetsInPvP then return end
    if BBP.IsInCompStomp then return end

    local widthKey = ShouldBeSmallPet(frame)
    if widthKey then
        local db = BetterBlizzPlatesDB
        if not frame.bbpWidthHook then
            hooksecurefunc(frame.HealthBarsContainer, "SetHeight", function(self)
                if self:IsForbidden() or not frame.unit then return end
                if BBP.IsInCompStomp then return end
                if frame.bbpAdjustingSmallPet then return end

                local wk = ShouldBeSmallPet(frame)
                if wk then
                    local db = BetterBlizzPlatesDB
                    frame.isSmallPet = true
                    frame.bbpSmallPetWidthKey = wk
                    frame.bbpAdjustingSmallPet = true
                    SetBarWidth(frame, db[wk], false)
                    if db.smallPetsInPvPHeight then
                        AdjustSmallPetHeight(frame)
                    end
                    frame.bbpAdjustingSmallPet = false
                elseif frame.isSmallPet then
                    frame.isSmallPet = false
                    frame.bbpForcedWidth = nil
                    frame.bbpForcedWidthUseOffsets = nil
                    SetNameplateBarSizes(frame)
                end
            end)
            frame.bbpWidthHook = true
        end

        frame.isSmallPet = true
        frame.bbpSmallPetWidthKey = widthKey
        SetBarWidth(frame, db[widthKey], false)
        if config.smallPetsInPvPHeight then
            AdjustSmallPetHeight(frame)
        end

    end
end
BBP.SmallPetsInPvP = SmallPetsInPvP


--##################################################################################################
-- Hide NPCs from list
function BBP.HideNPCs(frame, nameplate)
    if BBP.isMainline then return end
    if not frame or not frame.displayedUnit then return end

    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo

    if not frame.bbpAlphaHook then
        hooksecurefunc(frame, "SetAlpha", function(self)
            if not self.bbpHiddenNPC or self.changingAlpha or self:IsForbidden() then return end
            self.changingAlpha = true
            if self.unit and not BBP.TargetShowsHidden(self.unit) then
                self:SetAlpha(0)
            end
            self.changingAlpha = nil
        end)
        frame.bbpAlphaHook = true
    end

    BBP.ShowFrame(frame)
    if frame.murlocModeActive then
        frame.murlocMode:Hide()
        frame.hideNameOverride = false
        frame.hideCastbarOverride = false
        if config.classIndicatorHideFriendlyHealthbar then
            frame.HealthBarsContainer:SetAlpha((frame.ciChange and 0) or 1)
            frame.selectionHighlight:SetAlpha((config.hideTargetHighlight and 0) or (frame.ciChange and 0) or BBP.HideHpAlpha(frame, 0.22))
        else
            frame.HealthBarsContainer:SetAlpha(BBP.HideHpAlpha(frame, 1))
            frame.selectionHighlight:SetAlpha((config.hideTargetHighlight and 0) or BBP.HideHpAlpha(frame, 0.22))
        end
        ToggleNameplateBuffFrameVisibility(frame)
        frame.name:SetAlpha(1)
        frame.murlocModeActive = nil
    end

    local db = BetterBlizzPlatesDB
    local hideNPCArenaOnly = db.hideNPCArenaOnly
    local hideNPCWhitelistOn = db.hideNPCWhitelistOn
    --local hideNPCPetsOnly = db.hideNPCPetsOnly
    local inBg = BBP.isInPvP
    --local isPet = (UnitGUID(frame.displayedUnit) and select(6, strsplit("-", UnitGUID(frame.displayedUnit))) == "Pet")
    local hideAllNeutral = db.hideNPCAllNeutral and info.isNeutral and not UnitAffectingCombat(frame.unit)
    local hideSecondaryPets = db.hideNPCHideSecondaryPets
    local murlocSecondary = db.hideNPCSecondaryShowMurloc
    local hideOthersPets = db.hideNPCHideOthersPets
    local isTarget = BBP.TargetShowsHidden(frame.displayedUnit)

    if hideNPCArenaOnly and not inBg then
        return
    end

    if BBP.IsInCompStomp then return end

    -- Skip if the unit is a player
    if info.isPlayer then
        BBP.ResetFrame(frame, config, info)
        return
    end

    if hideAllNeutral and not isTarget then
        BBP.HideNameplate(frame)
        return
    end

    if hideOthersPets and ((info.isFriend and UnitIsOtherPlayersPet(frame.unit)) or (UnitIsOwnerOrControllerOfUnit("player", frame.unit) and not UnitIsUnit("pet", frame.unit))) then
        if not BBP.IsTotemUnit(frame.unit) then
            if UnitIsOwnerOrControllerOfUnit("player", frame.unit) then
                if UnitPlayerControlled("target") then
                    if not isTarget then
                        BBP.HideNameplate(frame)
                    end
                    return
                end
            else
                if not isTarget then
                    BBP.HideNameplate(frame)
                end
                return
            end
        end
    end

    local unitGUID = UnitGUID(frame.displayedUnit)
    if not unitGUID then return end

    local npcID = BBP.GetNPCIDFromGUID(unitGUID)
    local npcName = UnitName(frame.displayedUnit)
    local lowerCaseNpcName = strlower(npcName)

    -- Initialize murlocMode if not present
    BBP.InitMurlocMode(frame, config, db)

    local listToCheck = hideNPCWhitelistOn and db.hideNPCsWhitelist or db.hideNPCsList
    local inList, showMurloc = BBP.CheckNPCList(listToCheck, npcID, lowerCaseNpcName)

    -- Determine if the frame should be shown based on the list check or if it's the current target
    if isTarget then
        BBP.ShowFrame(frame)
        local alpha = BBP.HideHpAlpha(frame, 1)
        frame.HealthBarsContainer:SetAlpha(alpha)
        frame.selectionHighlight:SetAlpha((config.hideTargetHighlight and 0) or BBP.HideHpAlpha(frame, 0.22))
    elseif BBP.isInArena and hideSecondaryPets and mainPets[npcID] and info.isEnemy then
        local isFakePet = true
        for i = 1, 3 do
            if UnitIsUnit(frame.displayedUnit, "arenapet" .. i) then
                isFakePet = false
                break
            end
        end
        if isFakePet then
            if murlocSecondary then
                BBP.ShowMurloc(frame)
            else
                BBP.HideNameplate(frame)
            end
        end
    elseif hideNPCWhitelistOn then
        if inList then
            if showMurloc then
                BBP.ShowMurloc(frame)
            else
                BBP.ShowFrame(frame)
            end
        else
            if murlocSecondary and secondaryPets[npcID] then
                BBP.ShowMurloc(frame)
            else
                BBP.HideNameplate(frame)
            end
        end
    elseif inList then
        if showMurloc then
            BBP.ShowMurloc(frame)
        else
            BBP.HideNameplate(frame)
        end
    elseif hideSecondaryPets and secondaryPets[npcID] then
        if murlocSecondary then
            BBP.ShowMurloc(frame)
        else
            BBP.HideNameplate(frame)
        end
    else
        BBP.ShowFrame(frame)
    end
end

-- Resets the frame to default display settings
function BBP.ResetFrame(frame, config, info)
    if frame.murlocModeActive then
        frame.murlocMode:Hide()
        frame.hideNameOverride = false
        frame.hideCastbarOverride = false
        if config.classIndicatorHideFriendlyHealthbar then
            frame.HealthBarsContainer:SetAlpha((frame.ciChange and 0) or 1)
            frame.selectionHighlight:SetAlpha((config.hideTargetHighlight and 0) or (frame.ciChange and 0) or BBP.HideHpAlpha(frame, 0.22))
        else
            frame.HealthBarsContainer:SetAlpha(BBP.HideHpAlpha(frame, 1))
            frame.selectionHighlight:SetAlpha((config.hideTargetHighlight and 0) or BBP.HideHpAlpha(frame, 0.22))
        end
        ToggleNameplateBuffFrameVisibility(frame)
        frame.name:SetAlpha(1)
        frame.murlocModeActive = nil
    end
end

-- Initializes the murlocMode texture on the frame
function BBP.InitMurlocMode(frame, config, db)
    if not frame.murlocMode then
        frame.murlocMode = frame:CreateTexture(nil, "OVERLAY")
        frame.murlocMode:SetAtlas("newplayerchat-chaticon-newcomer")
        frame.murlocMode:SetSize(14, 14)
        frame.murlocMode:Hide()
    end

    if not config.hideNpcMurlocYPos or BBP.needsUpdate then
        config.hideNpcMurlocYPos = db.hideNpcMurlocYPos or 0
        config.hideNpcMurlocScale = db.hideNpcMurlocScale

        frame.murlocMode:SetPoint("CENTER", frame, "CENTER", 0, config.hideNpcMurlocYPos)
        frame.murlocMode:SetScale(config.hideNpcMurlocScale)
    end
end

-- Checks if an NPC is in the provided list
function BBP.CheckNPCList(list, npcID, lowerCaseNpcName)
    local inList = false
    local showMurloc = false
    for _, npc in ipairs(list) do
        if npc.id == tonumber(npcID) or strlower(npc.name) == lowerCaseNpcName then
            inList = true
            if npc.flags and npc.flags.murloc then
                showMurloc = true
            end
            break
        end
    end
    return inList, showMurloc
end

-- Shows the frame with default settings
function BBP.ShowFrame(frame)
    if frame.bbpHiddenNPC then
        frame.bbpHiddenNPC = nil
        frame:SetAlpha(1)
    end
    frame.hideCastInfo = false
    if frame.murlocMode then
        frame.murlocMode:Hide()
    end
    frame.murlocModeActive = nil
    frame.hideNameOverride = false
    frame.hideCastbarOverride = false
end

-- Shows the murlocMode on the frame
function BBP.ShowMurloc(frame)
    if frame.bbpHiddenNPC then
        frame.bbpHiddenNPC = nil
        frame:SetAlpha(1)
    end
    frame.murlocModeActive = true
    frame.selectionHighlight:SetAlpha(0)
    BBP.SetNameplateAurasShown(frame, false)
    frame.name:SetAlpha(0)
    frame.nameHidden = true
    BBP.SetHealthBarHidden(frame, true)
    frame.murlocMode:Show()
    frame.castBar:Hide()
    frame.hideNameOverride = true
    frame.hideCastbarOverride = true
end

-- Hides the nameplate by setting its parent to shadowRealm -- addon blocked error in 11.1.7
function BBP.HideNameplate(frame)
    frame.bbpHiddenNPC = true
    frame:SetAlpha(0)
end

local function ShowLastNameOnlyNpc(frame)
    local info = frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)
    if info.isNpc then
        local name = info.name
        if issecretvalue(name) or not name then return end
        local unit = frame.unit
        local isTotem = unit and BBP.IsTotemUnit(unit)
        if isTotem then
            -- Use first word (e.g., "Stoneclaw" from "Stoneclaw Totem")
            local firstWord = name:match("^[^%s%-]+")
            if firstWord then
                frame.name:SetText(firstWord)
            end
        else
            -- Use last word (e.g., "Guardian" from "Frostwolf Guardian")
            local lastWord = name:match("([^%s]+)$")
            frame.name:SetText(lastWord)
        end
    end
end

local offTanks = {}

local function IsGroupTank(unit)
	local role = UnitGroupRolesAssigned(unit)
	if not issecretvalue(role) and role == "TANK" then return true end
	if GetPartyAssignment("MAINTANK", unit) or GetPartyAssignment("MAINASSIST", unit) then return true end
	local tankAura = UnitHasEffectivelyTankAura(unit)
	return not issecretvalue(tankAura) and tankAura == true
end

local function GetGroupTanks()
	local tanks = {}
	local inRaid = IsInRaid()
	local unitPrefix = inRaid and "raid" or "party"
	local maxUnits = inRaid and MAX_RAID_MEMBERS or 4

	for i = 1, maxUnits do
		local unit = unitPrefix .. i
		if UnitExists(unit) and IsGroupTank(unit) then
			table.insert(tanks, unit)
		end

		local pet = unitPrefix .. "pet" .. i
		if UnitExists(pet) then
			table.insert(tanks, pet)
		end
	end

	if not inRaid and UnitExists("pet") then
		table.insert(tanks, "pet")
	end

	return tanks
end

function BBP.GetThreatColor(frame)
    if not frame or not frame.unit then return end
    if UnitPlayerControlled(frame.unit) then return end
    if UnitIsFriend(frame.unit, "player") then return end
    if UnitIsTapDenied(frame.unit) then
        frame.healthBar:SetStatusBarColor(0.9, 0.9, 0.9)
        return
    end
    if frame.isQuestNpc then return end

    local hideSolo = BetterBlizzPlatesDB.enemyColorThreatHideSolo and not IsInGroup()
    if hideSolo then return end
    local playerCombatOnly = BetterBlizzPlatesDB.enemyColorThreatCombatOnlyPlayer and not InCombatLockdown()
    if playerCombatOnly then return end
    local combatOnly = BetterBlizzPlatesDB.enemyColorThreatCombatOnly and not UnitAffectingCombat(frame.unit)
    if combatOnly then return end
    if BetterBlizzPlatesDB.threatColorRoleOnly then
        local roleKey = (BBP.isRoleTank and "threatColorRoleTank") or (BBP.isRoleHealer and "threatColorRoleHeal") or "threatColorRoleDps"
        if not BetterBlizzPlatesDB[roleKey] then return end
    end


    local threatStatus = UnitThreatSituation("player", frame.unit)
    local isTanking = threatStatus and threatStatus >= 2
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    local r, g, b

    if BBP.isRoleTank then
        if BetterBlizzPlatesDB.threatColorTankLosingOnly and threatStatus == 3 then
            return
        end
        -- Default color: no aggro
        r, g, b = unpack(BetterBlizzPlatesDB.tankNoAggroColorRGB)

        if isTanking then
            if threatStatus == 3 then
                if config.npcHealthbarColor then
                    return
                end
                -- Full threat (primary target, highest threat)
                r, g, b = unpack(BetterBlizzPlatesDB.tankFullAggroColorRGB)
            elseif threatStatus == 2 then
                -- Losing threat (primary target, but another unit has higher threat)
                r, g, b = unpack(BetterBlizzPlatesDB.tankLosingAggroColorRGB)
            end
        elseif threatStatus then
            -- Not tanking (status 0 or 1) — check if an offtank or a pet has full aggro
            local targetUnit = frame.unit.."target"
            if not UnitIsPlayer(targetUnit) then
                local otherThreatStatus = UnitThreatSituation(targetUnit, frame.unit)
                if otherThreatStatus and not issecretvalue(otherThreatStatus) and otherThreatStatus >= 2 then
                    r, g, b = unpack(BetterBlizzPlatesDB.tankOffTankAggroColorRGB)
                end
            else
                for _, unit in ipairs(offTanks) do
                    local otherThreatStatus = UnitThreatSituation(unit, frame.unit)
                    if otherThreatStatus and not issecretvalue(otherThreatStatus) and otherThreatStatus >= 2 then
                        r, g, b = unpack(BetterBlizzPlatesDB.tankOffTankAggroColorRGB)
                        break
                    end
                end
            end
        elseif config.npcHealthbarColor then
            return
        end
    else
        local isTargeted = false--UnitIsUnit(frame.unit.."target", "player") --bbp.ismidnight
        local hasAggro = isTanking-- or (threatStatus and threatStatus > 1)
        local gaining = threatStatus == 1
        if BetterBlizzPlatesDB.threatColorDpsGainingOnly and not hasAggro and not gaining then
            return
        end
        if config.npcHealthbarColor and not hasAggro and not gaining then
            if isTargeted then
                r, g, b = unpack(BetterBlizzPlatesDB.dpsOrHealTargetAggroColorRGB)
                frame.healthBar:SetStatusBarColor(r, g, b)
                return
            else
                return
            end
        end

        if hasAggro then
            r, g, b = unpack(BetterBlizzPlatesDB.dpsOrHealFullAggroColorRGB)
        elseif gaining then
            r, g, b = unpack(BetterBlizzPlatesDB.dpsOrHealGainingAggroColorRGB)
        elseif isTargeted then
            r, g, b = unpack(BetterBlizzPlatesDB.dpsOrHealTargetAggroColorRGB)
        else
            r, g, b = unpack(BetterBlizzPlatesDB.dpsOrHealNoAggroColorRGB)
        end
    end

    return r, g, b
end

--################################################################################################
-- Color NPCs
function BBP.ColorNpcHealthbar(frame)
    if not frame or not frame.unit then return end

    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)

    if (not BBP.isInPvE and not BetterBlizzPlatesDB.colorNPCEverywhere) or BBP.isInPvP
        or UnitIsPlayer(frame.unit) or not isEnemy(frame.unit) or not UnitCanAttack("player", frame.unit) then
        config.npcHealthbarColor = nil
        config.npcNameColor = nil
        return
    end

    if UnitIsTapDenied(frame.unit) then
        config.npcHealthbarColor = nil
        config.npcNameColor = nil
        frame.healthBar:SetStatusBarColor(0.9, 0.9, 0.9)
        return
    end

    local db = BetterBlizzPlatesDB
    local classification = UnitClassification(frame.unit)
    local caster = UnitHasPowerType(frame.unit, Enum.PowerType.Mana)

    if classification == "elite" then
        if UnitIsBossMob(frame.unit) or UnitEffectiveLevel(frame.unit) == -1 or UnitIsQuestBoss(frame.unit) then
            config.npcHealthbarColor = db.npcColorBoss
        elseif UnitIsLieutenant(frame.unit) then
            config.npcHealthbarColor = db.npcColorMiniboss
        elseif caster then
            config.npcHealthbarColor = db.npcColorCaster
        else
            config.npcHealthbarColor = db.npcColorMelee
        end
    elseif classification == "trivial" then
        if caster then
            config.npcHealthbarColor = db.npcColorCaster
        else
            config.npcHealthbarColor = db.npcColorTrivial
        end
    elseif classification == "minus" then
        if caster then
            config.npcHealthbarColor = db.npcColorCaster
        else
            config.npcHealthbarColor = db.npcColorMinus
        end
    elseif classification == "normal" then
        if caster then
            config.npcHealthbarColor = db.npcColorCaster
        else
            config.npcHealthbarColor = db.npcColorMelee
        end
    elseif classification == "rareelite" or classification == "rare" then
        config.npcHealthbarColor = db.npcColorRareElite
    elseif classification == "worldboss" then
        config.npcHealthbarColor = db.npcColorBoss
    else
        config.npcHealthbarColor = nil
        config.npcNameColor = nil
        return
    end

    local color = config.npcHealthbarColor
    local r,g,b,a = unpack(color)
    local neutralOutOfCombat = (config.colorNPCNeutralHpCombatOnly or config.colorNPCNeutralNameCombatOnly) and UnitReaction(frame.unit, "player") == 4 and not UnitAffectingCombat(frame.unit)

    if neutralOutOfCombat and config.colorNPCNeutralHpCombatOnly then
        config.npcHealthbarColor = nil
    elseif not frame.isQuestNpc then
        frame.healthBar:SetStatusBarColor(r, g, b, a)
    end

    if neutralOutOfCombat and config.colorNPCNeutralNameCombatOnly then
        config.npcNameColor = nil
    else
        config.npcNameColor = color
        if db.colorNPCName then
            frame.name:SetVertexColor(r, g, b)
        end
    end
end
-- frame.healthBar:SetStatusBarColor(config.npcHealthbarColor.r, config.npcHealthbarColor.g, config.npcHealthbarColor.b)
-- frame.name:SetVertexColor(config.npcHealthbarColor.r, config.npcHealthbarColor.g, config.npcHealthbarColor.b)

BBP.auraListNeedsUpdate = true
BBP.spellIdLookup = {}
BBP.auraNameLookup = {}

function BBP.UpdateAuraLookupTables()
    if not BBP.auraListNeedsUpdate then return end

    -- Clear existing lookup tables
    wipe(BBP.spellIdLookup)
    wipe(BBP.auraNameLookup)

    -- Populate new lookup tables
    for _, npc in ipairs(BetterBlizzPlatesDB.auraColorList) do
        if npc.id then
            -- If the aura has an ID, add it to spellIdLookup and skip the name
            BBP.spellIdLookup[npc.id] = {priority = npc.priority, color = npc.entryColors.text, onlyMine = npc.onlyMine}
        elseif npc.name then
            -- Only add to auraNameLookup if no ID is present
            local lowerCaseName = strlower(npc.name)
            BBP.auraNameLookup[lowerCaseName] = {priority = npc.priority, color = npc.entryColors.text, onlyMine = npc.onlyMine}
        end
    end

    BBP.auraListNeedsUpdate = false -- Reset the flag
end

function BBP.AuraColor(frame)
    if true then return end
    if not frame or not frame.unit then return end
    if frame.unit == "player" then return end
    -- Ensure the aura lookup tables are up-to-date
    BBP.UpdateAuraLookupTables()

    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    if BetterBlizzPlatesDB.auraColorPvEOnly and (BBP.isInPvP or UnitIsPlayer(frame.unit)) then
        if config.auraColorRGB then
            config.auraColorRGB = nil
            BBP.CompactUnitFrame_UpdateHealthColor(frame)
        end
        return
    end
    local highestPriority = 0
    local auraColor = nil

    local function ProcessAura(name, icon, count, dispelType, duration, expirationTime, source, isStealable, nameplateShowPersonal, spellId, canApplyAura, isBossDebuff, castByPlayer, nameplateShowAll, timeMod)
        -- Check by spellId first
        local spellInfo = BBP.spellIdLookup[spellId]

        -- If no spellId is found, fall back to checking by name
        if not spellInfo and name then
            spellInfo = BBP.auraNameLookup[strlower(name)]
        end

        -- If we found a valid spellInfo and it has a higher priority, apply the color
        if spellInfo and spellInfo.priority > highestPriority then
            -- Check if onlyMine is set, and ensure the aura was cast by the player if required
            if spellInfo.onlyMine and source ~= "player" then
                config.auraColorRGB = nil
            else
                highestPriority = spellInfo.priority
                auraColor = spellInfo.color
            end
        end

        return highestPriority >= 10
    end

    AuraUtil.ForEachAura(frame.unit, "HELPFUL", nil, ProcessAura)
    AuraUtil.ForEachAura(frame.unit, "HARMFUL", nil, ProcessAura)

    -- Set the vertex color based on the highest priority aura color
    if auraColor then
        config.auraColorRGB = auraColor
        frame.healthBar:SetStatusBarColor(config.auraColorRGB.r, config.auraColorRGB.g, config.auraColorRGB.b, config.auraColorRGB.a)
        if (config.focusTargetIndicator and config.focusTargetIndicatorColorNameplate and UnitIsUnit(frame.unit, "focus"))  then
            frame.healthBar:SetStatusBarColor(unpack(config.focusTargetIndicatorColorNameplateRGB))
        end
        if (config.targetIndicator and config.targetIndicatorColorNameplate and UnitIsUnit(frame.unit, "target")) then
            frame.healthBar:SetStatusBarColor(unpack(config.targetIndicatorColorNameplateRGB))
        end
    else
        config.auraColorRGB = nil
        BBP.CompactUnitFrame_UpdateHealthColor(frame)
    end
end

local UnitAuraEventFrame = nil
local function UnitAuraColorEvent(self, event, unit, unitAuraUpdateInfo)
    if unit:find("nameplate") then
        local nameplate, frame = BBP.GetSafeNameplate(unit)
        if not frame then return end
        local db = BetterBlizzPlatesDB
        if db.auraColor then
            BBP.AuraColor(frame)
            BBP.FollowHealthName(frame)
        end
        if BBP.isInBg then
            if db.bgIndicator or db.classIndicator then
                if unitAuraUpdateInfo then
                    local foundID
                    if unitAuraUpdateInfo.addedAuras then
                        for _, aura in ipairs(unitAuraUpdateInfo.addedAuras) do
                            if BBP.BgIndicatorColors[aura.spellId] then
                                foundID = aura.spellId
                            end
                        end
                    end

                    if unitAuraUpdateInfo.updatedAuraInstanceIDs then
                        for _, auraInstanceID in ipairs(unitAuraUpdateInfo.updatedAuraInstanceIDs) do
                            local auraInfo = C_UnitAuras.GetAuraDataByAuraInstanceID(unit, auraInstanceID)
                            if auraInfo and auraInfo.spellId then
                                if BBP.BgIndicatorColors[auraInfo.spellId] then
                                    foundID = auraInfo.spellId
                                end
                            end
                        end
                    end

                    if unitAuraUpdateInfo.removedAuraInstanceIDs then
                        for _, auraInstanceID in ipairs(unitAuraUpdateInfo.removedAuraInstanceIDs) do
                            local auraInfo = C_UnitAuras.GetAuraDataByAuraInstanceID(unit, auraInstanceID)
                            if auraInfo and auraInfo.spellId then
                                if BBP.BgIndicatorColors[auraInfo.spellId] then
                                    foundID = 0
                                end
                            end
                        end
                    end

                    if foundID then
                        if db.bgIndicator then
                            BBP.BgIndicator(frame, foundID)
                        end
                        if db.classIndicator then
                            BBP.ClassIndicator(frame, foundID)
                        end
                    end
                end
            end
        end
    end
end

function BBP.CreateUnitAuraEventFrame()
    -- if UnitAuraEventFrame then
    --     return
    -- end
    -- UnitAuraEventFrame = CreateFrame("Frame")
    -- UnitAuraEventFrame:SetScript("OnEvent", UnitAuraColorEvent)
    -- UnitAuraEventFrame:RegisterEvent("UNIT_AURA")
end

-- can run before a nameplate is fetched so needs updated info
hooksecurefunc("CompactUnitFrame_UpdateHealthColor", function(frame)
    if issecretvalue(frame) then return end
    if not frame.unit or not frame.unit:find("nameplate") then return end
    if frame:IsForbidden() then return end

    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    --local info = frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)
    frame.BetterBlizzPlates.unitInfo = BBP.GetNameplateUnitInfo(frame)
    local info = frame.BetterBlizzPlates.unitInfo
    if not info then return end

    if not config.updateHealthColorInitialized or BBP.needsUpdate then
        config.castBarEmphasisHealthbarColor = BetterBlizzPlatesDB.castBarEmphasisHealthbarColor
        config.classColorPersonalNameplate = BetterBlizzPlatesDB.classColorPersonalNameplate
        config.targetIndicatorColorNameplate = BetterBlizzPlatesDB.targetIndicatorColorNameplate
        config.enemyHealthBarColorNpcOnly = BetterBlizzPlatesDB.enemyHealthBarColorNpcOnly
        config.enemyNeutralHealthBarColorRGB = BetterBlizzPlatesDB.enemyNeutralHealthBarColorRGB or {1, 0, 0}
        config.enemyHealthBarColorRGB = BetterBlizzPlatesDB.enemyHealthBarColorRGB or {1, 0, 0}
        config.friendlyHealthBarColorRGB = BetterBlizzPlatesDB.friendlyHealthBarColorRGB or {96/255, 96/255, 1}
        config.focusTargetIndicatorColorNameplate = BetterBlizzPlatesDB.focusTargetIndicatorColorNameplate
        config.focusTargetIndicatorColorNameplateRGB = BetterBlizzPlatesDB.focusTargetIndicatorColorNameplateRGB
        config.focusTargetIndicator = BetterBlizzPlatesDB.focusTargetIndicator
        config.targetIndicatorColorNameplateRGB = BetterBlizzPlatesDB.targetIndicatorColorNameplateRGB
        --config.totemIndicatorColorHealthBar = BetterBlizzPlatesDB.totemIndicatorColorHealthBar
        --config.totemIndicatorColorName = BetterBlizzPlatesDB.totemIndicatorColorName
        config.colorNPC = BetterBlizzPlatesDB.colorNPC
        config.personalNpTRP3Color = BetterBlizzPlatesDB.personalNpTRP3Color

        config.updateHealthColorInitialized = true
    end

    ClassColorPlayerNameplate(frame)

    if config.friendlyHealthBarColor or config.enemyHealthBarColor then
        ColorNameplateByReaction(frame)
    end

    if config.colorNPC then--and config.npcHealthbarColor then --bodify need npc check here since it can run before np added
        --frame.healthBar:SetStatusBarColor(config.npcHealthbarColor.r, config.npcHealthbarColor.g, config.npcHealthbarColor.b)
        BBP.ColorNpcHealthbar(frame)
    end

    if ( BetterBlizzPlatesDB.enemyColorThreat and (BBP.isInPvE or BBP.isInAV or (BetterBlizzPlatesDB.threatColorAlwaysOn and not BBP.isInPvP)) ) then
        BBP.ColorThreat(frame)
    end

    if config.auraColor and config.auraColorRGB then
        BBP.AuraColor(frame)
        --frame.healthBar:SetStatusBarColor(config.auraColorRGB.r, config.auraColorRGB.g, config.auraColorRGB.b)
    end

    if (config.focusTargetIndicator and config.focusTargetIndicatorColorNameplate and info.isFocus) or config.focusTargetIndicatorTestMode then
        frame.healthBar:SetStatusBarColor(unpack(config.focusTargetIndicatorColorNameplateRGB))--mby replace info.isFocus with unit call bodify
        --BBP.FocusTargetIndicator(frame)
    end

    if (config.targetIndicator and config.targetIndicatorColorNameplate and info.isTarget) or config.targetIndicatorTestMode then
        frame.healthBar:SetStatusBarColor(unpack(config.targetIndicatorColorNameplateRGB))
    end

    if frame.isQuestNpc and not UnitIsTapDenied(frame.unit) then
        frame.healthBar:SetStatusBarColor(unpack(frame.isQuestNpc))
    end

    if config.executeIndicatorInRangeColor and frame.executeIndicatorInRange then
        frame.healthBar:SetStatusBarColor(unpack(config.executeIndicatorInRangeColorRGB))
        frame.needsRecolor = true
    end

    if config.castBarEmphasisHealthbarColor then
        if frame.emphasizedCast then
            local isCasting = UnitCastingInfo(frame.unit) or UnitChannelInfo(frame.unit)
            if isCasting then
                frame.healthBar:SetStatusBarColor(frame.emphasizedCast.entryColors.text.r, frame.emphasizedCast.entryColors.text.g, frame.emphasizedCast.entryColors.text.b)
            end
        end
    end

    if config.totemIndicator and info.isNpc then
        local totemColor = config.totemColorRGB
        if totemColor then
            local isEnemyOk = not config.totemIndicatorEnemyOnly or not info.isFriend
            if isEnemyOk and config.totemIndicatorColorHealthBar then
                if config.totemUninterruptible == nil
                    or not BBP.PaintTotemHealthbarFromBoolean(frame, config.totemUninterruptible, unpack(totemColor)) then
                    frame.healthBar:SetStatusBarColor(unpack(totemColor))
                end
            end
        end
    end

    if frame.mainPetColor then
        frame.healthBar:SetStatusBarColor(unpack(frame.mainPetColor))
    end

    if frame.mainHealerColor then
        frame.healthBar:SetStatusBarColor(unpack(frame.mainHealerColor))
    end
    BBP.FollowHealthName(frame)
end)


-- Copy of blizzards update health color function
function BBP.CompactUnitFrame_UpdateHealthColor(frame, exitLoop)
    if not frame or not frame.unit then return end
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    --local info = frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)
    frame.BetterBlizzPlates.unitInfo = BBP.GetNameplateUnitInfo(frame)
    local info = frame.BetterBlizzPlates.unitInfo
    if not info then return end

    if not config.updateHealthColorInitialized or BBP.needsUpdate then
        config.castBarEmphasisHealthbarColor = BetterBlizzPlatesDB.castBarEmphasisHealthbarColor
        config.classColorPersonalNameplate = BetterBlizzPlatesDB.classColorPersonalNameplate
        config.targetIndicatorColorNameplate = BetterBlizzPlatesDB.targetIndicatorColorNameplate
        config.enemyHealthBarColorNpcOnly = BetterBlizzPlatesDB.enemyHealthBarColorNpcOnly
        config.enemyNeutralHealthBarColorRGB = BetterBlizzPlatesDB.enemyNeutralHealthBarColorRGB or {1, 1, 0}
        config.enemyHealthBarColorRGB = BetterBlizzPlatesDB.enemyHealthBarColorRGB or {1, 0, 0}
        config.friendlyHealthBarColorRGB = BetterBlizzPlatesDB.friendlyHealthBarColorRGB or {96/255, 96/255, 1}
        config.focusTargetIndicatorColorNameplateRGB = BetterBlizzPlatesDB.focusTargetIndicatorColorNameplateRGB
        config.focusTargetIndicator = BetterBlizzPlatesDB.focusTargetIndicator
        config.targetIndicatorColorNameplateRGB = BetterBlizzPlatesDB.targetIndicatorColorNameplateRGB
        config.totemIndicatorColorHealthBar = BetterBlizzPlatesDB.totemIndicatorColorHealthBar
        config.totemIndicatorColorName = BetterBlizzPlatesDB.totemIndicatorColorName
        config.totemIndicatorColorNameOthers = BetterBlizzPlatesDB.totemIndicatorColorNameOthers
        config.colorNPC = BetterBlizzPlatesDB.colorNPC
        config.personalNpTRP3Color = BetterBlizzPlatesDB.personalNpTRP3Color

        config.updateHealthColorInitialized = true
    end

	local r, g, b;
	local unitIsConnected = UnitIsConnected(frame.unit);
	local unitIsDead = unitIsConnected and UnitIsDead(frame.unit);
	local unitIsPlayer = UnitIsPlayer(frame.unit) or UnitIsPlayer(frame.displayedUnit);

	if ( not unitIsConnected or (unitIsDead and not unitIsPlayer) ) then
		--Color it gray
		r, g, b = 0.5, 0.5, 0.5;
	else
		if ( frame.optionTable.healthBarColorOverride ) then
			local healthBarColorOverride = frame.optionTable.healthBarColorOverride;
			r, g, b = healthBarColorOverride.r, healthBarColorOverride.g, healthBarColorOverride.b;
		else
			--Try to color it by class.
			local class = UnitClassBase(frame.unit);
			local classColor = class and C_ClassColor.GetClassColor(class)
			--debug
			local useClassColors = CompactUnitFrame_GetOptionUseClassColors(frame, frame.optionTable);
			if ( (frame.optionTable.allowClassColorsForNPCs or UnitIsPlayer(frame.unit) or UnitTreatAsPlayerForDisplay(frame.unit)) and classColor and useClassColors ) then
				-- Use class colors for players if class color option is turned on
				r, g, b = classColor.r, classColor.g, classColor.b;
			elseif ( UnitIsTapDenied(frame.unit) ) then
				-- Use grey if not a player and can't get tap on unit
				r, g, b = 0.9, 0.9, 0.9;
			elseif ( frame.optionTable.colorHealthBySelection ) then
				-- Use color based on the type of unit (neutral, etc.)
				if ( frame.optionTable.considerSelectionInCombatAsHostile and CompactUnitFrame_IsOnThreatListWithPlayer(frame.displayedUnit) and not UnitIsFriend("player", frame.unit) ) then
					r, g, b = 1.0, 0.0, 0.0;
				elseif ( frame.optionTable.brightenFriendlyPlayerHealth and UnitIsHumanPlayer(frame.displayedUnit) and UnitIsFriend("player", frame.displayedUnit) ) then
					-- We don't want to use the selection color for friendly player nameplates because
					-- it doesn't show player health clearly enough.
					r, g, b = 0.667, 0.667, 1.0;
				else
					r, g, b = UnitSelectionColor(frame.unit, frame.optionTable.colorHealthWithExtendedColors);
				end
			elseif ( UnitIsFriend("player", frame.unit) ) then
				r, g, b = 0.0, 1.0, 0.0;
			else
				r, g, b = 1.0, 0.0, 0.0;
			end
		end
	end

	--local oldR, oldG, oldB = frame.healthBar:GetStatusBarColor();
	--if ( r ~= oldR or g ~= oldG or b ~= oldB ) then -- now secret
		frame.healthBar:SetStatusBarColor(r, g, b);

		if (frame.optionTable.colorHealthWithExtendedColors) then
			frame.selectionHighlight:SetVertexColor(r, g, b);
		else
			frame.selectionHighlight:SetVertexColor(1, 1, 1);
		end
	--end

    -- if frame.background then
	-- 	frame.background:SetVertexColor(CompactUnitFrame_GetOptionCustomHealthBarColorBG(frame):GetRGB());
	-- end

    ClassColorPlayerNameplate(frame)

    if config.friendlyHealthBarColor or config.enemyHealthBarColor then
        if not exitLoop then
            ColorNameplateByReaction(frame)
        end
    end

    if config.colorNPC then
        BBP.ColorNpcHealthbar(frame)
    end

    if ( BetterBlizzPlatesDB.enemyColorThreat and (BBP.isInPvE or BBP.isInAV or (BetterBlizzPlatesDB.threatColorAlwaysOn and not BBP.isInPvP)) ) then
        BBP.ColorThreat(frame)
    end

    if (config.focusTargetIndicator and config.focusTargetIndicatorColorNameplate and info.isFocus) or config.focusTargetIndicatorTestMode then
        frame.healthBar:SetStatusBarColor(unpack(config.focusTargetIndicatorColorNameplateRGB))
        --BBP.FocusTargetIndicator(frame)
    end

    -- if config.auraColor and config.auraColorRGB then --bodify
    --     frame.healthBar:SetStatusBarColor(config.auraColorRGB.r, config.auraColorRGB.g, config.auraColorRGB.b, config.auraColorRGB.a)
    -- end

    if (config.targetIndicator and config.targetIndicatorColorNameplate and info.isTarget) or config.targetIndicatorTestMode then
        frame.healthBar:SetStatusBarColor(unpack(config.targetIndicatorColorNameplateRGB))
    end

    if frame.isQuestNpc and not UnitIsTapDenied(frame.unit) then
        frame.healthBar:SetStatusBarColor(unpack(frame.isQuestNpc))
    end

    if config.castBarEmphasisHealthbarColor then
        if frame.emphasizedCast then
            local isCasting = UnitCastingInfo(frame.unit) or UnitChannelInfo(frame.unit)
            if isCasting then
                frame.healthBar:SetStatusBarColor(frame.emphasizedCast.entryColors.text.r, frame.emphasizedCast.entryColors.text.g, frame.emphasizedCast.entryColors.text.b)
            end
        end
    end

    if config.totemIndicator and info.isNpc then
        local totemColor = config.totemColorRGB
        if totemColor then
            local isEnemyOk = not config.totemIndicatorEnemyOnly or not info.isFriend
            if isEnemyOk then
                local uninterruptible = config.totemUninterruptible
                local colorName = config.totemIsImportant and config.totemIndicatorColorName or config.totemIndicatorColorNameOthers
                if config.totemIndicatorColorHealthBar then
                    if uninterruptible == nil
                        or not BBP.PaintTotemHealthbarFromBoolean(frame, uninterruptible, unpack(totemColor)) then
                        frame.healthBar:SetStatusBarColor(unpack(totemColor))
                    end
                end
                if colorName then
                    if uninterruptible == nil
                        or not BBP.PaintTotemNameFromBoolean(frame, uninterruptible, unpack(totemColor)) then
                        frame.name:SetVertexColor(unpack(totemColor))
                    end
                end
            end
        end
    end
    BBP.FollowHealthName(frame)
end

-- function BBP.ColorPRD()
--     local frame = PersonalResourceDisplayFrame and PersonalResourceDisplayFrame.HealthBarsContainer
--     if not frame then return end
--     _, playerClass = UnitClass("player")

--     local function ColorPRD()
--         if BetterBlizzPlatesDB.personalNpTRP3Color then
--             local r,g,b = GetRPNameColor("player")
--             if r then
--                 frame.healthBar:SetStatusBarColor(r, g, b)
--             elseif BetterBlizzPlatesDB.classColorPersonalNameplate then
--                 frame.healthBar:SetStatusBarColor(playerClassColor.r, playerClassColor.g, playerClassColor.b)
--             end
--         elseif BetterBlizzPlatesDB.classColorPersonalNameplate then
--             frame.healthBar:SetStatusBarColor(playerClassColor.r, playerClassColor.g, playerClassColor.b)
--         else
--             frame.healthBar:SetStatusBarColor(0, 1, 0)
--         end
--     end

--     ColorPRD()

--     if not BBP.prdColorHook then
--         hooksecurefunc(frame.healthBar, "SetStatusBarColor", function(self)
--             if self.changingColor then return end
--             self.changingColor = true
--             ColorPRD()
--             self.changingColor = nil
--         end)
--         BBP.prdColorHook = true
--     end
-- end

-- function BBP.ResizePRD()
--     local frame = PersonalResourceDisplayFrame
--     if not frame then return end
--     frame:SetWidth(BetterBlizzPlatesDB.nameplateSelfWidth or 200)
--     frame.PowerBar:SetWidth(BetterBlizzPlatesDB.nameplateSelfWidth or 200)
--     frame.AlternatePowerBar:SetWidth(BetterBlizzPlatesDB.nameplateSelfWidth or 200)
--     if not BetterBlizzPlatesDB.changeHealthbarHeight then return end
--     frame.HealthBarsContainer:SetHeight(BetterBlizzPlatesDB.hpHeightSelf or 11)
--     frame.PowerBar:SetHeight(BetterBlizzPlatesDB.hpHeightSelfMana or 11)
--     frame.AlternatePowerBar:SetHeight(BetterBlizzPlatesDB.hpHeightSelfMana or 11)
-- end

local function NameplateShadowAndMouseoverHighlight(frame)
    local showShadow = BetterBlizzPlatesDB.showNameplateShadow
    local highlightOnMouseover = BetterBlizzPlatesDB.highlightNpShadowOnMouseover

    if not showShadow and not highlightOnMouseover then
        return
    end

    local onlyShowHighlight = BetterBlizzPlatesDB.onlyShowHighlightedNpShadow
    local keepTargetHighlighted = BetterBlizzPlatesDB.keepNpShadowTargetHighlighted
    local healthVisible = frame.HealthBarsContainer.alphaZero ~= true and frame.HealthBarsContainer.healthBar:IsShown()-- and frame.healthBar:GetWidth() > 5
    local classColorShadow = BetterBlizzPlatesDB.showNameplateShadowClassColor and UnitIsPlayer(frame.unit)
    local r,g,b,a
    if classColorShadow then
        local class = UnitClassBase(frame.unit)
        local classColor = C_ClassColor.GetClassColor(class)
        if classColor then
            r,g,b = classColor.r, classColor.g, classColor.b
        else
            r,g,b,a = unpack(BetterBlizzPlatesDB.nameplateShadowRGB)
        end
    else
        r,g,b,a = unpack(BetterBlizzPlatesDB.nameplateShadowRGB)
    end
    local hlR,hlG,hlB,hlA = unpack(BetterBlizzPlatesDB.nameplateShadowHighlightRGB)
    local shadowAlpha = (not healthVisible and 0) or onlyShowHighlight and 0 or a
    local onlyOnTarget = BetterBlizzPlatesDB.showNameplateShadowOnlyTarget

    -- Create the highlight texture directly on the frame if it doesn't exist
    if not frame.BBPmouseoverTex then
        frame.BBPmouseoverTex = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
        frame.BBPmouseoverTex:SetAtlas("AdventureMap-textlabelglow")
        frame.BBPmouseoverTex:SetPoint("CENTER", frame.HealthBarsContainer, "CENTER", 0, 0)
        frame.BBPmouseoverTex:SetDesaturated(true)

        -- frame.BBPmouseoverTex:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", -6, 9)
        -- frame.BBPmouseoverTex:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", 6, -9)

        hooksecurefunc(frame.BBPmouseoverTex, "SetVertexColor", function(self)
            if frame.unit and UnitIsUnit(frame.unit, "player") then
                self:SetAlpha(0)
            end
        end)

        -- frame.healthBar:HookScript("OnHide", function(self)
        --     if self:IsForbidden() then return end
        --     if frame.BBPmouseoverTex then
        --         frame.BBPmouseoverTex:SetAlpha(0)
        --     end
        -- end)
    end

    frame.BBPmouseoverTex:ClearAllPoints()

    local isFriendly = frame.unit and not UnitCanAttack("player", frame.unit)
    local nameplateWidth = isFriendly and BetterBlizzPlatesDB.nameplateFriendlyWidth or BetterBlizzPlatesDB.nameplateEnemyWidth
    nameplateWidth = nameplateWidth or 110
    local horizontalOffset = math.floor((nameplateWidth * 0.065) + 0.5)
    local verticalOffset = 10

    frame.BBPmouseoverTex:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", -horizontalOffset, verticalOffset)
    frame.BBPmouseoverTex:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", horizontalOffset, -verticalOffset)

    if onlyOnTarget then
        if UnitIsUnit("target", frame.unit) then
            if keepTargetHighlighted and healthVisible then
                frame.BBPmouseoverTex:SetVertexColor(hlR, hlG, hlB, hlA)
            else
                frame.BBPmouseoverTex:SetVertexColor(r, g, b, shadowAlpha)
            end
        else
            frame.BBPmouseoverTex:SetVertexColor(0, 0, 0, 0)
        end
    else
        if keepTargetHighlighted and UnitIsUnit("target", frame.unit) and healthVisible then
            frame.BBPmouseoverTex:SetVertexColor(hlR, hlG, hlB, hlA)
        else
            frame.BBPmouseoverTex:SetVertexColor(r, g, b, shadowAlpha)
        end
    end
end
BBP.NameplateShadowAndMouseoverHighlight = NameplateShadowAndMouseoverHighlight


local periodicCheckTimer
local function StartPeriodicCheck()
    if periodicCheckTimer then return end

    periodicCheckTimer = C_Timer.NewTicker(0.1, function()
        if not UnitExists("mouseover") then
            local onlyShowHighlight = BetterBlizzPlatesDB.onlyShowHighlightedNpShadow

            for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
                local frame = nameplate.UnitFrame
                if frame and frame.BBPmouseoverTex then
                    local healthVisible = frame.HealthBarsContainer.alphaZero ~= true and frame.HealthBarsContainer.healthBar:IsShown()-- and frame.healthBar:GetWidth() > 5
                    local classColorShadow = BetterBlizzPlatesDB.showNameplateShadowClassColor and UnitIsPlayer(frame.unit)
                    local r,g,b,a
                    if classColorShadow then
                        local class = UnitClassBase(frame.unit)
                        local classColor = C_ClassColor.GetClassColor(class)
                        if classColor then
                            r,g,b = classColor.r, classColor.g, classColor.b
                        else
                            r,g,b,a = unpack(BetterBlizzPlatesDB.nameplateShadowRGB)
                        end
                    else
                        r,g,b,a = unpack(BetterBlizzPlatesDB.nameplateShadowRGB)
                    end
                    local hlR,hlG,hlB,hlA = unpack(BetterBlizzPlatesDB.nameplateShadowHighlightRGB)
                    local shadowAlpha = (not healthVisible and 0) or onlyShowHighlight and 0 or a
                    local onlyOnTarget = BetterBlizzPlatesDB.showNameplateShadowOnlyTarget
                    if BetterBlizzPlatesDB.keepNpShadowTargetHighlighted and UnitIsUnit("target", frame.unit) and healthVisible then
                        frame.BBPmouseoverTex:SetVertexColor(hlR, hlG, hlB, hlA)
                    else
                        if onlyOnTarget and not UnitIsUnit(frame.unit, "target") then
                            frame.BBPmouseoverTex:SetVertexColor(r, g, b, 0)
                        else
                            frame.BBPmouseoverTex:SetVertexColor(r, g, b, shadowAlpha)
                        end
                    end
                end
            end
            periodicCheckTimer:Cancel()
            periodicCheckTimer = nil
        end
    end)
end

local function EnableMouseoverChecker()
    if BBP.mouseoverChecker then return end
    if BetterBlizzPlatesDB.showNameplateShadow or BetterBlizzPlatesDB.highlightNpShadowOnMouseover then
        BBP.mouseoverChecker = true
        local checkMouseoverFrame = CreateFrame("Frame")
        checkMouseoverFrame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
        checkMouseoverFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
        checkMouseoverFrame:SetScript("OnEvent", function(_, event)
            local nameplate, moFrame = BBP.GetSafeNameplate("mouseover")

            for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
                local frame = nameplate.UnitFrame
                if frame and frame.BBPmouseoverTex then
                    local isMouseover = UnitIsUnit(frame.unit, "mouseover") and BetterBlizzPlatesDB.highlightNpShadowOnMouseover
                    local isTarget = UnitIsUnit(frame.unit, "target")
                    local healthVisible = frame.HealthBarsContainer.alphaZero ~= true and frame.HealthBarsContainer.healthBar:IsShown()-- and frame.healthBar:IsShown() and frame.healthBar:GetWidth() > 5
                    local onlyOnTarget = BetterBlizzPlatesDB.showNameplateShadowOnlyTarget
                    local classColorShadow = BetterBlizzPlatesDB.showNameplateShadowClassColor and UnitIsPlayer(frame.unit)
                    local r,g,b,a
                    if classColorShadow then
                        local class = UnitClassBase(frame.unit)
                        local classColor = C_ClassColor.GetClassColor(class)
                        if classColor then
                            r,g,b = classColor.r, classColor.g, classColor.b
                        else
                            r,g,b,a = unpack(BetterBlizzPlatesDB.nameplateShadowRGB)
                        end
                    else
                        r,g,b,a = unpack(BetterBlizzPlatesDB.nameplateShadowRGB)
                    end

                    local hlR,hlG,hlB,hlA = unpack(BetterBlizzPlatesDB.nameplateShadowHighlightRGB)

                    if (isMouseover or (isTarget and BetterBlizzPlatesDB.keepNpShadowTargetHighlighted)) and healthVisible then
                        frame.BBPmouseoverTex:SetVertexColor(hlR, hlG, hlB, hlA)
                    else
                        if onlyOnTarget and not UnitIsUnit(frame.unit, "target") then
                            frame.BBPmouseoverTex:SetVertexColor(0, 0, 0, 0)
                        else
                            local onlyShowHighlight = BetterBlizzPlatesDB.onlyShowHighlightedNpShadow
                            local shadowAlpha = (not healthVisible and 0) or onlyShowHighlight and 0 or a
                            frame.BBPmouseoverTex:SetVertexColor(r, g, b, shadowAlpha)
                        end
                    end
                end
            end

            -- Start periodic check to detect when the unit no longer exists (event does not trigger when it goes to nil)
            if moFrame then
                StartPeriodicCheck()
            end
        end)
    end
end


local function GuildNameText(guildName)
    if BetterBlizzPlatesDB.guildNameNoBrackets then return guildName end
    return "<"..guildName..">"
end

local function ShowGuildName(frame, unit)
    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo
    if not config.guildNameInitialized or BBP.needsUpdate then
        local db = BetterBlizzPlatesDB
        config.guildNamesFriendly = db.guildNamesFriendly
        config.guildNamesEnemy = db.guildNamesEnemy
        config.guildNameColor = db.guildNameColor
        config.guildNameColorRGB = db.guildNameColorRGB
        config.guildNameScale = db.guildNameScale
        config.guildNameEnemyColor = db.guildNameEnemyColor
        config.guildNameEnemyColorRGB = db.guildNameEnemyColorRGB
        config.guildNameEnemyScale = db.guildNameEnemyScale
        config.guildNameOutline = db.guildNameOutline == "NONE" and "" or db.guildNameOutline
        config.guildNameUnderName = db.guildNameUnderName
        config.guildNameUnderNameNoMove = db.guildNameUnderNameNoMove
        config.guildNameInitialized = true
    end
    local isFriendly = info.isFriend or (config.personalBarTweaks and info.isSelf)
    local showGuild
    if isFriendly then
        showGuild = config.guildNamesFriendly
    else
        showGuild = config.guildNamesEnemy and info.isPlayer and not info.isSelf
    end
    if not (config.showGuildNames and showGuild) then
        if frame.guildName then BBP.HideUnderText(frame, "guild") end
        return
    end
    if not frame.guildName then
        frame.guildName = frame:CreateFontString(nil, "BACKGROUND", "SystemFont_NamePlateFixed")
        frame.guildName:SetSmoothScaling(true)
        local db = BetterBlizzPlatesDB
        if db.useCustomFont then
            BBP.SetNameFontBasedOnOption(frame.guildName, 9, (db.useCustomFont and db.enableCustomFontOutline) and db.customFontOutline or "")
        else
            local font, size, outline = frame.name:GetFont()
            BBP.SetTextFont(frame.guildName, font, 9, outline)
        end
        frame.guildName:SetIgnoreParentScale(true)
    end

    local guildName = GetGuildInfo(unit)
    local nameText = frame.name:GetText()
    if issecretvalue(guildName) or not guildName or frame.nameHidden or issecretvalue(nameText) or nameText == "" then
        BBP.HideUnderText(frame, "guild")
        return
    end
    if BBP.needsUpdate or frame.guildNameOutline ~= config.guildNameOutline then
        local font, size, outline = frame.name:GetFont()
        BBP.SetTextFont(frame.guildName, font, 9, EnsureFontFlags(config.guildNameOutline or outline))
        frame.guildNameOutline = config.guildNameOutline
    end
    frame.guildName:SetText(GuildNameText(guildName))
    if (isFriendly and config.guildNameColor) or (not isFriendly and config.guildNameEnemyColor) then
        frame.guildName:SetTextColor(unpack(isFriendly and config.guildNameColorRGB or config.guildNameEnemyColorRGB))
    else
        frame.guildName:SetTextColor(frame.name:GetTextColor())
    end
    local scale = (isFriendly and config.guildNameScale or config.guildNameEnemyScale) or 1
    frame.guildName:SetIgnoreParentScale(false)
    frame.guildName:SetScale(scale)
    frame.guildName:SetIgnoreParentScale(true)
    local shift = config.guildNameUnderName and not config.guildNameUnderNameNoMove and 9 * scale / (frame.name.bbpNameScale or 1) or 0
    BBP.PlaceUnderText(frame, "guild", BBP.GetLevelSpanAnchor(frame, "BOTTOM"), config.guildNameUnderName, frame.HealthBarsContainer.alphaZero == true, shift)
end

function BBP.NameplateTargetAlpha(frame)
    local config = frame.BetterBlizzPlates.config

    if frame.fadedNpc then
        return
    end

    if not config.npTargetAlphaInit or BBP.needsUpdate then
        config.enableNpNonTargetAlphaTargetOnly = BetterBlizzPlatesDB.enableNpNonTargetAlphaTargetOnly
        config.nameplateNonTargetAlpha = BetterBlizzPlatesDB.nameplateNonTargetAlpha
        config.enableNpNonFocusAlpha = BetterBlizzPlatesDB.enableNpNonFocusAlpha
        config.enableNpNonTargetAlphaFullAlphaCasting = BetterBlizzPlatesDB.enableNpNonTargetAlphaFullAlphaCasting

        config.npTargetAlphaInit = true
    end

    local unit = frame.unit
    local isPlayer = false--UnitIsUnit(unit, "player")
    local isTarget = UnitIsUnit(unit, "target")
    local isFocus = UnitIsUnit(unit, "focus")

    local isCasting = config.enableNpNonTargetAlphaFullAlphaCasting and (UnitCastingInfo(unit) or UnitChannelInfo(unit))

    if isCasting then
        frame:SetAlpha(1)
        return
    end

    if isPlayer or isTarget or (isFocus and config.enableNpNonFocusAlpha) then
        frame:SetAlpha(1)
        return
    end

    if config.enableNpNonTargetAlphaTargetOnly and UnitExists("target") then
        frame:SetAlpha(config.nameplateNonTargetAlpha)
    elseif not config.enableNpNonTargetAlphaTargetOnly then
        frame:SetAlpha(config.nameplateNonTargetAlpha)
    else
        frame:SetAlpha(1)
    end
end

function BBP.ToggleNpNonTargetAlphaHook()
    if not BetterBlizzPlatesDB.enableNpNonTargetAlpha or BBP.enableNpNonTargetAlpha then return end
    BBP.enableNpNonTargetAlpha = true

    hooksecurefunc("CompactUnitFrame_UpdateCenterStatusIcon", function(frame)
        if issecretvalue(frame) then return end
        if not frame.unit or not frame.unit:find("nameplate") then return end
        if frame:IsForbidden() then return end
        if not BetterBlizzPlatesDB.enableNpNonTargetAlpha then return end
        if not frame.BetterBlizzPlates or not frame.BetterBlizzPlates.config then return end

        BBP.NameplateTargetAlpha(frame)
    end)
end

--################################################################################################
-- Apply raidmarker change
function BBP.ApplyRaidmarkerChanges(frame)
    local config = frame.BetterBlizzPlates.config

    if not config.raidmarkInitialized or BBP.needsUpdate then
        config.raidmarkIndicatorAnchor = BetterBlizzPlatesDB.raidmarkIndicatorAnchor or "TOP"
        config.raidmarkIndicatorXPos = BetterBlizzPlatesDB.raidmarkIndicatorXPos
        config.raidmarkIndicatorYPos = BetterBlizzPlatesDB.raidmarkIndicatorYPos
        config.raidmarkIndicatorScale = BetterBlizzPlatesDB.raidmarkIndicatorScale
        config.raidmarkIndicatorRaiseStrata = BetterBlizzPlatesDB.raidmarkIndicatorRaiseStrata
        config.raidmarkIndicatorFullAlpha = BetterBlizzPlatesDB.raidmarkIndicatorFullAlpha
        config.raidmarkInitialized = true
    end

    if config.raidmarkIndicator then

        local shouldMove = not BetterBlizzPlatesDB.raidmarkerPvPOnly or BBP.isInPvP

        if shouldMove then
            if config.raidmarkIndicatorAnchor == "TOP" then
                frame.RaidTargetFrame.RaidTargetIcon:ClearAllPoints()
                frame.RaidTargetFrame.RaidTargetIcon:SetPoint("BOTTOM", frame.name, config.raidmarkIndicatorAnchor, config.raidmarkIndicatorXPos, config.raidmarkIndicatorYPos)
            else
                local hbcHeight = frame.HealthBarsContainer:GetHeight()
                if not issecretvalue(hbcHeight) then
                    frame.hpBarHeight = hbcHeight
                else
                    hbcHeight = frame.hpBarHeight or 13
                end
                local hiddenHealthbarOffset = (config.friendlyHideHealthBar and config.raidmarkIndicatorAnchor == "BOTTOM" and not issecretvalue(frame.HealthBarsContainer:GetAlpha()) and frame.HealthBarsContainer:GetAlpha() == 0) and hbcHeight + 10 or 0
                frame.RaidTargetFrame.RaidTargetIcon:ClearAllPoints()
                frame.RaidTargetFrame.RaidTargetIcon:SetPoint("BOTTOM", BBP.GetLevelSpanAnchor(frame, config.raidmarkIndicatorAnchor), config.raidmarkIndicatorAnchor, config.raidmarkIndicatorXPos, config.raidmarkIndicatorYPos + hiddenHealthbarOffset)
            end
            frame.RaidTargetFrame.RaidTargetIcon:SetScale(config.raidmarkIndicatorScale or 1)
            frame.RaidTargetFrame.RaidTargetIcon:SetSize(22, 22)
            frame.RaidTargetFrame:SetFrameLevel(math.max(frame:GetFrameLevel() - 1, 0))
        else
            frame.RaidTargetFrame.RaidTargetIcon:ClearAllPoints()
            frame.RaidTargetFrame.RaidTargetIcon:SetScale(1)
            frame.RaidTargetFrame.RaidTargetIcon:SetSize(22, 22)
            frame.RaidTargetFrame.RaidTargetIcon:SetPoint("RIGHT", frame.healthBar, "LEFT", -15, 0)
        end

    elseif BBP.needsUpdate then
        frame.RaidTargetFrame.RaidTargetIcon:ClearAllPoints()
        frame.RaidTargetFrame.RaidTargetIcon:SetScale(1)
        frame.RaidTargetFrame.RaidTargetIcon:SetSize(22, 22)
        frame.RaidTargetFrame.RaidTargetIcon:SetPoint("RIGHT", frame.healthBar, "LEFT", -15, 0)
        frame.bbpRaidmarkOnHiddenBar = nil
        BBP.UpdateDefaultRaidmarker(frame)
    end
    if config.raidmarkIndicatorRaiseStrata then
        frame.RaidTargetFrame:SetFrameStrata("HIGH")
    end
    if config.raidmarkIndicatorFullAlpha then
        frame.RaidTargetFrame:SetIgnoreParentAlpha(true)
        frame.RaidTargetFrame:SetAlpha(1)
    end
end

function BBP.UpdateDefaultRaidmarker(frame)
    local db = BetterBlizzPlatesDB
    if db.raidmarkIndicator or db.hideRaidmarkIndicator then return end
    local icon = frame.RaidTargetFrame.RaidTargetIcon
    local container = frame.HealthBarsContainer
    if container.alphaZero and not frame:IsShowOnlyName() then
        icon:ClearAllPoints()
        icon:SetSize(22, 22)
        local nameAlpha = frame.name:GetAlpha()
        if not issecretvalue(nameAlpha) and nameAlpha == 0 then
            icon:SetPoint("CENTER", container, "CENTER", 0, 0)
        else
            icon:SetPoint("BOTTOM", frame.name, "TOP", 0, 10)
        end
        frame.bbpRaidmarkOnHiddenBar = true
    elseif frame.bbpRaidmarkOnHiddenBar then
        icon:ClearAllPoints()
        icon:SetAllPoints(frame.RaidTargetFrame)
        frame.bbpRaidmarkOnHiddenBar = nil
    end
end

function BBP.HideRaidmarker(frame)
    local config = frame.BetterBlizzPlates.config
    frame.RaidTargetFrame.RaidTargetIcon:SetAlpha(config.hideRaidmarkIndicator and 0 or 1)
end

-- Change raidmarker
function BBP.ChangeRaidmarker()
    for _, namePlate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = namePlate.UnitFrame
        BBP.ApplyRaidmarkerChanges(frame)
    end
end

function BBP.RefUnitAuraTotally(unitFrame)
    --local unit = unitFrame.unit
    --BBP.UpdateBuffs(unitFrame.AurasFrame, unit, nil, {}, unitFrame)
end

local function ColorLevelBadge(frame, r, g, b, a)
    local icon = frame.PlayerLevelDiffFrame.playerLevelDiffIcon
    icon.bbpColored = true
    icon:SetDesaturated(true)
    icon:SetVertexColor(r, g, b, a)
end

local function ColorOneSelectedBorder(border, r, g, b, a)
    border.changing = true
    border.bbpColored = true
    border:SetDesaturated(true)
    BBP.SetOwnBorderColor(border, r, g, b, a)
    border.changing = false
end

local function ColorSelectedBorder(frame, selectedBorder, r, g, b, a)
    if not selectedBorder then return end
    ColorOneSelectedBorder(selectedBorder, r, g, b, a)
    local levelBorder = frame.PlayerLevelDiffFrame.selectedBorder
    if levelBorder then ColorOneSelectedBorder(levelBorder, r, g, b, a) end
end

local function ResetOneSelectedBorder(border)
    if border.bbpColored then
        border.bbpColored = nil
        border.bbpColor = nil
        border.changing = true
        border:SetDesaturated(false)
        border:SetVertexColor(1, 1, 1)
        border.changing = false
    end
end

local function ResetSelectedBorderColor(frame)
    local barBorder = frame.HealthBarsContainer.healthBar.selectedBorder
    if not barBorder then return end
    ResetOneSelectedBorder(barBorder)
    local levelBorder = frame.PlayerLevelDiffFrame.selectedBorder
    if levelBorder then ResetOneSelectedBorder(levelBorder) end
end

local function ResetLevelBadgeColor(frame)
    local icon = frame.PlayerLevelDiffFrame.playerLevelDiffIcon
    if icon.bbpColored then
        icon.bbpColored = nil
        icon:SetDesaturated(false)
        icon:SetVertexColor(1, 1, 1)
    end
end

local function ColorNameplateBorder(self, frame)
    if self.changing or self:IsForbidden() then return end

    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    local info = frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)
    if not info then return end

    if (info.isSelf and not config.personalBarTweaks) then return end

    if not config.nameplateBorderInitialized or BBP.needsUpdate then
        config.npBorderTargetColor = BetterBlizzPlatesDB.npBorderTargetColor
        config.npBorderFriendFoeColor = BetterBlizzPlatesDB.npBorderFriendFoeColor
        config.npBorderClassColor = BetterBlizzPlatesDB.npBorderClassColor

        config.npBorderTargetColorRGB = BetterBlizzPlatesDB.npBorderTargetColorRGB
        config.npBorderFocusColorRGB = BetterBlizzPlatesDB.npBorderFocusColorRGB
        config.npBorderEnemyColorRGB = BetterBlizzPlatesDB.npBorderEnemyColorRGB
        config.npBorderFriendlyColorRGB = BetterBlizzPlatesDB.npBorderFriendlyColorRGB
        config.npBorderNeutralColorRGB = BetterBlizzPlatesDB.npBorderNeutralColorRGB
        config.npBorderNpcColorRGB = BetterBlizzPlatesDB.npBorderNpcColorRGB
        config.npBorderNonTargetColorRGB = BetterBlizzPlatesDB.npBorderNonTargetColorRGB

        config.nameplateBorderInitialized = true
    end

    self.changing = true

    if info.isTarget and config.npBorderTargetColor then
        self:SetVertexColor(unpack(config.npBorderTargetColorRGB))
    elseif info.isFocus and config.npBorderTargetColor then
        self:SetVertexColor(unpack(config.npBorderFocusColorRGB))
    else
        --non target
        if config.npBorderFriendFoeColor then
            if info.isEnemy then
                self:SetVertexColor(unpack(config.npBorderEnemyColorRGB))
            elseif info.isNeutral then
                self:SetVertexColor(unpack(config.npBorderNeutralColorRGB))
            elseif info.isFriend then
                self:SetVertexColor(unpack(config.npBorderFriendlyColorRGB))
            end
        end

        if config.npBorderClassColor then
            if info.isPlayer then
                local classColor = C_ClassColor.GetClassColor(info.class)
                if classColor then
                    self:SetVertexColor(classColor.r, classColor.g, classColor.b, 1)
                end
            else
                self:SetVertexColor(unpack(config.npBorderNpcColorRGB))
            end
        end

        if not config.npBorderFriendFoeColor and not config.npBorderClassColor then
            self:SetVertexColor(unpack(config.npBorderNonTargetColorRGB))
        end
    end
    ColorLevelBadge(frame, self.Bottom:GetVertexColor())
    if BetterBlizzPlatesDB.colorCastbarBorder then
        BBP.ColorCastbarBorder(frame, self.Bottom:GetVertexColor())
    else
        BBP.ColorCastbarBorder(frame)
    end
    self.changing = false
end

function BBP.ColorCastbarBorder(frame, r, g, b, a)
    local castBar = frame.castBar
    if not castBar or castBar:IsForbidden() then return end
    if r then
        local c = castBar.bbpBorderColor or {}
        c[1], c[2], c[3], c[4] = r, g, b, a or 1
        castBar.bbpBorderColor = c
    elseif castBar.bbpBorderColor then
        castBar.bbpBorderColor = nil
    else
        return
    end
    BBP.ApplyCastbarBorderColor(castBar)
end

function BBP.ApplyCastbarBorderColor(castBar)
    local c = castBar.bbpBorderColor
    if castBar.bbpBorderSlice then
        for _, part in ipairs(castBar.bbpBorderSlice.parts) do
            if c then
                part:SetVertexColor(c[1], c[2], c[3], c[4])
            else
                part:SetVertexColor(1, 1, 1, 1)
            end
        end
    end
    if castBar.bbpCastBorder then
        if c then
            castBar.bbpCastBorder:SetCastBorderColor(c[1], c[2], c[3], c[4], true)
            castBar.bbpCastUninterruptibleBorder:SetCastBorderColor(c[1], c[2], c[3], c[4], true)
        else
            castBar.bbpCastBorder:SetCastBorderColor(1, 1, 1, 1, false)
            castBar.bbpCastUninterruptibleBorder:SetCastBorderColor(1, 1, 1, 1, BetterBlizzPlatesDB.hideCastbarBorderShield)
        end
    end
    for _, bordered in ipairs({ castBar, castBar.bbpIconBorder }) do
        if bordered.borders and bordered.SetBorderColor then
            if c then
                bordered:SetBorderColor(c[1], c[2], c[3], c[4])
            else
                bordered:SetBorderColor(0, 0, 0, 1)
            end
        end
    end
end

function BBP.ColorNameplateBorder(frame) --classic border
    -- Support classic borders, classicRetailNameplates borders, and default midnight borders
    local border = frame.BetterBlizzPlates.bbpBorder
    local newBorder = frame.HealthBarsContainer and frame.HealthBarsContainer.newBorder
    local db = BetterBlizzPlatesDB
    local midnightBgBorder = frame.HealthBarsContainer.healthBar.bgTexture
    midnightBgBorder.bbpColor = nil

    if border then
        border:FollowBlizzardColor()
        border:SetDesaturated(false)
    end

    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    local info = frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)
    if not info then return end

    if (info.isSelf and not config.personalBarTweaks) then return end

    local nonMidnightBorder = db.classicRetailNameplates or config.classicNameplates
    local castR, castG, castB, castA
    local function SetCastColor(r, g, b, a)
        castR, castG, castB, castA = r, g, b, a
    end
    local badgeColored
    local function ColorMidnightBorder(r, g, b, a)
        BBP.SetOwnBorderColor(midnightBgBorder, r, g, b, a)
        ColorLevelBadge(frame, r, g, b, a)
        badgeColored = true
    end
    if not config.classicNameplates then border = nil end
    if not config.nameplateBorderInitialized or BBP.needsUpdate then
        config.npBorderTargetColor = BetterBlizzPlatesDB.npBorderTargetColor
        config.npBorderFocusColorRGB = BetterBlizzPlatesDB.npBorderFocusColorRGB
        config.npBorderFriendFoeColor = BetterBlizzPlatesDB.npBorderFriendFoeColor
        config.npBorderClassColor = BetterBlizzPlatesDB.npBorderClassColor

        config.npBorderTargetColorRGB = BetterBlizzPlatesDB.npBorderTargetColorRGB
        config.npBorderEnemyColorRGB = BetterBlizzPlatesDB.npBorderEnemyColorRGB
        config.npBorderFriendlyColorRGB = BetterBlizzPlatesDB.npBorderFriendlyColorRGB
        config.npBorderNeutralColorRGB = BetterBlizzPlatesDB.npBorderNeutralColorRGB
        config.npBorderNpcColorRGB = BetterBlizzPlatesDB.npBorderNpcColorRGB
        config.npBorderNonTargetColorRGB = BetterBlizzPlatesDB.npBorderNonTargetColorRGB

        config.nameplateBorderInitialized = true
    end

    if info.isTarget and config.npBorderTargetColor then
        SetCastColor(unpack(config.npBorderTargetColorRGB))
        if border then
            border:SetDesaturated(true)
            border:SetOwnColor(unpack(config.npBorderTargetColorRGB))
        elseif not nonMidnightBorder then
            ColorMidnightBorder(unpack(config.npBorderTargetColorRGB))
        end
        if newBorder and db.classicRetailNameplates then
            frame.HealthBarsContainer:SetBorderColor(unpack(config.npBorderTargetColorRGB))
        end
    elseif info.isFocus and config.npBorderTargetColor then
        SetCastColor(unpack(config.npBorderFocusColorRGB))
        if border then
            border:SetDesaturated(true)
            border:SetOwnColor(unpack(config.npBorderFocusColorRGB))
        elseif not nonMidnightBorder then
            ColorMidnightBorder(unpack(config.npBorderFocusColorRGB))
        end
        if newBorder and db.classicRetailNameplates then
            frame.HealthBarsContainer:SetBorderColor(unpack(config.npBorderFocusColorRGB))
        end
    else
        --non target
        if config.npBorderFriendFoeColor then
            if info.isEnemy then
                SetCastColor(unpack(config.npBorderEnemyColorRGB))
                if border then
                    border:SetDesaturated(true)
                    border:SetOwnColor(unpack(config.npBorderEnemyColorRGB))
                elseif not nonMidnightBorder then
                    ColorMidnightBorder(unpack(config.npBorderEnemyColorRGB))
                end
                if newBorder and db.classicRetailNameplates then
                    frame.HealthBarsContainer:SetBorderColor(unpack(config.npBorderEnemyColorRGB))
                end
            elseif info.isNeutral then
                SetCastColor(unpack(config.npBorderNeutralColorRGB))
                if border then
                    border:SetDesaturated(true)
                    border:SetOwnColor(unpack(config.npBorderNeutralColorRGB))
                elseif not nonMidnightBorder then
                    ColorMidnightBorder(unpack(config.npBorderNeutralColorRGB))
                end
                if newBorder and db.classicRetailNameplates then
                    frame.HealthBarsContainer:SetBorderColor(unpack(config.npBorderNeutralColorRGB))
                end
            elseif info.isFriend then
                SetCastColor(unpack(config.npBorderFriendlyColorRGB))
                if border then
                    border:SetDesaturated(true)
                    border:SetOwnColor(unpack(config.npBorderFriendlyColorRGB))
                elseif not nonMidnightBorder then
                    ColorMidnightBorder(unpack(config.npBorderFriendlyColorRGB))
                end
                if newBorder and db.classicRetailNameplates then
                    frame.HealthBarsContainer:SetBorderColor(unpack(config.npBorderFriendlyColorRGB))
                end
            end
        end

        if config.npBorderClassColor then
            if info.isPlayer then
                local classColor = C_ClassColor.GetClassColor(info.class)
                if classColor then
                    SetCastColor(classColor.r, classColor.g, classColor.b, 1)
                    if border then
                        border:SetDesaturated(true)
                        border:SetOwnColor(classColor.r, classColor.g, classColor.b, 1)
                    elseif not nonMidnightBorder then
                        ColorMidnightBorder(classColor.r, classColor.g, classColor.b, 1)
                    end
                    if newBorder and db.classicRetailNameplates then
                        frame.HealthBarsContainer:SetBorderColor(classColor.r, classColor.g, classColor.b, 1)
                    end
                end
            elseif not config.npBorderFriendFoeColor then
                SetCastColor(unpack(config.npBorderNpcColorRGB))
                if border then
                    border:SetDesaturated(true)
                    border:SetOwnColor(unpack(config.npBorderNpcColorRGB))
                elseif not nonMidnightBorder then
                    ColorMidnightBorder(unpack(config.npBorderNpcColorRGB))
                end
                if newBorder and db.classicRetailNameplates then
                    frame.HealthBarsContainer:SetBorderColor(unpack(config.npBorderNpcColorRGB))
                end
            end
        end

        if not config.npBorderFriendFoeColor and not config.npBorderClassColor and config.npBorderTargetColor then
            SetCastColor(unpack(config.npBorderNonTargetColorRGB))
            if border then
                border:SetDesaturated(true)
                border:SetOwnColor(unpack(config.npBorderNonTargetColorRGB))
            elseif not nonMidnightBorder then
                ColorMidnightBorder(unpack(config.npBorderNonTargetColorRGB))
            end
            if newBorder and db.classicRetailNameplates then
                frame.HealthBarsContainer:SetBorderColor(unpack(config.npBorderNonTargetColorRGB))
            end
        end
    end

    if not nonMidnightBorder and not badgeColored then
        ResetLevelBadgeColor(frame)
    end

    if db.colorCastbarBorder then
        BBP.ColorCastbarBorder(frame, castR, castG, castB, castA)
    else
        BBP.ColorCastbarBorder(frame)
    end
end

function BBP.ColorTargetHighlightBorder(frame)
    local db = BetterBlizzPlatesDB
    if not db.changeNameplateBorderColor or not db.npTargetHighlightBorder or db.classicRetailNameplates then return end
    local selectedBorder = frame.HealthBarsContainer.healthBar.selectedBorder
    local config = frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    if config.classicNameplates and not db.classicNameplatesTargetGlow then return end
    local info = frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)
    if not info then return end
    local color = (info.isTarget and db.npTargetHighlightTargetRGB) or (info.isFocus and db.npTargetHighlightFocusRGB)
    if color then
        ColorSelectedBorder(frame, selectedBorder, unpack(color))
    end
end

local function ApplyBorderSize(border, size, min)
    PixelUtil.SetWidth(border.Left, size, min)
    PixelUtil.SetPoint(border.Left, "TOPRIGHT", border, "TOPLEFT", 0, size, 0, min)
    PixelUtil.SetPoint(border.Left, "BOTTOMRIGHT", border, "BOTTOMLEFT", 0, -size, 0, min)

    PixelUtil.SetWidth(border.Right, size, min)
    PixelUtil.SetPoint(border.Right, "TOPLEFT", border, "TOPRIGHT", 0, size, 0, min)
    PixelUtil.SetPoint(border.Right, "BOTTOMLEFT", border, "BOTTOMRIGHT", 0, -size, 0, min)

    PixelUtil.SetHeight(border.Bottom, size, min)
    PixelUtil.SetPoint(border.Bottom, "TOPLEFT", border, "BOTTOMLEFT", 0, 0)
    PixelUtil.SetPoint(border.Bottom, "TOPRIGHT", border, "BOTTOMRIGHT", 0, 0)

    if border.Top then
        PixelUtil.SetHeight(border.Top, size, min)
        PixelUtil.SetPoint(border.Top, "BOTTOMLEFT", border, "TOPLEFT", 0, 0)
        PixelUtil.SetPoint(border.Top, "BOTTOMRIGHT", border, "TOPRIGHT", 0, 0)
    end
end

local function ChangeHealthbarBorderSize(frame)
    if frame.HealthBarsContainer.healthBar.borders then
        local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config
        if not config then return end

        local borderSize = config.nameplateBorderSize
        local minPixels = 0.5
        local unit = frame.unit

        if UnitIsUnit(unit, "target") then
            borderSize = config.nameplateTargetBorderSize
        -- elseif UnitIsUnit("player", unit) then
        --     borderSize = config.nameplatePersonalBorderSize

        --     local mana = ClassNameplateManaBarFrame and ClassNameplateManaBarFrame.Border
        --     if mana then
        --         ApplyBorderSize(mana, borderSize, minPixels)
        --     end
        end

        if BetterBlizzPlatesDB.castBarPixelBorder then
            if frame.castBar.SetBorderSize then
                frame.castBar:SetBorderSize(borderSize)
            end
        end
        if BetterBlizzPlatesDB.castBarIconPixelBorder then
            if frame.castBarIconFrame.Icon.SetBorderSize then
                frame.castBarIconFrame.Icon:SetBorderSize(borderSize)
            end
        end

        frame.HealthBarsContainer.healthBar:SetBorderSize(borderSize)

    elseif frame.HealthBarsContainer.borders and frame.HealthBarsContainer.SetBorderSize then
        -- (classicRetailNameplates)
        local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config
        if not config then return end

        local borderSize = config.nameplateBorderSize
        local unit = frame.unit

        if UnitIsUnit(unit, "target") then
            borderSize = config.nameplateTargetBorderSize
        end

        if BetterBlizzPlatesDB.castBarPixelBorder then
            if frame.castBar.SetBorderSize then
                frame.castBar:SetBorderSize(borderSize)
            end
        end
        if BetterBlizzPlatesDB.castBarIconPixelBorder then
            if frame.castBarIconFrame.Icon.SetBorderSize then
                frame.castBarIconFrame.Icon:SetBorderSize(borderSize)
            end
        end

        frame.HealthBarsContainer:SetBorderSize(borderSize)

    else
        if not frame.HealthBarsContainer.border then return end
        if frame.borderHooked then
            if BetterBlizzPlatesDB.nameplateMinScale == 1 then
                frame.HealthBarsContainer.border:SetBorderSize()
            end
            frame.HealthBarsContainer.border:UpdateSizes()
            local mana = frame.PowerBar and frame.PowerBar.Border
            if mana then
                ApplyBorderSize(mana, BetterBlizzPlatesDB.nameplatePersonalBorderSize, 0.5)
                if not BetterBlizzPlatesDB.hidePersonalBarManaFrame then
                    PersonalResourceDisplayFrame.HealthBarsContainer.border.Bottom:Hide()
                    PersonalResourceDisplayFrame.HealthBarsContainer.border.Bottom:SetAlpha(0)
                end
            end
            local altBar = frame.AlternatePowerBar and frame.AlternatePowerBar.Border
            if altBar then
                ApplyBorderSize(altBar, BetterBlizzPlatesDB.nameplatePersonalBorderSize, 0.5)
                if frame.AlternatePowerBar:IsShown() then
                    mana.Bottom:Hide()
                    mana.Bottom:SetAlpha(0)
                end
                PersonalResourceDisplayFrame.HealthBarsContainer.border.Bottom:Hide()
                PersonalResourceDisplayFrame.HealthBarsContainer.border.Bottom:SetAlpha(0)
            end
            return
        end

        hooksecurefunc(frame.HealthBarsContainer.border, "UpdateSizes", function(self)
            if frame:IsForbidden() then return end
            local borderSize = BetterBlizzPlatesDB.nameplatePersonalBorderSize
            local minPixels = 0.5

            local mana = self.PowerBar and self.PowerBar.Border
            if mana then
                ApplyBorderSize(mana, borderSize, minPixels)
            end

            ApplyBorderSize(self, borderSize, minPixels)
        end)

        local mana = frame.PowerBar and frame.PowerBar.Border
        if mana then
            ApplyBorderSize(mana, BetterBlizzPlatesDB.nameplatePersonalBorderSize, 0.5)
            if not BetterBlizzPlatesDB.hidePersonalBarManaFrame then
                PersonalResourceDisplayFrame.HealthBarsContainer.border.Bottom:Hide()
                PersonalResourceDisplayFrame.HealthBarsContainer.border.Bottom:SetAlpha(0)
            end
        end

        local altBar = frame.AlternatePowerBar and frame.AlternatePowerBar.Border
        if altBar then
            ApplyBorderSize(altBar, BetterBlizzPlatesDB.nameplatePersonalBorderSize, 0.5)
            if frame.AlternatePowerBar:IsShown() then
                mana.Bottom:Hide()
                mana.Bottom:SetAlpha(0)
            end
            PersonalResourceDisplayFrame.HealthBarsContainer.border.Bottom:Hide()
            PersonalResourceDisplayFrame.HealthBarsContainer.border.Bottom:SetAlpha(0)
        end

        frame.borderHooked = true
        frame.HealthBarsContainer.border:UpdateSizes()
    end
end
BBP.ChangeHealthbarBorderSize = ChangeHealthbarBorderSize


local function HookNameplateBorder(frame)
    if not frame.HealthBarsContainer.border then
        BBP.ColorNameplateBorder(frame)
        return
    end
    -- BBP.isMainline
    --HealthBarsContainer.healthBar.bgTexture = background Border
    --HealthBarsContainer.healthBar.selectedBorder = white border on target
    if not frame.BetterBlizzPlates.hooks.nameplateBorderColor then
        hooksecurefunc(frame.HealthBarsContainer.border, "SetVertexColor", function(self)
            if not self then return end
            ColorNameplateBorder(self, frame)
        end)
        hooksecurefunc(frame.HealthBarsContainer.border, "SetUnderlineColor", function(self) -- softtarget
            if not self then return end
            ColorNameplateBorder(self, frame)
        end)
        frame.BetterBlizzPlates.hooks.nameplateBorderColor = true
    end
    ColorNameplateBorder(frame.HealthBarsContainer.border, frame)
end

local function HookSelectedBorder(frame)
    if not frame.BetterBlizzPlates.hooks.selectedBorderColor then
        local function Recolor(self)
            if self.changing or frame:IsForbidden() then return end
            BBP.ColorTargetHighlightBorder(frame)
        end
        hooksecurefunc(frame.HealthBarsContainer.healthBar.selectedBorder, "SetVertexColor", Recolor)
        hooksecurefunc(frame.PlayerLevelDiffFrame.selectedBorder, "SetVertexColor", Recolor)
        frame.BetterBlizzPlates.hooks.selectedBorderColor = true
    end
    BBP.ColorTargetHighlightBorder(frame)
end

local function HookNameplateCastbarHide(frame)
    if not frame.castBar.hideHooked then
        -- hooksecurefunc(frame.castBar, "Hide", function(self)
        --     if UnitIsUnit(frame.unit, "target") then
        --         BBP.UpdateNameplateResourcePositionForCasting(nameplate, true)
        --     end
        -- end)--probably remove, stays for now bodify
        frame.castBar:HookScript("OnHide", function()
            if frame:IsForbidden() then return end
            if not frame.unit then return end
            if UnitIsUnit(frame.unit, "target") then
                BBP.UpdateNameplateResourcePositionForCasting(frame:GetParent(), true)
            end
        end)
        frame.castBar.hideHooked = true
    end
end

local function PlaceNpcTitle(frame)
    local db = BetterBlizzPlatesDB
    local shift = db.npcTitleUnderName and not db.npcTitleUnderNameNoMove and 12 * (db.npcTitleScale or 1) / (frame.name.bbpNameScale or 1) or 0
    BBP.PlaceUnderText(frame, "npcTitle", BBP.GetLevelSpanAnchor(frame, "BOTTOM"), db.npcTitleUnderName, frame.HealthBarsContainer.alphaZero == true, shift)
end

local function HideFriendlyHealthbar(frame)
    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo
    config.friendlyHideHealthBar = BetterBlizzPlatesDB.friendlyHideHealthBar
    local hide = (frame.healthBar and BBP.ShouldHideFriendlyHealthbar(frame, info)) and true or false
    frame.bbpHideHp = hide
    if frame.ciChange then return end
    BBP.SetHealthBarHidden(frame, hide)
    BBP.ApplyHideHpAlpha(frame)
    if hide then
        if not info.isPlayer then BBP.SetNameplateAurasShown(frame, false) end
    end
    BBP.UpdateHiddenBarName(frame)
    if frame.nameHooked then BBP.RepositionName(frame) end
    if frame.guildName and config.showGuildNames then ShowGuildName(frame, frame.unit) end
    if frame.npcTitle and frame.npcTitle:IsShown() and config.showNpcTitle then PlaceNpcTitle(frame) end
    if frame.questIndicator then BBP.PositionQuestIndicator(frame) end
    if frame.friendIndicator then BBP.PositionFriendIndicator(frame) end
    if frame.factionIndicator and (BetterBlizzPlatesDB.factionIndicator or BetterBlizzPlatesDB.factionIndicatorTestMode) then BBP.FactionIndicator(frame) end
    if frame.targetIndicator then
        BBP.PlaceTargetIndicator(frame)
        BBP.RefreshTargetIndicatorShown(frame)
    end
end

BBP.HideFriendlyHealthbar = HideFriendlyHealthbar

function BBP.ApplyHideHpAlpha(frame)
    frame.HealthBarsContainer:SetAlpha(BBP.HideHpAlpha(frame, 1))
    frame.selectionHighlight:SetAlpha(frame.BetterBlizzPlates.config.hideTargetHighlight and 0 or BBP.HideHpAlpha(frame, 0.22))
    BBP.ApplyUnderTextAlpha(frame)
end

function BBP.PositionFriendIndicator(frame)
    local indicator = frame.friendIndicator
    local relativeTo = frame.name
    if BBP.isInArena and frame.specNameText and frame.specNameText ~= "" then
        relativeTo = frame.specNameText
    end
    indicator:ClearAllPoints()
    if frame.HealthBarsContainer.alphaZero == true or frame:IsShowOnlyName() then
        indicator:SetPoint("BOTTOM", relativeTo, "TOP", 0, 0)
        return
    end
    local anchor = BetterBlizzPlatesDB.friendIndicatorAnchor or "LEFT"
    indicator:SetPoint(BBP.GetOppositeAnchor(anchor), relativeTo, anchor, 0, 0)
end

local function FriendIndicator(frame)
    local db = BetterBlizzPlatesDB
    local unit = frame.unit
    local desaturate, r, g, b
    if db.friendIndicatorFriend and (BBP.isFriendlistFriend(unit) or BBP.isUnitBNetFriend(unit)) then
        desaturate, r, g, b = false, 1, 1, 1
    elseif db.friendIndicatorGuild and BBP.isUnitGuildmate(unit) then
        desaturate, r, g, b = true, 0, 1, 0
    elseif db.friendIndicatorRecentAlly and BBP.IsRecentAlly(unit) then
        desaturate, r, g, b = true, 83/255, 201/255, 1
    else
        if frame.friendIndicator then
            frame.friendIndicator:Hide()
        end
        return
    end

    if not frame.friendIndicator then
        frame.friendIndicator = frame:CreateTexture(nil, "OVERLAY")
        frame.friendIndicator:SetAtlas("groupfinder-icon-friend")
        frame.friendIndicator:SetSize(20, 21)
    end

    local indicator = frame.friendIndicator
    indicator:SetScale(db.friendIndicatorScale or 1)
    indicator:SetDesaturated(desaturate)
    indicator:SetVertexColor(r, g, b)

    BBP.PositionFriendIndicator(frame)
    indicator:Show()
end


--#################################################################################################
--#################################################################################################
--#################################################################################################
-- What to do on a nameplate remvoed
local plateFrameByUnit = {}

local function HandleNamePlateRemoved(unit)
    local nameplate, frame = BBP.GetSafeNameplate(unit)
    frame = frame or plateFrameByUnit[unit]
    plateFrameByUnit[unit] = nil
    if not frame then return end

    frame.bbpHiddenNPC = nil
    if frame.bbpHiddenOtherPet then
        frame.bbpHiddenOtherPet = nil
        frame.hideCastbarOverride = false
    end
    BBP.ClearThreatTweaks(frame)
    frame.isQuestNpc = nil
    frame.isQuestName = nil
    frame.isSmallPet = nil
    frame.bbpAdjustingSmallPet = nil
    frame.ciChange = nil
    frame:SetAlpha(1)
    frame.name:SetAlpha(1)
    frame.nameHidden = nil
    if frame.HealthBarsContainer then
        BBP.SetHealthBarHidden(frame, false)
    end
    local hideTargetHighlight = BetterBlizzPlatesDB.hideTargetHighlight
    if not hideTargetHighlight then
        frame.selectionHighlight:SetAlpha(0.22)
    end
    if frame.executeColorOverlay then
        frame.executeColorOverlay:SetAlpha(0)
    end
    BBP.RestoreExecuteHealthBarTexture(frame)

    frame.arenaID = nil

    frame.bbpForcedWidth = nil
    frame.bbpForcedWidthUseOffsets = nil

    if frame.castHiddenName then
        frame.castHiddenName = nil
        -- CompactUnitFrame_UpdateName(frame)
        frame.name:SetAlpha(1)
        if frame.specNameText then
            frame.specNameText:SetAlpha(1)
        end
    end

    frame.totemRecheckArmed = nil
    BBP.DisableTotemAuraContainer(frame)

    if frame.BetterBlizzPlates and frame.BetterBlizzPlates.config then
        local config = frame.BetterBlizzPlates.config
        config.totemColorRGB = nil
        config.totemIsImportant = nil
        config.totemUninterruptible = nil
        config.totemTestType = nil
        config.auraColorRGB = nil
        config.npcHealthbarColor = nil
        config.npcNameColor = nil
        BBP.ClearTotemBooleanColors(frame)
        BBP.ClearPsyfiendIconAlpha(frame)
    end

    if frame.needsRecolor then
        BBP.CompactUnitFrame_UpdateHealthColor(frame, true)
        frame.needsRecolor = nil
    end

    if frame.partyPointer then
        frame.partyPointer:Hide()
    end

    if frame.murlocMode then
        frame.murlocMode:Hide()
    end

    if frame.mainPetColor then
        frame.mainPetColor = nil
    end
    if frame.mainHealerColor then
        frame.mainHealerColor = nil
    end
    if frame.hideCastInfo then
        frame.hideCastInfo = false
    end
    if frame.hideCastInfo then
        frame.hideCastInfo = false
    end
    if frame.hideCastbarOverride then
        frame.hideCastbarOverride = false
    end
    if frame.hideNameOverride then
        frame.hideNameOverride = false
    end
    -- Hide totem icons
    if frame.customIcon then
        frame.customIcon:Hide()
    end
    if frame.glowTexture then
        frame.glowTexture:Hide()
    end
    if frame.animationGroup then
        frame.animationGroup:Stop()
    end
    if frame.customCooldown then
        frame.customCooldown:Hide()
    end
    -- Hide healer icon
    if frame.healerIndicator then
        frame.healerIndicator:Hide()
    end
    if frame.healerIndicatorSecret then
        frame.healerIndicatorSecret:Hide()
    end
    frame.bbpHealerSecretIndex = nil
    if frame.healerBarClip then
        frame.healerBarClip:Hide()
    end
    if frame.factionIndicator then
        frame.factionIndicator:Hide()
    end
    -- Hide out of combat icon
    if frame.combatIndicatorSap then
        frame.combatIndicatorSap:Hide()
    end
    -- Hide out of combat icon
    if frame.combatIndicator then
        frame.combatIndicator:Hide()
    end
    -- Hide pet icon
    if frame.petIndicator then
        frame.petIndicator:Hide()
    end
    -- Hide absorb indicator
    if frame.absorbIndicator then
        frame.absorbIndicator:Hide()
    end
    -- Castbar timer
    if frame.CastTimerFrame then
        frame.CastTimerFrame:Hide()
    end
    if frame.CastTimer then
        frame.CastTimer:SetText("")
    end
    -- Target text
    if frame.TargetText then
        frame.TargetText:SetText("")
    end
    -- Arena ID
    if frame.arenaNumberText then
        frame.arenaNumberText:SetText("")
    end
    -- Arena Spec
    if frame.specNameText then
        frame.specNameText:SetText("")
    end
    -- Target indicator
    if frame.targetIndicator then
        frame.targetIndicator:Hide()
    end
    if frame.targetIndicatorMirror then
        frame.targetIndicatorMirror:Hide()
    end
    -- Execute indicator
    if frame.executeIndicator then
        frame.executeIndicator:SetText("")
    end
    if frame.executeSkull then
        frame.executeSkull:SetAlpha(0)
    end

    if frame.classIndicator then
        frame.classIndicator:Hide()
    end

    if frame.guildName then
        BBP.HideUnderText(frame, "guild")
    end

    if frame.npcTitle then
        BBP.HideUnderText(frame, "npcTitle")
    end

    if frame.friendIndicator then
        frame.friendIndicator:Hide()
    end

    if frame.arenaNumberCircle then
        frame.arenaNumberCircle:Hide()
    end

    if frame.bgIndicator then
        frame.bgIndicator:Hide()
    end

    frame.executeIndicatorInRange = nil

end

--#################################################################################################
--#################################################################################################
--#################################################################################################

BBP.InitializeNameplateSettings = InitializeNameplateSettings

local eliteIcons = {
    ["UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Star"] = true,
    ["UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare"] = true,
    ["nameplates-icon-elite-gold"] = true,
    ["nameplates-icon-elite-silver"] = true,
}

local eliteIndicatorAtlas = {
    elite = "nameplates-icon-elite-gold",
    worldboss = "nameplates-icon-elite-gold",
    rareelite = "nameplates-icon-elite-silver",
    rare = "nameplates-icon-elite-silver",
}

local function UpdateEliteIndicator(frame)
    local db = BetterBlizzPlatesDB
    local atlas = frame.unit and not db.hideEliteDragon and not BBP.EliteRingActive() and eliteIndicatorAtlas[UnitClassification(frame.unit)]
    local indicator = frame.bbpClassificationIndicator
    if not atlas then
        if indicator then indicator:Hide() end
        return
    end
    if not indicator then
        indicator = frame.HealthBarsContainer:CreateTexture(nil, "OVERLAY")
        frame.bbpClassificationIndicator = indicator
    end
    local tweaks = db.eliteDragonTweaks
    local classic = db.classicNameplates
    local baseSize = classic and 16 or 18
    indicator:SetSize(math.max(1, baseSize + (tweaks and db.normalEliteIconWidth or 0)), math.max(1, baseSize + (tweaks and db.normalEliteIconHeight or 0)))
    indicator:ClearAllPoints()
    indicator:SetPoint("RIGHT", frame.HealthBarsContainer, "LEFT", (classic and -5 or -3) + (tweaks and db.normalEliteIconXPos or 0), (classic and -1 or 0) + (tweaks and db.normalEliteIconYPos or 0))
    indicator:SetAtlas(atlas)
    indicator:Show()
end

function BBP.UpdateAllEliteIndicators()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        if frame and frame.HealthBarsContainer and not frame:IsForbidden() then
            UpdateEliteIndicator(frame)
        end
    end
end

function BBP.CustomizeClassificationFrame(frame)
    frame.ClassificationFrame:SetFrameStrata("LOW")
    frame.ClassificationFrame:SetScale(BetterBlizzPlatesDB.npClassificationScale or 1)

    if not frame.ClassificationFrame.bbpHook then
        local blizzIndicator = frame.ClassificationFrame.classificationIndicator
        if eliteIcons[blizzIndicator:GetAtlas()] then
            blizzIndicator:SetTexture(nil)
        end

        hooksecurefunc(blizzIndicator, "SetAtlas", function(self, newAtlas)
            if frame:IsForbidden() then return end
            if eliteIcons[newAtlas] then
                self:SetTexture(nil)
            end
        end)

        frame.ClassificationFrame.bbpHook = true
    end

    UpdateEliteIndicator(frame)
end

local nameJustify = {
    ["LEFT"] = "LEFT",
    ["TOPLEFT"] = "LEFT",
    ["BOTTOMLEFT"] = "LEFT",
    ["RIGHT"] = "RIGHT",
    ["TOPRIGHT"] = "RIGHT",
    ["BOTTOMRIGHT"] = "RIGHT",
    ["CENTER"] = "CENTER",
    ["TOP"] = "CENTER",
    ["BOTTOM"] = "CENTER",
}

local function ApplyFakeNamePosition(frame)
    if frame:IsForbidden() or not frame.unit or frame.name.changing then return end
    frame.name.changing = true
    local db = BetterBlizzPlatesDB
    local isfriend = isFriend(frame.unit)
    local unitInfo = frame.BetterBlizzPlates and frame.BetterBlizzPlates.unitInfo
    local barHidden = frame.HealthBarsContainer and frame.HealthBarsContainer.alphaZero == true and (isfriend or (unitInfo and unitInfo.isFriendlyNpc))
    local usedBottomAnchor = false
    frame.name:ClearAllPoints()
    if isfriend or barHidden then
        local onlyName = frame.IsShowOnlyName and frame:IsShowOnlyName()
        if db.useFakeNameAnchorBottom or onlyName or barHidden then
            usedBottomAnchor = true
            frame.name:SetPoint("BOTTOM", frame, "BOTTOM", db.fakeNameFriendlyXPos, db.fakeNameFriendlyYPos + 27)
        else
            frame.name:SetPoint(db.fakeNameAnchorFriendly, frame.healthBar.topNameAnchor or BBP.GetLevelSpanAnchor(frame, db.fakeNameAnchorRelativeFriendly), db.fakeNameAnchorRelativeFriendly, db.fakeNameFriendlyXPos, db.fakeNameFriendlyYPos + 4)
        end
    else
        frame.name:SetPoint(db.fakeNameAnchor, frame.healthBar.topNameAnchor or BBP.GetLevelSpanAnchor(frame, db.fakeNameAnchorRelative), db.fakeNameAnchorRelative, db.fakeNameXPos, db.fakeNameYPos + 4)
    end
    if db.fakeNameMaxWidthOn then
        frame.name:SetWidth(db.fakeNameMaxWidth)
        frame.name:SetJustifyH(usedBottomAnchor and "CENTER" or (nameJustify[isfriend and db.fakeNameAnchorFriendly or db.fakeNameAnchor] or "CENTER"))
    end
    frame.name.changing = false
end

function BBP.RepositionName(frame)
    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo

    if not config.fakeNameXPos or BBP.needsUpdate then
        config.fakeNameXPos = BetterBlizzPlatesDB.fakeNameXPos
        config.fakeNameYPos = BetterBlizzPlatesDB.fakeNameYPos
        config.fakeNameFriendlyXPos = BetterBlizzPlatesDB.fakeNameFriendlyXPos
        config.fakeNameFriendlyYPos = BetterBlizzPlatesDB.fakeNameFriendlyYPos
        config.useFakeNameAnchorBottom = BetterBlizzPlatesDB.useFakeNameAnchorBottom
        config.fakeNameAnchor = BetterBlizzPlatesDB.fakeNameAnchor
        config.fakeNameAnchorRelative = BetterBlizzPlatesDB.fakeNameAnchorRelative
        config.fakeNameAnchorFriendly = BetterBlizzPlatesDB.fakeNameAnchorFriendly
        config.fakeNameAnchorRelativeFriendly = BetterBlizzPlatesDB.fakeNameAnchorRelativeFriendly
        config.fakeNameScaleWithParent = BetterBlizzPlatesDB.fakeNameScaleWithParent
        config.fakeNameRaiseStrata = BetterBlizzPlatesDB.fakeNameRaiseStrata
        config.fakeNameMaxWidthOn = BetterBlizzPlatesDB.fakeNameMaxWidthOn
        config.fakeNameMaxWidth = BetterBlizzPlatesDB.fakeNameMaxWidth
    end
    if not frame.nameHooked then
        hooksecurefunc(frame.name, "SetPoint", function()
            ApplyFakeNamePosition(frame)
        end)

        frame.nameHooked = true
    end
    ApplyFakeNamePosition(frame)

    if config.fakeNameRaiseStrata then
        if not frame.newNameParent then
            frame.newNameParent = CreateFrame("Frame", nil, frame)
            frame.newNameParent:SetAllPoints(frame)
            frame.newNameParent:SetFrameStrata("HIGH")
        end
        frame.name:SetParent(frame.newNameParent)
        frame.name:SetDrawLayer("OVERLAY", 7)
    end
end

local function GetNameplateHookTable(frame)
    if not frame.BetterBlizzPlates.hooks then
        frame.BetterBlizzPlates.hooks = {}
    end

    return frame.BetterBlizzPlates.hooks
end

local GetUnitTooltipData = C_TooltipInfo.GetUnit
local npcTitleLevelPattern = "^" .. TOOLTIP_UNIT_LEVEL:gsub("%%s", ".+")
local npcTitleCache = {}

function BBP.WipeNpcTitleCache()
    wipe(npcTitleCache)
end

local function ScanNPCTitle(unit)
    local data = GetUnitTooltipData(unit)
    local lines = data and data.lines
    if not lines then return nil end
    local title
    for i = 2, #lines do
        local text = lines[i].leftText
        if text and not issecretvalue(text) then
            if text:find(npcTitleLevelPattern) then
                return title
            end
            title = text
        end
    end
    return nil
end

local function GetNPCTitle(unit)
    local guid = UnitGUID(unit)
    if not guid or issecretvalue(guid) or C_Secrets.ShouldUnitIdentityBeSecret(unit) then
        return ScanNPCTitle(unit)
    end
    local npcID = select(6, strsplit("-", guid))
    if not npcID then
        return ScanNPCTitle(unit)
    end
    local title = npcTitleCache[npcID]
    if title == nil then
        title = ScanNPCTitle(unit) or false
        npcTitleCache[npcID] = title
    end
    return title or nil
end

function BBP.SetNpcTitleScale(npcTitle)
    npcTitle:SetIgnoreParentScale(false)
    npcTitle:SetScale(BetterBlizzPlatesDB.npcTitleScale)
    npcTitle:SetIgnoreParentScale(true)
end

function BBP.UpdateNpcTitleScale()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        if frame and frame.npcTitle and not frame:IsForbidden() then
            BBP.SetNpcTitleScale(frame.npcTitle)
        end
    end
end

local function NameplateNPCTitle(frame)
    local info = frame.BetterBlizzPlates.unitInfo
    local title = not info.isPlayer and info.isFriendlyNpc and not UnitIsMinion(frame.unit) and GetNPCTitle(frame.unit)
    if not title or title == "" then
        if frame.npcTitle then BBP.HideUnderText(frame, "npcTitle") end
        return
    end
    if not frame.npcTitle then
        frame.npcTitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        frame.npcTitle:SetSmoothScaling(true)
        frame.npcTitle:SetIgnoreParentScale(true)
        BBP.SetFontBasedOnOption(frame.npcTitle, 10, (BetterBlizzPlatesDB.useCustomFont and BetterBlizzPlatesDB.enableCustomFontOutline) and BetterBlizzPlatesDB.customFontOutline or "")
    end
    BBP.SetNpcTitleScale(frame.npcTitle)
    frame.npcTitle:SetText(title)
    if BetterBlizzPlatesDB.npcTitleColor then
        frame.npcTitle:SetTextColor(unpack(BetterBlizzPlatesDB.npcTitleColorRGB))
    else
        frame.npcTitle:SetTextColor(1, 0.85, 0)
    end
    PlaceNpcTitle(frame)
end

function BBP.LayoutClassicCastbar(frame)
    if frame:IsForbidden() then return end
    local castBar = frame.castBar
    local container = frame.CastBarsContainer
    if not container or not castBar.bbpCastBorder then return end

    local height = GetCastbarHeight(frame)
    local bottomOffset = -((5/11) * height - 1.09)
    local topOffset = 1.97 * height
    local shieldDrop = height * 0.85
    local short = height < 8 and (8 - height) / 4 or 0
    local tall = height > 16 and (math.min(height, 36) - 16) / 20 or 0
    local borderTop = topOffset + 3 * short
    local borderBottom = bottomOffset - short + 4 * tall
    local shieldGrow = height <= 18 and 1 or 0
    local shieldTop = topOffset - shieldDrop - 4 + 3 * short + shieldGrow
    local shieldBottom = bottomOffset - 3 * short + 4 * tall - shieldDrop + 4 - shieldGrow

    local insetLeft = castBar.bbpInsetLeft or 17
    local insetRight = castBar.bbpInsetRight or 0
    local iconRight, _, _, noIconBorder = BBP.CastIconLayout()
    local plainRight = noIconBorder or not iconRight
    local rightExtend = plainRight and 1 or 0

    local function PlaceEnds(pieces, iconTexture, plainTexture, iconX, plainX, top, bottom)
        local left, right = pieces.left, pieces.right
        left:ClearAllPoints()
        right:ClearAllPoints()
        if noIconBorder or iconRight then
            left:SetTexture(plainTexture)
            left:SetTexCoord(1, 0, 0, 1)
            left:SetPoint("TOPRIGHT", container, "TOPLEFT", insetLeft + plainX + 0.5, top)
            left:SetPoint("BOTTOMRIGHT", container, "BOTTOMLEFT", insetLeft + plainX + 0.5, bottom)
        else
            left:SetTexture(iconTexture)
            left:SetTexCoord(0, 1, 0, 1)
            left:SetPoint("TOPLEFT", container, "TOPLEFT", insetLeft - 17 + iconX + 0.5, top)
            left:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", insetLeft - 17 + iconX + 0.5, bottom)
        end
        if iconRight and not noIconBorder then
            right:SetTexture(iconTexture)
            right:SetTexCoord(1, 0, 0, 1)
            right:SetPoint("TOPRIGHT", container, "TOPRIGHT", insetRight + 17 - iconX, top)
            right:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", insetRight + 17 - iconX, bottom)
        else
            right:SetTexture(plainTexture)
            right:SetTexCoord(0, 1, 0, 1)
            right:SetPoint("TOPLEFT", container, "TOPRIGHT", insetRight - plainX + rightExtend / 2, top)
            right:SetPoint("BOTTOMLEFT", container, "BOTTOMRIGHT", insetRight - plainX + rightExtend / 2, bottom)
        end
    end

    PlaceEnds(castBar.bbpCastBorder, "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastBorderLeft.png", "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastBorderRight.png", -4, 4.5, borderTop, borderBottom)

    local shield = castBar.bbpCastUninterruptibleBorder
    local hideShield = BetterBlizzPlatesDB.hideCastbarBorderShield
    if hideShield then
        PlaceEnds(shield, "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastBorderLeft.png", "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastBorderRight.png", -4, 4.5, borderTop, borderBottom)
        shield.center:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastBorderCenter.png")
    else
        PlaceEnds(shield, "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastUninterruptibleLeft.png", "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastUninterruptibleRight.png", -4 - shieldGrow, 7 - shieldGrow, shieldTop, shieldBottom)
        shield.center:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastUninterruptibleCenter.png")
    end
    local desaturateShield = hideShield or castBar.bbpBorderColor ~= nil
    shield.left:SetDesaturated(desaturateShield)
    shield.center:SetDesaturated(desaturateShield)
    shield.right:SetDesaturated(desaturateShield)

    castBar.Border:SetAlpha(0)
    castBar.BorderShield:SetAlpha(0)

    if not castBar.bbpClassicMask then
        local mask = castBar:CreateMaskTexture()
        mask:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\masks\\castbarNpMaskTemp.png")
        castBar.bbpClassicMask = mask
        castBar.bbpApplyClassicMask = function()
            local fill = castBar:GetStatusBarTexture()
            if fill then
                fill:AddMaskTexture(mask)
            end
            if castBar.Background then
                castBar.Background:AddMaskTexture(mask)
            end
        end
        hooksecurefunc(castBar, "SetStatusBarTexture", castBar.bbpApplyClassicMask)
        if castBar.Background then
            hooksecurefunc(castBar.Background, "SetTexture", castBar.bbpApplyClassicMask)
            hooksecurefunc(castBar.Background, "SetAtlas", castBar.bbpApplyClassicMask)
            hooksecurefunc(castBar.Background, "SetColorTexture", castBar.bbpApplyClassicMask)
        end
    end
    castBar.bbpApplyClassicMask()
    local mask = castBar.bbpClassicMask
    mask:ClearAllPoints()
    mask:SetPoint("TOPLEFT", castBar, "TOPLEFT", 0, 0)
    mask:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", rightExtend, 0)
    if castBar.Background then
        castBar.Background:ClearAllPoints()
        castBar.Background:SetPoint("TOPLEFT", castBar, "TOPLEFT", 1, 0)
        castBar.Background:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", rightExtend, 0)
    end

    if frame.castBarIconFrame then
        frame.castBarIconFrame:SetFrameStrata(shield:GetFrameStrata())
        frame.castBarIconFrame:SetFrameLevel(shield:GetFrameLevel() + 3)
    end

    if not castBar.bbpCastTargetHolder then
        castBar.bbpCastTargetHolder = CreateFrame("Frame", nil, castBar)
        castBar.bbpCastTargetHolder:SetAllPoints(castBar)
        castBar.bbpCastTargetHolder:SetFrameStrata("MEDIUM")
        castBar.bbpCastTargetHolder:SetFrameLevel(103)
    end
    castBar.CastTargetIndicator:SetParent(castBar.bbpCastTargetHolder)
    if not castBar.bbpCastTextHolder then
        castBar.bbpCastTextHolder = CreateFrame("Frame", nil, castBar)
        castBar.bbpCastTextHolder:SetAllPoints(castBar)
        castBar.bbpCastTextHolder:SetFrameStrata("MEDIUM")
        castBar.bbpCastTextHolder:SetFrameLevel(104)
    end
    castBar.Text:SetParent(castBar.bbpCastTextHolder)
    castBar.CastTargetIndicator:ClearAllPoints()
    castBar.CastTargetIndicator:SetPoint("TOPLEFT", castBar, "TOPLEFT", -1, 3)
    castBar.CastTargetIndicator:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", 1.5, -2.25)
end

function BBP.ClassicCastbarFillOn()
    local db = BetterBlizzPlatesDB
    return db.classicCastbarTextures and BBP.UsesClassicCastbar() and not db.enableCastbarCustomization
end

function BBP.PaintClassicCastbarFill(castBar, channeling, notInterruptible)
    castBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
    local fill = castBar:GetStatusBarTexture()
    if not fill then return end
    castBar.bbpClassicFillPainted = true
    fill:SetDesaturated(true)
    if castBar.bbpClassicFillInterrupted then
        fill:SetVertexColor(1, 0, 0)
        return
    end
    local colors = BBP.classicCastbarFillColors
    if not colors then
        colors = {
            cast = CreateColor(1, 0.8431373238563538, 0.2000000178813934),
            channel = CreateColor(0.4862745404243469, 1, 0.294117659330368),
            noInterrupt = CreateColor(0.4, 0.4, 0.4),
        }
        BBP.classicCastbarFillColors = colors
    end
    local color = channeling and colors.channel or colors.cast
    if notInterruptible ~= nil then
        fill:SetVertexColorFromBoolean(notInterruptible, colors.noInterrupt, color)
    else
        fill:SetVertexColor(color:GetRGB())
    end
end

function BBP.ApplyClassicCastbarFill(castBar)
    if castBar:IsForbidden() or BetterBlizzPlatesDB.enableCastbarCustomization then return end
    if not BBP.ClassicCastbarFillOn() then
        if castBar.bbpClassicFillPainted then
            castBar.bbpClassicFillPainted = nil
            local fill = castBar:GetStatusBarTexture()
            if fill then
                fill:SetDesaturated(false)
                fill:SetVertexColor(1, 1, 1)
            end
        end
        return
    end
    local notInterruptible
    if castBar.casting then
        notInterruptible = select(8, UnitCastingInfo(castBar.unit))
    elseif castBar.channeling then
        notInterruptible = select(7, UnitChannelInfo(castBar.unit))
    end
    BBP.PaintClassicCastbarFill(castBar, castBar.channeling, notInterruptible)
end

local function CreateBetterClassicCastbarBorders(frame)
    if not BBP.UsesClassicCastbar() then return end

    local function CreateBorder(frame, textureLeft, textureCenter, textureRight)
        local border = CreateFrame("Frame", nil, frame.CastBarsContainer.castBar)
        border:SetFrameStrata("MEDIUM")
        border:SetFrameLevel(102)
        local left = border:CreateTexture(nil, "ARTWORK", nil, 7)
        left:SetTexture(textureLeft)
        left:SetWidth(32)
        border.left = left

        local right = border:CreateTexture(nil, "ARTWORK", nil, 7)
        right:SetTexture(textureRight)
        right:SetWidth(32)
        border.right = right

        local center = border:CreateTexture(nil, "ARTWORK", nil, 7)
        center:SetTexture(textureCenter)
        center:SetPoint("TOPLEFT", left, "TOPRIGHT", 0, 0)
        center:SetPoint("BOTTOMLEFT", left, "BOTTOMRIGHT", 0, 0)
        center:SetPoint("TOPRIGHT", right, "TOPLEFT", 0, 0)
        center:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT", 0, 0)
        border.center = center

        function border:SetCastBorderColor(r, g, b, a, desaturate)
            self.left:SetDesaturated(desaturate)
            self.center:SetDesaturated(desaturate)
            self.right:SetDesaturated(desaturate)
            self.left:SetVertexColor(r, g, b, a)
            self.center:SetVertexColor(r, g, b, a)
            self.right:SetVertexColor(r, g, b, a)
        end

        border:SetAlpha(0)
        return border
    end

    if frame.BigDebuffs then
        frame.BigDebuffs:SetFrameStrata("HIGH")
    end

    BBP.SetupMidnightCastbarIcon(frame)

    if not frame.castBar.bbpCastBorder then
        frame.castBar.bbpCastBorder = CreateBorder(
            frame,
            "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastBorderLeft.png",
            "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastBorderCenter.png",
            "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastBorderRight.png"
        )
        frame.castBar.bbpCastBorder:SetAlpha(1)
    end

    if not frame.castBar.bbpCastUninterruptibleBorder then
        frame.castBar.bbpCastUninterruptibleBorder = CreateBorder(
            frame,
            "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastUninterruptibleLeft.png",
            "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastUninterruptibleCenter.png",
            "Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npCastUninterruptibleRight.png"
        )
    end

    local function UpdateBorders()
        if frame:IsForbidden() then return end
        local castBar = frame.castBar
        castBar.Border:SetAlpha(0)
        castBar.BorderShield:SetAlpha(0)

        local notInterruptible
        if castBar.casting then
            notInterruptible = select(8, UnitCastingInfo(frame.unit))
        elseif castBar.channeling then
            notInterruptible = select(7, UnitChannelInfo(frame.unit))
        end
        if castBar.bbpTestUninterruptable ~= nil then
            notInterruptible = castBar.bbpTestUninterruptable
        end
        if notInterruptible ~= nil then
            castBar.bbpCastUninterruptibleBorder:SetAlphaFromBoolean(notInterruptible, 1, 0)
            castBar.bbpCastBorder:SetAlphaFromBoolean(notInterruptible, 0, 1)
        end
    end

    if not frame.castBar.eventsHooked then
        frame.castBar.UpdateBorders = UpdateBorders
        frame.castBar:HookScript("OnEvent", UpdateBorders)
        frame.castBar.eventsHooked = true
    end

    if not frame.castBar.bbpClassicFillHooked then
        local castBar = frame.castBar
        if castBar.UpdateBarFillTexture then
            hooksecurefunc(castBar, "UpdateBarFillTexture", BBP.ApplyClassicCastbarFill)
        end
        castBar:HookScript("OnEvent", function(self, event, _, _, _, interruptedBy)
            if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" or event == "UNIT_SPELLCAST_EMPOWER_START" then
                self.bbpClassicFillInterrupted = nil
            elseif event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" or (event == "UNIT_SPELLCAST_CHANNEL_STOP" and interruptedBy ~= nil) then
                if not (self.casting or self.channeling) then
                    self.bbpClassicFillInterrupted = true
                end
            end
            BBP.ApplyClassicCastbarFill(self)
        end)
        castBar.bbpClassicFillHooked = true
    end
    BBP.ApplyClassicCastbarFill(frame.castBar)

    BBP.LayoutClassicCastbar(frame)
    if frame.castBar.bbpBorderColor then
        BBP.ApplyCastbarBorderColor(frame.castBar)
    end
    UpdateBorders()
end
BBP.CreateBetterClassicCastbarBorders = CreateBetterClassicCastbarBorders

BBP.classicMask = { left = 0, right = 0, top = 0, bottom = 0 }

function BBP.UpdateClassicHealthMask(frame)
    local container = frame.HealthBarsContainer
    local healthBar = container.healthBar
    local on = frame.BetterBlizzPlates.config.classicNameplates and true or false
    local mask = healthBar.bbpClassicMask
    if not mask then
        if not on then return end
        mask = healthBar:CreateMaskTexture()
        mask:SetSnapToPixelGrid(false)
        mask:SetTexelSnappingBias(0)
        mask:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\masks\\classicNpMask.png", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetTextureSliceMargins(4, 4, 4, 4)
        mask:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
        healthBar.bbpClassicMask = mask
        healthBar.bbpClassicMasked = {}
    end
    local tune = BBP.classicMask
    mask:ClearAllPoints()
    mask:SetPoint("TOPLEFT", healthBar, "TOPLEFT", tune.left, -tune.top)
    mask:SetPoint("BOTTOMRIGHT", healthBar, "BOTTOMRIGHT", -tune.right, tune.bottom)
    local masked = healthBar.bbpClassicMasked
    for _, target in ipairs({ healthBar:GetStatusBarTexture(), container.background }) do
        if on and not masked[target] then
            target:AddMaskTexture(mask)
            masked[target] = true
        elseif not on and masked[target] then
            target:RemoveMaskTexture(mask)
            masked[target] = nil
        end
    end
end

local function CreateBetterClassicHealthbarBorder(frame)
    local info = frame.BetterBlizzPlates.unitInfo
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)

    if not frame.BetterBlizzPlates.bbpBorder then
        if frame.HealthBarsContainer.border then
            frame.HealthBarsContainer.border:Hide()
        end
        if not frame.HealthBarsContainer.background then
            frame.HealthBarsContainer.background = frame.HealthBarsContainer:CreateTexture(nil, "BACKGROUND")
            frame.HealthBarsContainer.background:SetAllPoints(frame.HealthBarsContainer)
            frame.HealthBarsContainer.background:SetColorTexture(0, 0, 0, 0.4)
        end
        frame.HealthBarsContainer.background:SetParent(frame.HealthBarsContainer.healthBar)
        --frame.HealthBarsContainer.healthBar.selectedTexture:SetAlpha(0)
        frame.BetterBlizzPlates.bbpBorder = CreateFrame("Frame", nil, frame)
        local border = frame.BetterBlizzPlates.bbpBorder

        local left = border:CreateTexture(nil, "OVERLAY", nil, -1)
        left:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npBorderLeft.png")
        left:SetPoint("BOTTOMLEFT", frame.HealthBarsContainer, "BOTTOMLEFT", -28, -3)
        left:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", -28, 17)
        border.left = left

        local right = border:CreateTexture(nil, "OVERLAY", nil, -1)
        right:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npBorderRight.png")
        right:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", 27.5, -3)
        right:SetPoint("TOPRIGHT", frame.HealthBarsContainer, "TOPRIGHT", 27.5, 17)
        border.right = right

        local center = border:CreateTexture(nil, "OVERLAY", nil, -1)
        center:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npBorderCenter.png")
        center:SetPoint("BOTTOMLEFT", left, "BOTTOMRIGHT", 0, 0)
        center:SetPoint("TOPLEFT", left, "TOPRIGHT", 0, 0)
        center:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT", 0, 0)
        center:SetPoint("TOPRIGHT", right, "TOPLEFT", 0, 0)
        border.center = center

        border:SetParent(frame.healthBar)

        if frame.name and frame.name:GetParent() == frame then
            if not frame.classicNameParent then
                frame.classicNameParent = CreateFrame("Frame", nil, frame)
                frame.classicNameParent:SetAllPoints(frame)
            end
            frame.classicNameParent:SetFrameLevel(border:GetFrameLevel() + 1)
            frame.name:SetParent(frame.classicNameParent)
        end

        function border:SetDesaturated()
            self.left:SetDesaturated(true)
            self.center:SetDesaturated(true)
            self.right:SetDesaturated(true)
        end

        function border:SetBorderColor(r, g, b, a)
            if BetterBlizzPlatesDB.npBorderDesaturate then
                self:SetDesaturated()
            end
            self.left:SetVertexColor(r, g, b, a)
            self.center:SetVertexColor(r, g, b, a)
            self.right:SetVertexColor(r, g, b, a)
        end

        local bgTexture = frame.HealthBarsContainer.healthBar.bgTexture
        function border:SetOwnColor(r, g, b, a)
            self.bbpOwn = true
            self:SetBorderColor(r, g, b, a)
        end

        function border:FollowBlizzardColor()
            self.bbpOwn = nil
            self:SetBorderColor(bgTexture:GetVertexColor())
        end

        hooksecurefunc(bgTexture, "SetVertexColor", function()
            if border.bbpOwn then return end
            border:SetBorderColor(bgTexture:GetVertexColor())
        end)

        --if not config.hideLevelFrame then
            frame.ClassicLevelFrame = CreateFrame("Frame", nil, border)
            frame.ClassicLevelFrame.text = border:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            frame.ClassicLevelFrame.text:SetDrawLayer("OVERLAY", 7)
            frame.ClassicLevelFrame.text:SetFont(BBP.LevelFont("Fonts\\FRIZQT__.TTF"), 11, "OUTLINE, SLUG")
            frame.ClassicLevelFrame.text:SetSmoothScaling(true)
            frame.ClassicLevelFrame.text:SetJustifyH("CENTER")
            frame.ClassicLevelFrame.text:SetPoint("CENTER", frame.HealthBarsContainer, "RIGHT", 9.5, 0)
            frame.ClassicLevelFrame.text:SetShadowColor(0, 0, 0, 1)
            frame.ClassicLevelFrame.text:SetShadowOffset(1, -1)
            frame.ClassicLevelFrame.skull = border:CreateTexture(nil, "OVERLAY")
            frame.ClassicLevelFrame.skull:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
            frame.ClassicLevelFrame.skull:SetPoint("LEFT", frame.HealthBarsContainer, "RIGHT", 1.5, 0)
            frame.ClassicLevelFrame.skull:SetSize(16,16)
        --end

        frame.healthBar.topNameAnchor = CreateFrame("Frame", nil, frame)
        frame.healthBar.topNameAnchor:SetSize(50,10)
        frame.healthBar.topNameAnchor:SetPoint("TOPLEFT", frame.healthBar, "TOPLEFT", 0, 0)
        frame.healthBar.topNameAnchor:SetPoint("TOPRIGHT", right, "TOPRIGHT", -3, 0)
    end

    local levelHidden = BBP.IsLevelHidden(frame)
    local hideLevelBackground = BetterBlizzPlatesDB.hideLevelFrameBackground and not levelHidden
    if levelHidden or hideLevelBackground then
        frame.healthBar.topNameAnchor:SetPoint("TOPRIGHT", frame.healthBar, "TOPRIGHT", 0, 0)
    else
        frame.healthBar.topNameAnchor:SetPoint("TOPRIGHT", frame.BetterBlizzPlates.bbpBorder.right, "TOPRIGHT", -3, -2)
    end

    if config.useFakeName then
        BBP.RepositionName(frame)
    end

    if (info.isSelf and not config.personalBarTweaks) then
        frame.BetterBlizzPlates.bbpBorder:Hide()
        if frame.HealthBarsContainer.border then
            frame.HealthBarsContainer.border:Show()
        end
        frame.selfBorderHidden = true
        return
    elseif frame.selfBorderHidden then
        frame.selfBorderHidden = nil
        frame.BetterBlizzPlates.bbpBorder:Show()
        if frame.HealthBarsContainer.border then
            frame.HealthBarsContainer.border:Hide()
        end
    end

    if BBP.needsUpdate then
        frame.BetterBlizzPlates.bbpBorder:Show()
        if frame.HealthBarsContainer.border then
            frame.HealthBarsContainer.border:Hide()
        end
    end

    if frame.ClassicLevelFrame and not levelHidden then
        local unitLevel = BBP.GetNameplateLevel(frame.unit)
        frame.ClassicLevelFrame.text:SetText(unitLevel ~= -1 and unitLevel or "")
        local levelColor = BBP.GetNameplateLevelColor(frame)
        if levelColor then
            frame.ClassicLevelFrame.text:SetTextColor(levelColor:GetRGB())
        end
        if unitLevel == -1 then
            frame.ClassicLevelFrame.skull:Show()
            frame.ClassicLevelFrame.text:Hide()
        elseif unitLevel == 0 then
            frame.ClassicLevelFrame:Hide()
            frame.ClassicLevelFrame.skull:Hide()
            frame.ClassicLevelFrame.text:Hide()
        else
            frame.ClassicLevelFrame.skull:Hide()
        end
    end

    local height = frame.HealthBarsContainer:GetHeight()
    if not issecretvalue(height) then
        frame.hpBarHeight = height -- temp fix, needs a better way to handle this
    else
        height = frame.hpBarHeight or 13
    end
    local bottomOffset = -((0.455) * (frame.hpBarHeight or height) - 1.09)
    local topOffset = (2 * (frame.hpBarHeight or height)) - 1
    local noLevelBorder = levelHidden or hideLevelBackground
    local rightXOffset = noLevelBorder and 27.9 or 20.9
    local leftXOffset = -28

    if noLevelBorder then
        frame.BetterBlizzPlates.bbpBorder.right:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npBorderRightNoLevel.png")
    else
        frame.BetterBlizzPlates.bbpBorder.right:SetTexture("Interface\\AddOns\\BetterBlizzPlates\\media\\borders\\npBorderRight.png")
    end
    if levelHidden then
        frame.ClassicLevelFrame.text:Hide()
        frame.ClassicLevelFrame.skull:Hide()
    else
        frame.ClassicLevelFrame.text:Show()
        BBP.PlaceClassicLevelText(frame)
    end

    frame.BetterBlizzPlates.bbpBorder.left:ClearAllPoints()
    frame.BetterBlizzPlates.bbpBorder.left:SetPoint("BOTTOMLEFT", frame.HealthBarsContainer, "BOTTOMLEFT", leftXOffset, bottomOffset)
    frame.BetterBlizzPlates.bbpBorder.left:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", leftXOffset, topOffset)

    frame.BetterBlizzPlates.bbpBorder.right:ClearAllPoints()
    frame.BetterBlizzPlates.bbpBorder.right:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", rightXOffset, bottomOffset)
    frame.BetterBlizzPlates.bbpBorder.right:SetPoint("TOPRIGHT", frame.HealthBarsContainer, "TOPRIGHT", rightXOffset, topOffset)



    --local width = info.isFriend and BetterBlizzPlatesDB.nameplateFriendlyWidth or BetterBlizzPlatesDB.nameplateEnemyWidth
    -- local width = frame.healthBar:GetWidth() + 25
    -- frame.BetterBlizzPlates.bbpBorder.center:SetWidth(width - 40)

    --CreateBetterClassicCastbarBorders(frame)
end

function BBP.ClickableArea(nameplate)
    if not nameplate then return end
    local frame = nameplate.UnitFrame
    if not frame or frame:IsForbidden() then return end

    BBP.UpdateClickableArea(nameplate)

    local clickableArea = NameplateClickAreas[nameplate:GetName()]
    if not clickableArea then return end

    if not clickableArea.clickableAreaOverlay then
        clickableArea.clickableAreaOverlay = clickableArea:CreateTexture(nil, "OVERLAY")
        clickableArea.clickableAreaOverlay:SetColorTexture(math.random(), math.random(), math.random(), 0.5)
        clickableArea.clickableAreaOverlay:SetAllPoints()

        local mask = clickableArea:CreateMaskTexture()
        mask:SetTexture("interface\\masks\\squaremask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetPoint("TOPLEFT",     nameplate, "TOPLEFT",     0, 0)
        mask:SetPoint("BOTTOMRIGHT", nameplate, "BOTTOMRIGHT", 0, 0)
        clickableArea.clickableAreaOverlay:AddMaskTexture(mask)

        clickableArea.clickableAreaText = clickableArea:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        clickableArea.clickableAreaText:SetPoint("BOTTOM", clickableArea, "TOP", 0, 2)
    end

    local isClickthroughFriend = UnitIsFriend("player", frame.unit) and BetterBlizzPlatesDB.friendlyNameplateClickthrough
    clickableArea.clickableAreaText:SetText(isClickthroughFriend and L["Un_Clickable"] or L["Clickable_Area"])
    clickableArea.clickableAreaOverlay:Show()
    clickableArea.clickableAreaText:Show()

    nameplate.clickableAreaOverlay = clickableArea.clickableAreaOverlay
    nameplate.clickableAreaText    = clickableArea.clickableAreaText

    return clickableArea.clickableAreaOverlay
end









-- List of healer specialization IDs
local HEALER_SPEC_IDS = {
    [105] = true,  -- Restoration Druid
    [264] = true,  -- Restoration Shaman
    [270] = true,  -- Mistweaver Monk
    [257] = true,  -- Holy Priest
    [65] = true,   -- Holy Paladin
    [256] = true,  -- Discipline Priest
    [1468] = true, -- Preservation Evoker
}

-- Function to retrieve the specialization ID of a unit
local function GetSpecID(frame)
    local unit = frame.unit
    -- Check if the unit is a player
    if not UnitIsPlayer(unit) then
        return nil
    end

    local guid = UnitGUID(frame.unit)
    if issecretvalue(guid) then
        if BBP.isInArena then
            for i = 1, 3 do
                local arenaUnit = "arena"..i
                if BBP.UnitIsProbablyUnit(frame.unit, arenaUnit) then
                    local specID = GetArenaOpponentSpec(i)
                    if issecretvalue(specID) then
                        return nil, i
                    end
                    if specID then
                        return specID
                    end
                end
            end
        end
        return
    end

    return nil
end
BBP.GetSpecID = GetSpecID

-- Function to check if a unit is a healer
local function IsSpecHealer(frame)
    local unit = frame.unit

    -- Check if the unit is a player first (avoid processing NPCs)
    if not UnitIsPlayer(unit) then
        return false
    end

    local guid = UnitGUID(unit)
    if issecretvalue(guid) then
        if BBP.isInArena then
            for i = 1, 3 do
                local arenaUnit = "arena"..i
                if BBP.UnitIsProbablyUnit(frame.unit, arenaUnit) then
                    local specID = GetArenaOpponentSpec(i)
                    if issecretvalue(specID) then
                        return false, i
                    end
                    if specID then
                        return HEALER_SPEC_IDS[specID] or false
                    end
                end
            end
        end
        return false
    end

    local specID = GetSpecID(frame)

    -- If no valid spec ID found, return false
    if not specID then
        return false
    end

    -- Check if spec is a healer (direct lookup)
    return HEALER_SPEC_IDS[specID] or false
end
BBP.IsSpecHealer = IsSpecHealer


local function CreateBorder(frame, r, g, b, a)
    local border
    if frame.CreateTexture then
        border = frame:CreateTexture(nil, "OVERLAY", nil, -1)
    else
        border = frame:GetParent():CreateTexture(nil, "OVERLAY", nil, -1)
    end
    border:SetColorTexture(r, g, b, a)
    border:SetIgnoreParentScale(true)
    return border
end

function BBP.UpdateTargetBorder(frame)
    local db = BetterBlizzPlatesDB
    local healthBar = frame.HealthBarsContainer and frame.HealthBarsContainer.healthBar
    local border = healthBar and healthBar.selectedBorder
    if border then
        if db.hideTargetBorder then
            border:SetAlpha(0)
        elseif frame.bbpTargetBorderHidden and not db.classicNameplates and not db.classicRetailNameplates then
            border:SetAlpha(1)
        end
    end
    frame.bbpTargetBorderHidden = db.hideTargetBorder or nil
end

function BBP.SetupBorderOnFrame(frame, hpBar)
    if frame.border then
        frame.border:Hide()
    end
    if hpBar then
        frame.healthBar.bgTexture:SetAlpha(0)
        frame.healthBar.selectedBorder:SetAlpha(0)
        -- frame = frame.HealthBarsContainer
        if not frame.background then
            frame.background = frame:CreateTexture(nil, "BACKGROUND")
            frame.background:SetAllPoints(frame)
            frame.background:SetColorTexture(0, 0, 0, 0.4)
        end
        frame.background:SetParent(frame.healthBar)
        if frame.borders then
            if not frame.healthBar:IsShown() then
                frame.borders:Hide()
                frame.background:Hide()
            else
                frame.borders:Show()
                frame.background:Show()
            end
        end
        --frame.selectedBorder:SetParent(frame.hiddenFrame)
    end
    if frame.newBorder then return end

    -- Create a container frame for borders (SetAlpha on it hides/shows all children)
    local bordersFrame
    if frame.CreateTexture then
        bordersFrame = CreateFrame("Frame", nil, frame)
    else
        bordersFrame = CreateFrame("Frame", nil, frame:GetParent())
    end
    bordersFrame:SetAllPoints(frame)
    frame.borders = bordersFrame

    -- Create borders as children of the container frame
    local borderTop = CreateBorder(bordersFrame, 0, 0, 0, 1)  -- Black color
    local borderBottom = CreateBorder(bordersFrame, 0, 0, 0, 1)
    local borderLeft = CreateBorder(bordersFrame, 0, 0, 0, 1)
    local borderRight = CreateBorder(bordersFrame, 0, 0, 0, 1)

    -- Initial border thickness
    local borderThickness = 1
    local minPixels = 1

    -- Define the SizeBorders function to use PixelUtil
    local function SizeBorders(borderThickness)
        PixelUtil.SetHeight(borderTop, borderThickness, minPixels)
        PixelUtil.SetHeight(borderBottom, borderThickness, minPixels)
        PixelUtil.SetWidth(borderLeft, borderThickness, minPixels)
        PixelUtil.SetWidth(borderRight, borderThickness, minPixels)

        -- Adjust border positions to grow outward
        borderTop:ClearAllPoints()
        PixelUtil.SetPoint(borderTop, "BOTTOMLEFT", frame, "TOPLEFT", 0, 0)
        PixelUtil.SetPoint(borderTop, "BOTTOMRIGHT", frame, "TOPRIGHT", 0, 0)

        borderBottom:ClearAllPoints()
        PixelUtil.SetPoint(borderBottom, "TOPLEFT", frame, "BOTTOMLEFT", 0, 0)
        PixelUtil.SetPoint(borderBottom, "TOPRIGHT", frame, "BOTTOMRIGHT", 0, 0)

        borderLeft:ClearAllPoints()
        PixelUtil.SetPoint(borderLeft, "TOPLEFT", frame, "TOPLEFT", -borderThickness, borderThickness)
        PixelUtil.SetPoint(borderLeft, "BOTTOMLEFT", frame, "BOTTOMLEFT", -borderThickness, -borderThickness)

        borderRight:ClearAllPoints()
        PixelUtil.SetPoint(borderRight, "TOPRIGHT", frame, "TOPRIGHT", borderThickness, borderThickness)
        PixelUtil.SetPoint(borderRight, "BOTTOMRIGHT", frame, "BOTTOMRIGHT", borderThickness, -borderThickness)
    end

    SizeBorders(borderThickness)

    -- Define method to set border color
    function frame:SetBorderColor(r, g, b, a)
        borderTop:SetColorTexture(r, g, b, a)
        borderBottom:SetColorTexture(r, g, b, a)
        borderLeft:SetColorTexture(r, g, b, a)
        borderRight:SetColorTexture(r, g, b, a)
    end

    -- Define method to set border size
    function frame:SetBorderSize(size)
        SizeBorders(size)
        frame.bbpBorderThickness = size
        if frame.bbpSecondBorder then BBP.PlaceSecondBorder(frame) end
    end

    if hpBar then
        if not frame.healthBar:IsShown() then
            frame.borders:Hide()
            frame.background:Hide()
        else
            frame.borders:Show()
            frame.background:Show()
        end
    end

    frame.newBorder = true
end

do
local WHITE_RGB = { 1, 1, 1, 1 }

function BBP.PlaceSecondBorder(container)
    local lines = container.bbpSecondBorder
    local size = container.bbpBorderThickness or 1
    local o = size + BetterBlizzPlatesDB.preMidnightSecondBorderGap
    local top, bottom, left, right = lines[1], lines[2], lines[3], lines[4]
    PixelUtil.SetHeight(top, size, 1)
    PixelUtil.SetHeight(bottom, size, 1)
    PixelUtil.SetWidth(left, size, 1)
    PixelUtil.SetWidth(right, size, 1)
    top:ClearAllPoints()
    PixelUtil.SetPoint(top, "BOTTOMLEFT", container, "TOPLEFT", -o, o)
    PixelUtil.SetPoint(top, "BOTTOMRIGHT", container, "TOPRIGHT", o, o)
    bottom:ClearAllPoints()
    PixelUtil.SetPoint(bottom, "TOPLEFT", container, "BOTTOMLEFT", -o, -o)
    PixelUtil.SetPoint(bottom, "TOPRIGHT", container, "BOTTOMRIGHT", o, -o)
    left:ClearAllPoints()
    PixelUtil.SetPoint(left, "TOPRIGHT", container, "TOPLEFT", -o, o + size)
    PixelUtil.SetPoint(left, "BOTTOMRIGHT", container, "BOTTOMLEFT", -o, -o - size)
    right:ClearAllPoints()
    PixelUtil.SetPoint(right, "TOPLEFT", container, "TOPRIGHT", o, o + size)
    PixelUtil.SetPoint(right, "BOTTOMLEFT", container, "BOTTOMRIGHT", o, -o - size)
end

local function SecondBorderColor(frame)
    local db = BetterBlizzPlatesDB
    local unit = frame.unit
    local highlight = db.changeNameplateBorderColor and db.npTargetHighlightBorder
    if UnitIsUnit(unit, "target") then
        return highlight and db.npTargetHighlightTargetRGB or WHITE_RGB
    end
    if highlight and UnitIsUnit(unit, "focus") then
        return db.npTargetHighlightFocusRGB
    end
end

function BBP.UpdateSecondBorder(frame)
    local container = frame.HealthBarsContainer
    local color = BetterBlizzPlatesDB.preMidnightSecondBorder and container.borders and frame.unit and SecondBorderColor(frame)
    if not color then
        if container.bbpSecondBorder then
            for _, line in ipairs(container.bbpSecondBorder) do line:Hide() end
        end
        return
    end
    if not container.bbpSecondBorder then
        local lines = {}
        for i = 1, 4 do lines[i] = CreateBorder(container.borders, 1, 1, 1, 1) end
        container.bbpSecondBorder = lines
    end
    BBP.PlaceSecondBorder(container)
    for _, line in ipairs(container.bbpSecondBorder) do
        line:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
        line:Show()
    end
end

function BBP.ColorPreMidnightBorder(frame)
    local container = frame.HealthBarsContainer
    if not (BetterBlizzPlatesDB.classicRetailNameplates and container.newBorder) then return end
    local config = frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    if config.changeNameplateBorderColor then
        BBP.ColorNameplateBorder(frame)
    elseif not BetterBlizzPlatesDB.preMidnightSecondBorder and frame.unit and UnitIsUnit(frame.unit, "target") then
        container:SetBorderColor(1, 1, 1, 1)
    else
        container:SetBorderColor(0, 0, 0, 1)
    end
    BBP.UpdateSecondBorder(frame)
end

function BBP.RefreshPreMidnightBorders()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        if frame and not frame:IsForbidden() and frame.BetterBlizzPlates then
            BBP.ColorPreMidnightBorder(frame)
        end
    end
end
end

function BBP.SetupMidnightCastbarIcon(frame)
    --if not BetterBlizzPlatesDB.enableCastbarCustomization then return end
    if frame.castBarIconFrame then return end
    frame.castBarIconFrame = CreateFrame("Frame", nil, frame.castBar)
    frame.castBarIconFrame:SetFrameStrata("HIGH")
    frame.castBarIconFrame:SetFrameLevel(frame.castBar:GetFrameLevel()+1)

    local db = BetterBlizzPlatesDB

    local customCastbar = db.enableCastbarCustomization
    --frame.castBarIconFrame:SetSize(14,14)

    local scale, xPos, yPos = 1, 0, 0
    if customCastbar then
        frame.castBarIconFrame:SetSize(14,14)
        scale = BBP.GetCastIconScale(frame)
        xPos = BBP.CastbarSetting(frame, "castBarIconXPos") or 0
        yPos = BBP.CastbarSetting(frame, "castBarIconYPos") or 0
        frame.castBarIconFrame:SetPoint("CENTER", frame.castBar, "LEFT", -2 + xPos, yPos)
    else
        local setupOptions = NamePlateSetupOptions;
        PixelUtil.SetSize(frame.castBarIconFrame, setupOptions.castIconWidth, setupOptions.castIconHeight);
        local iconUnder = setupOptions.spellNameInsideCastBar ~= true
        if iconUnder then
            frame.castBarIconFrame:SetPoint("TOPLEFT", frame.castBar, "BOTTOMLEFT", 0, 0)
        else
            frame.castBarIconFrame:SetPoint("LEFT", frame.castBar, "LEFT", 0, 0)
        end
    end

    frame.castBarIconFrame:SetScale(scale)

    frame.castBar.Text:ClearAllPoints()
    frame.castBar.Text:SetPoint("LEFT", frame.castBarIconFrame, "RIGHT", 2, 0)

    frame.castBarIconFrame.Icon = frame.castBarIconFrame:CreateTexture(nil, "OVERLAY", nil, 2)
    frame.castBarIconFrame.Icon:SetAllPoints(frame.castBarIconFrame)

    local currentTexture = frame.castBar.Icon:GetTexture()
    if currentTexture then
        frame.castBarIconFrame.Icon:SetTexture(currentTexture)
    end

    frame.castBar.Icon:SetAlpha(0)
    frame.castBar.Text:SetParent(frame.castBar)
    frame.castBar.Text:SetDrawLayer("OVERLAY", 7)
    frame.castBar.BorderShield:SetParent(frame.castBarIconFrame)

    hooksecurefunc(frame.castBar.Icon, "SetTexture", function(self, texture)
        if frame:IsForbidden() then return end
        frame.castBarIconFrame.Icon:SetTexture(texture)
    end)

    hooksecurefunc(frame.castBar.Icon, "Show", function(self)
        if frame:IsForbidden() then return end
        self:Hide()
        frame.castBarIconFrame.Icon:Show()
    end)

    local function AdjustCustomBorderShield(frame)
        if frame:IsForbidden() or not frame.castBarIconFrame then return end
        local shield = frame.castBar.BorderShield
        shield:ClearAllPoints()
        if BetterBlizzPlatesDB.enableCastbarCustomization and BetterBlizzPlatesDB.showCastBarIconWhenNoninterruptible then
            shield:SetPoint("TOPLEFT", frame.castBarIconFrame, "TOPLEFT", -2.5, 3)
            shield:SetPoint("BOTTOMRIGHT", frame.castBarIconFrame, "BOTTOMRIGHT", 2.5, -6.5)
        elseif BetterBlizzPlatesDB.enableCastbarCustomization then
            shield:SetPoint("TOPLEFT", frame.castBarIconFrame, "TOPLEFT", 0.5, 1.5)
            shield:SetPoint("BOTTOMRIGHT", frame.castBarIconFrame, "BOTTOMRIGHT", 1, -3)
        else
            shield:SetPoint("CENTER", frame.castBarIconFrame, "CENTER", 0, 0)
        end
    end

    hooksecurefunc(frame.castBar.Icon, "Hide", function(self)
        if frame:IsForbidden() then return end
        frame.castBarIconFrame.Icon:Hide()
    end)

    hooksecurefunc(frame.castBar.Icon, "SetShown", function(self, shown)
        if frame:IsForbidden() then return end
        self:Hide()
        if BetterBlizzPlatesDB.enableCastbarCustomization and BetterBlizzPlatesDB.hideCastbarIcon then
            frame.castBarIconFrame.Icon:Hide()
        elseif BBP.UsesClassicCastbar() or (BetterBlizzPlatesDB.enableCastbarCustomization and BetterBlizzPlatesDB.showCastBarIconWhenNoninterruptible) then
            frame.castBarIconFrame.Icon:SetShown(true)
        else
            frame.castBarIconFrame.Icon:SetShown(shown)
        end
        AdjustCustomBorderShield(frame)
    end)

    hooksecurefunc(frame.castBar.BorderShield, "SetPoint", function(self)
        if frame:IsForbidden() then return end
        if self.changingIconPos then return end
        self.changingIconPos = true
        AdjustCustomBorderShield(frame)
        self.changingIconPos = nil
    end)

    BBP.AdjustCastbarBorderShield = AdjustCustomBorderShield
    AdjustCustomBorderShield(frame)
end

-- What to do on a new nameplate
function BBP.RaiseNameAboveHealthBar(frame)
    local name, healthBar = frame.name, frame.healthBar
    if not name or not healthBar then return end
    local parent = name:GetParent()
    if parent ~= frame and parent ~= frame.bbpNameParent then return end
    if not frame.bbpNameParent then
        frame.bbpNameParent = CreateFrame("Frame", nil, frame)
        frame.bbpNameParent:SetAllPoints(frame)
    end
    frame.bbpNameParent:SetFrameLevel(healthBar:GetFrameLevel() + 3)
    name:SetParent(frame.bbpNameParent)
end

local function HandleNamePlateAdded(unit)
    local nameplate, frame = BBP.GetSafeNameplate(unit)
    if not frame then return end
    --frame:SetAlpha(1)

    -- CLean up previous nameplates
    HandleNamePlateRemoved(unit)
    plateFrameByUnit[unit] = frame

    if not frame.castBar then
        frame.castBar = frame.CastBarsContainer.castBar
    end

    -- Get settings and unitInfo
    local config = InitializeNameplateSettings(frame)
    local info = GetNameplateUnitInfo(frame, unit)
    if not info then return end
    local hooks = GetNameplateHookTable(frame)
    BBP.FitMidnightBorder(frame)
    BBP.UpdateCastbarBorder(frame)

    ClassColorPlayerNameplate(frame)

    if info.isTarget then
        BBP.previousTargetNameplate = frame
        if BetterBlizzPlatesDB.nameplateResourceOnTarget then
            BBP.TargetResourceUpdater()
        end
    end
    if BetterBlizzPlatesDB.hideHealPrediction then
        BBP.HideHealPrediction(frame)
    end
    BBP.HookCastbarOnEvent(frame)
    if not frame.bbpOverlay then
        frame.bbpOverlay = CreateFrame("Frame", nil, frame.HealthBarsContainer.healthBar)
        frame.bbpOverlay:SetFrameStrata("DIALOG")
        frame.bbpOverlay:SetFrameLevel(9999)

    end
    BBP.RaiseNameAboveHealthBar(frame)
    if BBP.isMainline then

        if BetterBlizzPlatesDB.factionIndicator or BetterBlizzPlatesDB.factionIndicatorTestMode then
            BBP.FactionIndicator(frame)
        end

        local newBar = frame.HealthBarsContainer.healthBar
        -- frame.HealthBarsContainer.healthBar.selectedBorder:ClearAllPoints()
        -- frame.HealthBarsContainer.healthBar.selectedBorder:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", -3, 4)
        -- frame.HealthBarsContainer.healthBar.selectedBorder:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", 3, -3)

        -- frame.HealthBarsContainer.healthBar.bgTexture:ClearAllPoints()
        -- frame.HealthBarsContainer.healthBar.bgTexture:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", -3, 4)
        -- frame.HealthBarsContainer.healthBar.bgTexture:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", 3, -3)

        local castTexture = newBar:GetStatusBarTexture()
        if not BetterBlizzPlatesDB.classicNameplates and not BetterBlizzPlatesDB.classicRetailNameplates then
            BBP.ApplyMidnightMask(frame, castTexture)
        end

        local totalAbsorbOverlay = frame.HealthBarsContainer.healthBar.totalAbsorbOverlay
        if totalAbsorbOverlay and not totalAbsorbOverlay:IsForbidden() and not totalAbsorbOverlay.bbpRetextured then
            totalAbsorbOverlay:SetTexture("Interface\\RaidFrame\\Shield-Overlay", "REPEAT", "REPEAT")
            totalAbsorbOverlay:SetHorizTile(true)
            totalAbsorbOverlay:SetVertTile(true)
            totalAbsorbOverlay:SetVertexColor(1, 1, 1, 1)
            totalAbsorbOverlay.bbpRetextured = true
        end

        if frame.totalAbsorb and not frame.totalAbsorb:IsForbidden() and not frame.totalAbsorb.bbpMidnightMasked then
            if not BetterBlizzPlatesDB.classicNameplates and not BetterBlizzPlatesDB.classicRetailNameplates then
                BBP.ApplyMidnightMask(frame, frame.totalAbsorb)
            end
            frame.totalAbsorb:SetVertexColor(1, 1, 1, 1)
            frame.totalAbsorb.bbpMidnightMasked = true
        end

        -- BPP.isMidnight temp nameplate tweaks
        if not frame.bbpTempMidnightWidthHook then
            frame.bbpTempMidnightWidthHook = true
            hooksecurefunc(frame.HealthBarsContainer, "SetHeight", function(self)
                SetNameplateBarSizes(frame)
            end)

            -- hooksecurefunc(frame.HealthBarsContainer, "SetHeight", function(self)
            --     if frame:IsForbidden() or BetterBlizzPlatesDB.changeHealthbarHeight then return end
            --     self:SetSize(2, BetterBlizzPlatesDB.nameplateGeneralHpHeight or 16)
            -- end)
            -- frame.HealthBarsContainer:SetHeight(BetterBlizzPlatesDB.nameplateGeneralHpHeight or 16)
        end
        AdjustHealthBarHeight(frame)

        BBP.SetupMidnightCastbarIcon(frame)
        BBP.SetupDefaultCastBackground(frame.castBar)

        BBP.CastbarOnEvent(frame)

        --frame.name:SetFontHeight(cachedNameSize)
        -- if not BetterBlizzPlatesDB.useCustomFont and BetterBlizzPlatesDB.disableDefaultBlizzardOutline then
        --     local f,s = frame.name:GetFont()
        --     frame.name:SetFont(f,s,"SLUG")
        -- end
    end

    if config.enableNameplateAuraCustomisation then
        BBP.BindNameplateAuras(unit, frame, info)
    end


    if BetterBlizzPlatesDB.classicRetailNameplates then
        BBP.SetupBorderOnFrame(frame.HealthBarsContainer, true)
        BBP.ColorPreMidnightBorder(frame)
        frame.HealthBarsContainer.healthBar.deselectedOverlay:SetAlpha(0)
    end
    if BetterBlizzPlatesDB.classicRetailNameplates or not config.useCustomTextureForBars then
        if frame.HealthBarsContainer.healthBar.MaskTexture and not frame.bbpMaskForceShow then
            frame.HealthBarsContainer.healthBar.MaskTexture:Hide()
        end
    end
    -- if info.isFriend and BetterBlizzPlatesDB.friendlyNameplateClickthrough then
    --     frame.HitTestFrame:ClearAllPoints()
    --     frame.HitTestFrame:SetPoint("TOPLEFT", frame.HealthBarsContainer, "CENTER", 0, -50)
    --     frame.HitTestFrame:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "CENTER", 0, -50)
    -- else
    --     frame.HitTestFrame:ClearAllPoints()
    --     local extraClickHeight = 40 + (BetterBlizzPlatesDB.nameplateExtraClickHeight or 0)
    --     local extraClickWidth = 12 + (BetterBlizzPlatesDB.nameplateExtraClickWidth or 0)
    --     frame.HitTestFrame:SetPoint("TOPLEFT", frame.HealthBarsContainer, "TOPLEFT", -extraClickWidth, extraClickHeight)
    --     frame.HitTestFrame:SetPoint("BOTTOMRIGHT", frame.HealthBarsContainer, "BOTTOMRIGHT", extraClickWidth, -20)
    -- end

    if not frame.nameplateTweaksBBP then
        frame.ClassificationFrame:SetParent(frame.HealthBarsContainer)
        frame.castBar.Icon:SetIgnoreParentAlpha(false)
        frame.castBar.BorderShield:SetIgnoreParentAlpha(false)
        frame.nameplateTweaksBBP = true
    end

    local alwaysHideFriendlyCastbar = BetterBlizzPlatesDB.alwaysHideFriendlyCastbar
    local alwaysHideEnemyCastbar = BetterBlizzPlatesDB.alwaysHideEnemyCastbar
    if alwaysHideFriendlyCastbar or alwaysHideEnemyCastbar or BBP.hideFriendlyCastbar then
        if ((alwaysHideFriendlyCastbar or BBP.hideFriendlyCastbar) and frame.isFriend) or (alwaysHideEnemyCastbar and not frame.isFriend) then
            if (BetterBlizzPlatesDB.alwaysHideFriendlyCastbarShowTarget and frame.isFriend) or (BetterBlizzPlatesDB.alwaysHideEnemyCastbarShowTarget and not frame.isFriend) then
                -- go thruugh
            else
                frame.castBar:Hide()
            end
        end
    end

    SmallPetsInPvP(frame)

    local hpWidth = frame.HealthBarsContainer:GetWidth()
    local hpHeight = frame.healthBar:GetHeight()
    local castbarWidth = frame.castBar:GetWidth()
    if not issecretvalue(hpWidth) then
        frame.lastKnownHpWidth = hpWidth
    end
    if not issecretvalue(hpHeight) then
        frame.lastKnownHpHeight = hpHeight
    end
    if not issecretvalue(castbarWidth) then
        frame.lastKnownCastbarWidth = castbarWidth
    end

    if info.isFocus then
        BBP.previousFocusNameplate = frame
    end
    BBP.CustomizeClassificationFrame(frame)

    if config.bgIndicator then BBP.BgIndicator(frame) end

    if BetterBlizzPlatesDB.changeNpHpBgColor then
        if not frame.HealthBarsContainer.background then
            frame.HealthBarsContainer.background = frame.HealthBarsContainer:CreateTexture(nil, "BACKGROUND")
            frame.HealthBarsContainer.background:SetAllPoints(frame.HealthBarsContainer)
        end
        frame.HealthBarsContainer.background:SetParent(frame.HealthBarsContainer.healthBar)
        frame.HealthBarsContainer.background:SetTexture("Interface\\Buttons\\WHITE8x8")
        frame.HealthBarsContainer.background:SetVertexColor(unpack(BetterBlizzPlatesDB.npBgColorRGB))
        if not BetterBlizzPlatesDB.classicNameplates and not BetterBlizzPlatesDB.classicRetailNameplates then
            BBP.ApplyMidnightMask(frame, frame.HealthBarsContainer.background)
        end
    end

    if config.changeNameplateBorderSize then
        ChangeHealthbarBorderSize(frame)
    -- elseif BetterBlizzPlatesDB.classicRetailNameplates and frame.HealthBarsContainer.newBorder then
    --     -- Ensure classicRetailNameplates borders are initialized even if changeNameplateBorderSize is off
    --     ChangeHealthbarBorderSize(frame)
    end

    -- Apply custom healthbar texture
    if config.useCustomTextureForBars or BBP.needsUpdate or BetterBlizzPlatesDB.classicRetailNameplates then BBP.ApplyCustomTextureToNameplate(frame) end

    -- Hook castbar hide function for resource
    if config.nameplateResourceUnderCastbar then HookNameplateCastbarHide(frame) end

    -- Anon mode
    if config.anonModeOn then
        anonMode(frame, info)
    -- PvP Title Toggle
    elseif config.pvpTitleModeOn then
        pvpTitleMode(frame, info)
    end

    if config.arenaIndicatorBg then
        BBP.BattlegroundSpecNames(frame, nameplate, info.unitGUID)
    end

    -- Show Arena ID/Spec
    if config.arenaIndicators then BBP.ArenaIndicatorCaller(frame) end

    ToggleTargetNameplateHighlight(frame)

    -- Castbar customization
    if config.enableCastbarCustomization then BBP.CustomizeCastbar(unit) end

    -- Show Quest Indicator
    if config.questIndicator then BBP.QuestIndicator(frame) end

    -- Show Class Indicator
    if config.classIndicator then BBP.ClassIndicator(frame) end

    -- Show Target indicator
    if config.targetIndicator then BBP.TargetIndicator(frame) end

    -- Show absorb amount
    if config.absorbIndicator then BBP.AbsorbIndicator(frame) end

    -- Show HP Bar End Line
    if config.hpEndLine then BBP.HpBarEndLine(frame) end

    -- Show Execute Indicator
    if config.executeIndicator then BBP.ExecuteIndicator(frame) end

    if config.healthNumbers then BBP.HealthNumbers(frame) end

    -- Handle nameplate aura and target highlight visibility
    ToggleNameplateBuffFrameVisibility(frame)

    -- Hide friendly healthbar (non magic version)
    if config.friendlyHideHealthBar then HideFriendlyHealthbar(frame) else frame.bbpHideHp = nil end

    if BetterBlizzPlatesDB.friendlyHideOtherPets or frame.bbpHiddenOtherPet then BBP.HideOtherPet(frame) end

    -- Fade out NPCs from list if enabled
    if config.fadeOutNPC then BBP.FadeOutNPCs(frame) end

    if config.enableNpNonTargetAlpha then BBP.NameplateTargetAlpha(frame) end

    -- Hide NPCs from list if enabled
    if config.hideNPC then BBP.HideNPCs(frame, nameplate) end

    if config.partyPointer or config.partyPointerTestMode then BBP.PartyPointer(frame) end

    -- Color healthbar by reaction
    if config.friendlyHealthBarColor or config.enemyHealthBarColor then ColorNameplateByReaction(frame) end --isSelf skip

    -- Color NPC
    if config.colorNPC then BBP.ColorNpcHealthbar(frame) end

    if ( BetterBlizzPlatesDB.enemyColorThreat and (BBP.isInPvE or BBP.isInAV or (BetterBlizzPlatesDB.threatColorAlwaysOn and not BBP.isInPvP)) ) then
        BBP.ColorThreat(frame)
    end

    if BetterBlizzPlatesDB.threatPercent then BBP.UpdateThreatPercent(frame) end

    -- Show main hunter/lock pet icon
    if config.petIndicator then BBP.PetIndicator(frame) end

    -- Handle raid marker changes
    if config.raidmarkIndicator then BBP.ApplyRaidmarkerChanges(frame) end

    -- Hide raidmarker
    if config.hideRaidmarkIndicator then BBP.HideRaidmarker(frame) end

    -- Healer icon
    if config.healerIndicator then BBP.HealerIndicator(frame) end

    -- Apply Out Of Combat Icon
    if config.combatIndicator then BBP.CombatIndicator(frame) end

    -- Show Focus Target Indicator
    if config.focusTargetIndicator then BBP.FocusTargetIndicator(frame) end

    -- Name repositioning
    if config.useFakeName then BBP.RepositionName(frame) end

    if config.showNpcTitle then NameplateNPCTitle(frame) end

    if config.showLastNameNpc then ShowLastNameOnlyNpc(frame) end

    -- Show totem icons
    if config.totemIndicator and info.isNpc then
        BBP.ApplyTotemIconsAndColorNameplate(frame)
    else
        BBP.DisableTotemAuraContainer(frame)
    end

    -- Color nameplate depending on aura
    if config.auraColor then BBP.AuraColor(frame) end

    -- Friend Indicator
    if config.friendIndicator then FriendIndicator(frame) end

    CreateBetterClassicCastbarBorders(frame)
    BBP.UpdateClassicHealthMask(frame)
    if config.classicNameplates then
        CreateBetterClassicHealthbarBorder(frame)
        frame.HealthBarsContainer.healthBar.selectedBorder:SetAlpha(BetterBlizzPlatesDB.classicNameplatesTargetGlow and 1 or 0)
        frame.HealthBarsContainer.healthBar.deselectedOverlay:SetAlpha(0)
        frame.classicNameplatesOn = true
    elseif frame.classicNameplatesOn then
        frame.BetterBlizzPlates.bbpBorder:Hide()
        if frame.HealthBarsContainer.border then
            frame.HealthBarsContainer.border:Show()
        end
        frame.classicNameplatesOn = nil
    end

    BBP.UpdateBlizzardLevelFrame(frame)
    BBP.UpdateTargetBorder(frame)

    -- Hook nameplate border color
    if config.changeNameplateBorderColor then
        if not config.classicNameplates then
            HookNameplateBorder(frame)
        else
            BBP.ColorNameplateBorder(frame)
        end
    end
    if not config.changeNameplateBorderColor then
        BBP.ColorCastbarBorder(frame)
        BBP.ClearOwnBorderColor(frame.HealthBarsContainer.healthBar.bgTexture)
    end
    if not config.changeNameplateBorderColor or config.classicNameplates then
        ResetLevelBadgeColor(frame)
    end
    if config.changeNameplateBorderColor and BetterBlizzPlatesDB.npTargetHighlightBorder then
        HookSelectedBorder(frame)
    else
        ResetSelectedBorderColor(frame)
    end

    local showNameplateTargetText = BetterBlizzPlatesDB.showNameplateTargetText
    if showNameplateTargetText or frame.TargetText then
        BBP.UpdateNameplateTargetText(frame, frame.unit)
    end
    if ((config.hideFriendlyNameText or (config.partyPointerHideAll and frame.partyPointer and frame.partyPointer:IsShown())) and info.isFriend) or (config.hideEnemyNameText and not info.isFriend) then
        if not (BetterBlizzPlatesDB.forceShowTotemNames and BBP.IsProbablyTotem(frame.unit)) then
            frame.name:SetAlpha(0)
            frame.nameHidden = true
        end
    end
    BBP.UpdateDefaultRaidmarker(frame)

    if config.showGuildNames then ShowGuildName(frame, frame.unit) end

    NameplateShadowAndMouseoverHighlight(frame)

    if BetterBlizzPlatesDB.hideDeselectNonTargetOverlay then
        frame.HealthBarsContainer.healthBar.deselectedOverlay:SetAlpha(0)
    end

    BBP.UpdateClickableArea(nameplate)
    BBP.UpdateStackingZone(nameplate)

    SetNameplateBarSizes(frame)
    BBP.FollowHealthName(frame)
end
BBP.HA = HandleNamePlateAdded

--#################################################################################################
-- Event Listener
local frameAdded = CreateFrame("Frame")
frameAdded:RegisterEvent("NAME_PLATE_UNIT_ADDED")
frameAdded:SetScript("OnEvent", function(self, event, unit)
    HandleNamePlateAdded(unit)
end)

local frameRemoved = CreateFrame("Frame")
frameRemoved:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
frameRemoved:SetScript("OnEvent", function(self, event, unit)
    HandleNamePlateRemoved(unit)
    BBP.UnbindNameplateAuras(unit)
end)

do
    local function RefreshPlayerPetNameplate()
        local _, frame = BBP.GetSafeNameplate("pet")
        if frame and frame.unit then
            HandleNamePlateAdded(frame.unit)
        end
    end

    local petChanged = CreateFrame("Frame")
    petChanged:RegisterUnitEvent("UNIT_PET", "player")
    petChanged:SetScript("OnEvent", function()
        C_Timer.After(0, RefreshPlayerPetNameplate)
        BBP.PlayerPetChangedClassIcon()
    end)
end

--#################################################################################################
--Update all nameplates
function BBP.RefreshAllNameplates()
    local db = BetterBlizzPlatesDB
    if db.wasOnLoadingScreen then return end
    -- local useCustomFont = BetterBlizzPlatesDB.useCustomFont
    -- if useCustomFont then
    --     local fontName = BetterBlizzPlatesDB.customFont
    --     local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
    --     -- Table of font objects to update
    --     local fontsToUpdate = {
    --         SystemFont_LargeNamePlate,
    --         SystemFont_NamePlate,
    --         SystemFont_LargeNamePlateFixed,
    --         SystemFont_NamePlateFixed
    --     }
    --     for _, fontObject in ipairs(fontsToUpdate) do
    --         local fontSize = select(2, fontObject:GetFont())
    --         fontObject:SetFont(fontPath, fontSize, "THINOUTLINE")
    --     end
    -- end
    CacheFontSettings()
    if not db.skipAdjustingFixedFonts then
        UpdateAllNpFonts()
    end
    BBP.UpdateAuraTypeColors()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        local unitFrame = nameplate.UnitFrame
        if frame and not issecretvalue(frame) and not frame:IsForbidden() and frame.unit then
            local unitToken = frame.unit
            BBP.UpdateBlizzardLevelFrame(frame)

            --local config = InitializeNameplateSettings(frame)
            local info = GetNameplateUnitInfo(frame)
            if info then
                frame.name:SetText(GetUnitName(frame.unit, true))
                --nameplate:OnSizeChanged()

                -- Fix Blizzard bug with healthbar getting stuck hidden
                -- because of nameplateShowOnlyNameForFriendlyPlayerUnits CVar on enemy players on Mind Control 
                local enemyBarHidden = not frame.HealthBarsContainer.healthBar:IsShown()
                if not issecretvalue(enemyBarHidden) and enemyBarHidden and not info.isFriend then
                    frame.HealthBarsContainer.healthBar:Show()
                end

                if nameplate.clickableAreaText then
                    local isClickthroughFriend = UnitIsFriend("player", frame.unit) and BetterBlizzPlatesDB.friendlyNameplateClickthrough
                    nameplate.clickableAreaText:SetText(isClickthroughFriend and L["Un_Clickable"] or L["Clickable_Area"])
                end

                local hideHealthBar = BetterBlizzPlatesDB.totemIndicatorHideHealthBar

                if not BetterBlizzPlatesDB.hideRaidmarkIndicator then
                    frame.RaidTargetFrame.RaidTargetIcon:SetAlpha(1)
                end

                -- if BetterBlizzPlatesDB.enableNameplateAuraCustomisation then
                --     BBP.RefUnitAuraTotally(unitFrame)
                -- end

                if BetterBlizzPlatesDB.focusTargetIndicator then
                    BBP.FocusTargetIndicator(frame)
                end

                if BetterBlizzPlatesDB.healthNumbers then
                    BBP.HealthNumbers(frame)
                else
                    if frame.healthNumbers then
                        frame.healthNumbers:SetText("")
                    end
                end

                if BetterBlizzPlatesDB.auraColor then
                    BBP.AuraColor(frame)
                end

                if BetterBlizzPlatesDB.enableCastbarCustomization then
                    BBP.CustomizeCastbar(unitToken)
                end

                BBP.ClassColorAndScaleNames(frame)

                if frame.TargetText then
                    BBP.SetNameFontBasedOnOption(frame.TargetText, BetterBlizzPlatesDB.npTargetTextSize or 12)
                end
                if db.showNameplateTargetText or frame.TargetText then
                    BBP.UpdateNameplateTargetText(frame, unitToken)
                end
                if frame.absorbIndicator then
                    BBP.SetFontBasedOnOption(frame.absorbIndicator, 10)
                end
                if frame.CastTimer then
                    BBP.UpdateCastTimerStyle(frame)
                end
                if frame.executeIndicator then
                    BBP.SetFontBasedOnOption(frame.executeIndicator, 10, "THICKOUTLINE")
                end
                if frame.arenaNumberText then
                    BBP.SetFontBasedOnOption(frame.arenaNumberText, 15, "THINOUTLINE")
                end
                if frame.specNameText then
                    --BBP.SetFontBasedOnOption(frame.specNameText, 12, (db.useCustomFont and db.enableCustomFontOutline) and db.customFontOutline or nil)
                    BBP.SetFontBasedOnOption(frame.specNameText, 12, "THINOUTLINE")
                end
                if frame.guildName then
                    if BetterBlizzPlatesDB.showGuildNames then
                        ShowGuildName(frame, frame.unit)
                    else
                        BBP.HideUnderText(frame, "guild")
                    end
                end

                -- Hide quest indicator after testing
                if BetterBlizzPlatesDB.questIndicator or not BetterBlizzPlatesDB.questIndicatorTestMode then
                    if frame.questIndicator then
                        frame.questIndicator:Hide()
                    end
                    if BetterBlizzPlatesDB.questIndicator then
                        BBP.QuestIndicator(frame)
                    elseif frame.isQuestName then
                        frame.isQuestName = nil
                        BBP.ConsolidatedUpdateName(frame)
                    end
                end

                -- Hide focus marker after testing
                if BetterBlizzPlatesDB.focusTargetIndicator or not BetterBlizzPlatesDB.focusTargetIndicatorTestMode then
                    if frame.focusTargetIndicator then
                        frame.focusTargetIndicator:Hide()
                    end
                    if BetterBlizzPlatesDB.focusTargetIndicator then
                        BBP.FocusTargetIndicator(frame)
                    end
                end

                -- Always update the name
                --BBP.RestoreOriginalNameplateColors(frame)
                BBP.CompactUnitFrame_UpdateHealthColor(frame)
                BBP.ConsolidatedUpdateName(frame)
                HandleNamePlateAdded(frame.unit)
                if BetterBlizzPlatesDB.enableNpNonTargetAlpha then
                    BBP.NameplateTargetAlpha(frame)
                end
                if not BetterBlizzPlatesDB.fadeOutNPC then
                    if not BetterBlizzPlatesDB.enableNpNonTargetAlpha then
                        frame:SetAlpha(1)
                    end
                end
                if not BetterBlizzPlatesDB.friendlyHideHealthBar then
                    if frame.healthBar then
                        if not hideHealthBar and not BetterBlizzPlatesDB.totemIndicatorTestMode then
                            BBP.SetHealthBarHidden(frame, false)
                        end
                    end
                end
                HideFriendlyHealthbar(frame)
                -- if BetterBlizzPlatesDB.totemIndicatorTestMode then
                if BetterBlizzPlatesDB.totemIndicatorTestMode then
                    if hideHealthBar then
                        BBP.SetHealthBarHidden(frame, true)
                        frame.selectionHighlight:SetAlpha(0)
                    else
                        local hideTargetHighlight = BetterBlizzPlatesDB.hideTargetHighlight
                        BBP.SetHealthBarHidden(frame, false)
                        if not hideTargetHighlight then
                            frame.selectionHighlight:SetAlpha(0.22)
                        end
                    end
                end

                if BetterBlizzPlatesDB.totemIndicator and info.isNpc then
                    BBP.ApplyTotemIconsAndColorNameplate(frame)
                else
                    BBP.DisableTotemAuraContainer(frame)
                end

                if frame.castBar then
                    if not BetterBlizzPlatesDB.useCustomCastbarBGTexture then
                        frame.castBar.Background:SetDesaturated(false)
                        frame.castBar.Background:SetVertexColor(1,1,1,1)
                        frame.castBar.Background:SetAtlas("UI-CastingBar-Background")
                    else
                        local bgTexture = LSM:Fetch(LSM.MediaType.STATUSBAR, BetterBlizzPlatesDB.customCastbarBGTexture)
                        local bgColor = BetterBlizzPlatesDB.castBarBackgroundColor
                        frame.castBar.Background:SetDesaturated(true)
                        frame.castBar.Background:SetTexture(bgTexture)
                        frame.castBar.Background:SetAllPoints(frame.castBar)
                        frame.castBar.Background:SetVertexColor(unpack(bgColor))
                    end
                end

                if BetterBlizzPlatesDB.targetIndicator then
                    BBP.TargetIndicator(frame)
                end

                if BetterBlizzPlatesDB.hideNPC then
                    BBP.HideNPCs(frame, nameplate)
                end

                if BetterBlizzPlatesDB.classicNameplates then
                    CreateBetterClassicHealthbarBorder(frame)
                end
                CreateBetterClassicCastbarBorders(frame)

                if BetterBlizzPlatesDB.classIndicator then
                    BBP.ClassIndicator(frame)
                end

                if BetterBlizzPlatesDB.partyPointer or BetterBlizzPlatesDB.partyPointerTestMode then
                    BBP.PartyPointer(frame)
                else
                    if frame.partyPointer then
                        frame.partyPointer:Hide()
                    end
                end
                if BetterBlizzPlatesDB.focusTargetIndicator then
                    BBP.FocusTargetIndicator(frame)
                end
                BBP.ConsolidatedUpdateName(frame)
                SetNameplateBarSizes(frame)
                AdjustHealthBarHeight(frame)
                BBP.SetTextFont(frame.name, cachedFont, cachedNameSize, cachedActiveNameOutline)
                BBP.SetHealthTextFont(frame, cachedFont, cachedNameSize, cachedActiveNameOutline)
                --HideFriendlyHealthbar(frame)
            end
        end
    end
end

local function FactionReadd(frame)
    frame.bbpFactionPending = nil
    local unit = frame.unit
    if not unit or not unit:find("nameplate") then return end
    HandleNamePlateAdded(unit)
end

hooksecurefunc(NamePlateUnitFrameMixin, "OnUnitFactionChanged", function(self)
    local unit = self.unit
    if not unit or not unit:find("nameplate") then return end

    HandleNamePlateAdded(unit)
    if not self.bbpFactionPending then
        self.bbpFactionPending = true
        if not self.bbpFactionReadd then
            local frame = self
            self.bbpFactionReadd = function() FactionReadd(frame) end
        end
        C_Timer.After(0.2, self.bbpFactionReadd)
    end
end)

local unitFaction = CreateFrame("Frame")
unitFaction:RegisterEvent("UNIT_FACTION")
unitFaction:SetScript("OnEvent", function(self, event, unit)
    if not BBP.isInPvP then return end
    C_Timer.After(0.2, function()
        HandleNamePlateAdded(unit)
        local np, frame = BBP.GetSafeNameplate(unit)
        if frame then
            ClassColorPlayerNameplate(frame, true)
            local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config
            if config and (config.friendlyHealthBarColor or config.enemyHealthBarColor) then
                ColorNameplateByReaction(frame)
            end
        elseif unit:match("^arena[1-3]$") then
            if self.refreshTimer then self.refreshTimer:Cancel() end
            self.refreshTimer = C_Timer.NewTimer(0.3, function()
                self.refreshTimer = nil
                BBP.RefreshAllNameplates()
            end)
        end
    end)
end)

function BBP.RefreshAllNameplatesLightVer()
    CacheFontSettings()
    if not BetterBlizzPlatesDB.skipAdjustingFixedFonts then
        UpdateAllNpFonts()
    end
    --if not BBP.checkCombatAndWarn() then
        for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
            local frame = nameplate.UnitFrame
            --BBP.RestoreOriginalNameplateColors(frame)
            --CompactUnitFrame_UpdateName(frame)
            --HandleNamePlateAdded(frame.unit)
            BBP.ArenaIndicatorCaller(frame)
        end
    --end
end

--#################################################################################################
-- Nameplate updater etc
function BBP.ApplyNameColorLayers(frame, config, info)
    if config.colorNPC and config.colorNPCName and config.npcNameColor and not UnitIsTapDenied(frame.unit) then
        local r,g,b = unpack(config.npcNameColor)
        frame.name:SetVertexColor(r, g, b)
    end

    if frame.bbpThreatNameR then
        BBP.ApplyThreatNameColor(frame)
    end

    if config.colorFocusName and info.isFocus then
        frame.name:SetVertexColor(unpack(config.focusTargetIndicatorColorNameplateRGB))
    end

    if config.colorTargetName and info.isTarget then
        frame.name:SetVertexColor(unpack(config.targetIndicatorColorNameplateRGB))
    end

    if frame.isQuestName and not UnitIsTapDenied(frame.unit) then
        frame.name:SetVertexColor(unpack(frame.isQuestName))
    end

    if config.totemIndicator and config.totemColorRGB and not config.totemIndicatorHideNameAndShiftIconDown then
        local colorName = config.totemIsImportant and config.totemIndicatorColorName or config.totemIndicatorColorNameOthers
        if colorName then
            local uninterruptible = config.totemUninterruptible
            if uninterruptible == nil
                or not BBP.PaintTotemNameFromBoolean(frame, uninterruptible, unpack(config.totemColorRGB)) then
                frame.name:SetVertexColor(unpack(config.totemColorRGB))
            end
        end
    end
end

function BBP.ConsolidatedUpdateName(frame)
    if issecretvalue(frame) then return end --???
    if not frame or frame:IsForbidden() or not frame.unit then return end
    local unit = frame.unit
    -- Further processing only for nameplate units
    if not unit:find("nameplate") then return end

    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    --local info = GetNameplateUnitInfo(frame) --frame.BetterBlizzPlates.unitInfo or GetNameplateUnitInfo(frame)
    frame.BetterBlizzPlates.unitInfo = BBP.GetNameplateUnitInfo(frame)
    local info = frame.BetterBlizzPlates.unitInfo
    if not info then return end

    if not config.updateNameInitialized or BBP.needsUpdate then
        config.colorNPCName = BetterBlizzPlatesDB.colorNPCName
        config.hideFriendlyNameText = BetterBlizzPlatesDB.hideFriendlyNameText
        config.hideEnemyNameText = BetterBlizzPlatesDB.hideEnemyNameText
        config.hideNameShowTarget = BetterBlizzPlatesDB.hideNameShowTarget
        config.colorTargetName = BetterBlizzPlatesDB.targetIndicatorColorName and BetterBlizzPlatesDB.targetIndicator
        config.targetIndicatorColorNameplateRGB = BetterBlizzPlatesDB.targetIndicatorColorNameplateRGB
        config.colorFocusName = BetterBlizzPlatesDB.focusTargetIndicatorColorName and BetterBlizzPlatesDB.focusTargetIndicator
        config.focusTargetIndicatorColorNameplateRGB = BetterBlizzPlatesDB.focusTargetIndicatorColorNameplateRGB
        --config.totemIndicatorTest = config.totemIndicatorTestMode and frame.randomColor
        config.anonModeOn = BetterBlizzPlatesDB.anonMode
        config.pvpTitleModeOn = BetterBlizzPlatesDB.pvpTitleMode
        config.friendlyHealthBarColorRGB = BetterBlizzPlatesDB.friendlyHealthBarColorRGB or {96/255, 96/255, 1}
        config.totemIndicatorHideNameAndShiftIconDown = BetterBlizzPlatesDB.totemIndicatorHideNameAndShiftIconDown
        config.useFakeName = BetterBlizzPlatesDB.useFakeName
        config.totemIndicator = BetterBlizzPlatesDB.totemIndicator
        config.totemIndicatorColorHealthBar = BetterBlizzPlatesDB.totemIndicatorColorHealthBar
        config.totemIndicatorColorName = BetterBlizzPlatesDB.totemIndicatorColorName
        config.totemIndicatorColorNameOthers = BetterBlizzPlatesDB.totemIndicatorColorNameOthers
        config.showLastNameNpc = BetterBlizzPlatesDB.showLastNameNpc
        config.arenaIndicatorBg = BetterBlizzPlatesDB.arenaIndicatorBg
        config.removeRealmNames = BetterBlizzPlatesDB.removeRealmNames
        config.classIndicator = BetterBlizzPlatesDB.classIndicator
        config.classIconHealthNumbers = BetterBlizzPlatesDB.classIconHealthNumbers
        config.personalBarTweaks = BetterBlizzPlatesDB.personalBarTweaks

        config.updateNameInitialized = true
    end

    if config.removeRealmNames then
        BBP.RemoveRealmName(frame)
    end

    if not frame.bbpOverlay then
        frame.bbpOverlay = CreateFrame("Frame", nil, frame.healthBar)
        frame.bbpOverlay:SetFrameStrata("DIALOG")
        frame.bbpOverlay:SetFrameLevel(9999)
    end

    if frame.castHiddenName then
        if not (config.hideNameShowTarget and UnitIsUnit(frame.unit, "target")) then
            -- frame.name:SetText("")
            frame.name:SetAlpha(0)
            frame.nameHidden = true
            return
        end
    end

    --frame.name:SetFontHeight(cachedNameSize)

    -- Class color and scale names depending on their reaction
    BBP.ClassColorAndScaleNames(frame)
    -- BBP.isMainline
    -- Default new np name pos, this removes truncate:
    --frame.name:ClearAllPoints()
    --frame.name:SetPoint("BOTTOMLEFT", frame.HealthBarsContainer, "TOPLEFT", 4.2, 2)

    BBP.ApplyNameColorLayers(frame, config, info)

    --BBP.RepositionName(frame)

    --if config.useFakeName then BBP.RepositionName(frame) end

    if config.showLastNameNpc then ShowLastNameOnlyNpc(frame) end

    -- Anon mode replace name with class
    if config.anonModeOn then
        anonMode(frame, info)
    -- PvP Title replaces name
    elseif config.pvpTitleModeOn then
        pvpTitleMode(frame, info)
    end

    -- Use arena numbers
    if config.arenaIndicators then BBP.ArenaIndicatorCaller(frame) end

    if config.arenaIndicatorBg then
        BBP.BattlegroundSpecNames(frame)
    end

    -- -- Handle absorb indicator and reset absorb text if it exists
    -- if config.absorbIndicator then BBP.AbsorbIndicator(frame) end

    -- Show out of combat icon
    if config.combatIndicator then BBP.CombatIndicator(frame) end

    -- -- Show hunter pet icon
    -- if config.petIndicator then BBP.PetIndicator(frame) end

    -- -- Show healer icon
    -- if config.healerIndicator then BBP.HealerIndicator(frame) end

    -- Show Class Indicator
    --if config.classIndicator then BBP.ClassIndicator(frame) end --and not info.isSelf then BBP.ClassIndicator(frame) end bodify not sure if this needs to run here

    -- Color nameplate and pick random name or hide name during totem tester
    if config.totemIndicatorTest then
        if config.totemIndicatorColorName then
            frame.name:SetVertexColor(unpack(frame.randomColor))
            if config.totemIndicatorHideNameAndShiftIconDown then
                frame.name:SetText("")
            else
                frame.name:SetText(frame.randomName)
            end
        end
    end

    if config.totemIndicator and config.totemColorRGB and config.totemIndicatorHideNameAndShiftIconDown then
        frame.name:SetText("")
    end

    if (config.hideFriendlyNameText and info.isFriend) or (config.hideEnemyNameText and not info.isFriend) then
        if BetterBlizzPlatesDB.forceShowTotemNames and BBP.IsProbablyTotem(unit) then
            frame.name:SetAlpha(1)
            frame.nameHidden = nil
        else
            frame.name:SetAlpha(0)
        end
    end

    if frame.hideNameOverride then
        frame.name:SetAlpha(0)
        frame.nameHidden = true
    else
        if frame.partyPointer and config.partyPointerHideAll and frame.partyPointer:IsShown() then
            frame.name:SetAlpha(0)
            frame.nameHidden = true
        end
    end

    if frame.classIndicatorHideName then
        frame.name:SetText("")
        frame.nameHidden = true
    elseif config.classIndicator and config.classIconHealthNumbers then
        BBP.UpdateHealthText(frame)
    end
    if config.hideNameShowTarget and UnitIsUnit(frame.unit, "target") then
        frame.name:SetAlpha(1)
    end
end
-- Use the consolidated function to hook into CompactUnitFrame_UpdateName
hooksecurefunc("CompactUnitFrame_UpdateName", BBP.ConsolidatedUpdateName)
hooksecurefunc("CompactUnitFrame_UpdateName", function(frame)
    if issecretvalue(frame) or not frame or frame:IsForbidden() or not frame.targetIndicator then return end
    BBP.RefreshTargetIndicatorShown(frame)
end)

local function setNil(table, member)
    TextureLoadingGroupMixin.RemoveTexture(
        { textures = table }, member
    )
end

local function setTrue(table, member)
    TextureLoadingGroupMixin.AddTexture(
        { textures = table }, member
    )
end

local function IsInBrawlCompStomp()
    if C_PvP.IsInBrawl() then
        local brawlInfo = C_PvP.GetActiveBrawlInfo()
        if brawlInfo and (brawlInfo.brawlID == 121 or brawlInfo.name == "Brawl: Comp Stomp") then
            return true
        end
    end
    return false
end

-- Function to update the instance status
local function UpdateInstanceStatus()
    local inInstance, instanceType = IsInInstance()
    local pvpType, isPvPZone = C_PvP.GetZonePVPInfo()
    BBP.isInPvE = inInstance and (instanceType == "party" or instanceType == "raid" or instanceType == "scenario")
    BBP.isInArena = inInstance and (instanceType == "arena")
    BBP.isInBg = inInstance and (instanceType == "pvp")
    BBP.isInPvP = BBP.isInBg or BBP.isInArena
    BBP.isInWorld = not inInstance
    BBP.isInPvPZone = isPvPZone and pvpType ~= "sanctuary"
    BBP.IsInCompStomp = IsInBrawlCompStomp()

    local _, _, _, _, _, _, _, instanceMapID = GetInstanceInfo()
    BBP.isInAV = instanceMapID == 30 or instanceMapID == 2197 -- Alterac Valley, Korrak's Revenge
end

-- Function to update the current class role
local tankForms = {
    [5] = true, -- Bear Form
    [8] = true, -- Bear Form
    [18] = true, -- Defensive Stance
}

local talentRoleEvents = {
    PLAYER_ENTERING_WORLD = true,
    PLAYER_SPECIALIZATION_CHANGED = true,
    ACTIVE_TALENT_GROUP_CHANGED = true,
    PLAYER_TALENT_UPDATE = true,
    TRAIT_CONFIG_UPDATED = true,
}

local function GetPlayerRole()
    if BBP.forceTankRole then return "TANK" end
    local tankAura = UnitHasEffectivelyTankAura("player")
    if not issecretvalue(tankAura) and tankAura == true then return "TANK" end
    local form = GetShapeshiftFormID()
    if form and tankForms[form] then return "TANK" end
    if GetPartyAssignment("MAINTANK", "player") then return "TANK" end
    local assignedRole = UnitGroupRolesAssigned("player")
    if assignedRole and assignedRole ~= "NONE" then return assignedRole end
    return BBP.talentRole or "DAMAGER"
end

local function UpdateClassRoleStatus(self, event)
    if talentRoleEvents[event] or BBP.talentRole == nil then
        BBP.talentRole = BBP.GetTalentRole() or false
    end
    if not BetterBlizzPlatesDB.enemyColorThreat then return end
    local wasTank = BBP.isRoleTank
    local role = GetPlayerRole()
    BBP.isRoleTank = role == "TANK"
    BBP.isRoleHealer = role == "HEALER"

    if event ~= "UNIT_AURA" and event ~= "UPDATE_SHAPESHIFT_FORM" then
        offTanks = GetGroupTanks()
    end

    if wasTank ~= nil and wasTank ~= BBP.isRoleTank and (BBP.isInPvE or BBP.isInAV or (BetterBlizzPlatesDB.threatColorAlwaysOn and not BBP.isInPvP)) then
        for _, nameplate in pairs(C_NamePlate.GetNamePlates(issecure())) do
            local frame = nameplate.UnitFrame
            if frame and frame.unit then
                local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
                if not config.totemColorRGB then
                    if config.colorNPC then BBP.ColorNpcHealthbar(frame) end
                    BBP.ColorThreat(frame)
                end
            end
        end
    end
end

local ClassRoleChecker = CreateFrame("Frame")
ClassRoleChecker:RegisterEvent("PLAYER_ENTERING_WORLD")
ClassRoleChecker:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ClassRoleChecker:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
ClassRoleChecker:RegisterEvent("PLAYER_TALENT_UPDATE")
ClassRoleChecker:RegisterEvent("TRAIT_CONFIG_UPDATED")
ClassRoleChecker:RegisterEvent("PLAYER_ROLES_ASSIGNED")
ClassRoleChecker:RegisterEvent("GROUP_ROSTER_UPDATE")
ClassRoleChecker:RegisterEvent("UNIT_PET")
local roleCheckerClass = UnitClassBase("player")
if roleCheckerClass == "WARRIOR" or roleCheckerClass == "DRUID" then
    ClassRoleChecker:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
elseif roleCheckerClass == "PALADIN" then
    ClassRoleChecker:RegisterUnitEvent("UNIT_AURA", "player")
end
ClassRoleChecker:SetScript("OnEvent", UpdateClassRoleStatus)

local function ThreatSituationUpdate(self, event, unit)
    if BetterBlizzPlatesDB.enemyColorThreat and (BBP.isInPvE or BBP.isInAV or (BetterBlizzPlatesDB.threatColorAlwaysOn and not BBP.isInPvP)) then
        if event == "UNIT_THREAT_SITUATION_UPDATE" then
            if UnitIsPlayer(unit) then return end
            for _, nameplate in pairs(C_NamePlate.GetNamePlates(issecure())) do
                local frame = nameplate.UnitFrame
                local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
                if not config.totemColorRGB then
                    BBP.ColorThreat(frame)
                    BBP.FollowHealthName(frame)
                end
            end
        elseif event == "UNIT_TARGET" then
            -- update frame specific
            if UnitIsPlayer(unit) then return end
            local np, frame = BBP.GetSafeNameplate(unit)
            if frame then
                local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
                if config.totemColorRGB then return end
                BBP.ColorThreat(frame)
                BBP.FollowHealthName(frame)
            end
        end
    end
end

local ThreatSitUpdate = CreateFrame("Frame")
ThreatSitUpdate:RegisterEvent("UNIT_THREAT_SITUATION_UPDATE")
ThreatSitUpdate:RegisterEvent("UNIT_TARGET")
ThreatSitUpdate:SetScript("OnEvent", ThreatSituationUpdate)

local ClassificationUpdate = CreateFrame("Frame")
ClassificationUpdate:RegisterEvent("UNIT_CLASSIFICATION_CHANGED")
ClassificationUpdate:SetScript("OnEvent", function(self, event, unit)
    if not unit or not unit:find("nameplate") then return end
    local np, frame = BBP.GetSafeNameplate(unit)
    if not frame then return end
    BBP.CustomizeClassificationFrame(frame)
    if BBP.EliteRingActive() then
        BBP.UpdateBlizzardLevelFrame(frame)
    end
    if not BetterBlizzPlatesDB.colorNPC then return end
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    if config.totemColorRGB then return end
    BBP.ColorNpcHealthbar(frame)
    if BetterBlizzPlatesDB.enemyColorThreat and (BBP.isInPvE or BBP.isInAV or (BetterBlizzPlatesDB.threatColorAlwaysOn and not BBP.isInPvP)) then
        BBP.ColorThreat(frame)
    end
end)

-- Function to set the nameplate behavior
local InstanceChecker = CreateFrame("Frame")

local function SetNameplateBehavior()
    if InCombatLockdown() then
        if not InstanceChecker:IsEventRegistered("PLAYER_REGEN_ENABLED") then
            InstanceChecker:RegisterEvent("PLAYER_REGEN_ENABLED")
        end
    else
        if BetterBlizzPlatesDB.toggleNamesOffDuringPVE then C_CVar.SetCVar("UnitNameFriendlyPlayerName", BBP.isInPvE and 0 or 1) end
        BBP.UpdateNameplateToggles(true)
        BBP.ApplyNameplateWidth()
    end
end
BBP.SetNameplateBehavior = SetNameplateBehavior

-- Event handler function
local hideFriendlyCastbar
local function CheckIfInInstance(self, event, ...)
    hideFriendlyCastbar = BetterBlizzPlatesDB.alwaysHideFriendlyCastbar or BetterBlizzPlatesDB.hideCastbarFriendly
    -- UpdateInstanceStatus()
    -- SetNameplateBehavior()
    if event ~= "PLAYER_REGEN_ENABLED" then
        UpdateInstanceStatus()
        BBP.ToggleNpFlagUpdates()
        if event ~= "ZONE_CHANGED" then
            BBP.WipeNpcTitleCache()
            SetNameplateBehavior()
        end
        if BetterBlizzPlatesDB.factionIndicator then
            for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
                local frame = nameplate.UnitFrame
                BBP.FactionIndicator(frame)
            end
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        SetNameplateBehavior()
        InstanceChecker:UnregisterEvent("PLAYER_REGEN_ENABLED")
    end
end

InstanceChecker:RegisterEvent("PLAYER_ENTERING_WORLD")
InstanceChecker:RegisterEvent("ZONE_CHANGED_NEW_AREA")
InstanceChecker:RegisterEvent("ZONE_CHANGED")
InstanceChecker:SetScript("OnEvent", CheckIfInInstance)

function BBP.CheckIfInInstanceCaller()
    CheckIfInInstance()
end

local hookedGetNamePlateTypeFromUnit = false

local hpEndLineCurve
local function GetHpEndLineCurve()
    if not hpEndLineCurve then
        hpEndLineCurve = C_CurveUtil.CreateCurve()
        hpEndLineCurve:SetType(Enum.LuaCurveType.Linear)
        hpEndLineCurve:AddPoint(0.0, 1)
        hpEndLineCurve:AddPoint(0.98, 1)
        hpEndLineCurve:AddPoint(0.981, 0)
        hpEndLineCurve:AddPoint(1.0, 0)
    end
    return hpEndLineCurve
end

function BBP.HpBarEndLine(frame)
    local config = frame.BetterBlizzPlates.config
    local info = frame.BetterBlizzPlates.unitInfo

    if not config.hpEndLine then
        if frame.hpEndLineContainer then frame.hpEndLineContainer:SetAlpha(0) end
        return
    end

    -- Load border color settings if needed
    if not config.hpEndLineInitialized or BBP.needsUpdate then
        config.npBorderTargetColor = BetterBlizzPlatesDB.npBorderTargetColor
        config.npBorderFriendFoeColor = BetterBlizzPlatesDB.npBorderFriendFoeColor
        config.npBorderTargetColorRGB = BetterBlizzPlatesDB.npBorderTargetColorRGB
        config.npBorderFocusColorRGB = BetterBlizzPlatesDB.npBorderFocusColorRGB
        config.npBorderEnemyColorRGB = BetterBlizzPlatesDB.npBorderEnemyColorRGB
        config.npBorderFriendlyColorRGB = BetterBlizzPlatesDB.npBorderFriendlyColorRGB
        config.npBorderNeutralColorRGB = BetterBlizzPlatesDB.npBorderNeutralColorRGB
        config.hpEndLineInitialized = true
    end

    if not frame.hpEndLineContainer then
        frame.hpEndLineContainer = CreateFrame("Frame", nil, frame.healthBar)
        frame.hpEndLineContainer:SetFrameLevel(frame.healthBar:GetFrameLevel())
        frame.hpEndLineContainer:SetAllPoints(frame.healthBar)
        frame.hpEndLineContainer:SetAlpha(0)

        local hpTex = frame.healthBar:GetStatusBarTexture()

        frame.hpEndLine = frame.hpEndLineContainer:CreateTexture(nil, "ARTWORK", nil, 7)
        frame.hpEndLine:SetWidth(10.5)
        frame.hpEndLine:SetAtlas("AnimaChannel-Line-Mask")
        frame.hpEndLine:SetPoint("TOP", hpTex, "TOPRIGHT", -0.5, 2.7)
        frame.hpEndLine:SetPoint("BOTTOM", hpTex, "BOTTOMRIGHT", -0.5, -2)

        frame.hpEndLineBg = frame.hpEndLineContainer:CreateTexture(nil, "ARTWORK", nil, 6)
        frame.hpEndLineBg:SetWidth(7.5)
        frame.hpEndLineBg:SetAtlas("VAS-charList-arrow-line-beam")
        frame.hpEndLineBg:SetTexCoord(1, 0, 0, 1)
        frame.hpEndLineBg:SetPoint("TOPRIGHT", hpTex, "TOPRIGHT", 1, 3)
        frame.hpEndLineBg:SetPoint("BOTTOMRIGHT", hpTex, "BOTTOMRIGHT", 1, -2)
        frame.hpEndLineBg:SetVertexColor(0, 0, 0, 1)

        frame.healthBar:HookScript("OnValueChanged", function()
            if frame:IsForbidden() then return end
            if not frame.hpEndLineContainer then return end
            local cfg = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config
            if not cfg or not cfg.hpEndLine then
                frame.hpEndLineContainer:SetAlpha(0)
                return
            end
            local unit = frame.displayedUnit or frame.unit
            if not unit then return end
            local belowThreshold = UnitHealthPercent(unit, true, GetHpEndLineCurve())
            local nfo = frame.BetterBlizzPlates.unitInfo
            frame.hpEndLineContainer:SetAlpha(nfo and nfo.isTarget and belowThreshold or 0)
        end)
    end

    local r, g, b, a = 1, 1, 1, 1
    if config.changeNameplateBorderColor then
        if info.isTarget and config.npBorderTargetColor then
            r, g, b, a = unpack(config.npBorderTargetColorRGB)
        elseif info.isFocus and config.npBorderTargetColor then
            r, g, b, a = unpack(config.npBorderFocusColorRGB)
        elseif config.npBorderFriendFoeColor then
            if info.isEnemy then
                r, g, b, a = unpack(config.npBorderEnemyColorRGB)
            elseif info.isNeutral then
                r, g, b, a = unpack(config.npBorderNeutralColorRGB)
            elseif info.isFriend then
                r, g, b, a = unpack(config.npBorderFriendlyColorRGB)
            end
        end
    end

    frame.hpEndLine:SetVertexColor(r, g, b, a)

    local unit = frame.displayedUnit or frame.unit
    local belowThreshold = UnitHealthPercent(unit, true, GetHpEndLineCurve())
    frame.hpEndLineContainer:SetAlpha(info.isTarget and belowThreshold or 0)
end

function BBP.ToggleHpEndLine()
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        if not nameplate.UnitFrame:IsForbidden() then
            BBP.HpBarEndLine(nameplate.UnitFrame)
        end
    end
end

function BBP.ToggleHideHealthbar()
    BetterBlizzPlatesDB.friendlyHideHealthBar = not BetterBlizzPlatesDB.friendlyHideHealthBar
    if BBP.friendlyHideHealthBar then
        BBP.friendlyHideHealthBar:SetChecked(BetterBlizzPlatesDB.friendlyHideHealthBar)
        BBP.friendlyHideHealthBarOptions:UpdateEnabled()
    end
    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
        local frame = nameplate.UnitFrame
        HideFriendlyHealthbar(frame)
    end
    if BBP.isInPvE then
        if BetterBlizzPlatesDB.friendlyHideHealthBar then--for toggle keybind
            setTrue(DefaultCompactNamePlateFrameSetUpOptions, 'hideHealthbar')
        else
            setNil(DefaultCompactNamePlateFrameSetUpOptions, 'hideCastbar')
        end
    end
end

local function HideHealthbarInPvEMagic()
    if BetterBlizzPlatesDB.friendlyHideHealthBar and not hookedGetNamePlateTypeFromUnit then
        -- Set the hook flag
        hookedGetNamePlateTypeFromUnit = true


        -- nameplateShowOnlyNameForFriendlyPlayerUnits TODO: sort out this stuff

        --BBP.isMainline
        -- hooksecurefunc(
        --     NamePlateDriverFrame,
        --     'GetNamePlateTypeFromUnit',
        --     function(_, unit)
        --         if BBP.isInPvE then
        --             local isEnemy, isFriend, isNeutral = BBP.GetUnitReaction(unit)
        --             local isPlayer = UnitIsPlayer(unit) and BetterBlizzPlatesDB.friendlyHideHealthBar
        --             if not isFriend then
        --                 setNil(DefaultCompactNamePlateFrameSetUpOptions, 'hideHealthbar')
        --                 setNil(DefaultCompactNamePlateFrameSetUpOptions, 'hideCastbar')
        --             else
        --                 if isPlayer or hideDungeonNPCs then
        --                     local isTankOrHeal
        --                     if BetterBlizzPlatesDB.friendlyHideHealthBarShowTanksAndHeals then
        --                         local role = UnitGroupRolesAssigned(unit)
        --                         isTankOrHeal = role == "TANK" or role == "HEALER"
        --                     end
        --                     local skipHide = BetterBlizzPlatesDB.doNotHideFriendlyHealthbarInPve or (BetterBlizzPlatesDB.friendlyHideHealthBarShowPet and UnitIsUnit("pet", unit)) or isTankOrHeal or (UnitIsPlayer(unit) and not BetterBlizzPlatesDB.friendlyHideHealthBar)
        --                     if not skipHide then
        --                         setTrue(DefaultCompactNamePlateFrameSetUpOptions, 'hideHealthbar')
        --                     else
        --                         setNil(DefaultCompactNamePlateFrameSetUpOptions, 'hideHealthbar')
        --                     end
        --                     -- This method doesnt seem to work for castbar, works fine for healthbar.
        --                     if hideFriendlyCastbar then
        --                         setTrue(DefaultCompactNamePlateFrameSetUpOptions, 'hideCastbar')
        --                     else
        --                         setNil(DefaultCompactNamePlateFrameSetUpOptions, 'hideCastbar')
        --                     end
        --                 else
        --                     setNil(DefaultCompactNamePlateFrameSetUpOptions, 'hideHealthbar')
        --                     setNil(DefaultCompactNamePlateFrameSetUpOptions, 'hideCastbar')
        --                 end
        --             end
        --         end
        --         -- if not UnitIsPlayer(unit) then
        --         --     setTrue(DefaultCompactNamePlateFrameSetUpOptions, 'hideHealthbar')
        --         -- else
        --         --     setNil(DefaultCompactNamePlateFrameSetUpOptions, 'hideHealthbar')
        --         -- end
        --     end
        -- )
    end
end

function BBP.HideHealthbarInPvEMagicCaller()
    HideHealthbarInPvEMagic()
end

local npFlagFrame
local function NpFlagUpdate(self, event, unit)
    if not BBP.isInPvP or not unit or not unit:find("nameplate") then return end
    local _, frame = BBP.GetSafeNameplate(unit)
    if not frame then return end
    local classification = UnitPvpClassification(unit)
    if event == "UNIT_AURA" and frame.bbpPvpClassification == classification then return end
    frame.bbpPvpClassification = classification
    local config = frame.BetterBlizzPlates and frame.BetterBlizzPlates.config or InitializeNameplateSettings(frame)
    if config.classIndicator then
        BBP.ClassIndicator(frame)
    end
    if config.bgIndicator then
        BBP.BgIndicator(frame)
    end
end

function BBP.ToggleNpFlagUpdates()
    local db = BetterBlizzPlatesDB
    if db.classIndicator or db.bgIndicator then
        if not npFlagFrame then
            npFlagFrame = CreateFrame("Frame")
            npFlagFrame:SetScript("OnEvent", NpFlagUpdate)
        end
        npFlagFrame:RegisterEvent("UNIT_CLASSIFICATION_CHANGED")
        if BBP.isInBg then
            npFlagFrame:RegisterEvent("UNIT_AURA")
        else
            npFlagFrame:UnregisterEvent("UNIT_AURA")
        end
    elseif npFlagFrame then
        npFlagFrame:UnregisterAllEvents()
    end
end

local function MoveableSettingsPanel()
    local frame = SettingsPanel
    if frame and not frame:GetScript("OnDragStart") and not C_AddOns.IsAddOnLoaded("BlizzMove") then
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    end
end

BBP.popupBuilders["BBP_FIX_CUSTOM_NAMEPLATE_STYLE"] = function() return {
    text = L["Popup_Your_Nameplate_Style_Is_Set_To"],
    buttons = {
        {
            text = L["Yes"],
            onClick = function()
                if InCombatLockdown() then return end
                BetterBlizzPlatesDB.nameplateStyle = "1"
                C_CVar.SetCVar("nameplateStyle", "1")
                ReloadUI()
            end,
        },
        { text = L["No"] },
    },
} end

function BBP.IsSupportedNameplateStyle(style)
    style = tonumber(style)
    return style == 0 or style == 1 or style == 2 or style == 4
end

function BBP.SanitizeImportedNameplateStyle()
    local db = BetterBlizzPlatesDB
    if db.nameplateStyle == nil or BBP.IsSupportedNameplateStyle(db.nameplateStyle) then return end
    db.nameplateStyle = "1"
    if not InCombatLockdown() then
        C_CVar.SetCVar("nameplateStyle", "1")
    end
end

function BBP.CheckCustomNameplateStyle()
    local db = BetterBlizzPlatesDB
    local savedBad = db.fixedNameplateStyle and db.nameplateStyle ~= nil and not BBP.IsSupportedNameplateStyle(db.nameplateStyle)
    if BBP.IsSupportedNameplateStyle(C_CVar.GetCVar("nameplateStyle")) and not savedBad then return end
    BBP.ShowPopup("BBP_FIX_CUSTOM_NAMEPLATE_STYLE")
end

-- Event registration for PLAYER_LOGIN
local Frame = CreateFrame("Frame")
Frame:RegisterEvent("PLAYER_LOGIN")
--Frame:RegisterEvent("PLAYER_ENTERING_WORLD")
Frame:SetScript("OnEvent", function(...)
    local db = BetterBlizzPlatesDB

    if db.updates and db.updates ~= addonUpdates then
        -- if db.enableNameplateAuraCustomisation and db.classIndicator and db.classIndicatorFriendly and not db.classIndicatorUpdated then
        --     db.classIndicatorCCAuras = true
        --     if not db.friendlyNpdeBuffEnable then
        --         db.friendlyNpdeBuffEnable = true
        --         db.friendlyNpdeBuffFilterBlacklist = true
        --         db.friendlyNpdeBuffFilterWatchList = false
        --         db.friendlyNpdeBuffFilterCC = true
        --         db.friendlyNpdeBuffFilterBlizzard = false
        --         db.friendlyNpdeBuffFilterLessMinite = false
        --     else
        --         db.friendlyNpdeBuffFilterCC = true
        --     end

        --     db.classIndicatorUpdated = true
        -- end
    end

    --if db.updates and db.updates ~= addonUpdates then
        -- if db.enableNameplateAuraCustomisation and db.partyPointer and not db.partyPointerUpdated then
        --     if not db.friendlyNpdeBuffEnable then
        --         db.friendlyNpdeBuffEnable = true
        --         db.friendlyNpdeBuffFilterBlacklist = true
        --         db.friendlyNpdeBuffFilterWatchList = false
        --         db.friendlyNpdeBuffFilterCC = true
        --         db.friendlyNpdeBuffFilterBlizzard = false
        --         db.friendlyNpdeBuffFilterLessMinite = false
        --     else
        --         db.friendlyNpdeBuffFilterCC = true
        --     end
        --     db.partyPointerCCAuras = true
        --     db.partyPointerUpdated = true
        -- end
        if db.partyPointerUpdated and not db.partyPointerUpdated2 then
            db.partyPointerCCAuras = true
            db.partyPointerUpdated2 = true
        end
    --end

    if db.nameplateMotion == "1" and not db.fixedNameplateMotion then
        if db.friendlyNameplateNonstackable then
            C_CVar.SetCVarBitfield("nameplateStackingTypes", Enum.NamePlateStackType.Friendly, true)
        else
            C_CVar.SetCVarBitfield("nameplateStackingTypes", Enum.NamePlateStackType.Friendly, false)
        end
        C_CVar.SetCVarBitfield("nameplateStackingTypes", Enum.NamePlateStackType.Enemy, true)
        db.fixedNameplateMotion = true
    end

    CheckForUpdate()

    playerClass = UnitClassBase("player")
    playerClassColor = C_ClassColor.GetClassColor(playerClass)

    --BBP.ToggleSpellCastEventRegistration()

    BBP.ToggleTargetTextAlwaysShow()

    if db.enableNameplateAuraCustomisation then
        BBP.SetupNameplateAuras()
    else
        BBP.RestoreBlizzardNameplateAuras()
    end

    --if BetterBlizzPlatesDB.enableCastbarCustomization then
        --BBP.HookDefaultCompactNamePlateFrameAnchorInternal()
    --end

    -- local useCustomFont = BetterBlizzPlatesDB.useCustomFont
    -- if useCustomFont then
    --     local fontName = BetterBlizzPlatesDB.customFont
    --     local fontPath = LSM:Fetch(LSM.MediaType.FONT, fontName)
    --     -- Table of font objects to update
    --     local fontsToUpdate = {
    --         SystemFont_LargeNamePlate,
    --         SystemFont_NamePlate,
    --         SystemFont_LargeNamePlateFixed,
    --         SystemFont_NamePlateFixed
    --     }
    --     for _, fontObject in ipairs(fontsToUpdate) do
    --         local fontSize = select(2, fontObject:GetFont())
    --         fontObject:SetFont(fontPath, fontSize, "THINOUTLINE")
    --     end
    -- end

    C_Timer.After(1, function()
        BBP.TargetResourceUpdater()
        BBP.InstantComboPoints()
        CacheFontSettings()
        if not db.skipAdjustingFixedFonts then
            UpdateAllNpFonts()
        end
        MoveableSettingsPanel()
    end)


    BBP.HookHealthbarHeight()

    BBP.HookOverShields()
    BBP.ToggleThreatPercentEvents()
    BBP.ToggleNpFlagUpdates()

    BBP.ApplyNameplateWidth()

    C_Timer.After(1, function()
        if db.executeIndicatorScale <= 0 then --had a slider with borked values
            db.executeIndicatorScale = 1     --this will fix it for every user who made the error while bug was live
        end

        if db.changeResourceStrata then
            BBP.ChangeStrataOfResourceFrame()
        end
    end)

    BBP.FixZeroMotionSpeed()
    SetCVarsOnLogin()
    C_Timer.After(2, BBP.CheckCustomNameplateStyle)

    if BetterBlizzPlatesDB.classIndicator and BetterBlizzPlatesDB.classIconHealthNumbers then
        BBP.SetupClassIndicatorHealthText()
    end

    -- Re-open options when clicking reload button
    if db.reopenOptions then
        --InterfaceOptionsFrame_OpenToCategory(BetterBlizzPlates)
        C_Timer.After(1, function()
            if not InCombatLockdown() then
                Settings.OpenToCategory(BBP.category:GetID())
            end
        end)
        db.reopenOptions = false
    end
    --BBP.CreateUnitAuraEventFrame()

    -- Modify the hooksecurefunc based on instance status
    HideHealthbarInPvEMagic()
    BBP.HideNameplateAuraTooltip()
end)

local nameplateWidthOnEnterWorld = CreateFrame("Frame")
nameplateWidthOnEnterWorld:RegisterEvent("PLAYER_ENTERING_WORLD")
nameplateWidthOnEnterWorld:SetScript("OnEvent", function()
    BBP.ApplyNameplateWidth()
    C_Timer.After(1, function()
        if not InCombatLockdown() then
            BBP.ApplyNameplateWidth()
        end
    end)
    if BetterBlizzPlatesDB.darkModeNameplateResource then
        BBP.DarkModeNameplateResources()
        C_Timer.After(1, function()
            if not InCombatLockdown() then
                BBP.DarkModeNameplateResources()
            end
        end)
        if not BBP.DarkModeSpec then
            local specChangeListener = CreateFrame("Frame")
            specChangeListener:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
            specChangeListener:SetScript("OnEvent", function(self, event, ...)
                if event == "PLAYER_SPECIALIZATION_CHANGED" then
                    if BetterBlizzPlatesDB.darkModeNameplateResource then
                        local unitID = ...
                        if unitID == "player" then
                            local playerClass = UnitClassBase("player")

                            if playerClass == "ROGUE" or playerClass == "MONK" then
                                BBP.DarkModeNameplateResources()
                            end
                        end
                    end
                end
            end)
            BBP.DarkModeSpec = true
        end
    end
end)

-- Slash command
SLASH_BBP1 = "/bbp"
SlashCmdList["BBP"] = function(msg)
    local command = string.lower(msg)
    if command == "news" then
        BBP.ToggleUpdateMessageWindow()
    elseif command == "reset" then
        BBP.ShowPopup("CONFIRM_RESET_BETTERBLIZZPLATESDB")
    elseif command == "fixnameplates" then
        BBP.ShowPopup("CONFIRM_FIX_NAMEPLATES_BBP")
    elseif command == "ver" or command == "version" then
        BBP.Print(BBP.VersionNumber, true)
    elseif command == "dump" then
        local exportVersion = BetterBlizzPlatesDB.exportVersion or L["Print_No_Export_Version"]
        BBP.Print(exportVersion)
    elseif command == "profiles" then
        BBP.CreateIntroMessageWindow()
    elseif command == "resetcvars" then
        BBP.ResetNameplateCVars()
    elseif command == "uninstall" then
        BBP.ResetNameplateCVars()
        C_AddOns.DisableAddOn("BetterBlizzPlates")
        ReloadUI()
    elseif command == "swap" then

    elseif command == "snupylol" then
        local db = BetterBlizzPlatesDB
        db["classIndicatorFriendlyScale"] = 1.23
        db["classIndicatorAnchor"] = "TOP"
        db["classIndicatorEnemy"] = false
        db["classIndicatorYPos"] = 0
        db["classIndicatorHideRaidMarker"] = false
        db["classIndicatorFriendlyXPosXPos"] = 0
        db["classIndicatorFriendly"] = true
        db["classIndicatorScale"] = 1
        db["classIndicatorFrameStrataHigh"] = false
        db["classIndicatorHealer"] = true
        db["classIndicatorHighlight"] = true
        db["classIndicatorHideName"] = false
        db["classIndicatorSpecIcon"] = false
        db["classIndicatorFriendlyAnchor"] = "TOP"
        db["classIndicatorOnlyHealer"] = true
        db["classIndicatorXPos"] = 0
        db["classIndicatorFriendlyXPos"] = 0
        db["classIndicatorTank"] = false
        db["classIndicatorHighlightColor"] = true
        db["classIndicatorXPosXPos"] = 0
        db["classIndicatorFriendlyYPos"] = 0
        db["classIndicator"] = true
        db["classIndicatorFriendlyYPosYPos"] = 0
        db["classIndicatorAlpha"] = 1
        db["classIndicatorYPosYPos"] = 0
        db["classIconAlwaysShowBgObj"] = true
        db["classIconReactionBorder"] = false
        db["classIconArenaOnly"] = true
        db["classIconAlwaysShowTank"] = false
        db["classIconColorBorder"] = true
        db["classIconHealthNumbers"] = false
        db["classIconBgOnly"] = true
        db["classIconAlwaysShowHealer"] = false
        db["classIconSquareBorder"] = false
        db["classIconSquareBorderFriendly"] = false
        db["classIconHealerIconType"] = 2
        db["classIconEnemyHealIcon"] = true
        db.visibilityRowsMigrated = false
        ReloadUI()
    elseif command == "oldfonts" then
        BBP.UseOldFonts()
    else
        BBP.LoadGUI()
        MoveableSettingsPanel()
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("CVAR_UPDATE")
frame:SetScript("OnEvent", function(self, event, cvarName)
    if BBP.CVarTrackingDisabled then return end
    if cvarName == "NamePlateHorizontalScale" then
        if not BetterBlizzPlatesDB.wasOnLoadingScreen then
            if BBP.isLargeNameplatesEnabled() then
                BetterBlizzPlatesDB.NamePlateVerticalScale = 2.7
            else
                BetterBlizzPlatesDB.NamePlateVerticalScale = 1
            end
            RunNextFrame(function()
                BBP.ApplyNameplateWidth()
            end)
        end
    end
    if cvarName == "uiScale" or cvarName == "useUiScale" then
        RunNextFrame(function()
            BBP.ApplyNameplateWidth()
        end)
    end
end)

local ShuffleNpWidthUpdate = CreateFrame("Frame")
ShuffleNpWidthUpdate.eventRegistered = false

local function UpdateNpWidthShuffle(self, event, ...)
    if event == "ARENA_OPPONENT_UPDATE" or event == "GROUP_ROSTER_UPDATE" then
        if not BBP.isInArena then return end
        -- BBP.isMainline
        local aura = nil--C_UnitAuras.GetPlayerAuraBySpellID(32727) -- Arena Preparation
        if not aura then return end

        if InCombatLockdown() then
            if not ShuffleNpWidthUpdate.eventRegistered then
                ShuffleNpWidthUpdate:RegisterEvent("PLAYER_REGEN_ENABLED")
                ShuffleNpWidthUpdate.eventRegistered = true
            end
        else
            BBP.ApplyNameplateWidth()
            BBP.RefreshAllNameplates()
            C_Timer.After(1, function()
                if not InCombatLockdown() then
                    BBP.ApplyNameplateWidth()
                    BBP.RefreshAllNameplates()
                end
            end)
        end

    elseif event == "PLAYER_REGEN_ENABLED" then
        ShuffleNpWidthUpdate:UnregisterEvent("PLAYER_REGEN_ENABLED")
        ShuffleNpWidthUpdate.eventRegistered = false
        BBP.ApplyNameplateWidth()
        BBP.RefreshAllNameplates()
    end
end
ShuffleNpWidthUpdate:SetScript("OnEvent", UpdateNpWidthShuffle)
ShuffleNpWidthUpdate:RegisterEvent("ARENA_OPPONENT_UPDATE")
ShuffleNpWidthUpdate:RegisterEvent("GROUP_ROSTER_UPDATE")

function BBP.TurnOnFocusBorderColor()
    if BBP.focusBorderColor then return end
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_FOCUS_CHANGED")
    f:SetScript("OnEvent", function()
        local focusNp, frame = BBP.GetSafeNameplate("focus")
        local function Recolor(np)
            local border = np.HealthBarsContainer.border
            if border then
                ColorNameplateBorder(border, np)
            else
                BBP.ColorNameplateBorder(np)
            end
            BBP.ColorTargetHighlightBorder(np)
        end
        if BBP.previousFocusNameplate2 then
            Recolor(BBP.previousFocusNameplate2)
            BBP.previousFocusNameplate2 = nil
        end
        if frame then
            Recolor(frame)
            BBP.previousFocusNameplate2 = frame
        end
    end)
    BBP.focusBorderColor = true
end

BBP.totemIndicatorPvPCVars = {
    nameplateShowEnemyMinions = false,
    nameplateShowEnemyGuardians = false,
    nameplateShowEnemyMinus = false,
    nameplateShowEnemyTotems = true,
}

function BBP.MiniAurasOnNameplates()
    if not C_AddOns.IsAddOnLoaded("MiniAuras") then return false end

    local module = MiniAurasDB and MiniAurasDB.Modules and MiniAurasDB.Modules.Nameplates
    if not module then return false end

    local enabled = module.Enabled
    if enabled then
        local anyContext = false
        for _, context in ipairs({ "Always", "World", "Arena", "BattleGrounds", "Dungeons", "Raid" }) do
            if enabled[context] then
                anyContext = true
                break
            end
        end
        if not anyContext then return false end
    end

    for _, faction in ipairs({ "Friendly", "Enemy" }) do
        local bars = module[faction]
        if bars then
            for _, bar in ipairs({ "Bar1", "Bar2" }) do
                if bars[bar] and bars[bar].Enabled then
                    return true
                end
            end
        end
    end

    return false
end

BBP.bigAuraIconSettings = {
    "otherNpdeBuffFilterCC",
    "friendlyNpdeBuffFilterCC",
    "otherNpBuffFilterImportantBuffs",
    "friendlyNpBuffFilterImportantBuffs",
    "otherNpBuffFilterDefensives",
    "friendlyNpBuffFilterDefensives",
    "nameplateAuraCCOnEnemyPlayers",
    "nameplateAuraCCOnFriendlyPlayers",
    "nameplateAuraCCOnNpcs",
    "nameplateAuraCCBlizzardInPvE",
    "nameplateAuraBuffsOnEnemyPlayers",
    "nameplateAuraBuffsOnFriendlyPlayers",
    "nameplateAuraBuffsOnNpcs",
    "nameplateAuraBuffsBlizzardInPvE",
}

function BBP.BigAuraIconsEnabled()
    local db = BetterBlizzPlatesDB
    for _, setting in ipairs(BBP.bigAuraIconSettings) do
        if db[setting] then return true end
    end
    return false
end

BBP.auraNarrowingFilters = {
    otherNpBuff      = { "FilterDefensives", "FilterImportantBuffs", "FilterPurgeable", "FilterLessMinite" },
    otherNpdeBuff    = { "FilterWatchList", "FilterOnlyMe", "FilterCC", "FilterBlizzard", "FilterLessMinite" },
    friendlyNpBuff   = { "FilterWatchList", "FilterOnlyMe", "FilterDefensives", "FilterImportantBuffs", "FilterPurgeable", "FilterLessMinite" },
    friendlyNpdeBuff = { "FilterCC", "FilterPurgeable", "FilterBlizzard", "FilterLessMinite" },
}

function BBP.AnyAuraFilterOn(prefix)
    local db = BetterBlizzPlatesDB
    for _, filter in ipairs(BBP.auraNarrowingFilters[prefix]) do
        if db[prefix .. filter] then return true end
    end
    return false
end

function BBP.DisableBigAuraIconsForMiniAuras()
    local db = BetterBlizzPlatesDB

    for _, setting in ipairs(BBP.bigAuraIconSettings) do
        db[setting] = false
    end

    for prefix in pairs(BBP.auraNarrowingFilters) do
        if db[prefix .. "Enable"] and not BBP.AnyAuraFilterOn(prefix) then
            db[prefix .. "Enable"] = false
        end
    end

    BBP.RefreshBlizzardAuraCVarOverrides()
    BBP.RefreshAllNameplateAuras()
end

BBP.popupBuilders["BBP_MINIAURAS_OVERLAP"] = function() return {
    text = L["Popup_MiniAuras_Detected_Do_You_Want_To"],
    buttons = {
        {
            text = L["Yes_Disable_In_BBP"],
            onClick = function()
                BBP.DisableBigAuraIconsForMiniAuras()
            end,
        },
        { text = L["No_Ill_Fix_Myself"] },
        {
            text = L["Ill_Fix_Myself_Never_Show_Again"],
            onClick = function()
                BetterBlizzPlatesDB.miniAurasOverlapNeverShow = true
            end,
        },
    },
} end

function BBP.CheckMiniAurasOverlap()
    local db = BetterBlizzPlatesDB
    if db.miniAurasOverlapNeverShow then return end
    if not db.enableNameplateAuraCustomisation then return end
    if not BBP.BigAuraIconsEnabled() then return end
    if not BBP.MiniAurasOnNameplates() then return end

    BBP.ShowPopup("BBP_MINIAURAS_OVERLAP")
end


local function TurnOnEnabledFeaturesOnLogin()
    local db = BetterBlizzPlatesDB
    if db.raidmarkIndicator then
        BBP.ChangeRaidmarker()
    end

    if db.changeNameplateBorderColor and (db.npBorderTargetColor or db.npTargetHighlightBorder) then
        BBP.TurnOnFocusBorderColor()
    end

    --BBP.ToggleSpellCastEventRegistration()
    BBP.HookCastbarStyleAndAnchoring()
    BBP.ApplyNameplateWidth()
    BBP.ToggleAbsorbIndicator()
    BBP.ToggleCombatIndicator()
    BBP.ToggleHideHealPrediction()
    BBP.ToggleUnderNameHooks()
    BBP.ToggleQuestIndicator()
    BBP.ToggleExecuteIndicator()
    BBP.ToggleHpEndLine()
    BBP.ToggleFactionIndicator()
    BBP.ToggleNpNonTargetAlphaHook()
    BBP:RegisterTargetCastingEvents()
    BBP.ToggleHealthNumbers()
    BBP.ToggleHideHealthbarAbove()
    BBP.DruidAlwaysShowCombos()
    BBP.ForeverComboPoints()
    BBP.UpdateComboVisibility()
    EnableMouseoverChecker()

    BBP.SetupClassIndicatorCCAuraListener()
end


local function UpdateLateAdditionSettings(db)
    if db.smallPetsSmallerWidth == nil then
        db.smallPetsSmallerWidth = db.smallPetsWidth
    end

    if db.smallPetsSmallerHeight == nil then
        db.smallPetsSmallerHeight = db.smallPetsHeight
    end

    if db.classIndicator and db.classIconAlwaysShowHealer == nil then
        db.classIconAlwaysShowHealer = false
        db.classIconAlwaysShowTank = false

        if db.classIndicatorTank == nil then
            db.classIndicatorTank = false
        end
        if db.classIndicatorHealer == nil then
            db.classIndicatorHealer = false
        end
    end

    if not db.arenaIndicatorModeOne and not db.arenaIndicatorModeTwo and not db.arenaIndicatorModeThree and not db.arenaIndicatorModeFour and not db.arenaIndicatorModeFive then
        db.arenaIndicatorModeOff = true
    end

    if not db.partyIndicatorModeOne and not db.partyIndicatorModeTwo and not db.partyIndicatorModeThree and not db.partyIndicatorModeFour and not db.partyIndicatorModeFive then
        db.partyIndicatorModeOff = true
    end

    --bodifycheck
    if db.updates and db.updates ~= addonUpdates then
        -- if db.enableNameplateAuraCustomisation and db.classIndicator and db.classIndicatorFriendly and not db.classIndicatorUpdated then
        --     db.classIndicatorCCAuras = true
        --     if not db.friendlyNpdeBuffEnable then
        --         db.friendlyNpdeBuffEnable = true
        --         db.friendlyNpdeBuffFilterBlacklist = true
        --         db.friendlyNpdeBuffFilterWatchList = false
        --         db.friendlyNpdeBuffFilterCC = true
        --         db.friendlyNpdeBuffFilterBlizzard = false
        --         db.friendlyNpdeBuffFilterLessMinite = false
        --     else
        --         db.friendlyNpdeBuffFilterCC = true
        --     end

        --     db.classIndicatorUpdated = true
        -- end
    end

    --if db.updates and db.updates ~= addonUpdates then
        -- if db.enableNameplateAuraCustomisation and db.partyPointer and not db.partyPointerUpdated then
        --     if not db.friendlyNpdeBuffEnable then
        --         db.friendlyNpdeBuffEnable = true
        --         db.friendlyNpdeBuffFilterBlacklist = true
        --         db.friendlyNpdeBuffFilterWatchList = false
        --         db.friendlyNpdeBuffFilterCC = true
        --         db.friendlyNpdeBuffFilterBlizzard = false
        --         db.friendlyNpdeBuffFilterLessMinite = false
        --     else
        --         db.friendlyNpdeBuffFilterCC = true
        --     end
        --     db.partyPointerCCAuras = true
        --     db.partyPointerUpdated = true
        -- end
        if db.partyPointerUpdated and not db.partyPointerUpdated2 then
            db.partyPointerCCAuras = true
            db.partyPointerUpdated2 = true
        end
    --end

    if db.firstSaveComplete and not db.classIndicatorUpdated2 then
        db.classIndicatorBackground = false
        db.classIndicatorHideFriendlyHealthbar = false

        if db.classIndicatorPinMode then
            db.classIndicatorBackground = true
            db.classIndicatorBackgroundSize = 1
        end

        db.classIndicatorUpdated2 = true
    end
end

function BBP.UseOldFonts()
    local db = BetterBlizzPlatesDB
    if not db.old_defaultLargeNamePlateFont then return end
    db.defaultLargeNamePlateFont = db.old_defaultLargeNamePlateFont
    db.defaultLargeFontSize = db.old_defaultLargeFontSize
    db.defaultLargeNamePlateFontFlags = db.old_defaultLargeNamePlateFontFlags
    db.defaultNamePlateFont = db.old_defaultNamePlateFont
    db.defaultFontSize = db.old_defaultFontSize
    db.defaultNamePlateFontFlags = db.old_defaultNamePlateFontFlags
    db.skipFontCollect = true
    ReloadUI()
end

-- Event registration for PLAYER_LOGIN
local First = CreateFrame("Frame")
First:RegisterEvent("ADDON_LOADED")
First:SetScript("OnEvent", function(_, event, addonName)
    if event == "ADDON_LOADED" and addonName then
        if addonName == "BetterBlizzPlates" then
            local isNewProfile = BetterBlizzPlatesDB.version == nil
            local isFirstInstall = next(BetterBlizzPlatesDB) == nil
            BBP.ApplyLocale()
            local db = BetterBlizzPlatesDB
            local freshProfile = (db.hasSaved == nil and not db.scStart) or db.sendResetMessage
            local firstLaunch = db.hasSaved == nil or db.sendResetMessage or db.avoidPopups
            db.avoidPopups = nil
            local skipPopups = firstLaunch or db.skipUpdateMsg or BBP.skippedUpdateMsg or db.scStart
            TurnOffTestModes()
            if db.classicNameplates then
                if db.classicRetailNameplates then
                    db.classicRetailNameplates = nil
                end
            end
            db.castbarEventsOn = false
            db.wasOnLoadingScreen = true

            if not db.eliteDragonTweaksMigrated then
                if db.levelFrameEliteIcon then
                    db.eliteDragonTweaks = true
                end
                db.eliteDragonTweaksMigrated = true
            end

            if not db.dbCleanMidnight then
                MidnightDBClean()
                db.dbCleanMidnight = true
            end

            if not db.dbCleanAuraContainers then
                db.dbCleanAuraContainers = true
                local gone = {
                    "enableMidnightNameplateTweaks", "nameplateAuraRectangleSize",
                    "nameplateAuraHideCooldownNumbers", "nameplateAuraHideCooldownNumbersAll",
                    "forceNpCdTextScale", "nameplateCenterOnlyBuffs", "nameplateAurasGrowLeft",
                    "personalNpBuffEnable", "personalNpBuffFilterAll", "personalNpBuffFilterBlizzard",
                    "personalNpBuffFilterWatchList", "personalNpBuffFilterLessMinite",
                    "personalNpBuffFilterOnlyMe", "personalNpBuffFilterBlacklist",
                    "personalNpBuffFilterImportantBuffs",
                    "personalNpdeBuffEnable", "personalNpdeBuffFilterAll", "personalNpdeBuffFilterCC",
                    "personalNpdeBuffFilterWatchList", "personalNpdeBuffFilterLessMinite",
                    "personalNpdeBuffFilterBlacklist",
                    "nameplateAurasPersonalXPos", "nameplateAurasPersonalYPos",
                    "nameplateAurasPersonalCenteredAnchor", "hideDefaultPersonalNameplateAuras",
                    "nameplateAuraSelfScale", "nameplateAuraBuffSelfScale", "nameplateAuraDebuffSelfScale",
                    "disableEnlargedAurasOnSelf", "disableCompactedAurasOnSelf", "disableImportantAurasOnSelf",
                    "nameplateAuraCompactedScale", "nameplateAuraCompactedSquare",
                    "sortCompactedAurasFirst",
                    "onlyPandemicAuraMine",
                    "showInterruptsOnNameplateAuras", "separateAuraBuffRow", "nameplateAuraTypeGap",
                    "nameplateAurasNoNameYPos",
                    "importantCCFull", "importantCCDisarm", "importantCCRoot", "importantCCSilence",
                    "importantCCFullGlow", "importantCCDisarmGlow", "importantCCRootGlow", "importantCCSilenceGlow",
                    "importantCCFullGlowRGB", "importantCCDisarmGlowRGB", "importantCCRootGlowRGB", "importantCCSilenceGlowRGB",
                    "importantBuffsOffensives", "importantBuffsDefensives", "importantBuffsMobility",
                    "importantBuffsOffensivesGlow", "importantBuffsDefensivesGlow", "importantBuffsMobilityGlow",
                    "importantBuffsOffensivesGlowRGB", "importantBuffsDefensivesGlowRGB", "importantBuffsMobilityGlowRGB",
                    "nameplateAuraPreloadAll", "nameplateAuraDefensiveTier",
                    "nameplateAuraKeyAuraPositionEnabled", "nameplateAuraKeyAuraPositionEnabledFriendly",
                    "nameplateKeyAuraScale", "nameplateKeyAurasXPos", "nameplateKeyAurasYPos",
                    "nameplateKeyAurasHorizontalGap", "nameplateKeyAurasAnchor",
                    "keyAurasImportantBuffsEnabled", "keyAurasImportantGlowOn", "customKeyAuras",
                }
                for _, key in ipairs(gone) do db[key] = nil end
            end

            if not db.dbAuraSettingsRefreshed then
                db.dbAuraSettingsRefreshed = true
                BBP.ResetNameplateAuraSettings(AURA_LOOK_SETTINGS)
            end

            if not db.midnightAuraOverhaul then
                db.midnightAuraOverhaul = true

                local AURA_FILTERS = {
                    otherNpBuff      = { "FilterWatchList", "FilterOnlyMe", "FilterDefensives",
                                         "FilterImportantBuffs", "FilterPurgeable", "FilterLessMinite" },
                    otherNpdeBuff    = { "FilterWatchList", "FilterOnlyMe", "FilterCC",
                                         "FilterBlizzard", "FilterLessMinite" },
                    friendlyNpBuff   = { "FilterWatchList", "FilterOnlyMe", "FilterDefensives",
                                         "FilterImportantBuffs", "FilterPurgeable", "FilterLessMinite" },
                    friendlyNpdeBuff = { "FilterWatchList", "FilterOnlyMe", "FilterCC", "FilterPurgeable",
                                         "FilterBlizzard", "FilterLessMinite" },
                }
                local function AnyFilterOn(prefix)
                    for _, filter in ipairs(AURA_FILTERS[prefix]) do
                        if db[prefix .. filter] then return true end
                    end
                    return false
                end
                local hadFilter = {}
                for prefix in pairs(AURA_FILTERS) do
                    hadFilter[prefix] = AnyFilterOn(prefix)
                end

                local bigCCIcon = db.nameplateAuraSeparateCCIcon ~= false
                local ccOnPlayers = bigCCIcon and db.nameplateAuraCCOnPlayers ~= false
                local ccOnNpcs = bigCCIcon and db.nameplateAuraCCOnNpcs ~= false
                db.nameplateAuraCCOnEnemyPlayers = ccOnPlayers
                db.nameplateAuraCCOnFriendlyPlayers = ccOnPlayers
                db.nameplateAuraCCOnNpcs = ccOnNpcs
                if not (ccOnPlayers or ccOnNpcs) then
                    db.otherNpdeBuffFilterCC = false
                    db.friendlyNpdeBuffFilterCC = false
                end

                local buffsOnPlayers = db.nameplateAuraBuffsOnPlayers ~= false
                local buffsOnNpcs = db.nameplateAuraBuffsOnNpcs ~= false
                db.nameplateAuraBuffsOnEnemyPlayers = buffsOnPlayers
                db.nameplateAuraBuffsOnFriendlyPlayers = buffsOnPlayers
                db.nameplateAuraBuffsOnNpcs = buffsOnNpcs
                for _, prefix in ipairs({ "otherNpBuff", "friendlyNpBuff" }) do
                    if not (buffsOnPlayers or buffsOnNpcs) then
                        db[prefix .. "FilterImportantBuffs"] = false
                        db[prefix .. "FilterDefensives"] = false
                    elseif db[prefix .. "FilterDefensives"] == nil then
                        db[prefix .. "FilterDefensives"] = db[prefix .. "FilterImportantBuffs"] and true or false
                    end
                end

                db.nameplateAuraSeparateCCIcon = nil
                db.nameplateAuraCCOnPlayers = nil
                db.nameplateAuraBuffsOnPlayers = nil

                db.otherNpBuffFilterWatchList = nil
                db.friendlyNpdeBuffFilterWatchList = nil
                db.otherNpBuffFilterBlacklist = nil
                db.friendlyNpdeBuffFilterBlacklist = nil
                db.friendlyNpdeBuffFilterOnlyMe = nil
                db.otherNpBuffFilterOnlyMe = nil

                for prefix in pairs(AURA_FILTERS) do
                    if hadFilter[prefix] and db[prefix .. "Enable"] and not AnyFilterOn(prefix) then
                        db[prefix .. "Enable"] = false
                    end
                end

                local enemyCentered = db.nameplateAurasEnemyCenteredAnchor
                local friendlyCentered = db.nameplateAurasFriendlyCenteredAnchor
                db.nameplateAurasEnemyCenteredBuffs = enemyCentered and true or false
                db.nameplateAurasEnemyCenteredDebuffs = enemyCentered and true or false
                db.nameplateAurasFriendlyCenteredBuffs = friendlyCentered and true or false
                db.nameplateAurasFriendlyCenteredDebuffs = friendlyCentered and true or false
                db.nameplateAurasEnemyCenteredAnchor = nil
                db.nameplateAurasFriendlyCenteredAnchor = nil

                db.bbpDebuffPadding = tonumber(db.nameplateDebuffPadding) or 0
                db.bbpAuraScale = tonumber(db.nameplateAuraScale) or 1

                local auraBackup = db.bbpAuraCVarBackup
                if auraBackup then
                    if auraBackup.bitfields then
                        db.bitfields = db.bitfields or {}
                        for cvarName, indices in pairs(auraBackup.bitfields) do
                            db.bitfields[cvarName] = db.bitfields[cvarName] or {}
                            for key, value in pairs(indices) do
                                db.bitfields[cvarName][key] = value
                            end
                        end
                    end
                    db.bbpAuraCVarBackup = nil
                end
                db.blizzShowDebuffsOnFriendly = nil

                local useDefaults = db.enableNameplateAuraCustomisation
                for _, cvar in ipairs({ "nameplateDebuffPadding", "nameplateAuraScale" }) do
                    local value = useDefaults and C_CVar.GetCVarDefault(cvar) or C_CVar.GetCVar(cvar)
                    db[cvar] = value
                    if BBPCVarBackupsDB then BBPCVarBackupsDB[cvar] = value end
                end

                local skipUpdateMsg = skipPopups
                if db.firstSaveComplete and not skipUpdateMsg then
                    BBP.popupBuilders["BBP_MIDNIGHT_AURA_OVERHAUL"] = function() return {
                        text = "|A:services-icon-warning:20:20|a " .. L["Popup_IMPORTANT_READ_Lots_Of_Nameplate_Aura"],
                        width = 440,
                        textJustify = "LEFT",
                        buttons = {
                            { text = L["Okay"] },
                        },
                    } end
                    C_Timer.After(6, function()
                        BBP.ShowPopup("BBP_MIDNIGHT_AURA_OVERHAUL")
                    end)
                end
            end

            if db.nameplateShowFriendlyGuardians and db.nameplateShowFriendlyPlayerGuardians == nil then
                db.nameplateShowFriendlyPlayerGuardians = db.nameplateShowFriendlyGuardians
            end
            if db.nameplateShowFriendlyMinions and db.nameplateShowFriendlyPlayerMinions == nil then
                db.nameplateShowFriendlyPlayerMinions = db.nameplateShowFriendlyMinions
            end
            if db.nameplateShowFriendlyPets and db.nameplateShowFriendlyPlayerPets == nil then
                db.nameplateShowFriendlyPlayerPets = db.nameplateShowFriendlyPets
            end
            if db.nameplateShowFriendlyTotems and db.nameplateShowFriendlyPlayerTotems == nil then
                db.nameplateShowFriendlyPlayerTotems = db.nameplateShowFriendlyTotems
            end
            if db.nameplateResourceScale == 0.7 and not db.nameplateResourceScaleUpdated then
                db.nameplateResourceScale = 1
                db.nameplateResourceScaleUpdated = true
            end

            if db.nameplateMinAlphaDistance and tonumber(db.nameplateMinAlphaDistance) < 0 then
                db.nameplateMinAlphaDistance = 10
            end

            if not db.clickAreaMidnightFix then
                db.nameplateExtraClickHeight = 0
                db.nameplateExtraClickWidth = 0
                db.ccIconAnchor = "RIGHT"
                db.ccIconXPos = 0
                db.ccIconYPos = 0

                db.buffIconAnchor = "LEFT"
                db.buffIconXPos = 0
                db.buffIconYPos = 0
                db.clickAreaMidnightFix = true

                if db.showNameplateTargetText and not skipPopups then
                    C_Timer.After(3, function()
                        BBP.popupBuilders["BBP_TT_UPDATE"] = function() return {
                            text = L["Popup_Show_Target_Underneath_Castbar_Has_Been"],
                            buttons = {
                                { text = L["Ok"] },
                            },
                        } end
                        BBP.ShowPopup("BBP_TT_UPDATE")
                    end)
                end
            end

            C_Timer.After(3, function()
                if not BetterBlizzPlatesDB.fixedNameplateStyle then
                    BetterBlizzPlatesDB.nameplateStyle = C_CVar.GetCVar("nameplateStyle")
                    BetterBlizzPlatesDB.fixedNameplateStyle = true
                end
                if db.scStart then
                    db.scStart = nil
                end
                BBP.CVarTracker()
                db.hasSaved = true -- Ended up with a config without this tag, idk how. Put this here just in case.
            end)

            -- Midnight update
            if db.ShowClassColorInFriendlyNameplate then
                db.nameplateShowFriendlyClassColor = db.ShowClassColorInFriendlyNameplate
                db.ShowClassColorInFriendlyNameplate = nil
            end
            if db.ShowClassColorInNameplate then
                db.nameplateShowClassColor = db.ShowClassColorInNameplate
                db.ShowClassColorInNameplate = nil
            end
            if db.nameplateResourceOnTarget then
                if db.nameplateResourceOnTarget == 1 or db.nameplateResourceOnTarget == "1" or db.nameplateResourceOnTarget == true then
                    db.nameplateResourceOnTarget = true
                else
                    db.nameplateResourceOnTarget = false
                end
            end

            UpdateLateAdditionSettings(db)

            if db.hideNameplateAuras ~= nil then
                if db.hideNameplateAuras and not skipPopups then
                    BBP.popupBuilders["BBP_HIDE_NP_AURAS_REMOVED"] = function() return {
                        text = L["Popup_The_Hide_Nameplate_Auras_Setting_Has"],
                        buttons = {
                            { text = L["Ok"] },
                        },
                    } end
                    C_Timer.After(5, function()
                        BBP.ShowPopup("BBP_HIDE_NP_AURAS_REMOVED")
                    end)
                end
                db.hideNameplateAuras = nil
            end

            if isFirstInstall then
                db.nameplateResourceOnTarget = true
                db.nameplateResourceUnderCastbar = true
            end

            InitializeSavedVariables(isNewProfile)

            if db.totemIndicator then
                C_Timer.After(4, function()
                    BBP.UpdateNameplateToggles(true)
                end)
            end

            if not db.midnight121AuraUpdateMsg then
                db.midnight121AuraUpdateMsg = true
                if db.firstSaveComplete and not skipPopups then
                    BBP.popupBuilders["BBP_MIDNIGHT_121_AURA_UPDATE"] = function() return {
                        text = L["Popup_BetterBlizzPlates_Has_Been_Updated_For_Midnight"],
                        buttons = {
                            { text = L["Ok"] },
                        },
                    } end
                    C_Timer.After(7, function()
                        BBP.ShowPopup("BBP_MIDNIGHT_121_AURA_UPDATE")
                    end)
                end
            end

            if not db.hideMaxLevelMsg then
                db.hideMaxLevelMsg = true
                if db.firstSaveComplete and not skipPopups and db.classicNameplates and not BBP.HideLevelForAll() then
                    BBP.popupBuilders["BBP_HIDE_MAX_LEVEL"] = function() return {
                        text = L["Popup_Hide_Max_Level"],
                        buttons = {
                            { text = L["Ok"] },
                        },
                    } end
                    C_Timer.After(9, function()
                        BBP.ShowPopup("BBP_HIDE_MAX_LEVEL")
                    end)
                end
            end

            if not db.hideLevelBgFullWidthMsg then
                if db.firstSaveComplete and not skipPopups and db.hideLevelFrameBackground and not db.classicNameplates and not db.classicRetailNameplates then
                    BBP.popupBuilders["BBP_HIDE_LEVEL_BG_FULL_WIDTH"] = function() return {
                        text = "|A:services-icon-warning:16:16|a READ |A:services-icon-warning:16:16|a\n\n" .. L["Popup_Hide_Level_Background_Full_Width"],
                        buttons = {
                            {
                                text = L["Yes"],
                                onClick = function()
                                    db.hideLevelBgFullWidthMsg = true
                                    db.fakeNameXPos = 0
                                    db.fakeNameFriendlyXPos = 0
                                    db.nameplateDebuffXPadding = 0
                                    db.castBarXPos = 0
                                    db.friendlyCastBarXPos = 0
                                    BBP.needsUpdate = true
                                    BBP.RefreshAllNameplates()
                                    BBP.RefreshAllNameplateAuras()
                                    for _, nameplate in pairs(C_NamePlate.GetNamePlates()) do
                                        local frame = nameplate.UnitFrame
                                        if frame and not frame:IsForbidden() then
                                            BBP.SetNameplateBarSizes(frame)
                                        end
                                    end
                                end,
                            },
                            { text = L["No_Ill_Fix_Myself"] },
                        },
                        OnCancel = function()
                            db.hideLevelBgFullWidthMsg = true
                        end,
                    } end
                    C_Timer.After(8, function()
                        BBP.ShowPopup("BBP_HIDE_LEVEL_BG_FULL_WIDTH")
                    end)
                else
                    db.hideLevelBgFullWidthMsg = true
                end
            end

            if db.npDefaults2026 == nil then
                if freshProfile then BBP.SetNewNpDefaults() end
                BBP.WaitThen(function()
                    if freshProfile then
                        BBP.ApplyNewNpDefaults()
                    elseif skipPopups then
                        BBP.KeepOldNpLook()
                    else
                        BBP.popupBuilders["BBP_NEW_NP_DEFAULTS"] = function() return {
                            text = "|A:services-icon-warning:16:16|a " .. L["Popup_Important_Read"] .. " |A:services-icon-warning:16:16|a\n\n" .. L["Popup_New_Np_Defaults"]
                                .. "\n\n|cffffd100" .. L["Popup_New_Np_Defaults_Overview"] .. "|r\n" .. L["Popup_New_Np_Defaults_Changes"]
                                .. "\n\n|cff32f795" .. L["Option_A"] .. " " .. L["Option_A_Recommended"] .. "|r\n" .. L["Popup_New_Np_Defaults_A"]
                                .. "\n\n|cff00c0ff" .. L["Option_B"] .. "|r\n" .. L["Popup_New_Np_Defaults_B"]
                                .. "\n\n" .. L["Popup_New_Np_Defaults_Sorry"],
                            width = 520,
                            textJustify = "LEFT",
                            hideOnEscape = false,
                            closeButton = false,
                            buttons = {
                                { text = "|cff32f795" .. L["Option_A"] .. "|r", onClick = BBP.KeepOldNpLook, delay = 11 },
                                { text = "|cff00c0ff" .. L["Option_B"] .. "|r", onClick = BBP.ApplyNewNpDefaults, delay = 11 },
                            },
                        } end
                        C_Timer.After(8, function()
                            BBP.ShowPopup("BBP_NEW_NP_DEFAULTS")
                        end)
                    end
                end)
            end

            BBP.WaitThen(BBP.FollowBlizzardSize)

            -- Fetch Blizzard default values
            if not db.firstSaveComplete then
                db.defaultLargeNamePlateFont, db.defaultLargeFontSize, db.defaultLargeNamePlateFontFlags = SystemFont_LargeNamePlate:GetFont()
                db.defaultNamePlateFont, db.defaultFontSize, db.defaultNamePlateFontFlags = SystemFont_NamePlate:GetFont()
                db.defaultNamePlateOutlinedFont, db.defaultOutlinedFontSize, db.defaultNamePlateOutlinedFontFlags = SystemFont_NamePlate_Outlined:GetFont()
                FetchAndSaveValuesOnFirstLogin()

                db.firstSaveComplete = true
            else
                BBP.CVarAdditionFetcher()
            end
            if not BetterBlizzPlatesDB.nameplateGeneralHpHeight then
                BetterBlizzPlatesDB.nameplateGeneralHpHeight = ((BetterBlizzPlatesDB.NamePlateVerticalScale or 2.7) * 4) + 5.5
            end

            if BetterBlizzPlatesDB.prdLegacyLook == nil then
                BetterBlizzPlatesDB.prdLegacyLook = BetterBlizzPlatesDB.classicRetailNameplates and true or false
                BetterBlizzPlatesDB.prdSplitLines = true
                if not firstLaunch then
                    C_Timer.After(6, function()
                        BBP.Print(L["Print_Legacy_Look_For_PRD_Has_Been"])
                    end)
                end
            end

            if db.bitfields and db.bitfields["namePlateSimplifiedTypes"] then
                db.bitfields["namePlateSimplifiedTypes"] = nil
            end
            if BBPCVarBackupsDB and BBPCVarBackupsDB.bitfields and BBPCVarBackupsDB.bitfields["namePlateSimplifiedTypes"] then
                BBPCVarBackupsDB.bitfields["namePlateSimplifiedTypes"] = nil
            end

            if not db.old_defaultLargeNamePlateFont then
                db.old_defaultLargeNamePlateFont = db.defaultLargeNamePlateFont
                db.old_defaultLargeFontSize = db.defaultLargeFontSize
                db.old_defaultLargeNamePlateFontFlags = db.defaultLargeNamePlateFontFlags
                db.old_defaultNamePlateFont = db.defaultNamePlateFont
                db.old_defaultFontSize = db.defaultFontSize
                db.old_defaultNamePlateFontFlags = db.defaultNamePlateFontFlags
            end
            CacheFontSettings()
            if not db.skipFontCollect then
                db.defaultLargeNamePlateFont, db.defaultLargeFontSize, db.defaultLargeNamePlateFontFlags = SystemFont_LargeNamePlate:GetFont()
                db.defaultNamePlateFont, db.defaultFontSize, db.defaultNamePlateFontFlags = SystemFont_NamePlate:GetFont()
                db.defaultNamePlateOutlinedFont, db.defaultOutlinedFontSize, db.defaultNamePlateOutlinedFontFlags = SystemFont_NamePlate_Outlined:GetFont()
            end
            if not db.skipAdjustingFixedFonts then
                UpdateAllNpFonts()
                hooksecurefunc(NamePlateDriverFrame, "OnNamePlateAdded", function(self, unit)
                    if not unit:find("nameplate") then return end
                    local nameplate, frame = BBP.GetSafeNameplate(unit)
                    if not nameplate then
                        UpdateAllNpFonts()
                    else
                        BBP.SetTextFont(frame.name, cachedFont, cachedNameSize, cachedActiveNameOutline)
                        BBP.SetHealthTextFont(frame, cachedFont, cachedNameSize, cachedActiveNameOutline)
                    end
                end)
            end

            C_Timer.After(1, function()
                BBP.HidePersonalManabarFX()
                --()
                BBP.TexturePRD()
                --BBP.ResizePRD()
                --BBP.PersonalBarSettings()
                BBP.LegacyPRDLook()
                if db.changeNameplateBorderSize then
                    ChangeHealthbarBorderSize(PersonalResourceDisplayFrame)
                end

                local uiScaleMult = (C_CVar.GetCVar("useUiScale") and C_CVar.GetCVar("uiScale")) or 1
                BBP.OverlayFrame:SetScale(C_CVar.GetCVar("nameplateMinScale") * uiScaleMult)
                BBP.OverlayFrameTarget:SetScale(C_CVar.GetCVar("nameplateSelectedScale") * uiScaleMult)
            end)

            if not db.cleanedScaleScale then
                for key, _ in pairs(BetterBlizzPlatesDB) do
                    if string.match(key, "ScaleScale$") then
                        BetterBlizzPlatesDB[key] = nil
                    end
                end
                db.cleanedScaleScale = true
            end

            if not db.fixedFriendlyHealthbarHide then
                if not db.friendlyHideHealthBar then
                    db.friendlyHideHealthBarNpc = nil
                end
                db.fixedFriendlyHealthbarHide = true
            end

            if db.castBarIconXPos and not db.castBarIconPosReset then
                db.castBarIconXPos = 0
                db.castBarIconYPos = 0
                db.friendlyCastBarIconXPos = 0
                db.friendlyCastBarIconYPos = 0
                db.castBarIconPosReset = true
            end

            if not db.nameplateResourcePositionFix then
                if db.nameplateResourceYPos == 4 then
                    db.nameplateResourceYPos = 0
                end
                db.nameplateResourcePositionFix = true
            end

            if not db.nameplateMidnightStackingFixFinalRel then -- release = nonbeta
                if not db.nameplateMidnightStackingFix then
                    db.nameplateVerticalPosition = 0 --reset so no crazy stale values are now auto on
                    db.friendlyNameplateVerticalPosition = 0
                end
                db.nameplateOverlapH = 1
                db.nameplateOverlapV = 1
                db.nameplateMidnightStackingFixFinalRel = true

                if not skipPopups then
                    local extraMention = db.enableNpVerticalPos and ("\n\n" .. L["Popup_Stackfix_Vertical_Pos"]) or ""
                    BBP.popupBuilders["BBP_STACKFIX"] = function() return {
                        text = "|A:services-icon-warning:20:20|a |cffff8800" .. L["Important_Read"] .. "|r |A:services-icon-warning:20:20|a\n\n" .. string.format(L["Popup_Stackfix"], extraMention),
                        width = 440,
                        textJustify = "LEFT",
                        buttons = {
                            {
                                text = L["Okay"],
                                onClick = function()
                                    BBP.LoadGUI()
                                end,
                            },
                        },
                    } end
                    C_Timer.After(4, function()
                        BBP.ShowPopup("BBP_STACKFIX")
                    end)
                end
            end

            if db.skipUpdateMsg then
                db.skipUpdateMsg = nil
                BBP.skippedUpdateMsg = true
            end

            if not db.midnightAuraListsCleaned then
                local removedNameEntries = 0
                for _, listName in ipairs({ "auraBlacklist", "auraWhitelist" }) do
                    local list = db[listName]
                    if type(list) == "table" then
                        for i = #list, 1, -1 do
                            local entry = list[i]
                            if type(entry) ~= "table" or not tonumber(entry.id) then
                                table.remove(list, i)
                                removedNameEntries = removedNameEntries + 1
                            end
                        end
                    end
                end

                db.midnightAuraListsCleaned = true
                if removedNameEntries > 0 then
                    BBP.auraListNeedsUpdate = true
                end
            end

            if not db.optimizedAuraLists then
                for _, listName in ipairs({ "auraBlacklist", "auraWhitelist" }) do
                    db[listName] = BBP.NormalizeAuraList(db[listName])
                end
                db.optimizedAuraLists = true
                BBP.auraListNeedsUpdate = true
            end

            if db.nameplateMinScale and db.nameplateMaxScale then
                -- Check if the two values are not the same
                if db.nameplateMinScale ~= db.nameplateMaxScale and not BetterBlizzPlatesDB.disableCVarForceOnLogin then
                    -- Calculate the average of the two values to balance them
                    local average = (db.nameplateMinScale + db.nameplateMaxScale) / 2

                    -- Set both values to the average to make them equal
                    db.nameplateMinScale = average
                    db.nameplateMaxScale = average

                    -- Update the CVar settings to reflect the change
                    C_CVar.SetCVar("nameplateMinScale", average)
                    C_CVar.SetCVar("nameplateMaxScale", average)
                end
            end

            TurnOnEnabledFeaturesOnLogin()
            if db.enableNameplateAuraCustomisation then
                BBP.SetupNameplateAuras()
            else
                BBP.RestoreBlizzardNameplateAuras()
            end
            BBP.HideResourceFrames()
            BBP.InitializeOptions()

            C_Timer.After(5, function()
                BBP.CheckMiniAurasOverlap()
            end)
        end
    end
end)

local function OnVariablesLoaded(self, event)
    if event == "VARIABLES_LOADED" then
        if BetterBlizzPlatesDB.nameplateShowFriendlyNpcs == nil then
            BetterBlizzPlatesDB.nameplateShowFriendlyNpcs = BetterBlizzPlatesDB.nameplateShowFriendlyNPCs or GetCVar("nameplateShowFriendlyNpcs")
            BetterBlizzPlatesDB.nameplateShowAll = GetCVar("nameplateShowAll")
        end
        BBP.variablesLoaded = true
    end
end

-- Register the frame to listen for the "VARIABLES_LOADED" event
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("VARIABLES_LOADED")
eventFrame:SetScript("OnEvent", OnVariablesLoaded)




--#########################################
-- Nameplate castbar test mode, a fiesta mess... another one for the refactor
local nameplates = {}
local timers = {}
local temporaryNpCastTest = CreateFrame("Frame")

local CastTest = {}
CastTest.cycle = { "normal", "channeled", "uninterruptible" }
function CastTest.GetTestCastbarText(spellName)
    if BetterBlizzPlatesDB.showNameplateTargetText and BetterBlizzPlatesDB.castbarTargetTextInsideBar then
        local name = GetUnitName("player")
        local class = UnitClassBase("player")
        local color = class and C_ClassColor.GetClassColor(class)
        if color then
            name = color:WrapTextInColorCode(name)
        end
        return spellName .. ": " .. name
    end
    return spellName
end

CastTest.TEST_CASTBAR_GREY = {0.7, 0.7, 0.7, 1}
CastTest.TEST_CASTS = {
    normal = { spell = 116, name = "Frostbolt", atlas = "ui-castingbar-filling-standard" },
    uninterruptible = { spell = 19434, name = "Aimed Shot", icon = 135130, atlas = "ui-castingbar-uninterruptable" },
    channeled = { spell = 47540, name = "Penance", icon = "Interface\\Icons\\Spell_Holy_Penance", atlas = "ui-castingbar-filling-channel" },
}

function CastTest.TestCastbarHidden(frame)
    local db = BetterBlizzPlatesDB
    if not (db.alwaysHideFriendlyCastbar or db.alwaysHideEnemyCastbar or BBP.hideFriendlyCastbar) or not frame.unit then return false end
    local _, isFriend = BBP.GetUnitReaction(frame.unit)
    local isTarget = UnitIsUnit("target", frame.unit)
    if (db.alwaysHideFriendlyCastbar or BBP.hideFriendlyCastbar) and isFriend then
        return not (db.alwaysHideFriendlyCastbarShowTarget and isTarget)
    end
    if db.alwaysHideEnemyCastbar and not isFriend then
        return not (db.alwaysHideEnemyCastbarShowTarget and isTarget)
    end
    return false
end

function CastTest.SetTestIconAlpha(frame, castBar, alpha)
    castBar.Icon:SetAlpha(alpha)
    local iconFrame = frame.castBarIconFrame
    if iconFrame and iconFrame.Icon then
        iconFrame.Icon:SetAlpha(alpha)
        if iconFrame.Icon.borders then
            iconFrame.Icon.borders:SetAlpha(alpha)
        end
    end
end

function CastTest.ApplyTestCastIcon(frame, castBar, nonInt)
    local db = BetterBlizzPlatesDB
    local custom = db.enableCastbarCustomization
    if custom and db.hideCastbarIcon then
        castBar.Icon:Hide()
        castBar.Icon:SetAlpha(0)
        return
    end
    castBar.Icon:Show()
    if custom and db.showCastBarIconWhenNoninterruptible then
        castBar.BorderShield:SetDrawLayer("OVERLAY", 1)
        castBar.Icon:SetAlpha(nonInt and 1 or 0)
        castBar.Icon:SetDrawLayer("OVERLAY", 2)
    else
        CastTest.SetTestIconAlpha(frame, castBar, (nonInt and not BBP.UsesClassicCastbar()) and 0 or 1)
    end
end

function CastTest.ApplyTestCast(frame, castBar, castType)
    local db = BetterBlizzPlatesDB
    local info = CastTest.TEST_CASTS[castType]
    local nonInt = castType == "uninterruptible"
    local recolor = db.castBarRecolor
    local customTexture = db.useCustomCastbarTexture
    local customCastbar = db.enableCastbarCustomization
    local kickNotReady = db.castBarRecolorInterrupt and BBP.interruptReady == false and frame.unit and UnitCanAttack("player", frame.unit)

    castBar.BorderShield:SetShown(nonInt)
    BBP.UpdateKickSoon(castBar)
    if nonInt then
        if customCastbar then
            BBP.UpdateCastbarBorderShieldTexture(castBar)
        end
        if BBP.AdjustCastbarBorderShield then
            BBP.AdjustCastbarBorderShield(frame)
        end
    end
    if BetterBlizzPlatesDB.classicNameplates and castBar.UpdateBorders then
        castBar.bbpTestUninterruptable = nonInt
        castBar.UpdateBorders()
    end

    if customTexture then
        castBar:SetStatusBarTexture(LSM:Fetch(LSM.MediaType.STATUSBAR, db.customCastbarTexture))
    else
        castBar:SetStatusBarTexture(info.atlas)
    end
    local castBarTexture = castBar:GetStatusBarTexture()
    castBar:SetStatusBarColor(1, 1, 1, 1)
    local color
    if customCastbar and (recolor or customTexture) then
        castBarTexture:SetDesaturated(true)
        if nonInt then
            color = recolor and db.castBarNoninterruptibleColor or CastTest.TEST_CASTBAR_GREY
        elseif kickNotReady then
            color = db.castBarNoInterruptColor or CastTest.TEST_CASTBAR_GREY
        elseif castType == "channeled" then
            color = db.castBarChanneledColor
        else
            color = db.castBarCastColor
        end
    else
        castBarTexture:SetDesaturated(false)
        if customCastbar and kickNotReady and not nonInt then
            color = db.castBarNoInterruptColor or CastTest.TEST_CASTBAR_GREY
        end
    end
    if color then
        castBarTexture:SetVertexColor(unpack(color))
    end
    if customCastbar then
        BBP.UpdateCastbarNonIntOverlay(castBar, nonInt, true)
    end
    if BBP.ClassicCastbarFillOn() then
        castBar.bbpClassicFillInterrupted = nil
        BBP.PaintClassicCastbarFill(castBar, castType == "channeled", nonInt)
    end

    local bg = castBar.Background
    if customCastbar and db.useCustomCastbarBGTexture then
        bg:SetDesaturated(true)
        bg:SetTexture(LSM:Fetch(LSM.MediaType.STATUSBAR, db.customCastbarBGTexture))
        bg:SetAllPoints(castBar)
        if db.redBgCastColor and nonInt then
            bg:SetVertexColor(1, 0, 0, 1)
        else
            bg:SetVertexColor(unpack(db.castBarBackgroundColor))
        end
    else
        bg:SetDesaturated(false)
        if not castBar.bbpBgHidden then
            bg:SetVertexColor(1, 1, 1, 1)
        end
        bg:SetAtlas("UI-CastingBar-Background")
    end

    castBar.Text:SetText(CastTest.GetTestCastbarText(C_Spell.GetSpellName(info.spell) or info.name))
    castBar.Icon:SetTexture(info.icon or C_Spell.GetSpellTexture(info.spell))
    CastTest.ApplyTestCastIcon(frame, castBar, nonInt)
end

function CastTest.ApplyTestCastText(frame, castBar)
    local db = BetterBlizzPlatesDB
    if not frame.unit then return end
    local hideText
    if db.enableCastbarCustomization and db.hideCastbarText then
        if not UnitIsPlayer(frame.unit) then
            hideText = db.hideCastbarTextNpcs
        elseif UnitCanAttack("player", frame.unit) then
            hideText = db.hideCastbarTextEnemies
        else
            hideText = db.hideCastbarTextFriendly
        end
    end
    castBar.Text:SetAlpha(hideText and 0 or 1)
end

function CastTest.UpdateTestTargetText(frame)
    local db = BetterBlizzPlatesDB
    local unit = frame.unit
    local isFriend = unit and not UnitCanAttack("player", unit)
    local show = db.showNameplateTargetText and not db.targetTextTestMode and not db.castbarTargetTextInsideBar and unit
        and not (db.npTargetTextHideOnNpcs and not UnitIsPlayer(unit))
        and ((isFriend and db.targetTextFriendly) or (not isFriend and db.targetTextEnemy))
    if not show then
        if frame.dummyNameText then
            frame.dummyNameText:Hide()
        end
        return
    end
    if not frame.dummyNameText then
        frame.dummyNameText = frame.healthBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        frame.dummyNameText:SetJustifyH("CENTER")
        frame.dummyNameText:SetIgnoreParentScale(true)
        local name = GetUnitName("player")
        local color = C_ClassColor.GetClassColor((UnitClassBase("player")))
        frame.dummyNameText:SetText(color and color:WrapTextInColorCode(name) or name)
        frame.dummyNameText:SetTextColor(1, 1, 1)
        table.insert(ClickStackPreviews, frame.dummyNameText)
    end
    local anchor, relativeAnchor, xPos, yPos, textSize
    if isFriend then
        anchor = db.targetTextFriendlyAnchor or "TOP"
        relativeAnchor = db.targetTextFriendlyRelativeAnchor or anchor
        xPos = db.npTargetTextFriendlyXPos or 0
        yPos = (db.npTargetTextFriendlyYPos or 0) - 1
        textSize = db.npTargetTextFriendlySize or db.npTargetTextSize or 12
    else
        anchor = db.targetTextAnchor or "TOP"
        relativeAnchor = db.targetTextRelativeAnchor or anchor
        xPos = db.npTargetTextXPos or 0
        yPos = (db.npTargetTextYPos or 0) - 1
        textSize = db.npTargetTextSize or 12
    end
    local onCastbar = not db.targetTextStatic and (relativeAnchor == "BOTTOMLEFT" or relativeAnchor == "BOTTOM" or relativeAnchor == "BOTTOMRIGHT")
        and not frame.hideCastInfo
    frame.dummyNameText:SetParent(onCastbar and frame.castBar or (frame.bbpOverlay or frame.healthBar))
    frame.dummyNameText:ClearAllPoints()
    frame.dummyNameText:SetPoint(anchor, onCastbar and frame.castBar or BBP.GetLevelSpanAnchor(frame, relativeAnchor), relativeAnchor, xPos, yPos)
    BBP.SetNameFontBasedOnOption(frame.dummyNameText, textSize)
    frame.dummyNameText:Show()
end

function CastTest.UpdateTestCastTimer(frame, remaining)
    if not BetterBlizzPlatesDB.showNameplateCastbarTimer or frame.hideCastInfo or not frame.healthBar:IsShown() then
        if frame.dummyTimer then
            frame.dummyTimer:Hide()
        end
        return
    end
    if not frame.dummyTimer then
        frame.dummyTimerFrame = frame.dummyTimerFrame or BBP.CreateCastTimerFrame(frame.castBar)
        frame.dummyTimer = frame.dummyTimerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        frame.dummyTimer:SetTextColor(1, 1, 1)
        table.insert(ClickStackPreviews, frame.dummyTimer)
        BBP.UpdateCastTimerStyle(frame)
    end
    frame.dummyTimer:SetFormattedText("%.1f", remaining)
    frame.dummyTimer:Show()
end

function CastTest.NamePlateCastBarTestMode(frame)
    local castBar = frame.castBar
    if castBar then
        if CastTest.TestCastbarHidden(frame) then
            return
        end
        castBar:Show()
        castBar:SetAlpha(1)

        local db = BetterBlizzPlatesDB
        local minValue, maxValue = 0, 100
        local duration = 2 -- in seconds
        local stepsPerSecond = 50 -- adjust for smoothness
        local totalSteps = duration * stepsPerSecond
        local stepValue = (maxValue - minValue) / totalSteps
        local currentValue = maxValue
        local isChanneled = false
        local customCastbar = db.enableCastbarCustomization

        if customCastbar then
            BBP.UpdateCastbarTextStyle(castBar)
            if db.hideNameDuringCast then
                frame.castHiddenName = true
                frame.name:SetAlpha(0)
                if frame.specNameText then
                    frame.specNameText:SetAlpha(0)
                end
            end
        end

        castBar:SetMinMaxValues(minValue, maxValue)
        castBar:SetValue(currentValue)

        if not castBar.tickTimer then
            castBar.tickTimer = C_Timer.NewTicker(1 / stepsPerSecond, function()
                local castBarIconScale = BBP.CastbarSetting(frame, "castBarIconScale")

                if frame.castBarIconFrame then
                    if BetterBlizzPlatesDB.enableCastbarCustomization and BetterBlizzPlatesDB.hideCastbarIcon then
                        frame.castBarIconFrame:Hide()
                    else
                        frame.castBarIconFrame:Show()
                    end
                end

                castBar.Icon:SetScale(castBarIconScale)
                if frame.castBarIconFrame then
                    frame.castBarIconFrame:SetScale(BBP.GetCastIconScale(frame))
                end

                if isChanneled then
                    currentValue = currentValue - stepValue
                    if currentValue <= minValue then
                        isChanneled = false
                        CastTest.ApplyTestCast(frame, castBar, "normal")
                    end
                else
                    currentValue = currentValue + stepValue
                    if currentValue >= maxValue then
                        currentValue = minValue
                        castBar.bbpTestCycle = (castBar.bbpTestCycle or 0) % #CastTest.cycle + 1
                        local castType = CastTest.cycle[castBar.bbpTestCycle]
                        if castType == "channeled" then
                            isChanneled = true
                            currentValue = maxValue
                        end
                        CastTest.ApplyTestCast(frame, castBar, castType)
                    end
                end
                castBar:SetMinMaxValues(minValue, maxValue)
                castBar:SetValue(currentValue)
                CastTest.ApplyTestCastText(frame, castBar)
                CastTest.UpdateTestTargetText(frame)
                local left = isChanneled and (currentValue - minValue) or (maxValue - currentValue)
                CastTest.UpdateTestCastTimer(frame, duration * left / (maxValue - minValue))

                if BetterBlizzPlatesDB.enableCastbarCustomization and not BetterBlizzPlatesDB.useCustomCastbarBGTexture and BetterBlizzPlatesDB.castBarPixelBorder then
                    local sbt = castBar:GetStatusBarTexture()
                    if sbt then
                        sbt:SetTexCoord(0.05, 0.95, 0.05, 0.95)
                    end
                    castBar.Background:SetTexCoord(0.05, 0.95, 0.05, 0.95)
                    castBar.Background:ClearAllPoints()
                    castBar.Background:SetAllPoints(castBar)
                end
            end)
            table.insert(timers, castBar.tickTimer)
        end
    end
end

local function OnEvent(self, event, unit)
    local namePlateFrame = C_NamePlate.GetNamePlateForUnit(unit)
    if namePlateFrame then
        local frame = namePlateFrame.UnitFrame
        if frame then
            CastTest.NamePlateCastBarTestMode(frame)
            -- Add this nameplate to the tracking table
            table.insert(nameplates, namePlateFrame)
        end
    end
end

function BBP.nameplateCastBarTestMode()
    -- Clear existing nameplates
    wipe(nameplates)

    temporaryNpCastTest:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    temporaryNpCastTest:SetScript("OnEvent", OnEvent)

    -- Populate nameplates table
    nameplates = C_NamePlate.GetNamePlates()

    for _, nameplate in ipairs(nameplates) do
        local frame = nameplate.UnitFrame
        CastTest.NamePlateCastBarTestMode(frame)
    end
end

function BBP.cancelTimers()
    for _, timer in ipairs(timers) do
        timer:Cancel()
        timer = nil
    end
    -- Clear the timers table
    wipe(timers)
    -- Hide cast bars when canceling timers
    for _, nameplate in ipairs(nameplates) do
        local frame = nameplate.UnitFrame
        if frame then
            local castBar = frame.castBar
            if castBar then
                castBar:Hide()
                castBar.bbpTestUninterruptable = nil
                castBar.colorActive = nil
                if castBar.tickTimer then
                    castBar.tickTimer:Cancel()
                    castBar.tickTimer = nil
                end
            end
            if frame.dummyTimer then
                frame.dummyTimer:SetText("")
                frame.dummyTimer = nil
            end
            if frame.dummyNameText then
                frame.dummyNameText:SetText("")
                frame.dummyNameText = nil
            end
            if frame.castHiddenName then
                frame.castHiddenName = nil
                frame.name:SetAlpha(1)
                if frame.specNameText then
                    frame.specNameText:SetAlpha(1)
                end
                BBP.ConsolidatedUpdateName(frame)
            end
        end
    end
    temporaryNpCastTest:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
end


-- ill clean this a bit for nonbeta
BBP.UpdateMessageWindow = BBP.UpdateMessageWindow or nil
function BBP.CreateUpdateMessageWindow()
    if BBP.UpdateMessageWindow then
        BBP.UpdateMessageWindow:Show()
        return
    end
    local function CreateScrollingMessageFrame(parentFrame)
        local scrollingFrame = CreateFrame("ScrollFrame", nil, parentFrame, "UIPanelScrollFrameTemplate")
        scrollingFrame:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", 10, -60)
        scrollingFrame:SetPoint("BOTTOMRIGHT", parentFrame, "BOTTOMRIGHT", -30, 37)

        local content = CreateFrame("Frame", nil, scrollingFrame)
        scrollingFrame:SetScrollChild(content)
        content.fontStrings = {}
        content.icons = {}
        content.yOffset = 0 -- Starting Y offset for the first line

        function content:AddMessage(iconPath, message, note, lineSpacing, xOffset, yOffset, font, size)
            local iconXOffset = xOffset or 12
            local iconYOffset = yOffset or 0
            local textSpacing = lineSpacing or 0

            -- Create an icon texture
            local icon = content:CreateTexture(nil, "OVERLAY")
            icon:SetAtlas(iconPath)
            icon:SetSize(size or 16, size or 16) -- You can adjust the size if needed
            icon:SetPoint("TOPLEFT", content, "TOPLEFT", iconXOffset+4, self.yOffset + iconYOffset-1)
            table.insert(self.icons, icon)

            -- Create a font string for text
            local text = content:CreateFontString(nil, "OVERLAY", font or "GameFontNormalMed1")
            text:SetJustifyH("LEFT")
            text:SetWidth(scrollingFrame:GetWidth() - 40) -- Adjust width to leave space for the icon
            text:SetPoint("TOPLEFT", content, "TOPLEFT", iconXOffset + 20, self.yOffset)
            table.insert(self.fontStrings, text)

            -- Apply color and concatenate message with note if needed
            local fullMessage = message
            if note then
                fullMessage = message .. " |cff7E7E7E" .. note .. "|r"  -- 'ffffff00' is the color yellow. Change as needed.
            end
            text:SetText(fullMessage)

            -- Update yOffset for the next line
            self.yOffset = self.yOffset - text:GetStringHeight() - textSpacing

            -- Update content frame size to fit all messages
            local totalHeight = -self.yOffset
            content:SetSize(scrollingFrame:GetWidth(), totalHeight)
            scrollingFrame:UpdateScrollChildRect()
        end

        return content
    end



    -- Example of how to use the scrolling message frame
    BBP.UpdateMessageWindow = CreateFrame("Frame", "BBPUpdate", UIParent, "PortraitFrameTemplate")
    BBP.UpdateMessageWindow:SetSize(450,425)
    BBP.UpdateMessageWindow.Bg:SetDesaturated(true)
    BBP.UpdateMessageWindow.Bg:SetVertexColor(0.5,0.5,0.5, 0.98)
    local screenHeight = UIParent:GetHeight() -- Get the screen height
    local yOffset = screenHeight * -0.2-- Calculate 20% from the top. Negative because we're moving up.
    BBP.UpdateMessageWindow:ClearAllPoints() -- Clear any existing points
    BBP.UpdateMessageWindow:SetPoint("TOP", UIParent, "TOP", 0, yOffset)
    BBP.UpdateMessageWindow:SetMovable(true)
    BBP.UpdateMessageWindow:EnableMouse(true)
    BBP.UpdateMessageWindow:RegisterForDrag("LeftButton")
    BBP.UpdateMessageWindow:Show()
    BBP.UpdateMessageWindow:SetScript("OnDragStart", BBP.UpdateMessageWindow.StartMoving)
    BBP.UpdateMessageWindow:SetScript("OnDragStop", BBP.UpdateMessageWindow.StopMovingOrSizing)
    BBP.UpdateMessageWindow:SetPortraitToAsset(135724)
    BBP.UpdateMessageWindow:SetTitle("Better|cff00c0ffBlizz|rPlates " .. BBP.VersionNumber)
    BBP.UpdateMessageWindow:SetFrameStrata("FULLSCREEN_DIALOG")
    BBP.UpdateMessageWindow:SetFrameLevel(550)
    local testTitle = BBP.UpdateMessageWindow:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge2")
    testTitle:SetText("Better|cff00c0ffBlizz|rPlates " ..BBP.VersionNumber.. " Update!")
    testTitle:SetPoint("TOP", BBP.UpdateMessageWindow, "TOP", 0, -32)

    local okButton = CreateFrame("Button", nil, BBP.UpdateMessageWindow, "GameMenuButtonTemplate")
    okButton:SetPoint("BOTTOM", BBP.UpdateMessageWindow, "BOTTOM", 0, 10) -- Adjust the position as needed
    okButton:SetSize(100, 25) -- Width and height of the button
    okButton:SetText(L["Ok"])
    okButton:SetNormalFontObject("GameFontNormal")
    okButton:SetHighlightFontObject("GameFontHighlight")

    -- Script to close/hide the window when 'OK' is clicked
    okButton:SetScript("OnClick", function(self)
        BBP.UpdateMessageWindow:Hide()
    end)

    BBP.UpdateMessageWindow.textureTest = BBP.UpdateMessageWindow:CreateTexture(nil, "BACKGROUND") -- Ensure this is below the "ARTWORK" layer
    BBP.UpdateMessageWindow.textureTest:SetAtlas("communities-widebackground")
    BBP.UpdateMessageWindow.textureTest:SetSize(445, 150) -- Example size, set this to what you need
    BBP.UpdateMessageWindow.textureTest:SetPoint("TOP", BBP.UpdateMessageWindow, "TOP", 0, -15)

    -- Create a mask texture object
    local maskTexture = BBP.UpdateMessageWindow:CreateMaskTexture()
    maskTexture:SetAtlas("Azerite-CenterBG-ChannelGlowBar-FillingMask")
    maskTexture:SetSize(645, 300) -- Match the size of the textureTest or your needs
    --maskTexture:SetAllPoints(test.textureTest) -- Ensure mask is centered on the texture
    maskTexture:SetPoint("CENTER", BBP.UpdateMessageWindow.textureTest, "CENTER", 0, 50)

    BBP.UpdateMessageWindow.textureTest:AddMaskTexture(maskTexture)
    local scrollingMessageFrame = CreateScrollingMessageFrame(BBP.UpdateMessageWindow)

    -- Adding messages
    scrollingMessageFrame:AddMessage("QuestLegendary", "Important changes:", nil, 5, -3, 3, "GameFontNormalMed2", 16)
    scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Pet Indicator & Hide NPC can now accurately identify main hunter & warlock pets in Arena.\n\nThere's two new settings:\n1) Hide Secondary Pets\n2) Murloc Secondary Pets.\n\nThe murloc setting will replace the nameplates of secondary pets with a tiny murloc icon. By default this murloc setting will be enabled for both Pet Indicator and Hide NPC.", "", 11)
    scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "You can now adjust Personal Resource Display Aura size separately and chose to disable enlarge/compact/glow on it. You may need to re-adjust the personal settings to your liking.", "(Nameplate Auras)", 11)
    scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Bugfix: Friendly nameplate auras were showing too high in combination with the friendly NP setting \"Non-Stackable\". ", "(Nameplate Auras)", 11)
    scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Please check out the full list of updates in the CurseForge changelog.", "", 14)

    -- -- Adding messages
    -- scrollingMessageFrame:AddMessage("QuestNormal", "New Stuff:", nil, 5, -3, 3, "GameFontNormalMed2", 16)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Sort Enlarged & Compacted Auras (reversed ver)", "(Nameplate Auras)", 2)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Castbar Edge Highlighter now uses seconds instead of percentages", "(Castbar)", 2)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Party pointer healer icon replace setting", "(Advanced Settings)", 14)

    -- scrollingMessageFrame:AddMessage("Professions-Crafting-Orders-Icon", "Bugfixes and Tweaks:", nil, 5, -4, 2, "GameFontNormalMed2", 16)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Fixed some npc casts not triggering castbar customization", nil, 2)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Totem indicator icon now moves on top of np resource (if enabled) when targeting a totem", nil, 2)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Fixed Friendly NP color player/npc toggle resetting on reload", nil, 2)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Fix personal Nameplate Aura filtering issues", nil, 2)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Fixed a Blizzard bug:\nIf Nameplate Resource CVar is on then nameplate auras get pushed up 18 pixels by default but this used to happen even on specs that don't have a nameplate resource. This is fixed now.", nil, 14)

    -- scrollingMessageFrame:AddMessage("GarrisonTroops-Health", "Note from Developer:", nil, 5, 3, 0, "GameFontNormalMed2", 12)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "Thank you for all the love. Thanks to all users and especially beta testers and Patreon supporters.\nVery motivating thank you!<3", nil, 2)
    -- scrollingMessageFrame:AddMessage("Professions-Icon-Quality-Tier5-Inv", "If you run into any bugs please report them!", nil, 2)


    local okButton = CreateFrame("Button", nil, BBP.UpdateMessageWindow, "GameMenuButtonTemplate")
    okButton:SetPoint("BOTTOM", BBP.UpdateMessageWindow, "BOTTOM", 0, 10) -- Adjust the position as needed
    okButton:SetSize(100, 25) -- Width and height of the button
    okButton:SetText(L["Ok"])
    okButton:SetNormalFontObject("GameFontNormal")
    okButton:SetHighlightFontObject("GameFontHighlight")

    -- Script to close/hide the window when 'OK' is clicked
    okButton:SetScript("OnClick", function(self)
        BBP.UpdateMessageWindow:Hide()
    end)
end

function BBP.ToggleUpdateMessageWindow()
    if not BBP.UpdateMessageWindow then
        BBP.CreateUpdateMessageWindow()
    elseif BBP.UpdateMessageWindow:IsShown() then
        BBP.UpdateMessageWindow:Hide()
    else
        BBP.UpdateMessageWindow:Show()
    end
end

local hookedHpHeight
function BBP.HookHealthbarHeight()
    if not hookedHpHeight then
        hooksecurefunc(NamePlateUnitFrameMixin, "UpdateAnchors", function(frame)
            AdjustHealthBarHeight(frame)
        end)

        hookedHpHeight = true
    end
end

function BBP.ClickAndStackTestMode(enable)
    if enable then
        BBP.nameplateCastBarTestMode()
        BBP.AdjustAllCickAndStackAreas()
    else
        BBP.cancelTimers()
        for _, preview in ipairs(ClickStackPreviews) do
            preview:Hide()
        end
        wipe(ClickStackPreviews)
    end
end

-- local spellbar = CreateFrame("StatusBar", "PlayerBBPSpellbar", UIParent, "SmallCastingBarFrameTemplate")
-- spellbar:SetScale(1)

-- spellbar:SetUnit("player", true, true)
-- spellbar.Text:ClearAllPoints()
-- spellbar.Text:SetPoint("CENTER", spellbar, "BOTTOM", 0, -5.5)
-- spellbar.Text:SetFontObject("SystemFont_Shadow_Med1_Outline")
-- spellbar.Icon:ClearAllPoints()
-- spellbar.Icon:SetPoint("RIGHT", spellbar, "LEFT", -4, -5)
-- spellbar.Icon:SetSize(22,22)
-- spellbar.Icon:SetScale(BetterBlizzFramesDB.partyCastBarIconScale)
-- spellbar.BorderShield:ClearAllPoints()
-- spellbar.BorderShield:SetPoint("RIGHT", spellbar, "LEFT", -1, -7)
-- spellbar.BorderShield:SetSize(29,33)
-- spellbar.BorderShield:SetScale(BetterBlizzFramesDB.partyCastBarIconScale)
-- spellbar:SetScale(1)
-- spellbar:SetWidth(130)
-- spellbar:SetHeight(8)

-- spellbar.Timer = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
-- spellbar.Timer:SetPoint("LEFT", spellbar, "RIGHT", 3, 0)
-- spellbar.Timer:SetTextColor(1, 1, 1, 1)

-- spellbar.FakeTimer = spellbar:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1_Outline")
-- spellbar.FakeTimer:SetPoint("LEFT", spellbar, "RIGHT", 3, 0)
-- spellbar.FakeTimer:SetTextColor(1, 1, 1, 1)
-- spellbar.FakeTimer:SetText("1.8")
-- spellbar.FakeTimer:Hide()

-- Mixin(spellbar, SmoothStatusBarMixin)
-- spellbar:SetMinMaxSmoothedValue(0, 100)

-- function temp()
--     --local nameplate, frame = BBP.GetSafeNameplate("player")
--     local frame = ClassNameplateManaBarFrame
--     if frame then
--         spellbar:SetParent(frame)
--         spellbar:ClearAllPoints()
--         spellbar:SetPoint("TOP", frame, "BOTTOM",0, -2)
--     end
-- end

hooksecurefunc(NamePlateUnitFrameMixin, "UpdateAnchors", function(self)
    if self:IsForbidden() or not self.unit then return end
    BBP.ReapplyNameFont(self)
    if (BetterBlizzPlatesDB.useCustomTextureForBars or BetterBlizzPlatesDB.classicRetailNameplates) then
        BBP.ApplyCustomTextureToNameplate(self)
    end
    BBP.FixNpTextures(self)
    if self.friendIndicator then BBP.PositionFriendIndicator(self) end
    if not self.BetterBlizzPlates then return end
    local config = self.BetterBlizzPlates.config
    if not config then return end
    local texture = BBP.GetIndicatorBarTexture(self)
    if texture then
        self.healthBar:SetStatusBarTexture(texture)
    end
end)



local NameplatePostCombatUpdater = CreateFrame("Frame")
local needsNameplateUpdate = false
local nameplateUpdateQueued = false
local nameplateRefreshQueued = false
local function RunNameplateRefresh()
    nameplateRefreshQueued = false
    BBP.RefreshAllNameplates()
end

local function ApplyNameplateUpdates()
    needsNameplateUpdate = false
    nameplateUpdateQueued = false
    if NameplatePostCombatUpdater:IsEventRegistered("PLAYER_REGEN_ENABLED") then
        NameplatePostCombatUpdater:UnregisterEvent("PLAYER_REGEN_ENABLED")
    end
    BBP.ApplyNameplateWidth()
    if not nameplateRefreshQueued then
        nameplateRefreshQueued = true
        C_Timer.After(0, RunNameplateRefresh)
    end
end

local function QueueNameplateUpdates()
    if nameplateUpdateQueued then return end
    nameplateUpdateQueued = true
    C_Timer.After(0, ApplyNameplateUpdates)
end

NameplatePostCombatUpdater:SetScript("OnEvent", ApplyNameplateUpdates)

hooksecurefunc(NamePlateDriverFrame, "UpdateNamePlateOptions", function()
    if BBP.variablesLoaded then BBP.FollowBlizzardSize() end
    BBP.ApplyBlizzardFontSize()
    if (BetterBlizzPlatesDB and BetterBlizzPlatesDB.removeRealmNames) then
        setNil(NamePlateFriendlyFrameOptions, "updateNameUsesGetUnitName")
    end
    if InCombatLockdown() then
        if not needsNameplateUpdate then
            needsNameplateUpdate = true
            if not NameplatePostCombatUpdater:IsEventRegistered("PLAYER_REGEN_ENABLED") then
                NameplatePostCombatUpdater:RegisterEvent("PLAYER_REGEN_ENABLED")
            end
        end
        return
    end
    QueueNameplateUpdates()
end)

hooksecurefunc(NamePlateDriverFrame, "UpdateNamePlateSize", function(self, namePlateStyle, namePlateScale)
    if InCombatLockdown() then
        if not needsNameplateUpdate then
            needsNameplateUpdate = true
            if not NameplatePostCombatUpdater:IsEventRegistered("PLAYER_REGEN_ENABLED") then
                NameplatePostCombatUpdater:RegisterEvent("PLAYER_REGEN_ENABLED")
            end
        end
        return
    end
    QueueNameplateUpdates()
end)