local ALPHABETS = { "korean", "roman", "russian", "simplifiedchinese", "traditionalchinese" }

local LOCALE_ALPHABET = {
    koKR = "korean",
    ruRU = "russian",
    zhCN = "simplifiedchinese",
    zhTW = "traditionalchinese",
}
local ownAlphabet = LOCALE_ALPHABET[GetLocale()] or "roman"

local stock = SystemFont_NamePlate
local supported = type(CreateFontFamily) == "function" and stock and stock.GetFontObjectForAlphabet ~= nil

local stockFiles = {}
if supported then
    for _, alphabet in ipairs(ALPHABETS) do
        local member = stock:GetFontObjectForAlphabet(alphabet)
        stockFiles[alphabet] = member and member:GetFont()
    end
end

local applied = {}

local function SetFontIfChanged(fontObject, file, size, flags)
    local last = applied[fontObject]
    if last and last[1] == file and last[2] == size and last[3] == flags then
        local f, s, fl = fontObject:GetFont()
        if f == last[4] and s == last[5] and fl == last[6] then return end
    end
    fontObject:SetFont(file, size, flags)
    if not last then
        last = {}
        applied[fontObject] = last
    end
    last[1], last[2], last[3] = file, size, flags
    last[4], last[5], last[6] = fontObject:GetFont()
end

local memberLists = {}

local function GetMembers(fontObject)
    local list = memberLists[fontObject]
    if list then return list end
    list = {}
    for _, alphabet in ipairs(ALPHABETS) do
        local member = fontObject:GetFontObjectForAlphabet(alphabet)
        if member and member ~= fontObject then
            list[#list + 1] = member
            list[#list + 1] = alphabet ~= ownAlphabet and stockFiles[alphabet] or false
        end
    end
    memberLists[fontObject] = list
    return list
end

function BBP.SetFontOnFontObject(fontObject, file, size, flags)
    fontObject:SetFont(file, size, flags)
    if not supported or not fontObject.GetFontObjectForAlphabet then return end
    local list = GetMembers(fontObject)
    for i = 1, #list, 2 do
        SetFontIfChanged(list[i], list[i + 1] or file, size, flags)
    end
end

local textFamilies = {}
local textFamiliesCount = 0

local function FindTextFamily(file, flags, size)
    local byFlags = textFamilies[file]
    local bySize = byFlags and byFlags[flags]
    return bySize and bySize[size]
end

local function CreateTextFamily(file, flags, size, key, shadow)
    local members = {}
    for i, alphabet in ipairs(ALPHABETS) do
        members[i] = {
            alphabet = alphabet,
            file = alphabet ~= ownAlphabet and stockFiles[alphabet] or file,
            height = size,
            flags = flags,
        }
    end
    textFamiliesCount = textFamiliesCount + 1
    local family = CreateFontFamily("BBPTextFont" .. textFamiliesCount, members)
    if shadow then
        family:SetShadowColor(0, 0, 0, 1)
        family:SetShadowOffset(1, -1)
        for _, alphabet in ipairs(ALPHABETS) do
            local member = family:GetFontObjectForAlphabet(alphabet)
            member:SetShadowColor(0, 0, 0, 1)
            member:SetShadowOffset(1, -1)
        end
    end
    local byFlags = textFamilies[file]
    if not byFlags then
        byFlags = {}
        textFamilies[file] = byFlags
    end
    local bySize = byFlags[key]
    if not bySize then
        bySize = {}
        byFlags[key] = bySize
    end
    bySize[size] = family
    return family
end

local function ShadowOn()
    local db = BetterBlizzPlatesDB
    return db.useCustomFont and db.customFontShadow or false
end

local function ApplyShadow(fontString, swapped)
    if ShadowOn() then
        local r, g, b, a = fontString:GetShadowColor()
        local x, y = fontString:GetShadowOffset()
        if r == 0 and g == 0 and b == 0 and a == 1 and x == 1 and y == -1 then
            if not swapped then return end
        else
            fontString.bbpShadowSaved = { r, g, b, a, x, y }
        end
        fontString:SetShadowColor(0, 0, 0, 1)
        fontString:SetShadowOffset(0, 0)
        fontString:SetShadowOffset(1, -1)
    elseif fontString.bbpShadowSaved then
        local saved = fontString.bbpShadowSaved
        fontString.bbpShadowSaved = nil
        fontString:SetShadowColor(saved[1], saved[2], saved[3], saved[4])
        fontString:SetShadowOffset(saved[5], saved[6])
    end
end

local function ApplyTextFont(fontString, file, size, flags)
    flags = flags or ""
    if not supported or not file or not size then
        fontString:SetFont(file, size, flags)
        return true
    end
    size = math.floor(size * 100 + 0.5) / 100
    local shadow = ShadowOn()
    local key = shadow and flags .. "|shadow" or flags
    local family = FindTextFamily(file, key, size) or CreateTextFamily(file, flags, size, key, shadow)
    local _, height = fontString:GetFont()
    local resized = not height or height - size > 0.01 or size - height > 0.01
    local current = fontString:GetFontObject()
    if current == family and not resized then return false end
    local r, g, b, a = fontString:GetTextColor()
    local sr, sg, sb, sa = fontString:GetShadowColor()
    local sx, sy = fontString:GetShadowOffset()
    local justifyH, justifyV = fontString:GetJustifyH(), fontString:GetJustifyV()
    if current == family then
        fontString:SetFontObject(stock)
    end
    fontString:SetFontObject(family)
    fontString:SetTextColor(r, g, b, a)
    fontString:SetShadowColor(sr, sg, sb, sa)
    fontString:SetShadowOffset(sx, sy)
    fontString:SetJustifyH(justifyH)
    fontString:SetJustifyV(justifyV)
    return true
end

function BBP.SetTextFont(fontString, file, size, flags)
    ApplyShadow(fontString, ApplyTextFont(fontString, file, size, flags))
end

local function SetHealthTextPart(text, file, size, flags)
    if not text then return false end
    BBP.SetTextFont(text, file, size, flags)
    text:SetFontHeight(size)
    return true
end

function BBP.SetHealthTextFont(frame, file, size, flags)
    local healthBar = frame.HealthBarsContainer.healthBar
    if SetHealthTextPart(healthBar.Text, file, size, flags)
        and SetHealthTextPart(healthBar.LeftText, file, size, flags) then
        SetHealthTextPart(healthBar.RightText, file, size, flags)
    end
end
