local MAX_WEAPON_SLOTS = 6
local SELECTION_HOLD_TIME = 1.0
local SELECTION_FADE_TIME = 0.25
local FASTSWITCH_HOLD_TIME = 2.0
local FASTSWITCH_FADE_TIME = 1.0
local SMALL_BOX_SIZE = 32
local LARGE_BOX_WIDE = 112
local LARGE_BOX_TALL = 80
local BOX_GAP = 6
local BOX_Y_POS = 16
local NUMBER_POS = 4
local TEXT_BOTTOM_OFFSET = 8
local BOX_ALPHA = 90
local SELECTED_BOX_ALPHA = 150
local EMPTY_BOX_ALPHA = 70
local TEXT_ALPHA = 220
local GLOW_PULSE = 3
local GLOW_PULSE_TIME = 0.5
local FONT_NUMBER = "HudSelectionNumbers"
local FONT_TEXT = "LambdaWeaponSelectionText"
local FONT_TEXT_GLOW = "LambdaWeaponSelectionTextGlow"
local FONT_ICON = "LambdaWeaponSelectionIcon"
local FONT_ICON_SELECTED = "LambdaWeaponSelectionIconGlow"
local EMPTY_COLOR = Color(255, 0, 0)

local function CreateFonts()
    surface.CreateFont(FONT_TEXT, {
        font = "Verdana",
        size = util.ScreenScaleH(7),
        weight = 700,
        blursize = 0,
        scanlines = 0,
        antialias = true,
        additive = true
    })

    surface.CreateFont(FONT_TEXT_GLOW, {
        font = "Verdana",
        size = util.ScreenScaleH(7),
        weight = 700,
        blursize = util.ScreenScaleH(2),
        scanlines = 2,
        antialias = true,
        additive = true
    })

    surface.CreateFont(FONT_ICON, {
        font = "HalfLife2",
        size = util.ScreenScaleH(64),
        weight = 0,
        blursize = 0,
        scanlines = 0,
        antialias = true,
        additive = true
    })

    surface.CreateFont(FONT_ICON_SELECTED, {
        font = "HalfLife2",
        size = util.ScreenScaleH(64),
        weight = 0,
        blursize = util.ScreenScaleH(4),
        scanlines = 2,
        antialias = true,
        additive = true
    })
end

CreateFonts()
hook.Add("OnScreenSizeChanged", "LambdaWeaponSelectionFonts", CreateFonts)

local WEAPON_ICONS = {
    ["weapon_smg1"] = "a",
    ["weapon_shotgun"] = "b",
    ["weapon_crowbar"] = "c",
    ["weapon_pistol"] = "d",
    ["weapon_357"] = "e",
    ["weapon_crossbow"] = "g",
    ["weapon_physgun"] = "h",
    ["weapon_rpg"] = "i",
    ["weapon_bugbait"] = "j",
    ["weapon_frag"] = "k",
    ["weapon_ar2"] = "l",
    ["weapon_physcannon"] = "m",
    ["weapon_stunstick"] = "n",
    ["weapon_slam"] = "o"
}

local hud_fastswitch = GetConVar("hud_fastswitch")

local Selection = {
    Open = false,
    Fast = false,
    Weapon = nil,
    Time = 0,
    ChangeTime = 0
}

local function CloseSelection()
    Selection.Open = false
    Selection.Fast = false
    Selection.Weapon = nil
end

local function OpenSelection(wep, fast)
    if Selection.Weapon ~= wep then
        Selection.ChangeTime = RealTime()
    end

    Selection.Open = not fast
    Selection.Fast = fast
    Selection.Weapon = wep
    Selection.Time = RealTime()
end

local function GetGlowBlur()
    local fraction = (RealTime() - Selection.ChangeTime) / GLOW_PULSE_TIME
    return math.max(GLOW_PULSE * (1 - fraction), 0)
end

local function CanUseWeaponSelection(ply)
    if ply:Alive() == false then return false end
    if ply:IsSuitEquipped() == false then return false end
    if ply:IsFlagSet(FL_FROZEN) then return false end
    if ply:InVehicle() and ply:GetAllowWeaponsInVehicle() == false then return false end
    return true
end

local function IsSelectable(ply, wep)
    return GAMEMODE:WeaponHasAmmo(ply, wep)
end

local function CompareWeapons(a, b)
    local slotA = a:GetSlot()
    local slotB = b:GetSlot()
    if slotA ~= slotB then return slotA < slotB end
    local posA = a:GetSlotPos()
    local posB = b:GetSlotPos()
    if posA ~= posB then return posA < posB end
    return a:EntIndex() < b:EntIndex()
end

local function GetSortedWeapons(ply, slot)
    local weapons = {}
    for _, wep in ipairs(ply:GetWeapons()) do
        local wepSlot = wep:GetSlot()
        if wepSlot < MAX_WEAPON_SLOTS and (slot == nil or wepSlot == slot) then
            table.insert(weapons, wep)
        end
    end

    table.sort(weapons, CompareWeapons)
    return weapons
end

local function FindNextSelectable(ply, weapons, ref, dir)
    local count = #weapons
    if count == 0 then return nil end
    local start = dir > 0 and 0 or count + 1
    for i, wep in ipairs(weapons) do
        if wep == ref then
            start = i
            break
        end
    end

    for step = 1, count do
        local wep = weapons[((start - 1 + (step * dir)) % count) + 1]
        if IsSelectable(ply, wep) then return wep end
    end

    return nil
end

local function ConfirmSelection(ply)
    local wep = Selection.Weapon
    if not IsValid(wep) then
        CloseSelection()
        return
    end

    if IsSelectable(ply, wep) == false then
        ply:EmitSound("Player.DenyWeaponSelection")
        return
    end

    input.SelectWeapon(wep)
    CloseSelection()
    ply:EmitSound("Player.WeaponSelected")
end

function GM:WeaponSelectionInput(ply, bind, pressed)
    if pressed == false then return false end
    if CanUseWeaponSelection(ply) == false then
        CloseSelection()
        return false
    end

    bind = string.lower(bind)
    local fast = hud_fastswitch:GetInt() > 0

    if bind == "invnext" or bind == "invprev" then
        local dir = bind == "invnext" and 1 or -1
        local ref = Selection.Open and Selection.Weapon or ply:GetActiveWeapon()
        local wep = FindNextSelectable(ply, GetSortedWeapons(ply), ref, dir)
        if wep == nil then return true end
        if fast then
            input.SelectWeapon(wep)
        end

        OpenSelection(wep, fast)
        ply:EmitSound("Player.WeaponSelectionMoveSlot")
        return true
    end

    local slotNum = string.match(bind, "^slot(%d+)$")
    if slotNum ~= nil then
        local slot = tonumber(slotNum) - 1
        if slot < 0 or slot >= MAX_WEAPON_SLOTS then return false end
        local activeWep = ply:GetActiveWeapon()
        local ref = fast and activeWep or (Selection.Open and Selection.Weapon or nil)
        local wep = FindNextSelectable(ply, GetSortedWeapons(ply, slot), ref, 1)
        if wep == nil then
            ply:EmitSound("Player.DenyWeaponSelection")
            return true
        end

        if fast then
            if wep ~= activeWep then
                input.SelectWeapon(wep)
            end
        else
            OpenSelection(wep, false)
            ply:EmitSound("Player.WeaponSelectionMoveSlot")
        end

        return true
    end

    if bind == "lastinv" then
        local prev = ply:GetPreviousWeapon()
        if IsValid(prev) and prev:IsWeapon() then
            if IsSelectable(ply, prev) then
                input.SelectWeapon(prev)
            else
                ply:EmitSound("Player.DenyWeaponSelection")
            end
        end

        return true
    end

    if Selection.Open then
        if bind == "+attack" or bind == "+attack2" then
            ConfirmSelection(ply)
            return true
        elseif bind == "cancelselect" then
            CloseSelection()
            ply:EmitSound("Player.WeaponSelectionClose")
            return true
        end
    end

    return false
end

local function GetSelectionAlpha()
    if Selection.Open == false and Selection.Fast == false then return 0 end
    local holdTime = SELECTION_HOLD_TIME
    local fadeTime = SELECTION_FADE_TIME
    if Selection.Fast then
        holdTime = FASTSWITCH_HOLD_TIME
        fadeTime = FASTSWITCH_FADE_TIME
    end

    local elapsed = RealTime() - Selection.Time
    if elapsed >= holdTime + fadeTime then
        CloseSelection()
        return 0
    end

    if elapsed <= holdTime then return 1 end
    return 1 - ((elapsed - holdTime) / fadeTime)
end

local function GetWeaponName(wep)
    local name = wep:GetPrintName()
    if string.sub(name, 1, 1) == "#" then
        name = language.GetPhrase(string.sub(name, 2))
    end

    return name
end

local function DrawBox(x, y, w, h, bgColor, boxAlpha, alpha, number, textColor)
    draw.RoundedBox(8, x, y, w, h, Color(bgColor.r, bgColor.g, bgColor.b, boxAlpha * alpha))
    if number == nil then return end
    local numberPos = util.ScreenScaleH(NUMBER_POS)
    surface.SetFont(FONT_NUMBER)
    surface.SetTextColor(textColor.r, textColor.g, textColor.b, 255 * alpha)
    surface.SetTextPos(x + numberPos, y + numberPos)
    surface.DrawText(tostring(number))
end

local function DrawGlowText(text, x, y, col, alpha, blur)
    for i = blur, 0, -1 do
        if i <= 0 then break end
        surface.SetTextColor(col.r, col.g, col.b, alpha * math.min(i, 1))
        surface.SetTextPos(x, y)
        surface.DrawText(text)
    end
end

local function DrawWeaponIcon(wep, x, y, w, h, col, alpha, blur)
    if wep:IsScripted() and wep.DrawWeaponSelection ~= nil then
        wep:DrawWeaponSelection(x, y, w, h, 255 * alpha, col)
        for i = blur, 0, -1 do
            if i <= 0 then break end
            wep:DrawWeaponSelection(x, y, w, h, 255 * alpha * math.min(i, 1), col)
        end

        return
    end

    local icon = WEAPON_ICONS[wep:GetClass()]
    if icon == nil then return end
    surface.SetFont(FONT_ICON)
    local iconW, iconH = surface.GetTextSize(icon)
    local iconX = x + ((w - iconW) / 2)
    local iconY = y + ((h - iconH) / 2)
    surface.SetTextColor(col.r, col.g, col.b, 255 * alpha)
    surface.SetFont(FONT_ICON_SELECTED)
    surface.SetTextPos(iconX, iconY)
    surface.DrawText(icon)
    DrawGlowText(icon, iconX, iconY, col, 255 * alpha, blur)
    surface.SetFont(FONT_ICON)
    surface.SetTextColor(col.r, col.g, col.b, 255 * alpha)
    surface.SetTextPos(iconX, iconY)
    surface.DrawText(icon)
end

local function DrawWeaponBox(ply, wep, selected, x, y, w, h, alpha, number, textColor, bgColor, blur)
    DrawBox(x, y, w, h, bgColor, selected and SELECTED_BOX_ALPHA or BOX_ALPHA, alpha, number, textColor)
    local col = IsSelectable(ply, wep) and textColor or EMPTY_COLOR
    if selected then
        DrawWeaponIcon(wep, x, y, w, h, col, alpha, blur)
    end

    local name = GetWeaponName(wep)
    surface.SetFont(FONT_TEXT)
    local textW, textH = surface.GetTextSize(name)
    local textX = x + ((w - textW) / 2)
    local textY = y + h - util.ScreenScaleH(TEXT_BOTTOM_OFFSET) - (textH / 2)
    if selected then
        surface.SetFont(FONT_TEXT_GLOW)
        DrawGlowText(name, textX, textY, col, TEXT_ALPHA * alpha, blur)
        surface.SetFont(FONT_TEXT)
    end

    surface.SetTextColor(col.r, col.g, col.b, TEXT_ALPHA * alpha)
    surface.SetTextPos(textX, textY)
    surface.DrawText(name)
end

function GM:DrawWeaponSelectionMenu()
    local alpha = GetSelectionAlpha()
    if alpha <= 0 then return end
    local ply = LocalPlayer()
    local selected = Selection.Weapon
    if not IsValid(ply) or not IsValid(selected) or CanUseWeaponSelection(ply) == false then
        CloseSelection()
        return
    end

    local textVec = util.StringToType(lambda_hud_text_color:GetString(), "vector")
    local bgVec = util.StringToType(lambda_hud_bg_color:GetString(), "vector")
    local textColor = Color(textVec.x, textVec.y, textVec.z)
    local bgColor = Color(bgVec.x, bgVec.y, bgVec.z)

    local smallBox = util.ScreenScaleH(SMALL_BOX_SIZE)
    local largeWide = util.ScreenScaleH(LARGE_BOX_WIDE)
    local largeTall = util.ScreenScaleH(LARGE_BOX_TALL)
    local unselectedTall = largeTall / 4
    local gap = util.ScreenScaleH(BOX_GAP)
    local yPos = util.ScreenScaleH(BOX_Y_POS)
    local width = ((MAX_WEAPON_SLOTS - 1) * (smallBox + gap)) + largeWide
    local x = (ScrW() - width) / 2
    local activeSlot = selected:GetSlot()
    local blur = GetGlowBlur()

    local slots = {}
    for _, wep in ipairs(GetSortedWeapons(ply)) do
        local slot = wep:GetSlot()
        slots[slot] = slots[slot] or {}
        table.insert(slots[slot], wep)
    end

    for slot = 0, MAX_WEAPON_SLOTS - 1 do
        local slotWeapons = slots[slot]
        if slot == activeSlot and slotWeapons ~= nil then
            local y = yPos
            for i, wep in ipairs(slotWeapons) do
                local isSelected = wep == selected
                local tall = isSelected and largeTall or unselectedTall
                DrawWeaponBox(ply, wep, isSelected, x, y, largeWide, tall, alpha, i == 1 and slot + 1 or nil, textColor, bgColor, blur)
                y = y + tall + gap
            end

            x = x + largeWide
        else
            if slotWeapons ~= nil then
                DrawBox(x, yPos, smallBox, smallBox, bgColor, BOX_ALPHA, alpha, slot + 1, textColor)
            else
                DrawBox(x, yPos, smallBox, smallBox, bgColor, EMPTY_BOX_ALPHA, alpha, nil, textColor)
            end

            x = x + smallBox
        end

        x = x + gap
    end
end
