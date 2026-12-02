local L = BBP.L

local zoneRows = {
    { category = "world",   suffix = "World",   label = "Toggle_World" },
    { category = "city",    suffix = "City",    label = "Toggle_Cities" },
    { category = "arena",   suffix = "Arena",   label = "Toggle_Arenas" },
    { category = "bg",      suffix = "Bg",      label = "Toggle_BGs" },
    { category = "epicbg",  suffix = "EpicBg",  label = "Toggle_Epic_BGs" },
    { category = "dungeon", suffix = "Dungeon", label = "Toggle_Dungeons" },
    { category = "raid",    suffix = "Raid",    label = "Toggle_Raids" },
}

local zoneSuffix = {}
for _, zone in ipairs(zoneRows) do
    zoneSuffix[zone.category] = zone.suffix
end

local HIDE_ON = "friendlyHideHealthBarOn"
local HIDE_IN = "friendlyHideHealthBarIn"
local CLASS_ON = "classIndicatorOn"
local CLASS_IN = "classIndicatorIn"
local POINTER_ON = "partyPointerOn"
local POINTER_IN = "partyPointerIn"

local features = {
    { field = "hideHpZoneOn", prefix = HIDE_IN, master = "friendlyHideHealthBar", groupPrefix = HIDE_ON, nested = true },
    { field = "classIndicatorZoneOn", prefix = CLASS_IN, master = "classIndicator", groupPrefix = CLASS_ON },
    { field = "partyPointerZoneOn", prefix = POINTER_IN, master = "partyPointer", groupPrefix = POINTER_ON },
}

local groupSuffixes = { "Party", "Friend", "Guild", "Player" }
local roleSuffixes = { "Healer", "Tank", "Damage" }

local defaults = {
    visibilityRowsMigrated = false,
    friendlyHideHealthBarAbove = false,
    friendlyHideHealthBarAbovePercent = 95,
    friendlyHideHealthBarAboveParty = false,
    hideLevelEnemyPlayer = false,
    hideLevelEnemyNpc = false,
    hideLevelFriendlyPlayer = true,
    hideLevelFriendlyNpc = true,
}
for _, feature in ipairs(features) do
    for _, zone in ipairs(zoneRows) do
        defaults[feature.prefix .. zone.suffix] = true
    end
    for _, suffix in ipairs(groupSuffixes) do
        defaults[feature.groupPrefix .. suffix] = true
    end
end
for _, suffix in ipairs({ "Target", "Npc", "Pet", "OthersPets" }) do
    defaults[HIDE_ON .. suffix] = true
end
for _, prefix in ipairs({ CLASS_ON, POINTER_ON }) do
    for _, suffix in ipairs(roleSuffixes) do
        defaults[prefix .. suffix] = true
    end
end
BBP.visibilityRowDefaults = defaults

function BBP.VisibilityZoneOptions(prefix)
    local options = {}
    for _, zone in ipairs(zoneRows) do
        if BBP.nameplateToggleCategoryByKey[zone.category].available then
            options[#options + 1] = { key = prefix .. zone.suffix, label = L[zone.label] }
        end
    end
    return options
end

function BBP.VisibilityGroupOptions(prefix, nested)
    local playersOn = nested and function() return BetterBlizzPlatesDB[prefix .. "Player"] end or nil
    return {
        { key = prefix .. "Player", label = L["Players"], tooltip = nested and L["Tooltip_Hide_Players_Desc"] or nil },
        { key = prefix .. "Party", label = L["Party_Members"], indent = true, isEnabled = playersOn },
        { key = prefix .. "Friend", label = L["Friends"], indent = true, isEnabled = playersOn },
        { key = prefix .. "Guild", label = L["Guildies"], indent = true, isEnabled = playersOn },
    }
end

function BBP.VisibilityRoleOptions(prefix)
    return {
        { key = prefix .. "Healer", label = L["Healers"] },
        { key = prefix .. "Tank", label = L["Tanks"] },
        { key = prefix .. "Damage", label = L["Damage"] },
    }
end

function BBP.VisibilityMenuOptions(sections)
    local options = {}
    for _, section in ipairs(sections) do
        options[#options + 1] = { title = section.title }
        for _, rows in ipairs(section) do
            for _, row in ipairs(rows) do
                options[#options + 1] = row
            end
        end
    end
    return options
end

function BBP.VisibilityGroupRow(unit, prefix)
    local db = BetterBlizzPlatesDB
    local players = db[prefix .. "Player"] and true or false
    if (db[prefix .. "Party"] and true or false) ~= players and UnitInParty(unit) then return not players end
    if (db[prefix .. "Guild"] and true or false) ~= players and BBP.IsGuildUnit(unit) then return not players end
    if (db[prefix .. "Friend"] and true or false) ~= players and BBP.IsFriendUnit(unit) then return not players end
    return players
end

function BBP.VisibilityRoleRow(prefix, isHealer, isTank)
    local db = BetterBlizzPlatesDB
    if isHealer then return db[prefix .. "Healer"] end
    if isTank then return db[prefix .. "Tank"] end
    return db[prefix .. "Damage"]
end

function BBP.VisibilityRolesAll(prefix)
    local db = BetterBlizzPlatesDB
    return db[prefix .. "Healer"] and db[prefix .. "Tank"] and db[prefix .. "Damage"]
end

function BBP.IsLevelFriendly(unit)
    local reaction = UnitReaction(unit, "player")
    if not reaction then return false end
    return reaction >= 5 or (reaction == 4 and not UnitCanAttack("player", unit))
end

local levelHideKeys = {
    [true] = { [true] = "hideLevelFriendlyPlayer", [false] = "hideLevelFriendlyNpc" },
    [false] = { [true] = "hideLevelEnemyPlayer", [false] = "hideLevelEnemyNpc" },
}

function BBP.HideLevelForUnit(unit)
    local db = BetterBlizzPlatesDB
    if not db.hideLevelFrame then return false end
    return db[levelHideKeys[BBP.IsLevelFriendly(unit)][UnitIsPlayer(unit) and true or false]] and true or false
end

function BBP.HideLevelForAll()
    local db = BetterBlizzPlatesDB
    return (db.hideLevelFrame and db.hideLevelEnemyPlayer and db.hideLevelEnemyNpc and db.hideLevelFriendlyPlayer and db.hideLevelFriendlyNpc) and true or false
end

function BBP.HideLevelEverywhere()
    local db = BetterBlizzPlatesDB
    db.hideLevelFrame = true
    db.hideLevelEnemyPlayer = true
    db.hideLevelEnemyNpc = true
    db.hideLevelFriendlyPlayer = true
    db.hideLevelFriendlyNpc = true
end

function BBP.MigrateLevelHideRows(legacyFriendly)
    local db = BetterBlizzPlatesDB
    if db.hideLevelRowsMigrated then return end
    if db.version then
        local hideAll = db.hideLevelFrame
        if hideAll == nil then hideAll = BBP.exportDefaults.hideLevelFrame end
        local friendly = db.hideLevelOnFriendly
        if friendly == nil then friendly = legacyFriendly end
        if hideAll then
            BBP.HideLevelEverywhere()
        elseif friendly then
            db.hideLevelFrame = true
            db.hideLevelEnemyPlayer = false
            db.hideLevelEnemyNpc = false
            db.hideLevelFriendlyPlayer = true
            db.hideLevelFriendlyNpc = true
        end
    end
    db.hideLevelOnFriendly = nil
    db.hideLevelRowsMigrated = true
end

function BBP.IsFriendlyPet(unit)
    return UnitPlayerControlled(unit) and not UnitIsPlayer(unit) and UnitIsFriend("player", unit) or false
end

function BBP.IsGuildUnit(unit)
    local guildName = GetGuildInfo(unit)
    return guildName ~= nil and guildName == GetGuildInfo("player")
end

function BBP.ShouldHideFriendlyHealthbar(frame, info)
    local db = BetterBlizzPlatesDB
    if not db.friendlyHideHealthBar or not BBP.hideHpZoneOn then return false end
    if info.isSelf or not (info.isFriend or info.isFriendlyNpc) then return false end
    local unit = frame.unit
    if not db[HIDE_ON .. "Target"] and UnitIsUnit(unit, "target") then return false end
    if info.isPet then return db[HIDE_ON .. "Pet"] end
    if not info.isPlayer then
        if UnitIsOtherPlayersPet(unit) then return db[HIDE_ON .. "OthersPets"] end
        if not db[HIDE_ON .. "Npc"] then return false end
        return not (db.friendlyHideHealthBarNpcShowInPve and BBP.isInPvE)
    end
    if not db[HIDE_ON .. "Player"] then return false end
    if db.friendlyHideHealthBarShowTanksAndHeals and BBP.isInPvE then
        local role = UnitGroupRolesAssigned(unit)
        if role == "TANK" or role == "HEALER" then return false end
    end
    if not db[HIDE_ON .. "Party"] and UnitInParty(unit) then return false end
    if not db[HIDE_ON .. "Guild"] and BBP.IsGuildUnit(unit) then return false end
    if not db[HIDE_ON .. "Friend"] and BBP.IsFriendUnit(unit) then return false end
    return true
end

local aboveCurves = {}
local aboveCurvesPercent

local function GetAboveCurve(percent, peak)
    if aboveCurvesPercent ~= percent then
        aboveCurves = {}
        aboveCurvesPercent = percent
    end
    local curve = aboveCurves[peak]
    if not curve then
        curve = C_CurveUtil.CreateCurve()
        curve:SetType(Enum.LuaCurveType.Step)
        curve:AddPoint(0, peak)
        curve:AddPoint(percent / 100, 0)
        aboveCurves[peak] = curve
    end
    return curve
end

function BBP.HideHpAlpha(frame, shown)
    if not frame.bbpHideHp then return shown end
    local db = BetterBlizzPlatesDB
    if not db.friendlyHideHealthBarAbove then return 0 end
    if db.friendlyHideHealthBarAboveParty and not UnitInParty(frame.unit) then return 0 end
    local percent = db.friendlyHideHealthBarAbovePercent
    if BBP.isMainline then
        return UnitHealthPercent(frame.unit, true, GetAboveCurve(percent, shown))
    end
    local max = UnitHealthMax(frame.unit)
    if max > 0 and UnitHealth(frame.unit) / max * 100 >= percent then return 0 end
    return shown
end

local goneCurves = {}

local function GetGoneCurve(percent)
    local curve = goneCurves[percent]
    if not curve then
        curve = C_CurveUtil.CreateCurve()
        curve:SetType(Enum.LuaCurveType.Step)
        curve:AddPoint(0, 0)
        curve:AddPoint(percent / 100, 1)
        goneCurves[percent] = curve
    end
    return curve
end

function BBP.HideHpGoneAlpha(frame)
    local db = BetterBlizzPlatesDB
    if db.friendlyHideHealthBarAboveParty and not UnitInParty(frame.unit) then return 1 end
    local percent = db.friendlyHideHealthBarAbovePercent
    if BBP.isMainline then
        return UnitHealthPercent(frame.unit, true, GetGoneCurve(percent))
    end
    local max = UnitHealthMax(frame.unit)
    if max > 0 and UnitHealth(frame.unit) / max * 100 >= percent then return 1 end
    return 0
end

local UNDER_TEXT = {
    guild = { key = "guildName", nameY = 0, barY = -3 },
    npcTitle = { key = "npcTitle", nameY = -2, barY = -2 },
}

local function ApplyUnderTextAlpha(frame, text)
    if not text or not text.bbpSplit or not text.bbpBarCopy then return end
    text:SetAlpha(BBP.HideHpGoneAlpha(frame))
    text.bbpBarCopy:SetAlpha(BBP.HideHpAlpha(frame, 1))
end

function BBP.ApplyUnderTextAlpha(frame)
    ApplyUnderTextAlpha(frame, frame.guildName)
    ApplyUnderTextAlpha(frame, frame.npcTitle)
end

function BBP.HideUnderText(frame, source)
    local text = frame[UNDER_TEXT[source].key]
    text:Hide()
    if text.bbpBarCopy then text.bbpBarCopy:Hide() end
    BBP.SetNameShift(frame, source, 0)
end

function BBP.PlaceUnderText(frame, source, barAnchor, underName, barHidden, shift)
    local spec = UNDER_TEXT[source]
    local text = frame[spec.key]
    text:ClearAllPoints()
    if underName or barHidden then
        text:SetPoint("TOP", frame.name, "BOTTOM", 0, spec.nameY)
    else
        text:SetPoint("TOP", barAnchor, "BOTTOM", 0, spec.barY)
    end
    text:Show()
    BBP.SetNameShift(frame, source, shift)
    local split = not underName and barHidden and frame.bbpHideHp and BetterBlizzPlatesDB.friendlyHideHealthBarAbove or false
    local copy = text.bbpBarCopy
    if not split then
        text.bbpSplit = false
        text:SetAlpha(1)
        if copy then copy:Hide() end
        return
    end
    if not copy then
        local layer, sublevel = text:GetDrawLayer()
        copy = frame:CreateFontString(nil, layer, nil, sublevel)
        text.bbpBarCopy = copy
    end
    text.bbpSplit = true
    copy:SetFont(text:GetFont())
    copy:SetText(text:GetText())
    copy:SetTextColor(text:GetTextColor())
    copy:SetIgnoreParentScale(false)
    copy:SetScale(text:GetScale())
    copy:SetIgnoreParentScale(true)
    copy:ClearAllPoints()
    copy:SetPoint("TOP", barAnchor, "BOTTOM", 0, spec.barY)
    copy:Show()
    ApplyUnderTextAlpha(frame, text)
end

local healthAboveFrame
function BBP.ToggleHideHealthbarAbove()
    local db = BetterBlizzPlatesDB
    if db.friendlyHideHealthBar and db.friendlyHideHealthBarAbove then
        if not healthAboveFrame then
            healthAboveFrame = CreateFrame("Frame")
            healthAboveFrame:SetScript("OnEvent", function(_, _, unit)
                local _, frame = BBP.GetSafeNameplate(unit)
                if not frame or not frame.bbpHideHp or frame.ciChange or frame.murlocModeActive then return end
                BBP.ApplyHideHpAlpha(frame)
            end)
        end
        healthAboveFrame:RegisterEvent("UNIT_HEALTH")
        healthAboveFrame:RegisterEvent("UNIT_MAXHEALTH")
    elseif healthAboveFrame then
        healthAboveFrame:UnregisterAllEvents()
    end
end

function BBP.HideHealthbarZoneAllows(category)
    local db = BetterBlizzPlatesDB
    return db.friendlyHideHealthBar and db[HIDE_IN .. zoneSuffix[category]] and db[HIDE_ON .. "Player"] and db[HIDE_ON .. "Party"]
end

local rosterFrame
local rosterQueued
local rosterSignature
local rosterParts = {}

local function RosterSignature()
    local prefix, count = "party", GetNumSubgroupMembers()
    if IsInRaid() then
        prefix, count = "raid", GetNumGroupMembers()
    end
    for i = 1, count do
        local guid = UnitGUID(prefix .. i)
        if issecretvalue(guid) then return nil end
        rosterParts[i] = guid or ""
    end
    for i = count + 1, #rosterParts do
        rosterParts[i] = nil
    end
    return prefix .. table.concat(rosterParts, ",")
end

local function RosterRefresh()
    rosterQueued = nil
    if InCombatLockdown() then
        rosterFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    local signature = RosterSignature()
    if signature and signature == rosterSignature then return end
    rosterSignature = signature
    BBP.RefreshAllNameplates()
end

local function OnRosterEvent(self, event)
    if event == "PLAYER_REGEN_ENABLED" then
        self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    elseif InCombatLockdown() then
        self:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    if rosterQueued then return end
    rosterQueued = true
    C_Timer.After(0.5, RosterRefresh)
end

local function PartyRowMatters(feature)
    local db = BetterBlizzPlatesDB
    local prefix = feature.groupPrefix
    if feature.nested then
        return db[prefix .. "Player"] and not db[prefix .. "Party"]
    end
    return (db[prefix .. "Party"] and true or false) ~= (db[prefix .. "Player"] and true or false)
end

function BBP.UpdateVisibilityRosterEvents()
    local needed = false
    for _, feature in ipairs(features) do
        if PartyRowMatters(feature) then
            needed = true
        end
    end
    local db = BetterBlizzPlatesDB
    if db.friendlyHideHealthBar and db.friendlyHideHealthBarAbove and db.friendlyHideHealthBarAboveParty then
        needed = true
    end
    if needed and not rosterFrame then
        rosterFrame = CreateFrame("Frame")
        rosterFrame:SetScript("OnEvent", OnRosterEvent)
    end
    if rosterFrame then
        if needed then
            rosterSignature = RosterSignature()
            rosterFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
        else
            rosterFrame:UnregisterEvent("GROUP_ROSTER_UPDATE")
            rosterFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
        end
    end
end

function BBP.UpdateVisibilityZone()
    local db = BetterBlizzPlatesDB
    local suffix = zoneSuffix[BBP.DetectNameplateToggleCategory()]
    local refresh = false
    for _, feature in ipairs(features) do
        local on = db[feature.prefix .. suffix] and true or false
        if BBP[feature.field] ~= on then
            BBP[feature.field] = on
            if db[feature.master] then refresh = true end
        end
    end
    if refresh then
        BBP.needsUpdate = true
        BBP.RefreshAllNameplates()
    end
end

function BBP.VisibilityRowsChanged()
    BBP.ToggleHideHealthbarAbove()
    BBP.UpdateVisibilityZone()
    BBP.UpdateVisibilityRosterEvents()
    BBP.UpdateNameplateToggles(true)
end

local function OnlyZones(db, prefix, keep)
    for _, zone in ipairs(zoneRows) do
        db[prefix .. zone.suffix] = keep[zone.suffix] or false
    end
end

local function OnlyGroups(db, prefix, keep)
    for _, suffix in ipairs(groupSuffixes) do
        db[prefix .. suffix] = keep[suffix] or false
    end
end

local function MigrateZoneOnly(db, prefix, arenaKey, bgKey)
    local arena, bg = db[arenaKey], db[bgKey]
    if arena or bg then
        OnlyZones(db, prefix, { Arena = arena, Bg = bg, EpicBg = bg })
    end
    db[arenaKey] = nil
    db[bgKey] = nil
end

function BBP.MigrateVisibilityRows()
    local db = BetterBlizzPlatesDB
    if db.visibilityRowsMigrated then return end

    local master, npc = db.friendlyHideHealthBar, db.friendlyHideHealthBarNpc
    if not BBP.isMainline then npc = master and npc end
    if master or npc then
        if not master then
            db.friendlyHideHealthBar = true
            OnlyGroups(db, HIDE_ON, {})
        end
        db[HIDE_ON .. "Npc"] = npc and true or false
        db[HIDE_ON .. "Pet"] = (npc and not db.friendlyHideHealthBarShowPet) and true or false
        db[HIDE_ON .. "OthersPets"] = db[HIDE_ON .. "Pet"]
        db[HIDE_ON .. "Target"] = not db.friendlyHideHealthBarShowTarget
    end
    if db.doNotHideFriendlyHealthbarInPve then
        db[HIDE_IN .. "Dungeon"] = false
        db[HIDE_IN .. "Raid"] = false
    end
    db.friendlyHideHealthBarNpc = nil
    db.friendlyHideHealthBarShowPet = nil
    db.friendlyHideHealthBarShowTarget = nil
    db.doNotHideFriendlyHealthbarInPve = nil

    MigrateZoneOnly(db, CLASS_IN, "classIconArenaOnly", "classIconBgOnly")
    local onlyParty, onlyFriends = db.classIndicatorOnlyParty, db.classIndicatorOnlyFriends
    if onlyParty or onlyFriends then
        OnlyGroups(db, CLASS_ON, { Party = onlyParty, Friend = onlyFriends, Guild = onlyFriends })
        db.classIndicatorEnemy = false
    end
    if db.classIndicatorOnlyHealer then
        db[CLASS_ON .. "Tank"] = false
        db[CLASS_ON .. "Damage"] = false
    end
    db.classIndicatorOnlyParty = nil
    db.classIndicatorOnlyFriends = nil
    db.classIndicatorOnlyHealer = nil

    MigrateZoneOnly(db, POINTER_IN, "partyPointerArenaOnly", "partyPointerBgOnly")
    if db.partyPointerOnlyParty then
        OnlyGroups(db, POINTER_ON, { Party = true })
    end
    if db.partyPointerHealerOnly then
        db[POINTER_ON .. "Tank"] = false
        db[POINTER_ON .. "Damage"] = false
    end
    db.partyPointerOnlyParty = nil
    db.partyPointerHealerOnly = nil

    db.visibilityRowsMigrated = true
end
